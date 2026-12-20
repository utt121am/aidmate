# AidMate Mobile (Flutter)

## Run (normal Flutter workflow)

From `apps/mobile`:

```powershell
flutter pub get
flutter run
```

### Run on a specific device
```powershell
flutter devices
flutter run -d android
flutter run -d chrome
flutter run -d windows
```

> This app is Android-first. Web/Windows are enabled for local UI preview convenience; some mobile-specific behaviors (dialer/secure storage/platform integrations) may differ.

## Build APK

Debug APK:
```powershell
flutter build apk --debug
```

Release APK:
```powershell
flutter build apk --release
```

APK output:
- `build/app/outputs/flutter-apk/app-debug.apk`
- `build/app/outputs/flutter-apk/app-release.apk`

## Demo mode (local only)
The app runs without backend using local mock data.

- Demo email: `demo@aidmate.local`
- Demo password: `AidMateDemo123!`

Demo mode is intended for development only and must not be treated as real authentication.
