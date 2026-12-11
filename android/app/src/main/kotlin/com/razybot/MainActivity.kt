package com.razybot

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.util.Log
import android.os.Looper
import com.chaquo.python.Python
import com.chaquo.python.android.AndroidPlatform
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

// A fragment activity, which the fingerprint prompt needs.
class MainActivity : FlutterFragmentActivity() {
    // Starting and stopping Python can take seconds, so keep it off the UI thread.
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    // The bot still runs if the learner refuses; only the notification is hidden.
    private fun askToNotify() {
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1)
        }
    }

    private fun keepAlive() {
        val intent = Intent(this, BotService::class.java)
        try {
            if (Build.VERSION.SDK_INT >= 26) startForegroundService(intent) else startService(intent)
        } catch (error: Exception) {
            // Android refuses if the app has already left the screen.
            Log.w("razybot", "Could not start the background service", error)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "razybot/python")
            .setMethodCallHandler { call, result ->
                if (call.method == "run") askToNotify()
                worker.execute {
                    try {
                        if (!Python.isStarted()) {
                            Python.start(AndroidPlatform(applicationContext))
                        }
                        val runner = Python.getInstance().getModule("razy_runner")
                        when (call.method) {
                            "run" -> runner.callAttr(
                                "start",
                                call.argument<String>("code"),
                                call.argument<String>("token"),
                            )
                            "send" -> runner.callAttr("send", call.argument<String>("line"))
                            "stop" -> runner.callAttr("stop")
                        }
                        if (call.method == "run" && runner.callAttr("running").toBoolean()) {
                            main.post { keepAlive() }
                        }
                        val state = mapOf(
                            "running" to runner.callAttr("running").toBoolean(),
                            "output" to runner.callAttr("output").toString(),
                        )
                        main.post { result.success(state) }
                    } catch (error: Throwable) {
                        main.post { result.error("python", error.message, null) }
                    }
                }
            }
    }
}
