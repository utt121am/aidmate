# AidMate

**Emergency support and first-aid guidance, designed to be simple to use when every second matters.**

AidMate is an Android-first Flutter mobile app prototype focused on emergency support information, basic first-aid guidance, nearby care discovery, and practical assistance actions. It is designed for accessibility, including rural and semi-urban users in India.

> **Project status:** Frontend prototype (local demo mode). The Flutter app is implemented under `apps/mobile/`. The backend is planned but **not implemented/connected** in this phase.

---

## What’s in this repo

- `apps/mobile/` — Flutter (Material 3) mobile app (Android-first; web/Windows scaffolds enabled for local preview)
- `backend/` — planned backend placeholder (do not treat as active implementation)
- `docs/api/flutter-api-contract.md` — proposed Flutter ↔ backend API contract (not implemented)
- `README.md` — this file

## Key features (current prototype)

- **Emergency-first home:** SOS / Call 112 action, quick emergency categories, guided next actions
- **Emergency screen:** India emergency numbers/ambulance options and safety-focused quick actions
- **First-aid library:** demo first-aid guides with category browsing, detail view, and safety disclaimers
- **AI assistant (local demo):** rule/mock-based guidance UI with urgency cues and action chips (not medical diagnosis)
- **Nearby care finders:** hospital and diagnostic-lab screens with manual area input + GPS-assisted Maps lookup (sample/demo listings)
- **Quick actions (external handoff):** call ambulance (108/102/112 dialer), book ride (Uber/Rapido), order medicines (pharmacy apps/web), book doctor (appointment platforms / clinic Maps search)
- **Profile & settings:** local demo profile/preferences, language (EN/BN/HI), light/dark/system theme
- **Demo mode banner:** clearly labeled local sample-data mode

## Safety & privacy principles

- No fake emergency/service actions: the app opens the phone dialer/maps/external apps only after explicit user action and does not claim calls/bookings completed.
- No diagnosis or invented treatment: first-aid/assistant content is demo guidance only; users are directed to local emergency services (India: **112**) for emergencies.
- Point-of-use permissions only: location is requested only when the user taps a location/GPS feature. No mic/camera/contacts/notification permission prompts at launch.
- No secrets/tokens in source. Demo auth is local-only and blocked from release/mock misuse.
- No personal/medical data is uploaded by this prototype (no real backend connected).

## Tech stack (mobile)

- Flutter / Dart
- Material 3
- Riverpod (state management)
- GoRouter (routing)
- Dio (API client abstraction; mock/local demo in use)
- `shared_preferences` (non-sensitive local prefs)
- `flutter_secure_storage` (future token storage)
- `url_launcher` (dialer/maps/external app links)
- `geolocator` (location, on user request)
- `flutter_animate` / custom UI components

## Prerequisites

- Flutter SDK (stable) + Dart
- Android Studio / Android SDK toolchain
- An Android emulator or physical Android device
- Git

Verify:

```bash
flutter doctor
```

## Run locally

From the repo root:

```bash
cd apps/mobile
flutter pub get
flutter run
```

Run on a specific device:

```bash
flutter devices
flutter run -d android
flutter run -d chrome
flutter run -d windows
```

> Android is the primary target. Web/Windows are for local UI preview; dialer/maps/location/secure-storage behavior may differ from mobile.

## Local demo mode

The app runs without a backend using local mock data.

| Field | Value |
|---|---|
| Email | `demo@aidmate.local` |
| Password | `AidMateDemo123!` |

Notes:
- Demo credentials work only in development/mock mode.
- Mock/demo authentication is guarded against release misuse.
- Demo data is sample/local only and is labeled in the UI.

## Build APK

From `apps/mobile`:

```bash
flutter build apk --debug
flutter build apk --release
```

Outputs:
- `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`
- `apps/mobile/build/app/outputs/flutter-apk/app-release.apk`

## Test & analyze

From `apps/mobile`:

```bash
flutter analyze
flutter test
```

## Project structure (actual)

```text
aidmate/
├── README.md
├── apps/
│   └── mobile/
│       ├── android/ ios/ web/ windows/
│       ├── assets/
│       ├── lib/
│       │   ├── app.dart
│       │   ├── bootstrap.dart
│       │   ├── main.dart
│       │   ├── core/          # config, router, theme, network, utils, widgets
│       │   ├── shared/        # Riverpod providers
│       │   └── features/      # auth, home, emergency, ai_assistant, first_aid, hospitals, labs, profile, settings
│       ├── test/
│       ├── pubspec.yaml
│       └── README.md
├── backend/                   # planned (not active)
├── docs/
│   └── api/flutter-api-contract.md
├── infrastructure/            # planned
├── scripts/                   # planned
└── .github/workflows/
```

## Backend integration plan (future)

The UI uses repository interfaces so mock data can be replaced by real API implementations later. Proposed endpoints/schemas are documented in `docs/api/flutter-api-contract.md`.

Planned direction (when requested): Java + Spring Boot REST API + MySQL, with proper auth, validation, medical-content review, and security controls.

## Medical disclaimer

AidMate provides general first-aid information for guidance only. It is **not** medical advice, diagnosis, or treatment, and it is not a medical device. In an emergency, contact local emergency services immediately (India: **112**).

## License

No license has been selected yet. Unless a license is added, all rights are reserved by the project owner.
