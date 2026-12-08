package com.razybot

import android.os.Handler
import android.os.Looper
import com.chaquo.python.Python
import com.chaquo.python.android.AndroidPlatform
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    // Starting and stopping Python can take seconds, so keep it off the UI thread.
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "razybot/python")
            .setMethodCallHandler { call, result ->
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
