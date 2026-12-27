package dev.demyanovsky.garage_obd_transport

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import java.io.IOException
import java.util.UUID
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

internal sealed interface RxItem {
    data class Data(val bytes: ByteArray) : RxItem
    data class Closed(val errorCode: String) : RxItem
}

/** Bounded byte queue shared by the socket reader thread, read() and disconnect(). */
internal class RxQueue {
    private val queue = LinkedBlockingQueue<RxItem>()

    fun clear() {
        queue.clear()
    }

    fun offerData(bytes: ByteArray) {
        if (bytes.isNotEmpty()) queue.offer(RxItem.Data(bytes))
    }

    fun offerClosed(code: String) {
        queue.offer(RxItem.Closed(code))
    }

    fun poll(timeoutMs: Long): RxItem? = queue.poll(timeoutMs, TimeUnit.MILLISECONDS)

    fun drainToClosed(code: String) {
        queue.clear()
        queue.offer(RxItem.Closed(code))
    }
}

/**
 * Classic RFCOMM host implementation. All socket I/O runs on Dispatchers.IO;
 * a dedicated reader thread blocks in InputStream.read and hands byte chunks
 * to [RxQueue]. Pigeon coroutine calls remain concurrent, so disconnect can
 * close the socket while read() is waiting.
 */
