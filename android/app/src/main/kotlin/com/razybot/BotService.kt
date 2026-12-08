package com.razybot

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import com.chaquo.python.Python
import kotlin.concurrent.thread

/**
 * Keeps the app's process alive while the learner's bot runs, with a
 * notification that can stop it. Ends itself when the program ends.
 */
class BotService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var wakeLock: PowerManager.WakeLock? = null

    private val watch = object : Runnable {
        override fun run() {
            if (runner().callAttr("running").toBoolean()) {
                handler.postDelayed(this, 3000)
            } else {
                stopSelf()
            }
        }
    }

    private fun runner() = Python.getInstance().getModule("razy_runner")

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == STOP) {
            // Stopping can take seconds, so keep it off the main thread.
            thread {
                runner().callAttr("stop")
                stopSelf()
            }
            return START_NOT_STICKY
        }
        val notification = notification()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(ID, notification)
        }
        if (wakeLock == null) {
            wakeLock = (getSystemService(Context.POWER_SERVICE) as PowerManager)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "razybot:bot")
                .apply { acquire(12 * 60 * 60 * 1000L) }
        }
        handler.removeCallbacks(watch)
        handler.postDelayed(watch, 3000)
        // A restarted process would have no program to run.
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacks(watch)
        wakeLock?.let { if (it.isHeld) it.release() }
        super.onDestroy()
    }

    @Suppress("DEPRECATION")
    private fun notification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(CHANNEL, "บอทที่กำลังทำงาน", NotificationManager.IMPORTANCE_LOW),
            )
            Notification.Builder(this, CHANNEL)
        } else {
            Notification.Builder(this)
        }
        val immutable = PendingIntent.FLAG_IMMUTABLE
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java), immutable,
        )
        val stop = PendingIntent.getService(
            this, 1, Intent(this, BotService::class.java).setAction(STOP), immutable,
        )
        return builder
            .setContentTitle("razybot")
            .setContentText("บอทของคุณกำลังทำงาน")
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setContentIntent(open)
            .setOngoing(true)
            .addAction(Notification.Action.Builder(null as android.graphics.drawable.Icon?, "หยุด", stop).build())
            .build()
    }

    private companion object {
        const val CHANNEL = "bot"
        const val ID = 1
        const val STOP = "com.razybot.STOP"
    }
}
