package com.islamak.app.adhan

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Handler
import android.os.Looper

/**
 * Plays the first source that works. Use it from the main thread only.
 *
 * [onFinished] gets `false` when nothing could be played.
 */
class AdhanPlayer(
    private val context: Context,
    private val attributes: AudioAttributes,
    private val onFinished: (Boolean) -> Unit,
) {
    private val handler = Handler(Looper.getMainLooper())
    private var player: MediaPlayer? = null
    private var isMuted = false
    private var isPaused = false

    fun play(sources: List<AdhanSource>) = playFrom(sources, 0)

    fun mute() {
        isMuted = true
        player?.setVolume(0f, 0f)
    }

    fun pause() {
        val current = player ?: return
        if (!current.isPlaying) return
        current.pause()
        isPaused = true
    }

    /** Only after [pause]: starting a player that is still loading is an error. */
    fun resume() {
        if (!isPaused) return
        isPaused = false
        player?.start()
    }

    fun release() {
        handler.removeCallbacksAndMessages(null)
        player?.release()
        player = null
        isPaused = false
    }

    private fun playFrom(sources: List<AdhanSource>, index: Int) {
        release()
        val source = sources.getOrNull(index)
        if (source == null) {
            onFinished(false)
            return
        }
        val candidate = MediaPlayer()
        player = candidate
        val isTone = source is AdhanSource.Tone
        try {
            candidate.setAudioAttributes(attributes)
            source.open(context, candidate)
            candidate.isLooping = isTone
            candidate.setOnPreparedListener { ready ->
                if (isTone) fadeIn(ready, 0) else applyVolume(ready, 1f)
                ready.start()
                if (isTone) handler.postDelayed({ finish() }, TONE_MILLIS)
            }
            candidate.setOnCompletionListener { finish() }
            candidate.setOnErrorListener { _, _, _ ->
                playFrom(sources, index + 1)
                true
            }
            candidate.prepareAsync()
        } catch (error: Exception) {
            // Damaged file, or a sound this app may not read: try the next one.
            playFrom(sources, index + 1)
        }
    }

    private fun finish() {
        release()
        onFinished(true)
    }

    /** Phone alarm sounds start abruptly, so they come in over three seconds. */
    private fun fadeIn(target: MediaPlayer, step: Int) {
        if (target !== player) return
        applyVolume(target, (step + 1) / FADE_STEPS.toFloat())
        if (step + 1 < FADE_STEPS) {
            handler.postDelayed({ fadeIn(target, step + 1) }, FADE_STEP_MILLIS)
        }
    }

    private fun applyVolume(target: MediaPlayer, volume: Float) {
        val actual = if (isMuted) 0f else volume
        target.setVolume(actual, actual)
    }

    private companion object {
        const val TONE_MILLIS = 45_000L
        const val FADE_STEPS = 10
        const val FADE_STEP_MILLIS = 300L
    }
}
