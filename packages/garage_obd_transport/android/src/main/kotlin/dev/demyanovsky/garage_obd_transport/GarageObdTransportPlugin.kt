package dev.demyanovsky.garage_obd_transport

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger

class GarageObdTransportPlugin : FlutterPlugin {
    private var hostApi: RfcommHostApi? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        hostApi = RfcommHostApi(binding.applicationContext, binding.binaryMessenger)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        hostApi?.shutdown()
        ObdHostApi.setUp(binding.binaryMessenger, null)
        hostApi = null
    }
}
