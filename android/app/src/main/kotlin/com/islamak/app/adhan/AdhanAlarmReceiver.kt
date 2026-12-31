package com.islamak.app.adhan

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.islamak.app.widget.NextPrayerWidgetProvider

class AdhanAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_QUIET_REMINDER) {
            QuietReminders.onAlarm(context, intent)
            return
        }
        val alert = AdhanAlert.readFrom(intent) ?: return
        // Moving the clock forward releases every alarm in between at once.
        val isLate = System.currentTimeMillis() - alert.timeMillis > LATE_MILLIS
        when (intent.action) {
            ACTION_ADHAN -> if (!isLate) {
                AdhanPlaybackService.start(context, alert)
                if (AdhanAlarmScheduler.isScheduleEnding(context)) {
                    AdhanNotifications.showScheduleEnding(context)
                }
            }
            ACTION_REMINDER -> if (!isLate) AdhanNotifications.showReminder(context, alert)
        }
        // Last: nothing may come before the adhan itself.
        NextPrayerWidgetProvider.refresh(context)
    }

    companion object {
        const val ACTION_ADHAN = "com.islamak.app.ADHAN"
        const val ACTION_REMINDER = "com.islamak.app.PRE_ADHAN"
        const val ACTION_QUIET_REMINDER = "com.islamak.app.QUIET_REMINDER"
        private const val LATE_MILLIS = 15 * 60_000L
    }
}
