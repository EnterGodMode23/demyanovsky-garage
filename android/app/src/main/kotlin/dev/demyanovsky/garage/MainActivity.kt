package dev.demyanovsky.garage

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        RecordingServiceChannel.attach(
            applicationContext,
            flutterEngine.dartExecutor.binaryMessenger,
        )
    }
}
