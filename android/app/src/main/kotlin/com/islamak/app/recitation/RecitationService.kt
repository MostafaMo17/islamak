package com.islamak.app.recitation

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaMetadata
import android.media.MediaPlayer
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import com.islamak.app.R
import com.islamak.app.adhan.AdhanNotifications
import com.islamak.app.platform.systemService

/**
 * Plays one recording at a time, also with the screen off, and shows it on the lock
 * screen. It knows nothing about ayahs: Dart decides what comes next and sets a
 * marker, see `RecitationController`.
 *
 * Everything runs on the main thread.
 */
class RecitationService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val attributes: AudioAttributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
        .build()

    private var player: MediaPlayer? = null
    private var session: MediaSession? = null
    private var focusRequest: AudioFocusRequest? = null
    private var title = ""
    private var subtitle = ""
    private var isPrepared = false
    private var isWantedPlaying = false
    private var isPausedByOthers = false
    private var hasNoisyReceiver = false

    /** Reaching this position reports it, and first jumps to [markerTarget]. */
    private var markerMillis = NONE
    private var markerTarget = NONE
    private var ticks = 0

    private val focusListener = AudioManager.OnAudioFocusChangeListener { change -> onFocusChange(change) }

    /** Unplugged headphones must not make the phone recite aloud. */
    private val noisyReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = pause()
    }

    private val tick = object : Runnable {
        override fun run() {
            onTick()
            handler.postDelayed(this, TICK_MILLIS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        current = this
        val newSession = MediaSession(this, "islamak-recitation")
        newSession.setCallback(
            object : MediaSession.Callback() {
                override fun onPlay() = resume()
                override fun onPause() = pause()
                override fun onStop() = stopSelf()
                override fun onSkipToNext() = emit("command", "name" to "next")
                override fun onSkipToPrevious() = emit("command", "name" to "previous")
                override fun onSeekTo(pos: Long) {
                    seekTo(pos.toInt())
                    emit("command", "name" to "seeked", "position" to pos.toInt())
                }
            },
            handler,
        )
        newSession.isActive = true
        session = newSession
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent != null && intent.action == ACTION_LOAD) {
            load(intent)
            return START_NOT_STICKY
        }
        // A button of an old notification: nothing is loaded, so there is nothing to do.
        if (player == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        when (intent?.action) {
            ACTION_TOGGLE -> if (isWantedPlaying) pause() else resume()
            ACTION_NEXT -> emit("command", "name" to "next")
            ACTION_PREVIOUS -> emit("command", "name" to "previous")
            else -> stopSelf()
        }
        return START_NOT_STICKY
    }

    /** Swiped away: Dart is gone, so nobody could control the recitation. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        stopSelf()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        releasePlayer()
        abandonFocus()
        unregisterNoisyReceiver()
        session?.release()
        session = null
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        if (current === this) current = null
        emit("stopped")
        super.onDestroy()
    }

    // --- Called by RecitationChannel and the lock screen ---

    private fun load(intent: Intent) {
        title = intent.getStringExtra(EXTRA_TITLE).orEmpty()
        subtitle = intent.getStringExtra(EXTRA_SUBTITLE).orEmpty()
        val source = intent.getStringExtra(EXTRA_SOURCE).orEmpty()
        val startMillis = intent.getIntExtra(EXTRA_START, 0)
        releasePlayer()
        isWantedPlaying = true
        isPausedByOthers = false
        try {
            showInForeground()
        } catch (error: RuntimeException) {
            fail("FOREGROUND")
            return
        }
        if (!requestFocus()) {
            fail("BUSY")
            return
        }
        val newPlayer = MediaPlayer()
        player = newPlayer
        try {
            newPlayer.setAudioAttributes(attributes)
            newPlayer.setWakeMode(applicationContext, PowerManager.PARTIAL_WAKE_LOCK)
            newPlayer.setDataSource(source)
            newPlayer.setOnPreparedListener { onPrepared(it, startMillis) }
            newPlayer.setOnCompletionListener { onCompleted() }
            newPlayer.setOnErrorListener { _, what, extra ->
                fail("PLAYER $what $extra")
                true
            }
            newPlayer.setOnInfoListener { _, what, _ ->
                if (what == MediaPlayer.MEDIA_INFO_BUFFERING_START) emit("buffering", "value" to true)
                if (what == MediaPlayer.MEDIA_INFO_BUFFERING_END) emit("buffering", "value" to false)
                false
            }
            newPlayer.prepareAsync()
        } catch (error: Exception) {
            fail("SOURCE")
        }
    }

    fun resume() {
        isWantedPlaying = true
        isPausedByOthers = false
        val ready = player ?: return
        if (!isPrepared || !requestFocus()) return
        ready.start()
        onPlayingChanged(true)
    }

    fun pause() {
        isWantedPlaying = false
        val ready = player ?: return
        if (isPrepared && ready.isPlaying) ready.pause()
        onPlayingChanged(false)
    }

    fun seekTo(positionMillis: Int) {
        val ready = player ?: return
        if (!isPrepared) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // The default jumps to an earlier point and would repeat a syllable.
            ready.seekTo(positionMillis.toLong(), MediaPlayer.SEEK_CLOSEST)
        } else {
            ready.seekTo(positionMillis)
        }
        updateSession()
    }

    fun setMarker(positionMillis: Int, targetMillis: Int) {
        markerMillis = positionMillis
        markerTarget = targetMillis
    }

    fun setSubtitle(value: String) {
        if (value == subtitle) return
        subtitle = value
        updateSession()
        if (isPrepared) systemService<NotificationManager>().notify(NOTIFICATION_ID, buildNotification())
    }

    // --- Playback ---

    private fun onPrepared(ready: MediaPlayer, startMillis: Int) {
        isPrepared = true
        emit("prepared", "duration" to ready.duration)
        if (startMillis > 0) seekTo(startMillis)
        if (isWantedPlaying) {
            ready.start()
            onPlayingChanged(true)
        }
        handler.removeCallbacks(tick)
        handler.post(tick)
    }

    private fun onTick() {
        val ready = player ?: return
        if (!isPrepared || !ready.isPlaying) return
        val position = ready.currentPosition
        if (markerMillis != NONE && position >= markerMillis) {
            val reached = markerMillis
            val target = markerTarget
            markerMillis = NONE
            markerTarget = NONE
            // Before telling Dart: waiting for it would let the next ayah begin.
            if (target != NONE) seekTo(target)
            emit("marker", "position" to reached)
        }
        ticks++
        if (ticks % TICKS_PER_POSITION == 0) emit("position", "position" to position)
    }

    private fun onCompleted() {
        isWantedPlaying = false
        onPlayingChanged(false)
        // Last: Dart may start again right away.
        emit("completed")
    }

    private fun onPlayingChanged(isPlaying: Boolean) {
        if (isPlaying) registerNoisyReceiver() else unregisterNoisyReceiver()
        updateSession()
        systemService<NotificationManager>().notify(NOTIFICATION_ID, buildNotification())
        emit("playing", "value" to isPlaying)
    }

    private fun fail(code: String) {
        emit("error", "code" to code)
        stopSelf()
    }

    private fun releasePlayer() {
        handler.removeCallbacks(tick)
        isPrepared = false
        markerMillis = NONE
        markerTarget = NONE
        player?.release()
        player = null
    }

    // --- Other apps ---

    private fun onFocusChange(change: Int) {
        when (change) {
            AudioManager.AUDIOFOCUS_GAIN -> if (isPausedByOthers) resume()
            AudioManager.AUDIOFOCUS_LOSS -> pause()
            // The adhan, a call or a navigation voice. Never recite below them.
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT,
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK,
            -> if (isWantedPlaying) {
                pause()
                isPausedByOthers = true
            }
        }
    }

    private fun requestFocus(): Boolean {
        val manager = systemService<AudioManager>()
        val answer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = focusRequest ?: AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                .setAudioAttributes(attributes)
                .setWillPauseWhenDucked(true)
                .setOnAudioFocusChangeListener(focusListener, handler)
                .build()
            focusRequest = request
            manager.requestAudioFocus(request)
        } else {
            @Suppress("DEPRECATION")
            manager.requestAudioFocus(focusListener, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN)
        }
        return answer == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    private fun abandonFocus() {
        val manager = systemService<AudioManager>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focusRequest?.let { manager.abandonAudioFocusRequest(it) }
            focusRequest = null
        } else {
            @Suppress("DEPRECATION")
            manager.abandonAudioFocus(focusListener)
        }
    }

    private fun registerNoisyReceiver() {
        if (hasNoisyReceiver) return
        ContextCompat.registerReceiver(
            this,
            noisyReceiver,
            IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY),
            ContextCompat.RECEIVER_NOT_EXPORTED,
        )
        hasNoisyReceiver = true
    }

    private fun unregisterNoisyReceiver() {
        if (!hasNoisyReceiver) return
        unregisterReceiver(noisyReceiver)
        hasNoisyReceiver = false
    }

    // --- Lock screen and notification ---

    private fun updateSession() {
        val active = session ?: return
        val ready = player
        val position = if (ready != null && isPrepared) ready.currentPosition.toLong() else 0L
        val state = when {
            !isPrepared -> PlaybackState.STATE_BUFFERING
            isWantedPlaying -> PlaybackState.STATE_PLAYING
            else -> PlaybackState.STATE_PAUSED
        }
        active.setPlaybackState(
            PlaybackState.Builder()
                .setActions(
                    PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or
                        PlaybackState.ACTION_PLAY_PAUSE or PlaybackState.ACTION_STOP or
                        PlaybackState.ACTION_SKIP_TO_NEXT or PlaybackState.ACTION_SKIP_TO_PREVIOUS or
                        PlaybackState.ACTION_SEEK_TO,
                )
                .setState(state, position, if (isWantedPlaying) 1f else 0f)
                .build(),
        )
        active.setMetadata(
            MediaMetadata.Builder()
                .putString(MediaMetadata.METADATA_KEY_TITLE, title)
                .putString(MediaMetadata.METADATA_KEY_ARTIST, subtitle)
                .putLong(
                    MediaMetadata.METADATA_KEY_DURATION,
                    if (ready != null && isPrepared) ready.duration.toLong() else -1L,
                )
                .build(),
        )
    }

    private fun showInForeground() {
        createChannel()
        updateSession()
        ServiceCompat.startForeground(
            this,
            NOTIFICATION_ID,
            buildNotification(),
            ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
        )
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            CHANNEL,
            "تلاوة القرآن",
            NotificationManager.IMPORTANCE_LOW,
        )
        channel.description = "أزرار التحكم أثناء الاستماع"
        channel.setShowBadge(false)
        channel.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        systemService<NotificationManager>().createNotificationChannel(channel)
    }

    private fun buildNotification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val style = Notification.MediaStyle().setShowActionsInCompactView(0, 1, 2)
        session?.let { style.setMediaSession(it.sessionToken) }
        val toggleIcon = if (isWantedPlaying) {
            android.R.drawable.ic_media_pause
        } else {
            android.R.drawable.ic_media_play
        }
        return builder
            .setSmallIcon(R.drawable.ic_stat_adhan)
            .setColor(getColor(R.color.lapis))
            .setContentTitle(title)
            .setContentText(subtitle)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setOngoing(isWantedPlaying)
            .setContentIntent(AdhanNotifications.openApp(this))
            .setDeleteIntent(control(ACTION_STOP, 14))
            .addAction(action(android.R.drawable.ic_media_previous, "الآية السابقة", ACTION_PREVIOUS, 11))
            .addAction(action(toggleIcon, if (isWantedPlaying) "إيقاف مؤقت" else "تشغيل", ACTION_TOGGLE, 12))
            .addAction(action(android.R.drawable.ic_media_next, "الآية التالية", ACTION_NEXT, 13))
            .setStyle(style)
            .build()
    }

    private fun action(icon: Int, label: String, name: String, code: Int): Notification.Action =
        Notification.Action.Builder(
            android.graphics.drawable.Icon.createWithResource(this, icon),
            label,
            control(name, code),
        ).build()

    private fun control(name: String, code: Int): PendingIntent = PendingIntent.getService(
        this,
        code,
        Intent(this, RecitationService::class.java).setAction(name),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    companion object {
        private const val ACTION_LOAD = "com.islamak.app.RECITATION_LOAD"
        private const val ACTION_TOGGLE = "com.islamak.app.RECITATION_TOGGLE"
        private const val ACTION_NEXT = "com.islamak.app.RECITATION_NEXT"
        private const val ACTION_PREVIOUS = "com.islamak.app.RECITATION_PREVIOUS"
        private const val ACTION_STOP = "com.islamak.app.RECITATION_STOP"
        private const val EXTRA_SOURCE = "source"
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_SUBTITLE = "subtitle"
        private const val EXTRA_START = "start"
        private const val CHANNEL = "islamak_recitation"

        /** 1 to 3 belong to the adhan. */
        private const val NOTIFICATION_ID = 4
        private const val NONE = -1
        private const val TICK_MILLIS = 50L
        private const val TICKS_PER_POSITION = 8

        /** The running service, if any. */
        var current: RecitationService? = null
            private set

        /** Set by [RecitationChannel] while Flutter is attached. */
        var listener: ((Map<String, Any?>) -> Unit)? = null

        private fun emit(event: String, vararg values: Pair<String, Any?>) {
            listener?.invoke(mapOf("event" to event, *values))
        }

        /** [source] is a file path or an https address. */
        fun load(context: Context, source: String, title: String, subtitle: String, startMillis: Int) {
            ContextCompat.startForegroundService(
                context,
                Intent(context, RecitationService::class.java)
                    .setAction(ACTION_LOAD)
                    .putExtra(EXTRA_SOURCE, source)
                    .putExtra(EXTRA_TITLE, title)
                    .putExtra(EXTRA_SUBTITLE, subtitle)
                    .putExtra(EXTRA_START, startMillis),
            )
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, RecitationService::class.java))
        }
    }
}
