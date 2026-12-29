package com.soloquestapp.soloquest

import android.hardware.GeomagneticField
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Android compasses point to magnetic north; Qibla needs true north.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "solo_quest/native").setMethodCallHandler { call, result ->
            val lat = call.argument<Double>("lat")
            val lng = call.argument<Double>("lng")
            if (call.method != "declination" || lat == null || lng == null) {
                result.notImplemented()
            } else {
                result.success(GeomagneticField(lat.toFloat(), lng.toFloat(), 0f, System.currentTimeMillis()).declination.toDouble())
            }
        }
    }
}
