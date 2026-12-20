# AidMate Flutter UI/UX Build Prompt

## Role

Act as a senior Flutter engineer, mobile product designer, and
application architect. Build the **AidMate** Android-first mobile
application UI in Flutter. The result must look and behave like a
polished, production-quality consumer app (the visual quality and
interaction refinement expected from apps such as Blinkit), while
remaining appropriate for a medical-emergency first-aid guidance
product.

Work only on the Flutter application in this task. **Do not create,
modify, or attempt to run the Spring Boot backend.** The backend will be
developed separately later.

## 1. Product objective

AidMate helps people understand what immediate first-aid steps may be
appropriate during an emergency and how to reach emergency services. It
is an information and guidance interface, not a diagnostic or
treatment-replacement product.

Design for ordinary users, including people in rural areas, people with
limited technical confidence, and users who may be stressed during an
emergency.

Primary product principles:

1.  Emergency actions must be immediately visible and easy to reach.
2.  Use plain, reassuring language and short instructions.
3.  Make the interface accessible: readable typography, strong contrast,
    large touch targets, clear icons, and support for longer translated
    text.
4.  Do not make decorative animation, onboarding, login, or AI chat a
    barrier to emergency access.
5.  Never imply that the app has contacted an ambulance, hospital,
    emergency contact, or emergency service unless a real backend
    integration confirms it.

## 2. Technology decisions

Use:

-   Flutter stable and Dart with sound null safety.
-   Material 3 as the foundation, with a custom AidMate design system.
-   Riverpod for state management.
-   GoRouter for navigation.
-   Dio behind an API-client abstraction for future REST integration.
-   Flutter Secure Storage for future sensitive tokens; do not store
    credentials or tokens in plain preferences.
-   SharedPreferences only for non-sensitive UI preferences, if needed.
-   SQLite or an appropriately maintained local database only if offline
    content persistence is implemented.
-   `flutter_svg` for SVG assets where useful.
-   `cached_network_image` only for remote images; provide local
    placeholders and handle failures.
-   `flutter_animate` for restrained UI motion.
-   Rive or Lottie only where an actual animation materially improves
    the experience.
-   `intl` for formatting and localization support.

Before adding a package, verify that it is compatible with the current
Flutter stable version. Avoid unnecessary dependencies and avoid
abandoned packages.

## 3. Project structure

Keep the Flutter project in `AidMate/apps/mobile/`. Do not place
Flutter source code in the backend folder.

Use a feature-first structure with clear separation between
presentation, domain, and data:

``` text
apps/mobile/
├── android/
├── ios/
├── assets/
│   ├── fonts/
│   ├── icons/
│   ├── images/
│   ├── illustrations/
│   └── animations/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── bootstrap.dart
│   ├── core/
│   │   ├── config/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── localization/
│   │   ├── network/
│   │   ├── router/
│   │   ├── security/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── home/
│   │   ├── emergency/
│   │   ├── ai_assistant/
│   │   ├── first_aid/
│   │   ├── hospitals/
│   │   ├── profile/
│   │   └── settings/
│   └── shared/
│       ├── models/
│       ├── providers/
│       └── widgets/
├── test/
├── integration_test/
├── pubspec.yaml
└── analysis_options.yaml
```

Within each substantial feature, use `data/`, `domain/`, and
`presentation/` folders. Do not create empty abstractions just to fill
the structure. Keep widgets reusable but avoid one giant shared widget
folder.

## 4. Visual direction and design system

Create an original AidMate visual identity. Take inspiration from the
clarity, density, polished cards, category navigation, and smooth
interactions of leading consumer apps, but do not copy Blinkit's
branding, assets, exact layout, or trade dress.

Use a **light-first, predominantly white interface**:

-   Main background: white or very light neutral.
-   Surface/cards: white with subtle neutral borders or restrained
    shadows.
-   Primary brand color: confident healthcare green.
-   Secondary accent: soft mint.
-   Emergency/SOS: accessible red, used only for urgent actions.
-   Text: near-black for primary text and muted grey for secondary text.
-   Avoid excessive gradients, glassmorphism, neon effects, and
    decorative clutter.

