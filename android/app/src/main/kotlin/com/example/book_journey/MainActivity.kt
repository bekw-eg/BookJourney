package com.example.book_journey

import io.flutter.embedding.android.FlutterActivity

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val prefs = getSharedPreferences("reading", MODE_PRIVATE)
        MethodChannel(engine.dartExecutor.binaryMessenger, "book_journey/reading")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "load" -> result.success(prefs.getInt("mask", 0))
                    "save" -> {
                        prefs.edit().putInt("mask", call.arguments as Int).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
