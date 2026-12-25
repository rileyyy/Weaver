package com.example.weaver

import android.content.Intent
import android.os.Bundle
import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hands captures from the share sheet, the home-screen widget and the
 * launcher shortcut to Dart over the `weaver/quick_capture` channel. The
 * capture waits here until Dart takes it, so one that arrives before
 * Flutter is ready, or while signed out, isn't lost.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pending: Map<String, Any?>? = null

    // Whether the waiting share is the one that started this activity. Only
    // then does finishing it return the user to the app they shared from;
    // a share delivered to an already-running Weaver sends the task back
    // instead, so their place in Weaver survives.
    private var pendingStartedActivity = false
    private var shownShareStartedActivity = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // Recreating after process death, or reopening from Recents, hands
        // back the original intent: that capture was already dealt with.
        val isReplay = savedInstanceState != null ||
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (!isReplay) {
            pending = SharedIntentReader(this).read(intent)
            pendingStartedActivity = pending != null
        }
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val capture = SharedIntentReader(this).read(intent) ?: return
        pending = capture
        pendingStartedActivity = false
        channel?.invokeMethod("captureArrived", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "takePending" -> {
                        result.success(pending)
                        shownShareStartedActivity = pendingStartedActivity
                        pending = null
                    }
                    "finishShare" -> {
                        val message = call.argument<String>("message")
                        if (message != null) {
                            Toast.makeText(this@MainActivity, message, Toast.LENGTH_SHORT).show()
                        }
                        if (shownShareStartedActivity) finish() else moveTaskToBack(true)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    companion object {
        const val CHANNEL = "weaver/quick_capture"
        const val ACTION_QUICK_CAPTURE = "com.example.weaver.QUICK_CAPTURE"
    }
}
