package com.islamak.app.adhan

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import com.islamak.app.platform.systemService

object AdhanNotificationChannels {
    /**
     * Silent on purpose. Android fixes the sound of a channel when it is created,
     * so the voice is played by [AdhanPlaybackService], where it can change.
     */
    const val PLAYBACK = "islamak_adhan_playback"

    private const val QUIET = "islamak_quiet_reminders"
    private const val REMINDER_DEFAULT_SOUND = "islamak_pre_adhan"
    private const val REMINDER_OWN_SOUND = "islamak_pre_adhan_sound"
    private const val REMINDER_FILE = "pre_adhan_reminder"

    fun createPlayback(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            PLAYBACK,
            "الأذان",
            NotificationManager.IMPORTANCE_HIGH,
        )
        channel.description = "يظهر عند دخول وقت الصلاة"
        channel.setSound(null, null)
        channel.enableVibration(true)
        channel.lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
        manager(context).createNotificationChannel(channel)
    }

    /**
     * Creates the reminder channel and returns its id. There are two ids, because
     * adding the sound file later could not change an existing channel.
     */
    fun createReminder(context: Context): String {
        val hasOwnSound = context.resources
            .getIdentifier(REMINDER_FILE, "raw", context.packageName) != 0
        val id = if (hasOwnSound) REMINDER_OWN_SOUND else REMINDER_DEFAULT_SOUND
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return id

        val channel = NotificationChannel(
            id,
            "تنبيه ما قبل الأذان",
            NotificationManager.IMPORTANCE_HIGH,
        )
        channel.description = "يسبق الأذان بالدقائق التي تختارها"
        if (hasOwnSound) {
            channel.setSound(
                Uri.parse("android.resource://${context.packageName}/raw/$REMINDER_FILE"),
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            manager(context).deleteNotificationChannel(REMINDER_DEFAULT_SOUND)
        }
        manager(context).createNotificationChannel(channel)
        return id
    }

    /** For the optional reminders: seen, not heard. */
    fun createQuiet(context: Context): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                QUIET,
                "التذكيرات الهادئة",
                NotificationManager.IMPORTANCE_DEFAULT,
            )
            channel.description = "الأذكار ويوم الجمعة وورد الختمة، بلا صوت"
            channel.setSound(null, null)
            channel.enableVibration(false)
            manager(context).createNotificationChannel(channel)
        }
        return QUIET
    }

    private fun manager(context: Context): NotificationManager =
        context.systemService<NotificationManager>()
}
