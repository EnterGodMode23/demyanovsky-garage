package dev.demyanovsky.garage

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * Foreground service that keeps the process (and therefore the live Flutter
 * engine) alive while a trip is recording with the screen off. It never records
 * telemetry itself; the Dart recorder remains the single writer.
 */
class RecordingService : Service() {
    private var wakeLock: PowerManager.WakeLock? = null
    private var connectedDeviceForeground = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        createChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> startRecordingForeground(
                intent.getBooleanExtra(EXTRA_CONNECTED_DEVICE, false),
            )
            ACTION_STOP -> stopRecording()
            ACTION_STOP_FROM_NOTIFICATION -> {
                RecordingServiceChannel.emitEvent(mapOf("type" to "stop"))
                // If the Dart side is gone, do not leave a permanent notification behind.
                android.os.Handler(mainLooper).postDelayed({ stopRecording() }, 3000)
            }
            else -> stopSelf()
        }
        return START_NOT_STICKY
    }

    private fun startRecordingForeground(connectedDevice: Boolean) {
        val upgrade = connectedDevice && hasBluetoothConnect() && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q
        if (isRunning && (!upgrade || connectedDeviceForeground)) return
        val notification = buildNotification()
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                var types = ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION
                // Android 14 checks the runtime prerequisites of every type
                // passed here. Only request CONNECTED_DEVICE when an OBD session
                // is attached and BLUETOOTH_CONNECT is actually granted, so a
                // GPS-only trip never fails on a missing Nearby-devices grant.
                if (upgrade) {
                    types = types or ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE
                }
                startForeground(NOTIFICATION_ID, notification, types)
                connectedDeviceForeground = upgrade
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
            if (isRunning) return
            isRunning = true
            val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
            wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "demyanovsky_garage:recording").apply {
                setReferenceCounted(false)
                acquire()
            }
        } catch (e: Exception) {
            RecordingServiceChannel.emitEvent(
                mapOf("type" to "error", "code" to "foreground_start_failed", "message" to (e.message ?: e.javaClass.simpleName)),
            )
            stopSelf()
        }
    }

    private fun hasBluetoothConnect(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        return checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun stopRecording() {
        isRunning = false
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(true)
            }
        } catch (_: Exception) {
        }
        stopSelf()
    }

    override fun onDestroy() {
        isRunning = false
        connectedDeviceForeground = false
        try {
            wakeLock?.let { if (it.isHeld) it.release() }
        } catch (_: Exception) {
        }
        wakeLock = null
        super.onDestroy()
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        // The FlutterActivity (and its engine) is destroyed when the task is swiped away.
        // Stop the foreground service so it cannot claim to be recording without Dart.
        stopRecording()
        super.onTaskRemoved(rootIntent)
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java)
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Запись поездки",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Уведомление о фоновой записи поездки"
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openPending = PendingIntent.getActivity(
            this,
            1,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val stopIntent = Intent(this, RecordingService::class.java).setAction(ACTION_STOP_FROM_NOTIFICATION)
        val stopPending = PendingIntent.getService(
            this,
            2,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setContentTitle("Demyanovsky Garage")
            .setContentText("Идёт запись поездки")
            .setSmallIcon(android.R.drawable.ic_menu_mylocation)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setContentIntent(openPending)
            .addAction(0, "Завершить", stopPending)
            .build()
    }

    companion object {
        const val CHANNEL_ID = "trip_recording"
        const val NOTIFICATION_ID = 4242
        const val ACTION_START = "dev.demyanovsky.garage.recording.START"
        const val ACTION_STOP = "dev.demyanovsky.garage.recording.STOP"
        const val ACTION_STOP_FROM_NOTIFICATION = "dev.demyanovsky.garage.recording.STOP_FROM_NOTIFICATION"
        const val EXTRA_CONNECTED_DEVICE = "connectedDevice"
        @Volatile var isRunning: Boolean = false
            private set

        fun start(context: Context, connectedDevice: Boolean = false) {
            val intent = Intent(context, RecordingService::class.java)
                .setAction(ACTION_START)
                .putExtra(EXTRA_CONNECTED_DEVICE, connectedDevice)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, RecordingService::class.java))
        }
    }
}
