package com.islamak.app.platform

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import com.islamak.app.adhan.AdhanAlarmScheduler
import com.islamak.app.adhan.AdhanPrefsStore

/** Asks for permissions and opens the settings pages for the special ones. */
class PermissionHelper(private val activity: Activity) {
    private val store = AdhanPrefsStore(activity)
    private var onNotificationAnswer: ((Boolean) -> Unit)? = null
    private var onLocationAnswer: ((Boolean) -> Unit)? = null

    fun status(): Map<String, Any> = mapOf(
        "notifications" to areNotificationsOn(),
        "exactAlarms" to AdhanAlarmScheduler.canScheduleExact(activity),
        "fullScreenIntent" to canUseFullScreen(),
        "batteryUnrestricted" to isBatteryUnrestricted(),
        "location" to hasLocation(),
        "sdkInt" to Build.VERSION.SDK_INT,
    )

    /** The system question, or the settings page once Android stops asking. */
    fun askNotifications(onAnswer: (Boolean) -> Unit) {
        if (areNotificationsOn()) {
            onAnswer(true)
            return
        }
        val canAsk = Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            !isGranted(Manifest.permission.POST_NOTIFICATIONS) &&
            (!store.hasAskedForNotifications ||
                activity.shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS))
        if (!canAsk) {
            openNotificationSettings()
            onAnswer(false)
            return
        }
        store.hasAskedForNotifications = true
        onNotificationAnswer?.invoke(false)
        onNotificationAnswer = onAnswer
        activity.requestPermissions(
            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
            NOTIFICATIONS_REQUEST,
        )
    }

    fun askLocation(onAnswer: (Boolean) -> Unit) {
        if (hasLocation()) {
            onAnswer(true)
            return
        }
        onLocationAnswer?.invoke(false)
        onLocationAnswer = onAnswer
        activity.requestPermissions(
            arrayOf(
                Manifest.permission.ACCESS_COARSE_LOCATION,
                Manifest.permission.ACCESS_FINE_LOCATION,
            ),
            LOCATION_REQUEST,
        )
    }

    /** Returns whether the answer belonged to one of the questions above. */
    fun onRequestPermissionsResult(requestCode: Int): Boolean {
        when (requestCode) {
            NOTIFICATIONS_REQUEST -> {
                val callback = onNotificationAnswer
                onNotificationAnswer = null
                callback?.invoke(areNotificationsOn())
            }
            LOCATION_REQUEST -> {
                val callback = onLocationAnswer
                onLocationAnswer = null
                // Approximate location alone is enough.
                callback?.invoke(hasLocation())
            }
            else -> return false
        }
        return true
    }

    fun openExactAlarmSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            launch(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, packageUri()))
        }
    }

    fun openFullScreenSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            launch(Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT, packageUri()))
        }
    }

    /** `true` when nothing needs to be asked any more. */
    fun requestBatteryExemption(): Boolean {
        if (isBatteryUnrestricted()) return true
        launch(Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, packageUri()))
        return false
    }

    fun openLocationSettings() = launch(Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS))

    fun hasFineLocation(): Boolean = isGranted(Manifest.permission.ACCESS_FINE_LOCATION)

    private fun openNotificationSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            launch(
                Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName),
            )
        } else {
            launch(appDetails())
        }
    }

    /** Some phones lack one of these pages. The app's own page always exists. */
    private fun launch(intent: Intent) {
        try {
            activity.startActivity(intent)
        } catch (error: ActivityNotFoundException) {
            activity.startActivity(appDetails())
        } catch (error: SecurityException) {
            activity.startActivity(appDetails())
        }
    }

    private fun appDetails() = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, packageUri())

    private fun packageUri(): Uri = Uri.fromParts("package", activity.packageName, null)

    private fun notificationManager(): NotificationManager =
        activity.systemService<NotificationManager>()

    private fun areNotificationsOn(): Boolean = notificationManager().areNotificationsEnabled()

    private fun canUseFullScreen(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
            notificationManager().canUseFullScreenIntent()

    private fun isBatteryUnrestricted(): Boolean =
        activity.systemService<PowerManager>()
            .isIgnoringBatteryOptimizations(activity.packageName)

    private fun hasLocation(): Boolean =
        isGranted(Manifest.permission.ACCESS_COARSE_LOCATION) || hasFineLocation()

    private fun isGranted(permission: String): Boolean =
        activity.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    private companion object {
        const val NOTIFICATIONS_REQUEST = 4101
        const val LOCATION_REQUEST = 4102
    }
}
