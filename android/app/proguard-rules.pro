# The app's own native code is small, and Android creates most of it by name from
# the manifest. Keeping it whole costs nothing and leaves readable crash reports.
-keep class com.islamak.app.** { *; }
