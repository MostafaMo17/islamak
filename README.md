# إسلامك (Islamak)

Offline-first Islamic app for Android, built with Flutter: prayer times with a real
adhan, live qibla, Mushaf reader with search and tafsir, adhkar, tasbih, duas,
simplified fiqh, a khatmah planner and a home screen widget. Arabic only. No accounts, no servers, no tracking.

صدقة جارية على روح المرحوم عبدالله محمد عبدالله ابو العجوز غلاب

## Develop

```powershell
flutter pub get
flutter analyze
flutter test
```

After changing a database table, also run `dart run build_runner build`.

## Get an APK without the Android SDK

1. Push to GitHub.
2. Open **Actions**, then **Build Android APK**, then **Run workflow**.
3. When it finishes, download `islamak-arm64-apk` from the run and install the APK
   inside the zip on the phone. Android asks to allow installs from that source.

These APKs are signed with a test key. If a later one does not install over the
old one, make a backup in the app's settings, uninstall, and install again.

Before sharing the app, make a permanent key: [docs/RELEASE_SIGNING.md](docs/RELEASE_SIGNING.md).

## Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md): layers, import rules, data flow
- [assets/ASSETS_README.md](assets/ASSETS_README.md): sources and licences,
  fonts, images, sounds
- [assets/DATA_SCHEMA.md](assets/DATA_SCHEMA.md): Quran, tafsir and other content
- [docs/ANDROID_NATIVE_SETUP.md](docs/ANDROID_NATIVE_SETUP.md): the Kotlin
  side with adhan, compass and widget
- [docs/RELEASE_SIGNING.md](docs/RELEASE_SIGNING.md): the permanent signing key
- [docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md): also shown in the app

The Quran text, Tafsir Muyassar and Quran font come from the King Fahd Glorious Quran
Printing Complex, unchanged. Sources, licences and checks are in the asset guide. The
app never contains ayahs typed by hand.
