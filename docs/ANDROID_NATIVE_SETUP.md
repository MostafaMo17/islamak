# Android native setup (Phase 2A)

Blueprint for the Kotlin side of the `com.islamak/adhan` channel. The Dart side
exists in `lib/core/services/adhan_scheduler_service.dart` and already copes with
the native side being absent.

**None of this Kotlin has been compiled.** It was written on a machine without the
Android SDK. Add it in small steps and build after each one.

## 1. The contract

| Method | Arguments | Returns |
|---|---|---|
| `scheduleAlarms` | `alarms`: list of `{slot, label, timeMillis}`, `muadhinId`, `preAdhanMinutes` (nullable) | – |
| `cancelSchedule` | – | – |
| `scheduleSingleTest` | – | – |
| `scheduleTestPreAdhanReminder` | – | – |
| `getCurrentLocation` | – | `{latitude, longitude, countryCode?, label?}` |
| `openLocationSettings` | – | – |
| `askNotificationAndExactAlarmPermissions` | – | `{notifications, exactAlarms, fullScreenIntent}` |
| `requestBatteryExemption` | – | `Boolean`: exempt now? |
| `setKeepScreenOn` | `enabled` | – |

- `timeMillis` is a UTC instant. Dart sends it as an integer: read it with
  `(x as Number).toLong()`, because small values arrive as `Int`.
- `scheduleAlarms` replaces the whole schedule.
- For a refused permission, answer `result.error("PERMISSION_DENIED", …)`.
- Answer every call exactly once, or the Dart side waits forever.

`muadhinId` is `abdelbasset`, `afasy` or `nakshabandi`: name the sound files after
them.

## 2. Manifest

`android/app/src/main/AndroidManifest.xml`, above `<application>`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"
    android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS" />
```

Inside `<application>`:

```xml
<receiver android:name=".adhan.AdhanAlarmReceiver" android:exported="false" />
<receiver android:name=".adhan.RescheduleReceiver" android:exported="true">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED" />
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
        <action android:name="android.intent.action.TIME_SET" />
        <action android:name="android.intent.action.TIMEZONE_CHANGED" />
        <action android:name="android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED" />
    </intent-filter>
</receiver>
<service
    android:name=".adhan.AdhanService"
    android:exported="false"
    android:foregroundServiceType="mediaPlayback" />
<activity
    android:name=".adhan.AdhanActivity"
    android:excludeFromRecents="true"
    android:exported="false"
    android:launchMode="singleInstance"
    android:showWhenLocked="true"
    android:turnScreenOn="true" />
```

Google Play reviews three of these. `USE_EXACT_ALARM` and `USE_FULL_SCREEN_INTENT`
are meant for apps whose core purpose is alarms, and need a declaration.
`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` is only accepted for certain uses; if it is
refused, open the general battery settings instead.

## 3. Schedule and store

Flutter is not running after a reboot, so Kotlin keeps its own copy of the
payload.

```kotlin
package com.islamak.app.adhan

data class AdhanAlarm(val slot: String, val label: String, val timeMillis: Long)

data class AdhanSchedule(
    val alarms: List<AdhanAlarm>,
    val muadhinId: String,
    val preAdhanMinutes: Int?,
)

/** Keeps the last schedule for after a reboot. */
class ScheduleStore(context: Context) {
    // Device-protected storage would allow re-arming before the first unlock.
    private val prefs = context.getSharedPreferences("adhan_schedule", Context.MODE_PRIVATE)

    fun save(schedule: AdhanSchedule) {
        val json = JSONObject()
            .put("muadhinId", schedule.muadhinId)
            .put("preAdhanMinutes", schedule.preAdhanMinutes ?: JSONObject.NULL)
            .put("alarms", JSONArray(schedule.alarms.map {
                JSONObject().put("slot", it.slot).put("label", it.label).put("timeMillis", it.timeMillis)
            }))
        prefs.edit().putString("schedule", json.toString()).apply()
    }

    fun load(): AdhanSchedule? {
        val json = JSONObject(prefs.getString("schedule", null) ?: return null)
        val alarms = json.getJSONArray("alarms")
        return AdhanSchedule(
            alarms = List(alarms.length()) { index ->
                val alarm = alarms.getJSONObject(index)
                AdhanAlarm(alarm.getString("slot"), alarm.getString("label"), alarm.getLong("timeMillis"))
            },
            muadhinId = json.getString("muadhinId"),
            preAdhanMinutes = if (json.isNull("preAdhanMinutes")) null else json.getInt("preAdhanMinutes"),
        )
    }

    fun clear() = prefs.edit().clear().apply()
}
```

```kotlin
class AdhanScheduler(private val context: Context) {
    private val alarmManager = context.getSystemService(AlarmManager::class.java)
    private val store = ScheduleStore(context)

    fun replace(schedule: AdhanSchedule) {
        cancelAlarms()
        store.save(schedule)
        arm(schedule)
    }

