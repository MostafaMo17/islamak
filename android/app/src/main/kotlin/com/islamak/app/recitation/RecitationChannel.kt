package com.islamak.app.recitation

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** `com.islamak/recitation`: commands from Dart, and events back to it. */
class RecitationChannel(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "com.islamak/recitation")

    init {
        channel.setMethodCallHandler { call, result -> onMethodCall(call, result) }
        RecitationService.listener = { event -> channel.invokeMethod("onEvent", event) }
    }

    /** Without Flutter nothing could follow the ayahs or stop the sound. */
    fun close() {
        channel.setMethodCallHandler(null)
        RecitationService.listener = null
        RecitationService.stop(context)
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val service = RecitationService.current
        try {
            when (call.method) {
                "load" -> RecitationService.load(
                    context,
                    source = call.argument<String>("source").orEmpty(),
                    title = call.argument<String>("title").orEmpty(),
                    subtitle = call.argument<String>("subtitle").orEmpty(),
                    startMillis = call.argument<Int>("start") ?: 0,
                )
                "play" -> service?.resume()
                "pause" -> service?.pause()
                "seek" -> service?.seekTo(call.argument<Int>("position") ?: 0)
                "setMarker" -> service?.setMarker(
                    call.argument<Int>("position") ?: -1,
                    call.argument<Int>("target") ?: -1,
                )
                "setSubtitle" -> service?.setSubtitle(call.argument<String>("subtitle").orEmpty())
                "stop" -> RecitationService.stop(context)
                else -> {
                    result.notImplemented()
                    return
                }
            }
            result.success(null)
        } catch (error: RuntimeException) {
            // Android may refuse to start a service, for example in the background.
            result.error("FAILED", error.toString(), null)
        }
    }
}
