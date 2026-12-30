package com.islamak.app.adhan

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.VibrationEffect
import android.os.Vibrator
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import com.islamak.app.platform.systemService

/** Plays the adhan with the screen off, until it ends or the user stops it. */
class AdhanPlaybackService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val attributes: AudioAttributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_ALARM)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()

    private var player: AdhanPlayer? = null
    private var focus: AdhanAudioFocus? = null
    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val alert = if (intent == null) null else AdhanAlert.readFrom(intent)
        when (intent?.action) {
            ACTION_PLAY -> if (alert == null) stopSelf() else begin(alert)
            ACTION_MUTE -> player?.mute()
            else -> stopSelf()
        }
        // A killed adhan must not start again at some later moment.
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        stopSound()
        releaseWakeLock()
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        AdhanPlaybackState.update(null)
        super.onDestroy()
    }

    private fun begin(alert: AdhanAlert) {
        try {
            // First of all: Android ends the app if this comes too late.
            ServiceCompat.startForeground(
                this,
                AdhanNotifications.PLAYBACK_ID,
                AdhanNotifications.playback(this, alert),
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
            )
        } catch (error: RuntimeException) {
            AdhanNotifications.showWithoutPlayback(this, alert)
            stopSelf()
            return
        }
        stopSound()
        acquireWakeLock()
        AdhanPlaybackState.update(alert)
        handler.postDelayed({ stopSelf() }, MAX_MILLIS)

        val schedule = AdhanPrefsStore(this).loadSchedule()
        if (schedule?.respectSilentMode == true && isPhoneSilenced()) {
            showSilently()
            return
        }
        val newFocus = AdhanAudioFocus(this, attributes, ::onFocusChange)
        if (!newFocus.request()) {
            showSilently()
            return
        }
        focus = newFocus
        val newPlayer = AdhanPlayer(this, attributes) { hasPlayed ->
            if (hasPlayed) stopSelf() else showSilently()
        }
        player = newPlayer
        newPlayer.play(
            AdhanVoices.playbackOrder(this, schedule?.muadhinId.orEmpty()),
        )
    }

    private fun onFocusChange(change: Int) {
        when (change) {
            AudioManager.AUDIOFOCUS_GAIN -> player?.resume()
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> player?.pause()
            AudioManager.AUDIOFOCUS_LOSS -> stopSelf()
        }
    }

    private fun isPhoneSilenced(): Boolean =
        systemService<AudioManager>().ringerMode != AudioManager.RINGER_MODE_NORMAL

    /** Keeps the notification for a minute, with a vibration instead of sound. */
    private fun showSilently() {
        val pattern = longArrayOf(0, 600, 400, 600, 400, 600)
        val vibrator = systemService<Vibrator>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createWaveform(pattern, -1))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(pattern, -1)
        }
        handler.postDelayed({ stopSelf() }, SILENT_MILLIS)
    }

    private fun stopSound() {
        handler.removeCallbacksAndMessages(null)
        player?.release()
        player = null
        focus?.abandon()
        focus = null
    }

    /** Lets go by itself after five minutes, whatever happens. */
    private fun acquireWakeLock() {
        releaseWakeLock()
        val lock = systemService<PowerManager>()
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "islamak:adhan")
        lock.acquire(WAKE_LOCK_MILLIS)
        wakeLock = lock
    }

    private fun releaseWakeLock() {
        wakeLock?.let { lock -> if (lock.isHeld) lock.release() }
        wakeLock = null
    }

    companion object {
        const val ACTION_PLAY = "com.islamak.app.PLAY_ADHAN"
        const val ACTION_STOP = "com.islamak.app.STOP_ADHAN"
        const val ACTION_MUTE = "com.islamak.app.MUTE_ADHAN"

        private const val WAKE_LOCK_MILLIS = 5 * 60_000L

        /** An imported file can be an hour long. */
        private const val MAX_MILLIS = 8 * 60_000L
        private const val SILENT_MILLIS = 60_000L

        fun start(context: Context, alert: AdhanAlert) {
            val intent = Intent(context, AdhanPlaybackService::class.java).setAction(ACTION_PLAY)
            alert.writeTo(intent)
            try {
                ContextCompat.startForegroundService(context, intent)
            } catch (error: IllegalStateException) {
                // Android 12+ allows this from the background only for exact
                // alarms, or without battery restrictions.
                AdhanNotifications.showWithoutPlayback(context, alert)
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, AdhanPlaybackService::class.java))
        }

        /** Only while the adhan is playing. */
        fun mute(context: Context) {
            context.startService(
                Intent(context, AdhanPlaybackService::class.java).setAction(ACTION_MUTE),
            )
        }
    }
}
