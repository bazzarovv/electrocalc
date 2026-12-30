# Android — Электрокалькулятор

Native Android wrapper for the offline calculator in `../web/index.html`. Package: `com.electrocalc.app`, min Android 6.0 (API 23), target SDK 34. Only local HTML is executed; network/file access denied. Source links open the system browser.

## Rebuild
Install Android SDK platform 35, JDK 17, Gradle 8.9. From this directory: `gradle assembleDebug`. Output: `app/build/outputs/apk/debug/app-debug.apk`. This is a debug-signed local installable APK, not a Play Store release. No Internet permissions, accounts, telemetry or external dependencies at runtime.

Official documentation: https://developer.android.com/develop/ui/views/layout/webapps/load-local-content and https://developer.android.com/build/building-cmdline
