package com.islamak.app.adhan

import android.app.Activity
import android.os.Build
import android.os.Bundle
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import com.islamak.app.R

/** The adhan over the lock screen. Closes itself when the adhan ends. */
class AdhanAlertActivity : Activity() {
    private val onPlaybackChanged: () -> Unit = { bind() }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        showOverLockScreen()
        setContentView(R.layout.activity_adhan_alert)
        findViewById<View>(R.id.adhan_stop).setOnClickListener { AdhanPlaybackService.stop(this) }
        findViewById<View>(R.id.adhan_mute).setOnClickListener { mute() }
        AdhanPlaybackState.addListener(onPlaybackChanged)
        bind()
    }

    override fun onDestroy() {
        AdhanPlaybackState.removeListener(onPlaybackChanged)
        super.onDestroy()
    }

    /** A volume key is the quickest way to quiet a phone in a pocket. */
    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
        if (keyCode == KeyEvent.KEYCODE_VOLUME_DOWN || keyCode == KeyEvent.KEYCODE_VOLUME_UP) {
            mute()
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    private fun bind() {
        val alert = AdhanPlaybackState.alert
        if (alert == null) {
            finish()
            return
        }
        findViewById<TextView>(R.id.adhan_title).text = alert.title
        findViewById<TextView>(R.id.adhan_details).text = alert.details
    }

    private fun mute() {
        if (AdhanPlaybackState.alert == null) return
        AdhanPlaybackService.mute(this)
        findViewById<View>(R.id.adhan_mute).visibility = View.INVISIBLE
    }

    private fun showOverLockScreen() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON,
            )
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }
}
