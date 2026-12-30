package com.islamak.app.adhan

/**
 * The adhan that is playing now, shared by the service and the adhan screen.
 * Main thread only.
 */
object AdhanPlaybackState {
    private val listeners = mutableListOf<() -> Unit>()

    var alert: AdhanAlert? = null
        private set

    fun update(value: AdhanAlert?) {
        alert = value
        listeners.toList().forEach { it() }
    }

    fun addListener(listener: () -> Unit) {
        listeners.add(listener)
    }

    fun removeListener(listener: () -> Unit) {
        listeners.remove(listener)
    }
}
