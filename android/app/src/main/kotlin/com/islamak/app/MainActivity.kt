package com.islamak.app

import android.content.Intent
import android.media.AudioAttributes
import android.view.WindowManager
import com.islamak.app.adhan.AdhanAlarmScheduler
import com.islamak.app.adhan.AdhanAlert
import com.islamak.app.adhan.AdhanAlertActivity
import com.islamak.app.adhan.AdhanAudioFocus
import com.islamak.app.adhan.AdhanPlaybackState
import com.islamak.app.adhan.AdhanPlayer
import com.islamak.app.adhan.AdhanPrefsStore
import com.islamak.app.adhan.AdhanSchedule
import com.islamak.app.adhan.AdhanVoices
import com.islamak.app.adhan.QuietReminder
import com.islamak.app.adhan.QuietReminders
import com.islamak.app.adhan.ScheduledPrayer
import com.islamak.app.compass.CompassStreamHandler
import com.islamak.app.platform.CustomAudioPicker
import com.islamak.app.platform.FileSharer
import com.islamak.app.platform.LocationFinder
import com.islamak.app.platform.PermissionHelper
import com.islamak.app.recitation.RecitationChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/** Answers the `com.islamak/adhan` channel. The Dart side is `NativeChannel`. */
class MainActivity : FlutterActivity() {
    /** One thread, so that schedules are applied in the order they were sent. */
    private val scheduling = Executors.newSingleThreadExecutor()

    private lateinit var permissions: PermissionHelper
    private lateinit var locationFinder: LocationFinder
    private lateinit var audioPicker: CustomAudioPicker

    private var channel: MethodChannel? = null
    private var compass: CompassStreamHandler? = null
    private var recitation: RecitationChannel? = null
    private var preview: AdhanPlayer? = null
    private var previewFocus: AdhanAudioFocus? = null
    private var shownAlert: AdhanAlert? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        permissions = PermissionHelper(this)
        locationFinder = LocationFinder(this, permissions)
        audioPicker = CustomAudioPicker(this)

        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val newCompass = CompassStreamHandler(this)
        EventChannel(messenger, "com.islamak/compass").setStreamHandler(newCompass)
        compass = newCompass
        recitation = RecitationChannel(applicationContext, messenger)

        val newChannel = MethodChannel(messenger, "com.islamak/adhan")
        newChannel.setMethodCallHandler { call, result -> onMethodCall(call, result) }
        channel = newChannel
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        compass?.onCancel(null)
        compass = null
        recitation?.close()
        recitation = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /**
     * Without the notification permission there is no other way to reach the stop
     * button. Once per adhan, so that going back is possible.
     */
    override fun onStart() {
        super.onStart()
        val alert = AdhanPlaybackState.alert ?: return
        if (alert === shownAlert) return
        shownAlert = alert
        startActivity(Intent(this, AdhanAlertActivity::class.java))
    }

    /** A reminder was tapped while the app was open. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        takeRoute(intent)?.let { channel?.invokeMethod("onOpenRoute", it) }
    }

    override fun onResume() {
        super.onResume()
        compass?.resume()
    }

    override fun onPause() {
        compass?.pause()
        super.onPause()
    }

    override fun onStop() {
        stopPreview()
        super.onStop()
    }

    override fun onDestroy() {
        scheduling.shutdown()
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        if (!this.permissions.onRequestPermissionsResult(requestCode)) {
            super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!audioPicker.onActivityResult(requestCode, resultCode, data)) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getPermissionStatus" -> result.success(permissions.status())
            "askNotificationPermission" -> permissions.askNotifications { result.success(it) }
            "openExactAlarmSettings" -> answer(result) { permissions.openExactAlarmSettings() }
            "openFullScreenIntentSettings" -> answer(result) { permissions.openFullScreenSettings() }
            "requestBatteryExemption" -> result.success(permissions.requestBatteryExemption())

            "scheduleAlarms" -> schedule(result) {
                AdhanAlarmScheduler.replaceSchedule(applicationContext, readSchedule(call))
            }
            "cancelSchedule" -> schedule(result) {
                AdhanAlarmScheduler.cancelSchedule(applicationContext)
            }
            "scheduleReminders" -> schedule(result) {
                QuietReminders.replace(applicationContext, readReminders(call))
            }
            "takeLaunchRoute" -> result.success(takeRoute(intent))
            "scheduleSingleTest" -> answer(result) {
                AdhanAlarmScheduler.scheduleSingleTest(applicationContext, readSeconds(call))
            }
            "scheduleTestPreAdhanReminder" -> answer(result) {
                AdhanAlarmScheduler.scheduleTestReminder(applicationContext, readSeconds(call))
            }

            "getAvailableVoices" -> result.success(readVoices())
            "previewAdhan" -> startPreview(call.argument<String>("muadhinId").orEmpty(), result)
            "stopPreview" -> answer(result) { stopPreview() }
            "pickCustomAdhanAudio" -> audioPicker.pick(
                object : CustomAudioPicker.Callback {
                    override fun onPicked(name: String?) = result.success(name)
                    override fun onError(code: String) = result.error(code, null, null)
                },
            )
            "clearCustomAdhanAudio" -> answer(result) {
                stopPreview()
                audioPicker.clear()
            }

            "getCurrentLocation" -> locationFinder.find(
                object : LocationFinder.Callback {
                    override fun onFound(location: Map<String, Any?>) = result.success(location)
                    override fun onError(code: String) = result.error(code, null, null)
                },
            )
            "openLocationSettings" -> answer(result) { permissions.openLocationSettings() }

            "hasCompass" -> result.success(compass?.isAvailable == true)
            "setKeepScreenOn" -> answer(result) {
                val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                if (call.argument<Boolean>("enabled") == true) window.addFlags(flag) else window.clearFlags(flag)
            }
            "shareImageBytes" -> share(call, result, "image/png")
            "shareTextFile" -> share(call, result, "application/json")
            "shareText" -> answer(result) {
                FileSharer(this).shareText(call.argument<String>("text").orEmpty())
            }
            else -> result.notImplemented()
        }
    }

    /** Runs [action] now, and turns a failure into an error for Dart. */
    private fun answer(result: MethodChannel.Result, action: () -> Unit) {
        try {
            action()
            result.success(null)
        } catch (error: Exception) {
            result.error("FAILED", error.toString(), null)
        }
    }