internal class RfcommHostApi(
    private val context: Context,
    messenger: BinaryMessenger,
) : ObdHostApi {
    private val queue = RxQueue()
    private val lock = Any()
    @Volatile private var socket: BluetoothSocket? = null
    @Volatile private var connected = false
    @Volatile private var readerGeneration = 0L

    init {
        ObdHostApi.setUp(messenger, this)
    }

    private fun adapter(): BluetoothAdapter? =
        (context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter

    private fun hasConnectPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        return context.checkSelfPermission(android.Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
    }

    override suspend fun isBluetoothEnabled(): Boolean = try {
        adapter()?.isEnabled == true
    } catch (_: SecurityException) {
        false
    }

    override suspend fun listBondedDevices(): DeviceListResult {
        if (!hasConnectPermission()) {
            return DeviceListResult(emptyList(), "permission_denied", "BLUETOOTH_CONNECT is required")
        }
        val adapter = adapter()
            ?: return DeviceListResult(emptyList(), "bluetooth_unavailable", "Bluetooth adapter not found")
        if (!adapter.isEnabled) {
            return DeviceListResult(emptyList(), "bluetooth_off", "Bluetooth is disabled")
        }
        return try {
            val devices = adapter.bondedDevices
                .map { BondedDevice(it.name ?: it.address, it.address) }
                .sortedBy { it.name.lowercase() }
            DeviceListResult(devices)
        } catch (e: SecurityException) {
            DeviceListResult(emptyList(), "permission_denied", e.message ?: "BLUETOOTH_CONNECT is required")
        }
    }

    override suspend fun connect(address: String, uuid: String, timeoutMs: Long): HostResult {
        if (!hasConnectPermission()) return fail("permission_denied", "BLUETOOTH_CONNECT is required")
        val adapter = adapter() ?: return fail("bluetooth_unavailable", "Bluetooth adapter not found")
        if (!adapter.isEnabled) return fail("bluetooth_off", "Bluetooth is disabled")

        disconnectInternal("reconnecting")
        val device = try {
            adapter.getRemoteDevice(address)
        } catch (e: IllegalArgumentException) {
            return fail("bad_address", e.message ?: "Invalid adapter address")
        }
        val socket = try {
            device.createRfcommSocketToServiceRecord(UUID.fromString(uuid))
        } catch (e: Throwable) {
            return fail("socket_create_failed", e.message ?: e.javaClass.simpleName)
        }

        val outcome = CompletableDeferred<HostResult>()
        val worker = Thread({
            try {
                socket.connect()
                outcome.complete(HostResult(true))
            } catch (e: Throwable) {
                outcome.complete(fail(mapIoError(e), e.message ?: e.javaClass.simpleName))
            }
        }, "garage-rfcomm-connect")
        worker.isDaemon = true
        worker.start()

        val result = withTimeoutOrNull(timeoutMs.coerceAtLeast(500)) { outcome.await() }
            ?: fail("timeout", "Connection timed out")
        if (!result.ok) {
            closeQuietly(socket)
            return result
        }
        synchronized(lock) {
            this.socket = socket
            connected = true
            startReaderLocked(socket)
        }
        return result
    }

    private fun startReaderLocked(s: BluetoothSocket) {
        val generation = ++readerGeneration
        // Discard the previous session's bytes and close marker; otherwise the
        // first ATZ read on the fresh socket receives the stale "reconnecting".
        queue.clear()
        Thread({
            val buffer = ByteArray(512)
            try {
                val input = s.inputStream
                while (connected && generation == readerGeneration) {
                    val read = input.read(buffer)
                    if (read < 0) break
                    if (read > 0) {
                        val chunk = buffer.copyOf(read)
                        synchronized(lock) {
                            if (connected && generation == readerGeneration) {
                                queue.offerData(chunk)
                            }
                        }
                    }
                }
                if (generation == readerGeneration) finishWithError(generation, "eof")
            } catch (_: IOException) {
                if (generation == readerGeneration) finishWithError(generation, "connection_lost")
            } catch (_: Throwable) {
                if (generation == readerGeneration) finishWithError(generation, "io_error")
            }
        }, "garage-rfcomm-reader").apply { isDaemon = true }.start()
    }

    private fun finishWithError(generation: Long, code: String) {
        synchronized(lock) {
            if (generation != readerGeneration) return
            connected = false
            readerGeneration++
            closeQuietly(socket)
            socket = null
            queue.offerClosed(code)
        }
    }

    override suspend fun disconnect() {
        disconnectInternal("disconnected")
    }

    private fun disconnectInternal(code: String) {
        synchronized(lock) {
            connected = false
            readerGeneration++
            closeQuietly(socket)
            socket = null
        }
        queue.drainToClosed(code)
    }

    override suspend fun isConnected(): Boolean = connected && socket?.isConnected == true

    override suspend fun write(data: ByteArray, timeoutMs: Long): HostResult = withContext(Dispatchers.IO) {
        val s = socket
        if (s == null || !connected) return@withContext fail("not_connected", "No RFCOMM socket")
        val generation = readerGeneration
        val outcome = CompletableDeferred<HostResult>()
        val worker = Thread({
            try {
                val out = s.outputStream
                out.write(data)
                out.flush()
                outcome.complete(HostResult(true))
            } catch (e: Throwable) {
                outcome.complete(fail(mapIoError(e), e.message ?: e.javaClass.simpleName))
            }
        }, "garage-rfcomm-write")
        worker.isDaemon = true
        worker.start()
        val result = withTimeoutOrNull(timeoutMs.coerceAtLeast(200)) { outcome.await() }
            ?: fail("timeout", "Write timed out")
        if (!result.ok) finishWithError(generation, "write_failed")
        result
    }

    override suspend fun read(timeoutMs: Long): ReadResult = withContext(Dispatchers.IO) {
        val item = queue.poll(timeoutMs.coerceIn(20, 2000))
        when (item) {
            is RxItem.Data -> ReadResult(item.bytes, false, null)
            is RxItem.Closed -> ReadResult(ByteArray(0), true, item.errorCode)
            null -> ReadResult(ByteArray(0), false, null)
        }
    }

    fun shutdown() {
        disconnectInternal("disconnected")
    }

    private fun fail(code: String, message: String) = HostResult(ok = false, errorCode = code, errorMessage = message)

    private fun mapIoError(e: Throwable): String = when (e) {
        is SecurityException -> "permission_denied"
        else -> "io_error"
    }

    private fun closeQuietly(s: BluetoothSocket?) {
        try {
            s?.close()
        } catch (_: Throwable) {
        }
    }
}
