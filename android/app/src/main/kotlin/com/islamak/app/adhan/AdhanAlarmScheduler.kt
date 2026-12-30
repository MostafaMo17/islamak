package com.islamak.app.adhan

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import com.islamak.app.platform.systemService
import com.islamak.app.widget.NextPrayerWidgetProvider

/** Turns the stored schedule into Android alarms. */
object AdhanAlarmScheduler {
    private const val ADHAN_CODES = 1_000
    private const val REMINDER_CODES = 5_000
    private const val TEST_ADHAN_CODE = 9_001
    private const val TEST_REMINDER_CODE = 9_002

    /** Replaces everything that was scheduled before. */
    fun replaceSchedule(context: Context, schedule: AdhanSchedule) {
        AdhanPrefsStore(context).saveSchedule(schedule)
        rescheduleAllFromPrefs(context)
    }

    fun cancelSchedule(context: Context) {
        cancelAlarms(context)
        AdhanPrefsStore(context).clearSchedule()
        NextPrayerWidgetProvider.refresh(context)
    }

    /** After a restart, a clock change or an app update. Needs no Flutter. */
    fun rescheduleAllFromPrefs(context: Context) {
        cancelAlarms(context)
        setAlarms(context)
        NextPrayerWidgetProvider.refresh(context)
    }

    private fun setAlarms(context: Context) {
        val store = AdhanPrefsStore(context)
        val schedule = store.loadSchedule() ?: return
        val now = System.currentTimeMillis()
        schedule.prayers.forEachIndexed { index, prayer ->
            if (!prayer.adhanEnabled || prayer.timeMillis <= now) return@forEachIndexed
            setAlarm(
                context,
                prayer.timeMillis,
                alarmIntent(
                    context,
                    ADHAN_CODES + index,
                    AdhanAlarmReceiver.ACTION_ADHAN,
                    AdhanAlert(
                        title = "حان الآن موعد صلاة ${prayer.label}",
                        timeLabel = prayer.timeLabel,
                        city = schedule.city,
                        timeMillis = prayer.timeMillis,
                    ),
                ),
            )
            val minutes = schedule.preAdhanMinutes ?: return@forEachIndexed
            val reminderTime = prayer.timeMillis - minutes * 60_000L
            if (reminderTime <= now) return@forEachIndexed
            setAlarm(
                context,
                reminderTime,
                alarmIntent(
                    context,
                    REMINDER_CODES + index,
                    AdhanAlarmReceiver.ACTION_REMINDER,
                    AdhanAlert(
                        title = "اقترب موعد صلاة ${prayer.label}",
                        timeLabel = prayer.timeLabel,
                        city = schedule.city,
                        timeMillis = reminderTime,
                        minutesBefore = minutes,
                    ),
                ),
            )
        }
        store.armedCount = schedule.prayers.size
    }

    /** Whether this was one of the last alarms, so the user should open the app. */
    fun isScheduleEnding(context: Context): Boolean {
        val schedule = AdhanPrefsStore(context).loadSchedule() ?: return false
        val now = System.currentTimeMillis()
        val remaining = schedule.prayers.count { it.adhanEnabled && it.timeMillis > now }
        return remaining in 1..3
    }

    /** Goes through the same receiver, service and screen as a real adhan. */
    fun scheduleSingleTest(context: Context, delaySeconds: Int) {
        val time = System.currentTimeMillis() + delaySeconds * 1_000L
        val alert = AdhanAlert(
            title = "تجربة الأذان",
            timeLabel = "هكذا يظهر الأذان عند دخول الوقت",
            city = "",
            timeMillis = time,
        )
        setAlarm(
            context,
            time,
            alarmIntent(context, TEST_ADHAN_CODE, AdhanAlarmReceiver.ACTION_ADHAN, alert),
        )
    }

    fun scheduleTestReminder(context: Context, delaySeconds: Int) {
        val time = System.currentTimeMillis() + delaySeconds * 1_000L
        val alert = AdhanAlert(
            title = "تجربة تنبيه ما قبل الأذان",
            timeLabel = "هكذا يصلك التنبيه قبل كل صلاة",
            city = "",
            timeMillis = time,
            minutesBefore = 1,
        )
        setAlarm(
            context,
            time,
            alarmIntent(context, TEST_REMINDER_CODE, AdhanAlarmReceiver.ACTION_REMINDER, alert),
        )
    }

    fun canScheduleExact(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            context.systemService<AlarmManager>().canScheduleExactAlarms()

    /** An alarm clock rings to the minute, even while the phone is asleep. */
    private fun setAlarm(context: Context, timeMillis: Long, operation: PendingIntent) {
        val manager = context.systemService<AlarmManager>()
        if (canScheduleExact(context)) {
            try {
                manager.setAlarmClock(
                    AlarmManager.AlarmClockInfo(timeMillis, AdhanNotifications.openApp(context)),
                    operation,
                )
                return
            } catch (error: SecurityException) {
                // The permission was taken away in between. Continue below.
            }
        }
        manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, timeMillis, operation)
    }

    private fun alarmIntent(
        context: Context,
        requestCode: Int,
        action: String,
        alert: AdhanAlert,
    ): PendingIntent = PendingIntent.getBroadcast(
        context,
        requestCode,
        alert.writeTo(Intent(context, AdhanAlarmReceiver::class.java).setAction(action)),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun cancelAlarms(context: Context) {
        for (index in 0 until AdhanPrefsStore(context).armedCount) {
            cancel(context, ADHAN_CODES + index, AdhanAlarmReceiver.ACTION_ADHAN)
            cancel(context, REMINDER_CODES + index, AdhanAlarmReceiver.ACTION_REMINDER)
        }
    }

    private fun cancel(context: Context, requestCode: Int, action: String) {
        val existing = PendingIntent.getBroadcast(
            context,
            requestCode,
            Intent(context, AdhanAlarmReceiver::class.java).setAction(action),
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        ) ?: return
        context.systemService<AlarmManager>().cancel(existing)
        existing.cancel()
    }
}