    /** After a reboot, a clock change or an app update. */
    fun rearm() = store.load()?.let(::arm)

    fun cancel() {
        cancelAlarms()
        store.clear()
    }

    private fun arm(schedule: AdhanSchedule) {
        if (Build.VERSION.SDK_INT >= 31 && !alarmManager.canScheduleExactAlarms()) return
        val now = System.currentTimeMillis()
        schedule.alarms.forEachIndexed { index, alarm ->
            if (alarm.timeMillis > now) {
                set(alarm.timeMillis, adhanIntent(index, alarm, schedule.muadhinId))
            }
            schedule.preAdhanMinutes?.let { minutes ->
                val reminder = alarm.timeMillis - minutes * 60_000L
                if (reminder > now) set(reminder, reminderIntent(index, alarm, minutes))
            }
        }
    }

    /** setAlarmClock rings on time even in Doze, and shows the alarm icon. */
    private fun set(timeMillis: Long, operation: PendingIntent) {
        val show = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
        )
        alarmManager.setAlarmClock(AlarmManager.AlarmClockInfo(timeMillis, show), operation)
    }

    private fun adhanIntent(index: Int, alarm: AdhanAlarm, muadhinId: String) =
        broadcast(index, AdhanAlarmReceiver.ACTION_ADHAN) {
            putExtra("label", alarm.label).putExtra("muadhinId", muadhinId)
        }

    // Its own request code, or it would replace the adhan alarm.
    private fun reminderIntent(index: Int, alarm: AdhanAlarm, minutes: Int) =
        broadcast(REMINDER_OFFSET + index, AdhanAlarmReceiver.ACTION_REMINDER) {
            putExtra("label", alarm.label).putExtra("minutes", minutes)
        }

    private fun broadcast(code: Int, action: String, extras: Intent.() -> Unit): PendingIntent =
        PendingIntent.getBroadcast(
            context, code,
            Intent(context, AdhanAlarmReceiver::class.java).setAction(action).apply(extras),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun cancelAlarms() {
        val count = store.load()?.alarms?.size ?: return
        repeat(count) { index ->
            alarmManager.cancel(broadcast(index, AdhanAlarmReceiver.ACTION_ADHAN) {})
            alarmManager.cancel(broadcast(REMINDER_OFFSET + index, AdhanAlarmReceiver.ACTION_REMINDER) {})
        }
    }

    private companion object { const val REMINDER_OFFSET = 10_000 }
}
```

Android allows 500 alarms per app. Thirty days of five prayers with reminders are
300.

## 4. Receivers

```kotlin
class RescheduleReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        AdhanScheduler(context).rearm()
    }
}

class AdhanAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val label = intent.getStringExtra("label").orEmpty()
        when (intent.action) {
            // An exact alarm may start a foreground service from the background.
            ACTION_ADHAN -> ContextCompat.startForegroundService(
                context,
                Intent(context, AdhanService::class.java).putExtras(intent),
            )
            ACTION_REMINDER -> AdhanNotifications.showReminder(
                context, label, intent.getIntExtra("minutes", 0),
            )
        }
    }

    companion object {
        const val ACTION_ADHAN = "com.islamak.app.ADHAN"
        const val ACTION_REMINDER = "com.islamak.app.REMINDER"
    }
}
```

The times are fixed instants for the chosen city, so a changed clock or time zone
only needs the same alarms armed again, not new calculations.

## 5. Playing the adhan

A foreground service plays the sound and shows the full-screen notification.

```kotlin
class AdhanService : Service() {
    private var player: MediaPlayer? = null