Define design tokens centrally:

-   Color palette and semantic colors.
-   Typography scale and font weights.
-   Spacing scale.
-   Corner radii.
-   Elevation/shadows.
-   Icon sizes.
-   Minimum touch-target sizes.
-   Motion durations and curves.

Use a legible font such as Inter if bundled/licensed appropriately, with
a robust system-font fallback. Ensure Bengali, Hindi, and English glyphs
render correctly; do not assume Inter alone covers every script. Use
localization-ready strings rather than hard-coded UI text.

Build reusable components such as:

-   `AidMatePrimaryButton`
-   `AidMateSecondaryButton`
-   `EmergencySosButton`
-   `AidMateSearchBar`
-   `SectionHeader`
-   `FirstAidCategoryCard`
-   `EmergencyActionCard`
-   `AiAssistantEntryCard`
-   `HospitalResultCard`
-   `InfoBanner`
-   `LoadingSkeleton`
-   `ErrorState`
-   `EmptyState`
-   `AppBottomNavigation`

## 5. Required screens and navigation

Build a coherent, navigable first version of these screens.

### A. Splash and onboarding

-   A simple branded splash screen.
-   Short onboarding explaining the app's purpose and limitations.
-   Ask for permissions only when the user invokes a feature that needs
    them.
-   Do not request location, microphone, camera, contacts, or
    notification permission immediately at app launch.
-   Provide Skip where appropriate.

### B. Authentication

Create polished login and registration UI with:

-   Phone/email input UI (choose a sensible initial design).
-   Password visibility toggle if password login is shown.
-   Form validation and clear error messages.
-   Loading, success, and failure states.
-   Forgot-password UI only as a frontend placeholder until backend
    support exists.
-   A clearly labelled **Demo login** option for local UI testing.

Authentication must be implemented through an interface/repository. Do
not hard-code demo credentials in production code or pretend that local
demo login is secure authentication.

### C. Home screen

Design a high-quality, scrollable consumer-app home screen with:

-   Location/context row, but do not fabricate the user's location. Show
    a neutral prompt until permission and a location provider are
    available.
-   Greeting and concise value proposition.
-   Search field such as "What happened? How can we help?"
-   Highly visible SOS/emergency action.
-   AI assistant entry card.
-   First-aid category grid or horizontally scrollable category row.
-   Nearby hospital/medical help section with clear demo labels when
    using mock data.
-   Educational safety content cards.
-   Bottom navigation.

The SOS action must be visually prominent and reachable without
scrolling. Do not make it dependent on signing in.

### D. Emergency screen

-   Present clear choices for urgent help and first-aid topics.
-   Keep the emergency services action prominent.
-   For India, show 112 as the emergency number, but do not claim the
    app has placed a call. If implementing a call launcher, require a
    clear user action and use the platform dialer.
-   Make clear that the user should contact emergency services directly
    in a life-threatening situation.
-   Do not add a countdown or multi-step confirmation that delays access
    to emergency help.
-   Include a confirmation/feedback state only for actions the app can
    actually perform.

### E. AI assistant screen

Create a polished chat interface with:

-   Message bubbles, timestamps, typing/loading indicator, retry state.
-   Text input and send action.
-   Voice-input button as a disabled/clearly marked "Coming soon"
    placeholder unless voice capture is implemented and permission is
    requested at point of use.
-   Suggested prompts for common first-aid topics.
-   Clear emergency escalation banner when relevant.
-   A persistent disclaimer: AI guidance can be wrong and is not a
    substitute for emergency services or professional medical care.
-   Demo responses must be labelled as sample/demo content.

Do not build a free-form medical advice engine with invented medical
protocols. Use clearly labelled placeholder/demo content until a
medically reviewed knowledge source and safe backend workflow exist.

### F. First-aid library

-   Search and category filtering.
-   Readable topic detail pages with short sections and numbered steps.
-   Show source/review metadata fields in the UI model, such as
    `reviewedBy`, `reviewedAt`, and `sourceName`.
