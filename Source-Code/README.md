# Doctor Visit Summary Management System

A simple Flutter and Dart student project for recording doctor visits,
reviewing care notes, and managing follow-up dates. It uses Material 3 and
stores patient and visit information locally in the browser/device.

## Run in Chrome

Open this folder (`Source-Code`) in VS Code, then run:

```powershell
flutter config --enable-web
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

To build a web release, run `flutter build web`.

## Android

Install Android Studio and the Android SDK, then use
`flutter doctor --android-licenses` to accept SDK licenses if requested.
Connect an Android device or start an emulator, then run
`flutter run -d <android-device-id>`.

## Data and privacy

Visits and the patient profile are saved using SharedPreferences. On the web,
this is browser-local storage for the current origin. Clearing site data or
using another browser/device will not retain or share those records. The app
does not send notifications; follow-up reminders are shown in the app.
