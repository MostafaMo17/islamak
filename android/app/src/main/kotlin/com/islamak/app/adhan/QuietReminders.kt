package com.islamak.app.adhan

import android.app.AlarmManager
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import com.islamak.app.MainActivity
import com.islamak.app.R
import com.islamak.app.platform.systemService
import java.util.Calendar

/** A reminder that comes back every day, or every week. */
data class QuietReminder(
    val id: String,
    val title: String,
    val text: String,
    /** Where a tap leads, a route of the app. */
    val route: String,
    val minutesOfDay: Int,
    /** A day of [Calendar], or 0 for every day. */
    val dayOfWeek: Int,
) {
    /** The first time after [now]. */
    fun nextTime(now: Long): Long {
        val calendar = Calendar.getInstance()
        calendar.timeInMillis = now
        calendar.set(Calendar.HOUR_OF_DAY, minutesOfDay / 60)
        calendar.set(Calendar.MINUTE, minutesOfDay % 60)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        while (
            calendar.timeInMillis <= now ||
            (dayOfWeek != 0 && calendar.get(Calendar.DAY_OF_WEEK) != dayOfWeek)
        ) {
            calendar.add(Calendar.DAY_OF_YEAR, 1)
        }
        return calendar.timeInMillis
    }
}

/**
 * The optional reminders. Android keeps the rules, not single dates, so they go on
 * however long the app stays closed.
 */
object QuietReminders {
    private const val EXTRA_ID = "reminderId"
    private const val CODES = 7_000

    /** More than there will ever be, to cancel every one of an older version. */
    private const val MAX = 10
    private const val NOTIFICATION_IDS = 100

    fun replace(context: Context, reminders: List<QuietReminder>) {
        AdhanPrefsStore(context).reminders = reminders
        arm(context)
    }

    /** Also after a restart or a clock change. */
    fun arm(context: Context) {
        val manager = context.systemService<AlarmManager>()
        for (index in 0 until MAX) manager.cancel(alarm(context, index, ""))
        AdhanPrefsStore(context).reminders.take(MAX).forEachIndexed { index, reminder ->
            armOne(context, index, reminder)
        }
    }

    /** Shows it, and prepares the next time. */
    fun onAlarm(context: Context, intent: Intent) {
        val reminders = AdhanPrefsStore(context).reminders
        val index = reminders.indexOfFirst { it.id == intent.getStringExtra(EXTRA_ID) }
        if (index < 0) return
        armOne(context, index, reminders[index])
        show(context, index, reminders[index])
    }

    /** A few minutes more or less do not matter, so no exact alarm is needed. */
    private fun armOne(context: Context, index: Int, reminder: QuietReminder) {
        context.systemService<AlarmManager>().setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            reminder.nextTime(System.currentTimeMillis()),
            alarm(context, index, reminder.id),
        )
    }

    private fun alarm(context: Context, index: Int, id: String): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            CODES + index,
            Intent(context, AdhanAlarmReceiver::class.java)
                .setAction(AdhanAlarmReceiver.ACTION_QUIET_REMINDER)
                .putExtra(EXTRA_ID, id),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun show(context: Context, index: Int, reminder: QuietReminder) {
        val open = PendingIntent.getActivity(
            context,
            CODES + index,
            Intent(context, MainActivity::class.java)
                .putExtra(MainActivity.EXTRA_ROUTE, reminder.route)
                .addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                ),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val channel = AdhanNotificationChannels.createQuiet(context)
        val notification = NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setColor(context.getColor(R.color.lapis))
            .setContentTitle(reminder.title)
            .setContentText(reminder.text)
            .setStyle(NotificationCompat.BigTextStyle().bigText(reminder.text))
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setSilent(true)
            .setAutoCancel(true)
            .setContentIntent(open)
            .build()
        context.systemService<NotificationManager>().notify(NOTIFICATION_IDS + index, notification)
    }
}