-   For this UI prototype, use only conservative placeholder content
    clearly marked "Demo content --- not medical instructions".
-   Do not invent clinical guidance, dosages, diagnosis, or treatment
    instructions.

### G. Hospital finder

-   Search/list UI and map placeholder.
-   Hospital cards with name, address, phone, distance, facilities, and
    open-status fields only when supplied by a data source.
-   Mock records must visibly say "Sample data".
-   Never invent real-time availability, distance, opening hours, or
    ambulance availability.
-   Ask for location permission only when the user chooses nearby
    search.
-   Provide manual location/search fallback.

### H. Profile and settings

-   Basic profile UI.
-   Language selection UI for English, Bengali, and Hindi.
-   Emergency contacts UI as a frontend prototype only; do not access
    contacts without explicit user action and permission.
-   Optional medical profile fields, with clear privacy explanation and
    no requirement to fill them.
-   Privacy, terms, app version, and sign-out UI.
-   Provide account/data deletion UI only as a clearly marked future
    backend feature until implemented.

## 6. Local demo mode and test credentials

The app must run and demonstrate its screens **without any Spring Boot
backend**.

Implement a development-only mock authentication repository and mock
data repositories. Add an explicit environment/configuration switch such
as:

-   `APP_ENV=development`
-   `USE_MOCK_API=true`
-   `API_BASE_URL=http://10.0.2.2:8080/api/v1` for Android emulator
    development later.

For a physical Android phone, the backend base URL must eventually be a
reachable LAN or hosted address; `localhost` and `10.0.2.2` are not the
phone's computer.

Use these local-only demo credentials in the login UI/help text:

-   Email: `demo@aidmate.local`
-   Password: `AidMateDemo123!`

These are **fake demo credentials only**. They must work only when the
app is explicitly running in development/mock mode. They must not be
sent to a server, reused as real user credentials, or enabled in
release/production builds.

Implementation requirements:

1.  Put mock authentication behind an `AuthRepository` interface.
2.  Have `MockAuthRepository` accept only the demo credentials above.
3.  Have `RemoteAuthRepository` prepared for future backend integration,
    but do not call it while mock mode is active.
4.  Prevent mock mode from being enabled in release builds. Add a
    compile-time/environment guard and fail safely if a release build
    attempts to use mock authentication.
5.  Display a visible "DEMO MODE --- local sample data" indicator in
    development builds.
6.  Add a logout action that returns to the login screen.
7.  Do not store the demo password. Persist only a non-sensitive local
    demo session flag if needed, and clear it on logout.
8.  Never put real secrets, API keys, signing credentials, or production
    passwords in source control.

The mock mode is solely for previewing the interface. It is not a
security mechanism and must never be presented as real authentication.

## 7. Backend integration readiness

Do not implement the backend, database, or server-side authentication.
Prepare the Flutter client so a backend can be connected later without
rewriting screens.

Use repository interfaces and DTOs. Keep UI widgets independent of Dio
and HTTP response formats.

Create a centralized API client with:

-   Configurable base URL per environment.
-   Connection and receive timeouts.
-   JSON serialization.
-   Consistent API error mapping.
-   Request/response logging only in debug mode, with sensitive fields
    redacted.
-   Authentication interceptor that reads tokens from secure storage.
-   No token or password logging.
-   No automatic retry for non-idempotent emergency actions unless the
    API supports idempotency.
-   Cancellation support for requests when appropriate.

Prepare versioned endpoint constants/placeholders, not invented backend
behavior:

-   `POST /api/v1/auth/login`
-   `POST /api/v1/auth/register`
-   `POST /api/v1/auth/refresh`
-   `GET /api/v1/users/me`
-   `GET /api/v1/first-aid`
-   `GET /api/v1/first-aid/{id}`
-   `POST /api/v1/ai/conversations`
-   `POST /api/v1/ai/conversations/{id}/messages`
-   `GET /api/v1/hospitals`

