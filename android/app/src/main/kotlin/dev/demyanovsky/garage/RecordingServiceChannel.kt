package dev.demyanovsky.garage

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Bridges Flutter to the foreground recording service and relays notification stop actions. */
object RecordingServiceChannel : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private const val METHOD_CHANNEL = "dev.demyanovsky.garage/recording_service"
    private const val EVENT_CHANNEL = "dev.demyanovsky.garage/recording_events"

    private lateinit var appContext: Context
    private val mainHandler = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private val pendingEvents = mutableListOf<Map<String, Any?>>()

    fun attach(context: Context, messenger: BinaryMessenger) {
        appContext = context.applicationContext
        MethodChannel(messenger, METHOD_CHANNEL).setMethodCallHandler(this)
        EventChannel(messenger, EVENT_CHANNEL).setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> {
                try {
                    val connected = call.argument<Boolean>("connectedDevice") ?: false
                    RecordingService.start(appContext, connected)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("start_failed", e.message, null)
                }
            }
            "stop" -> {
                try {
                    RecordingService.stop(appContext)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("stop_failed", e.message, null)
                }
            }
            "isRunning" -> result.success(RecordingService.isRunning)
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
        if (pendingEvents.isNotEmpty()) {
            val copy = pendingEvents.toList()
            pendingEvents.clear()
            mainHandler.post { copy.forEach { events?.success(it) } }
        }
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    fun emitEvent(event: Map<String, Any?>) {
        mainHandler.post {
            val current = sink
            if (current != null) {
                current.success(event)
            } else {
                synchronized(pendingEvents) { pendingEvents.add(event) }
            }
        }
    }
}
