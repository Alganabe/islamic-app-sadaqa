package com.alganabe.islamicappsadaqa
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "noor.alquran/widget").setMethodCallHandler { call, result ->
            when (call.method) {
                "updateWidget" -> { PrayerWidgetProvider.refreshAll(this); result.success(true) }
                else -> result.notImplemented()
            }
        }
    }
}