Treat these as proposed client integration contracts that will need
agreement with the backend implementation. Document request/response DTO
assumptions in `docs/api/` or a Flutter-side API contract document. Do
not assume these endpoints already exist.

Use separate repositories such as:

-   `AuthRepository`
-   `UserRepository`
-   `FirstAidRepository`
-   `EmergencyRepository`
-   `AiAssistantRepository`
-   `HospitalRepository`

Each should have mock and remote implementations where appropriate. Use
Riverpod providers to select implementations based on environment
configuration.

## 8. Security and privacy requirements

Even though this is currently a frontend-only prototype:

-   Never hard-code real credentials, private API keys, database
    passwords, or signing keys.
-   Never store passwords.
-   Store future access/refresh tokens only using secure platform
    storage.
-   Do not put sensitive health information in logs, analytics, crash
    reports, or unencrypted local storage.
-   Request runtime permissions only at the point of use and explain
    why.
-   Use HTTPS for all production API calls.
-   Validate input on the client for usability, while recognizing that
    server-side validation is mandatory later.
-   Do not rely on client-side role checks or hidden UI as
    authorization.
-   Do not include medical history or emergency contacts in analytics
    events.
-   Provide clear consent and privacy explanations before collecting
    sensitive information.
-   Make logout clear local session state and sensitive cached data.
-   Keep demo data obviously fake and separate from production data.

## 9. Accessibility, localization, and responsive behavior

-   Support English, Bengali, and Hindi localization architecture.
-   Avoid text embedded inside images.
-   Test long translations and smaller Android screens.
-   Use semantic labels for buttons and icons.
-   Ensure sufficient color contrast.
-   Use large touch targets (aim for at least 48 logical pixels).
-   Support system text scaling without overflow.
-   Avoid color as the only way to communicate urgency or status.
-   Respect safe areas, keyboard insets, and Android system navigation.
-   Support portrait phone layouts first; handle tablets gracefully.
-   Keep critical actions accessible with screen readers.

## 10. Quality and testing

Implement and run:

-   `flutter analyze`
-   `flutter test`
-   Widget tests for login validation, demo login, navigation, SOS
    visibility, and loading/error states.
-   At least one integration test for demo login → home → first-aid
    detail → logout.
-   Responsive checks for small and large phone dimensions.
-   Tests ensuring demo login is unavailable in release mode.
-   Tests ensuring no sensitive values are written to logs.

Do not claim a test passed unless it was actually run. Fix analyzer
errors and important warnings before finishing.

## 11. Build and handoff requirements

The app must:

1.  Run without a backend using local demo mode.
2.  Have a polished white/light visual theme.
3.  Have working navigation and meaningful interactions across all
    required screens.
4.  Show the demo credentials on the login screen or a clearly
    accessible demo-login helper.
5.  Show an obvious demo-mode label.
6.  Have mock data clearly marked as sample data.
7.  Have clean separation between UI, state, repositories, and API
    client.
8.  Be ready for later Spring Boot integration through documented API
    contracts.
9.  Build a debug APK successfully if the Android SDK is available.

Useful commands:

``` bash
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --debug
```

The debug APK should be generated at:

``` text
build/app/outputs/flutter-apk/app-debug.apk
```

## 12. Working rules for the coding agent

-   First inspect the existing repository and preserve any valid project
    files.
-   If the Flutter project does not exist, create it under
    `apps/mobile/`.
-   Do not modify `backend/` or create backend code.
-   Implement incrementally, screen by screen, while keeping the project
    runnable.
-   Do not leave primary buttons inert. If an action is not implemented,
    clearly mark it as unavailable/coming soon.
-   Do not use fake real-world hospital records or imply emergency
    actions have succeeded.
-   Prefer maintainable, readable code over excessive abstraction.
-   Keep dependencies minimal.
-   After implementation, report the files created, packages added,
    commands run, test results, APK path (if built), and any remaining
    limitations.

**Start by inspecting the repository, then implement the Flutter
application in `apps/mobile/`. The immediate goal is a complete,
polished, navigable frontend prototype using local mock data, not a
backend implementation.**
