# Signing the app with a permanent key

Android installs an update only over an app that was signed with the same key. The
test builds use a temporary key from GitHub's cache. Make one permanent key before you
share the app, or people have to uninstall it for an update and lose their bookmarks.

Without a key everything still works: builds get the test key.

## 1. Make the key (once, on Windows)

`keytool` comes with Java. If it is missing:

```powershell
winget install EclipseAdoptium.Temurin.17.JDK
```

Open a new terminal, then make the key **outside the project folder**:

```powershell
keytool -genkeypair -v -keystore "$HOME\islamak-release.jks" -alias islamak -keyalg RSA -keysize 4096 -validity 10000
```

It asks for a password (use a long one) and a name.

**Keep two copies of the `.jks` file and its password**, for example on a USB stick and
in a password manager. If they are lost, the app can never be updated again. Never
commit them or send them to anyone: whoever has them can publish as this app.

## 2. Give it to GitHub

Copy the file as text:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$HOME\islamak-release.jks")) | Set-Clipboard
```

In the repository open **Settings → Secrets and variables → Actions → New repository
secret** and add:

| Name | Value |
|---|---|
| `KEYSTORE_BASE64` | Paste from the clipboard |
| `KEYSTORE_PASSWORD` | The password |
| `KEY_ALIAS` | `islamak` |
| `KEY_PASSWORD` | Same as `KEYSTORE_PASSWORD`, unless you chose another. Can be left out |

The next run of **Build Android APK** uses the key. The step *Check the signature*
prints the fingerprint of the certificate: it must be the same in every build.

## 3. Move from a test build

The key changes once, so Android refuses to install over a test build. In the app:
**الإعدادات → النسخ الاحتياطي والاستعادة → مشاركة كملف**. Uninstall, install the new
APK, and restore the file. Every later update installs directly.

## Building on a computer with the Android SDK

Create `android/key.properties`, which Git ignores:

```properties
storeFile=C:/Users/you/islamak-release.jks
storePassword=...
keyAlias=islamak
keyPassword=...
```

The environment variables `KEYSTORE_FILE`, `KEYSTORE_PASSWORD`, `KEY_ALIAS` and
`KEY_PASSWORD` do the same. A keystore without its password stops the build instead of
quietly using the test key.