    /** Two weeks of alarms take a moment, so they do not block the screen. */
    private fun schedule(result: MethodChannel.Result, action: () -> Unit) {
        scheduling.execute {
            var failure: Exception? = null
            try {
                action()
            } catch (error: Exception) {
                failure = error
            }
            val message = failure?.toString()
            runOnUiThread {
                if (message == null) result.success(null) else result.error("FAILED", message, null)
            }
        }
    }

    private fun readSeconds(call: MethodCall): Int = call.argument<Int>("seconds") ?: 10

    private fun readSchedule(call: MethodCall): AdhanSchedule {
        val prayers = call.argument<List<Map<String, Any?>>>("prayers").orEmpty()
        return AdhanSchedule(
            prayers = prayers.map { prayer ->
                ScheduledPrayer(
                    slot = prayer["slot"] as String,
                    label = prayer["label"] as String,
                    // Dart integers arrive as Int or Long, depending on their size.
                    timeMillis = (prayer["timeMillis"] as Number).toLong(),
                    timeLabel = prayer["timeLabel"] as String,
                    dateLabel = prayer["dateLabel"] as String,
                    adhanEnabled = prayer["adhanEnabled"] as Boolean,
                )
            },
            city = call.argument<String>("city").orEmpty(),
            muadhinId = call.argument<String>("muadhinId").orEmpty(),
            preAdhanMinutes = call.argument<Int>("preAdhanMinutes"),
            respectSilentMode = call.argument<Boolean>("respectSilentMode") ?: false,
        )
    }

    private fun readReminders(call: MethodCall): List<QuietReminder> =
        call.argument<List<Map<String, Any?>>>("reminders").orEmpty().map { reminder ->
            QuietReminder(
                id = reminder["id"] as String,
                title = reminder["title"] as String,
                text = reminder["text"] as String,
                route = reminder["route"] as String,
                minutesOfDay = (reminder["minutesOfDay"] as Number).toInt(),
                dayOfWeek = (reminder["dayOfWeek"] as Number).toInt(),
            )
        }

    /** The screen a tapped reminder asks for. Only once, and not from the recents. */
    private fun takeRoute(source: Intent?): String? {
        if (source == null) return null
        val route = source.getStringExtra(EXTRA_ROUTE) ?: return null
        source.removeExtra(EXTRA_ROUTE)
        val isFromRecents = source.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        return if (isFromRecents) null else route
    }

    private fun readVoices(): Map<String, Any?> = mapOf(
        "bundled" to AdhanVoices.bundled(this),
        "downloaded" to AdhanVoices.downloaded(this),
        "hasCustom" to AdhanVoices.hasCustom(this),
        "customName" to AdhanPrefsStore(this).customAudioName,
    )

    private fun startPreview(muadhinId: String, result: MethodChannel.Result) {
        stopPreview()
        val voice = AdhanVoices.find(this, muadhinId)
        if (voice == null) {
            result.error("VOICE_MISSING", muadhinId, null)
            return
        }
        val attributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
            .build()
        val focus = AdhanAudioFocus(this, attributes) { change -> if (change < 0) stopPreview() }
        focus.request()
        previewFocus = focus
        val player = AdhanPlayer(this, attributes) { stopPreview() }
        preview = player
        player.play(listOf(voice))
        // A damaged file has already ended the preview.
        if (preview === player) result.success(null) else result.error("NOT_PLAYABLE", muadhinId, null)
    }

    /** Tells Dart as well, because the sound can also end by itself. */
    private fun stopPreview() {
        val player = preview ?: return
        preview = null
        player.release()
        previewFocus?.abandon()
        previewFocus = null
        channel?.invokeMethod("onPreviewStopped", null)
    }

    private fun share(call: MethodCall, result: MethodChannel.Result, mimeType: String) {
        val bytes = call.argument<ByteArray>("bytes")
        val fileName = call.argument<String>("fileName")
        if (bytes == null || fileName == null) {
            result.error("FAILED", "bytes and fileName are required", null)
            return
        }
        answer(result) { FileSharer(this).share(bytes, fileName, mimeType, call.argument<String>("text")) }
    }

    companion object {
        const val EXTRA_ROUTE = "route"
    }
}
