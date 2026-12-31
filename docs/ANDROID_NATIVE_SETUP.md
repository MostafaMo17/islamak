# Android native side

Kotlin under `android/app/src/main/kotlin/com/islamak/app/`, for what Flutter cannot
do: ringing while the app is closed, sensors, sharing and the home screen widget.
There are no third-party libraries, only `androidx.core`.

| Folder | Holds |
|---|---|
| `MainActivity.kt` | Answers both channels |
| `adhan/` | Schedule, alarms, playback, the screen over the lock screen |
| `platform/` | Permissions, location, picking a sound, sharing |
| `compass/` | Sensor stream for the qibla |
| `widget/` | Next prayer on the home screen |
| `recitation/` | Player with lock screen controls |

## Method channel `com.islamak/adhan`

Dart calls it through `NativeChannel`, which never throws.
`test/core/services/adhan_scheduler_service_test.dart` checks that `MainActivity.kt`
answers every method and knows every argument.

| Method | Arguments | Returns |
|---|---|---|
| `getPermissionStatus` | – | `notifications`, `exactAlarms`, `fullScreenIntent`, `batteryUnrestricted`, `location`, `sdkInt` |
| `askNotificationPermission` | – | On now? Opens the settings once Android stops asking |
| `openExactAlarmSettings`, `openFullScreenIntentSettings`, `openLocationSettings` | – | – |
| `requestBatteryExemption` | – | `true` if exempt already, `false` if Android now asks |
| `scheduleAlarms` | `prayers`, `city`, `muadhinId`, `preAdhanMinutes?`, `respectSilentMode` | – |
| `cancelSchedule` | – | – |
| `scheduleSingleTest`, `scheduleTestPreAdhanReminder` | `seconds` | – |
| `scheduleReminders` | `reminders` | – |
| `takeLaunchRoute` | – | Route of the reminder that started the app, once |
| `getAvailableVoices` | – | `bundled`, `downloaded`: ids, `hasCustom`, `customName?` |
| `previewAdhan` | `muadhinId` | – |
| `stopPreview` | – | – |
| `pickCustomAdhanAudio` | – | Name of the sound, `null` if cancelled |
| `clearCustomAdhanAudio` | – | – |
| `getCurrentLocation` | – | `latitude`, `longitude`, `accuracy`, `countryCode?` |
| `hasCompass` | – | `Boolean` |
| `setKeepScreenOn` | `enabled` | – |
| `shareImageBytes`, `shareTextFile` | `bytes`, `fileName`, `text?` | – |
| `shareText` | `text` | – |

- Each of the `prayers` has `slot`, `label`, `timeMillis`, `timeLabel`, `dateLabel` and
  `adhanEnabled`. The texts arrive ready to show, so Kotlin formats nothing.
- Each of the `reminders` has `id`, `title`, `text`, `route`, `minutesOfDay` and
  `dayOfWeek` (as in `java.util.Calendar`, 0 for every day).
- Kotlin calls `onPreviewStopped` when a preview ends, and `onOpenRoute` when a
  reminder is tapped while the app is open.
- `NativeChannel` maps the error codes to `AppFailureKind`.

Event channel `com.islamak/compass`: listen with `latitude` and `longitude`, get
`heading` (degrees from true north) and `accuracy` (0 to 3).

Method channel `com.islamak/recitation`: `load` (`source`, `title`, `subtitle`, `start`),
`play`, `pause`, `seek`, `setMarker` (`position`, `target` or -1), `setSubtitle`, `stop`.
The service answers with `onEvent`. It uses Android's own `MediaSession`: `audio_service`
would need another activity and bring its own HTTP client and cache.

## How an adhan rings

```text
Dart: adhanScheduleSyncProvider ─ 14 days ─→ scheduleAlarms
AdhanPrefsStore (device-protected) → AdhanAlarmScheduler → setAlarmClock
        … Flutter is not running …
AdhanAlarmReceiver → AdhanPlaybackService → notification with a full-screen intent
                                          → AdhanAlertActivity
```

- **The schedule reaches 14 days ahead** and is renewed whenever the app opens or a
  setting changes. When three adhans are left, a notification asks to open the app.
- **`AdhanBootReceiver`** sets the alarms again after a restart (also before the first
  unlock), a clock change, an update, or a new exact alarm permission.
- **Without the exact alarm permission** alarms use `setAndAllowWhileIdle` and can be
  late. If Android then refuses the playback service, a notification with sound
  appears instead.
- **An adhan that is more than 15 minutes late is skipped.** Moving the clock forward
  would otherwise release several at once.
- **The voice** is the chosen one (the user's file, a download, or a bundled file), else
  any other with a file, else the alarm sound of
  the phone. The notification channel is silent, because Android fixes the sound of a
  channel for good.
- **`respectSilentMode`** vibrates instead of playing while the phone is not in normal
  mode. During a call it always vibrates.

## Optional reminders

`QuietReminders` keeps rules (a time, and perhaps a weekday), not dates, so they go on
however long the app stays closed. They use inexact alarms, a silent channel, and the
same `AdhanAlarmReceiver`, `AdhanPrefsStore` and `AdhanBootReceiver` as the adhan.

| | Adhan | Reminder before it | Tests | Widget | Optional reminders | Recitation |
|---|---|---|---|---|---|---|
| Alarm codes | 1000+ | 5000+ | 9001, 9002 | 9100 | 7000+ | – |
| Notification ids | 1 to 3 | | | – | 100+ | 4 |

## Permissions

| Permission | Granted by default? | Without it |
|---|---|---|
| `POST_NOTIFICATIONS` | No, since Android 13 | Sound only. Opening the app shows the stop button |
| `SCHEDULE_EXACT_ALARM` | No, since Android 14 | The adhan can be late |
| `USE_FULL_SCREEN_INTENT` | Depends, since Android 14 | A notification instead of the full screen |
| Battery exemption | No | Some brands stop alarms of unused apps |
| Location | No | Choose a city by hand |

The adhan screen (`/prayer-times/adhan`) shows their state and asks for them.

Google Play reviews `USE_FULL_SCREEN_INTENT`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`
and the media playback service. Each needs a declaration in the Play Console.

## Release builds

- Flutter shrinks code and resources. `res/raw/keep.xml` protects the sounds, which are
  looked up by name, and `proguard-rules.pro` keeps the app's own classes.
- `test/architecture/android_native_test.dart` finds missing resources, wrong packages
  and undeclared components without an Android SDK. It does not compile Kotlin: only
  the GitHub workflow does.

## Test on a real phone

- [ ] "جرّب الأذان بعد ١٠ ثواني" with the screen locked: sound, full screen, stop button.
- [ ] The adhan rings after an hour without use, and after a restart.
- [ ] It rings before the first unlock after a restart.
- [ ] A muted prayer stays silent. The reminder comes first.
- [ ] A sound from the phone still plays after its original was deleted.
- [ ] A recitation goes on with the screen off, and pauses for a call and for the adhan.
- [ ] The lock screen shows the surah, and its buttons change the ayah.
- [ ] A reminder comes at its time, without sound, also after a restart. Tapping it opens
      its screen, with the app closed and open.
- [ ] The qibla turns with the phone and agrees with another compass.
- [ ] The widget changes after each prayer.
- [ ] A shared card arrives as an image in WhatsApp.
- [ ] Samsung, Xiaomi and one more brand, with battery saving on.