    override fun onBind(intent: Intent?) = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null || intent.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        val label = intent.getStringExtra("label").orEmpty()
        ServiceCompat.startForeground(
            this, NOTIFICATION_ID, AdhanNotifications.adhan(this, label),
            ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK,
        )
        play(intent.getStringExtra("muadhinId").orEmpty())
        return START_NOT_STICKY
    }

    private fun play(muadhinId: String) {
        val sound = resources.getIdentifier("adhan_$muadhinId", "raw", packageName)
        if (sound == 0) return // Notification only.
        player?.release()
        player = MediaPlayer().apply {
            setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build(),
            )
            setWakeMode(applicationContext, PowerManager.PARTIAL_WAKE_LOCK)
            resources.openRawResourceFd(sound).use { setDataSource(it.fileDescriptor, it.startOffset, it.length) }
            setOnCompletionListener { stopSelf() }
            prepare()
            start()
        }
    }

    override fun onDestroy() {
        player?.release()
        player = null
        super.onDestroy()
    }

    companion object {
        const val ACTION_STOP = "com.islamak.app.STOP"
        const val NOTIFICATION_ID = 1
    }
}
```

`getIdentifier` hides the files from the resource shrinker. Add
`res/raw/keep.xml` with `tools:keep="@raw/adhan_*"`, or release builds are silent.

Notification of the adhan:

- Channel `adhan`: importance high, **no sound of its own**, or it plays over the
  adhan. Its settings cannot be changed later, only under a new channel id.
- `setCategory(CATEGORY_ALARM)`, `setOngoing(true)`, public on the lock screen.
- `setFullScreenIntent(…AdhanActivity…, true)`.
- An action "إيقاف" that sends `ACTION_STOP` to the service.

Since Android 14, users can refuse full-screen intents. The notification then
appears as a normal heads-up, and the sound still plays.

## 6. Permissions

```kotlin
private fun permissions(): Map<String, Boolean> = mapOf(
    "notifications" to NotificationManagerCompat.from(this).areNotificationsEnabled(),
    "exactAlarms" to (Build.VERSION.SDK_INT < 31 ||
        getSystemService(AlarmManager::class.java).canScheduleExactAlarms()),
    "fullScreenIntent" to (Build.VERSION.SDK_INT < 34 ||
        getSystemService(NotificationManager::class.java).canUseFullScreenIntent()),
)
```

`askNotificationAndExactAlarmPermissions` asks one after another and answers with
this map at the end:

1. `POST_NOTIFICATIONS` as a normal request (Android 13+).
2. `Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM` if `exactAlarms` is false.
3. `Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT` if `fullScreenIntent` is
   false.

Steps 2 and 3 open a settings page. Read the map again in `onResume`.

`requestBatteryExemption`:

```kotlin
val power = getSystemService(PowerManager::class.java)
if (power.isIgnoringBatteryOptimizations(packageName)) {
    result.success(true)
} else {
    pendingBatteryResult = result // Answer in onResume with the new value.
    startActivity(
        Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:$packageName")),
    )
}
```

## 7. Location

Coarse location is enough: 5 km change a prayer time by seconds. Use the
framework's `LocationManager`, so no Play Services are needed.

1. Request `ACCESS_COARSE_LOCATION`. If refused, answer `PERMISSION_DENIED`.
2. Use `LocationManagerCompat.getCurrentLocation` with the network provider, and
   the last known location as a fallback. Give up after about 20 seconds.
3. `Geocoder` can add `countryCode` and `label`, but needs a connection on many
   phones. Leave both out when it fails.

## 8. The channel

```kotlin
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val scheduler = AdhanScheduler(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.islamak/adhan")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleAlarms" -> {
                        scheduler.replace(parseSchedule(call))
                        result.success(null)
                    }
                    "cancelSchedule" -> {
                        scheduler.cancel()
                        result.success(null)
                    }
                    "scheduleSingleTest" -> { scheduler.testAdhanIn(10); result.success(null) }
                    "scheduleTestPreAdhanReminder" -> { scheduler.testReminderIn(10); result.success(null) }
                    "getCurrentLocation" -> locate(result)
                    "openLocationSettings" -> {
                        startActivity(Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS))
                        result.success(null)
                    }
                    "askNotificationAndExactAlarmPermissions" -> askPermissions(result)
                    "requestBatteryExemption" -> requestBatteryExemption(result)
                    "setKeepScreenOn" -> {
                        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
                        if (call.argument<Boolean>("enabled") == true) window.addFlags(flag) else window.clearFlags(flag)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun parseSchedule(call: MethodCall) = AdhanSchedule(
        alarms = call.argument<List<Map<String, Any>>>("alarms")!!.map {
            AdhanAlarm(it["slot"] as String, it["label"] as String, (it["timeMillis"] as Number).toLong())
        },
        muadhinId = call.argument<String>("muadhinId")!!,
        preAdhanMinutes = call.argument<Int>("preAdhanMinutes"),
    )
}
```

The test methods must not go through `replace`, or a test would delete the real
schedule. Give them their own request codes.

## 9. What is still missing in Dart

Nothing calls `scheduleAlarms` yet. Add a provider to
`lib/features/prayer_times/application/` that:

1. watches the prayer calendar and the adhan settings;
2. collects the next 30 days of enabled prayers with `PrayerCalendar.timesOn`,
   skipping times in the past;
3. calls `scheduleAlarms` when any of them changes and every time the app is
   opened.

The alarms run out 30 days after the app was last opened.

## 10. Compass

Implement `CompassHeadingService` (in `lib/features/qibla/domain/`) with
`Sensor.TYPE_ROTATION_VECTOR` over an `EventChannel`. Add
`GeomagneticField(…).declination` to the azimuth: the qibla bearing counts from
true north, the sensor from magnetic north. Report `needsCalibration` when the
accuracy is `SENSOR_STATUS_ACCURACY_LOW` or worse.

## 11. Test on a real phone

- [ ] The adhan rings with the screen off, after an hour without use.
- [ ] It rings after a restart, without opening the app.
- [ ] It rings after changing the time and the time zone.
- [ ] A muted prayer stays silent, and the reminder comes first.
- [ ] The stop action works on the lock screen.
- [ ] Everything still works in a **release** build.
- [ ] Samsung, Xiaomi and one more brand, with battery saving on.
