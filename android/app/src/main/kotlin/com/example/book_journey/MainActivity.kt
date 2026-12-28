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
                    "load" -> {
                        val name = call.arguments as String
                        val key = if (name.isEmpty()) "mask" else "mask:$name"
                        result.success(if (prefs.contains(key)) prefs.getInt(key, 0) else null)
                    }
                    "save" -> {
                        val name = call.argument<String>("name")!!
                        val key = if (name.isEmpty()) "mask" else "mask:$name"
                        prefs.edit().putInt(key, call.argument<Int>("mask")!!).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
