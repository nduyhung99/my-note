package io.github.nduyhung99.my_note

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var dartReady = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "my_note/home_widget")
        channel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "initialNote" -> {
                    dartReady = true
                    result.success(consumeNoteIntent(intent))
                }
                "update" -> {
                    try {
                        NotesWidget.setNote(
                            this,
                            call.argument<String>("id"),
                            call.argument<String>("title"),
                            call.argument<String>("body"),
                        )
                        result.success(null)
                    } catch (error: RuntimeException) {
                        result.error("widget_update", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (dartReady) {
            consumeNoteIntent(intent)?.let { channel?.invokeMethod("openNote", it) }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        dartReady = false
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun consumeNoteIntent(intent: Intent): String? {
        val link = intent.data
        if (link?.scheme != "mynote") return null
        intent.data = null
        return when (link.host) {
            "home" -> ""
            "note" -> link.pathSegments.singleOrNull()
            else -> null
        }
    }
}
