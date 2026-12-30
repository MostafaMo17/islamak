package com.islamak.app.adhan

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import com.islamak.app.MainActivity
import com.islamak.app.R
import com.islamak.app.platform.systemService

object AdhanNotifications {
    const val PLAYBACK_ID = 1
    private const val REMINDER_ID = 2
    private const val EXPIRY_ID = 3

    private const val FLAGS = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

    /** Opens the adhan screen over the lock screen, with a button that stops it. */
    fun playback(context: Context, alert: AdhanAlert): Notification {
        AdhanNotificationChannels.createPlayback(context)
        val screen = PendingIntent.getActivity(
            context,
            0,
            Intent(context, AdhanAlertActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            FLAGS,
        )
        val stop = PendingIntent.getService(
            context,
            0,
            Intent(context, AdhanPlaybackService::class.java)
                .setAction(AdhanPlaybackService.ACTION_STOP),
            FLAGS,
        )
        return base(context, AdhanNotificationChannels.PLAYBACK, alert)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setOngoing(true)
            .setContentIntent(screen)
            .setFullScreenIntent(screen, true)
            .setDeleteIntent(stop)
            .addAction(R.drawable.ic_stat_adhan, "إيقاف الأذان", stop)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    fun showReminder(context: Context, alert: AdhanAlert) {
        val channel = AdhanNotificationChannels.createReminder(context)
        show(
            context,
            REMINDER_ID,
            base(context, channel, alert)
                .setCategory(NotificationCompat.CATEGORY_REMINDER)
                .setContentIntent(openApp(context))
                .setAutoCancel(true)
                .setTimeoutAfter(alert.minutesBefore * 60_000L + 60_000L)
                .build(),
        )
    }

    /**
     * For when Android does not allow the playback service to start, which happens
     * without the exact alarm permission. Uses the channel that has a sound.
     */
    fun showWithoutPlayback(context: Context, alert: AdhanAlert) {
        val channel = AdhanNotificationChannels.createReminder(context)
        show(
            context,
            REMINDER_ID,
            base(context, channel, alert)
                .setCategory(NotificationCompat.CATEGORY_ALARM)
                .setContentIntent(openApp(context))
                .setAutoCancel(true)
                .build(),
        )
    }

    /** The schedule covers two weeks and is renewed whenever the app opens. */
    fun showScheduleEnding(context: Context) {
        val channel = AdhanNotificationChannels.createReminder(context)
        show(
            context,
            EXPIRY_ID,
            builder(context, channel)
                .setContentTitle("افتح إسلامك ليستمر الأذان")
                .setContentText("المواقيت المحفوظة على وشك الانتهاء، وفتح التطبيق يجددها.")
                .setContentIntent(openApp(context))
                .setAutoCancel(true)
                .build(),
        )
    }

    fun openApp(context: Context): PendingIntent = PendingIntent.getActivity(
        context,
        1,
        Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_LAUNCHER)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        FLAGS,
    )

    private fun base(context: Context, channel: String, alert: AdhanAlert) =
        builder(context, channel)
            .setContentTitle(alert.title)
            .setContentText(alert.details)

    private fun builder(context: Context, channel: String) =
        NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setColor(context.getColor(R.color.lapis))
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)

    /** Without the notification permission Android drops it silently. */
    private fun show(context: Context, id: Int, notification: Notification) {
        context.systemService<NotificationManager>().notify(id, notification)
    }
}
