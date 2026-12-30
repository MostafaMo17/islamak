package com.islamak.app.widget

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.UserManager
import android.text.format.DateUtils
import android.view.View
import android.widget.RemoteViews
import com.islamak.app.R
import com.islamak.app.adhan.AdhanNotifications
import com.islamak.app.adhan.AdhanPrefsStore
import com.islamak.app.adhan.AdhanSchedule
import com.islamak.app.adhan.ScheduledPrayer
import com.islamak.app.platform.systemService
import java.util.Calendar

/** The next prayer on the home screen, read from the stored adhan schedule. */
class NextPrayerWidgetProvider : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_REFRESH) refresh(context)
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        refresh(context)
    }

    companion object {
        private const val ACTION_REFRESH = "com.islamak.app.REFRESH_WIDGET"
        private const val REFRESH_CODE = 9_100

        /** Android 12 does not accept a shorter window. */
        private const val WINDOW_MILLIS = 10 * 60_000L

        /** Redraws every copy. Does nothing while there is none. */
        fun refresh(context: Context) {
            // Before the first unlock after a restart there is no home screen.
            if (!context.systemService<UserManager>().isUserUnlocked) return
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(
                ComponentName(context, NextPrayerWidgetProvider::class.java),
            )
            if (ids.isEmpty()) return

            val schedule = AdhanPrefsStore(context).loadSchedule()
            val now = System.currentTimeMillis()
            val next = schedule?.prayers?.firstOrNull { it.timeMillis > now }
            manager.updateAppWidget(ids, draw(context, schedule, next))
            if (next != null) refreshAt(context, minOf(next.timeMillis, nextMidnight()))
        }

        private fun draw(
            context: Context,
            schedule: AdhanSchedule?,
            next: ScheduledPrayer?,
        ): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.widget_next_prayer)
            views.setOnClickPendingIntent(R.id.widget_root, AdhanNotifications.openApp(context))
            if (schedule == null || next == null) {
                views.setTextViewText(R.id.widget_prayer, context.getString(R.string.widget_empty))
                views.setTextViewText(R.id.widget_city, "")
                views.setViewVisibility(R.id.widget_time, View.GONE)
                views.setViewVisibility(R.id.widget_date, View.GONE)
                return views
            }
            views.setTextViewText(R.id.widget_prayer, next.label)
            views.setTextViewText(R.id.widget_time, next.timeLabel)
            views.setTextViewText(R.id.widget_city, schedule.city)
            views.setTextViewText(R.id.widget_date, dateToday(schedule, next))
            views.setViewVisibility(R.id.widget_time, View.VISIBLE)
            views.setViewVisibility(R.id.widget_date, View.VISIBLE)
            return views
        }

        /** After Isha the next prayer belongs to tomorrow, but the date does not. */
        private fun dateToday(schedule: AdhanSchedule, next: ScheduledPrayer): String {
            val today = schedule.prayers.firstOrNull { DateUtils.isToday(it.timeMillis) }
            return (today ?: next).dateLabel
        }

        private fun nextMidnight(): Long {
            val calendar = Calendar.getInstance()
            calendar.add(Calendar.DAY_OF_YEAR, 1)
            calendar.set(Calendar.HOUR_OF_DAY, 0)
            calendar.set(Calendar.MINUTE, 0)
            calendar.set(Calendar.SECOND, 0)
            calendar.set(Calendar.MILLISECOND, 0)
            return calendar.timeInMillis
        }

        /** Does not wake the phone: nobody sees the widget while it sleeps. */
        private fun refreshAt(context: Context, timeMillis: Long) {
            val operation = PendingIntent.getBroadcast(
                context,
                REFRESH_CODE,
                Intent(context, NextPrayerWidgetProvider::class.java).setAction(ACTION_REFRESH),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            context.systemService<AlarmManager>()
                .setWindow(AlarmManager.RTC, timeMillis + 1_000L, WINDOW_MILLIS, operation)
        }
    }
}
