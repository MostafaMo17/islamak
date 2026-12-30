package com.islamak.app.adhan

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Build
import com.islamak.app.platform.systemService

/** Quiets music while the adhan plays, and hears about phone calls. */
class AdhanAudioFocus(
    context: Context,
    private val attributes: AudioAttributes,
    onChange: (Int) -> Unit,
) {
    private val audioManager = context.systemService<AudioManager>()
    private val listener = AudioManager.OnAudioFocusChangeListener { change -> onChange(change) }
    private var activeRequest: AudioFocusRequest? = null

    /** `false` during a phone call, for example. */
    fun request(): Boolean {
        val answer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attributes)
                .setOnAudioFocusChangeListener(listener)
                .build()
            activeRequest = focus
            audioManager.requestAudioFocus(focus)
        } else {
            @Suppress("DEPRECATION")
            audioManager.requestAudioFocus(
                listener,
                AudioManager.STREAM_ALARM,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT,
            )
        }
        return answer == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    fun abandon() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            activeRequest?.let { audioManager.abandonAudioFocusRequest(it) }
            activeRequest = null
        } else {
            @Suppress("DEPRECATION")
            audioManager.abandonAudioFocus(listener)
        }
    }
}
