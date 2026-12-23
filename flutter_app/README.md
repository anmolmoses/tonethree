# ToneThree Flutter

Android floating-bubble companion for ToneThree. It stays available over other
apps and turns a pasted rough thought into Natural, Personal, and Viral versions
using the OpenAI Responses API.

## What is included

- Draggable, edge-snapping Android system overlay
- Compact bubble that expands into a full composer
- On-device OpenAI API key storage through Android Keystore
- Current default model: `gpt-5.6-sol`
- Strict structured output for three reliable result tabs
- Copy and Android share actions
- No fixed output character limit
- No automatic clipboard reading

## Run

Install Android SDK Platform 36 and the current command-line/build/platform
tools from Android Studio's SDK Manager. Then review and accept the Android SDK
licenses interactively:

```powershell
flutter doctor --android-licenses
flutter doctor
```

Build and run:

```powershell
flutter pub get
flutter run
```

Create a debug APK:

```powershell
flutter build apk --debug
```

On first launch:

1. Enter a personal OpenAI API key.
2. Keep or change the model name.
3. Save settings.
4. Grant **Display over other apps**.
5. Start the floating bubble.

## Security note

The key is encrypted through `flutter_secure_storage`, backed by Android
Keystore. A key inside any client application can still be recovered on a
compromised device. Use a personal restricted key, set spend limits, and monitor
usage. A multi-user production release should call a controlled backend instead
of distributing API keys to clients.

## Platform support

The system-wide overlay is Android-only. iOS does not allow arbitrary floating
windows over other applications.
