# AidMate

**Emergency support and first-aid guidance, designed to be simple to use
when every second matters.**

AidMate is an Android-first mobile application concept focused on
helping people access emergency-support information, basic first-aid
resources, and relevant assistance. The product is being designed for
broad accessibility, including people in rural and semi-urban
communities in India.

> **Project status:** Frontend-first development. The Flutter
> application is the current focus. The backend is planned but is not
> part of the current implementation phase.

------------------------------------------------------------------------

## Table of contents

-   [Project vision](#project-vision)
-   [Current development scope](#current-development-scope)
-   [Planned features](#planned-features)
-   [Technology stack](#technology-stack)
-   [Repository structure](#repository-structure)
-   [Getting started](#getting-started)
-   [Local demo mode](#local-demo-mode)
-   [Backend integration plan](#backend-integration-plan)
-   [Security and privacy principles](#security-and-privacy-principles)
-   [Medical safety](#medical-safety)
-   [Development workflow](#development-workflow)
-   [Testing and build](#testing-and-build)
-   [Roadmap](#roadmap)
-   [Contributing](#contributing)
-   [License](#license)

------------------------------------------------------------------------

## Project vision

In an emergency, people need clear information and simple actions---not
a complicated interface. AidMate aims to provide an accessible starting
point for emergency support through:

-   A clear, easy-to-understand mobile experience.
-   Quick access to emergency calling options.
-   Carefully reviewed first-aid educational content.
-   A future AI-assisted information experience with clear safety
    limits.
-   A future way to discover nearby hospitals and relevant services.

AidMate is intended to support users, not replace emergency services,
qualified medical professionals, or in-person medical care.

## Current development scope

The current phase is **Flutter frontend development only**.

-   Build and refine the mobile UI/UX.
-   Use local mock data and a mock authentication flow so the interface
    can be tested without a server.
-   Keep the app architecture ready for a future API integration.
-   Do not create, modify, or depend on a running backend during this
    phase.

The backend is planned separately. Until it exists, all demo content and
mock responses must be clearly identified as sample data.

## Planned features

The following are product targets, not a claim that every feature is
already implemented.

  -----------------------------------------------------------------------
  Feature                 Purpose                 Current phase
  ----------------------- ----------------------- -----------------------
  Home dashboard          Simple access to the    Flutter UI
                          app's main areas        

  Emergency support       Prominent access to     Flutter UI
                          emergency options,      
                          including India's 112   
                          emergency number        

  First-aid library       Educational first-aid   UI with clearly
                          topics and instructions labelled sample content

  AI assistant            Future AI-assisted      UI / mock experience
                          information experience  only

  Hospital finder         Future nearby-hospital  UI with sample data
                          discovery               only

  User profile            Store user-controlled   UI / local mock
                          profile and emergency   
                          details                 

  Settings and language   Preferences and         Flutter UI
                          accessibility options   
  -----------------------------------------------------------------------

Feature availability will be updated as implementation progresses.

## Technology stack

### Mobile application

-   **Flutter** --- cross-platform UI framework, Android-first delivery.
-   **Dart** --- application language.
-   **Material 3** --- design system foundation.
-   **Riverpod** --- state management and dependency injection.
-   **GoRouter** --- navigation and route management.
-   **Dio** --- HTTP client for future API integration.
-   **Flutter Secure Storage** --- secure storage for authentication
    tokens when remote authentication is introduced.
-   **SharedPreferences** --- non-sensitive preferences only.

Package choices may evolve during implementation. Keep dependencies
purposeful and maintained.

### Planned backend

The intended backend direction is:

-   **Java + Spring Boot** --- REST API.
-   **MySQL** --- relational database.

The backend is not required to run the current Flutter demo. API
contracts and endpoint names remain proposals until the backend is
implemented and documented.

## Repository structure

The intended monorepo layout is:

``` text
AidMate/
├── README.md
├── prompt.md
├── .gitignore
├── .env.example
├── docker-compose.yml              # Add when local infrastructure is introduced
│
├── apps/
│   └── mobile/                     # Flutter application
│       ├── android/
│       ├── assets/
│       ├── lib/
│       │   ├── app/
│       │   ├── core/
│       │   ├── shared/
│       │   └── features/
│       │       ├── auth/
│       │       ├── home/
│       │       ├── emergency/
│       │       ├── ai_assistant/
│       │       ├── first_aid/
│       │       ├── hospitals/
│       │       ├── profile/
│       │       └── settings/
│       ├── test/
│       └── integration_test/
│
├── backend/
│   └── aidmate-api/                # Planned Spring Boot service
│
├── infrastructure/                 # Planned deployment and local infrastructure
├── docs/                            # Architecture, API, database and safety docs
├── scripts/                         # Development and maintenance scripts
└── .github/
    └── workflows/                   # CI workflows
```

Some directories are planned and may not exist yet. Do not create
backend or infrastructure components as part of a Flutter-only task
unless explicitly requested.

## Getting started

### Prerequisites

Install the following before running the mobile application:

1.  Flutter SDK (stable channel).
2.  Dart SDK (included with Flutter).
3.  Android Studio or Android SDK command-line tools.
4.  An Android emulator or a physical Android device.
5.  Git.

Verify the installation:

``` bash
flutter doctor
flutter --version
dart --version
git --version
```

Resolve the Android toolchain issues reported by `flutter doctor` before
building.

### Get the project

If the repository is already on your machine, open a terminal at the
repository root. Otherwise, clone your repository:

``` bash
git clone <YOUR_REPOSITORY_URL>
cd AidMate
```

Replace `<YOUR_REPOSITORY_URL>` with the actual repository URL.

### Run the Flutter app

``` bash
cd apps/mobile
flutter pub get
flutter run
```

If the Flutter project has not yet been generated, create it in
`apps/mobile` before running these commands:

``` bash
flutter create apps/mobile
```

Do not run `flutter create` over an existing, populated Flutter
application without first checking its contents.

## Local demo mode

The frontend should support a local mock mode so that screens can be
explored without a backend.

**Demo credentials**

  Field      Value
  ---------- -----------------------
  Email      `demo@aidmate.local`
  Password   `AidMateDemo123!`

These credentials are for local demonstration only. They must be
accepted only when an explicit development/mock configuration is active.
They are not real user credentials and must never be sent to a server.

Recommended development configuration:

``` text
APP_ENV=development
USE_MOCK_API=true
API_BASE_URL=http://10.0.2.2:8080/api/v1
```

Notes:

-   `10.0.2.2` is the Android Emulator address for reaching the host
    computer's `localhost`. It is a future backend address, not needed
    while mock mode is enabled.
-   A physical Android device needs a reachable computer/LAN address or
    a hosted HTTPS API; `10.0.2.2` will not work as the device's host
    address.
-   Do not commit real secrets, access tokens, private keys, or
    production credentials.
-   Display a visible **Demo Mode** indicator while mock data is active.
-   Ensure mock authentication and demo credentials are unavailable in
    release builds.

The exact mechanism for passing build-time configuration should be
documented in the mobile app once implemented.

## Backend integration plan

The Flutter app should communicate with data sources through repository
interfaces rather than calling HTTP endpoints directly from widgets.

Recommended pattern:

``` text
Screen / Widget
      |
Provider / Controller
      |
Repository interface
      |
  ┌───┴─────────────┐
  |                 |
Mock repository   Remote repository
(local demo)      (future REST API)
```

This separation allows the UI to work with mock data now and a real API
later, without rewriting screens.

### Proposed API contract

The following routes are examples for future planning only. They are
**not implemented or guaranteed backend endpoints**.

  Method   Proposed endpoint                          Purpose
  -------- ------------------------------------------ -----------------------------------
  POST     `/api/v1/auth/login`                       Sign in
  POST     `/api/v1/auth/register`                    Create an account
  POST     `/api/v1/auth/refresh`                     Refresh an access token
  GET      `/api/v1/users/me`                         Get the signed-in user's profile
  GET      `/api/v1/first-aid`                        List first-aid educational topics
  GET      `/api/v1/first-aid/{id}`                   Get a topic
  POST     `/api/v1/ai/conversations`                 Create an AI conversation
  POST     `/api/v1/ai/conversations/{id}/messages`   Send a message
  GET      `/api/v1/hospitals`                        Search hospitals

Before connecting to a real backend, agree on request/response schemas,
validation rules, error formats, authentication, pagination, and
versioning. Document the final contract in `docs/api/`.

## Security and privacy principles

Security must be considered from the beginning, even while the app uses
mock data.

-   Never hardcode production credentials, API keys, or private secrets
    in the Flutter source.
-   Store future authentication tokens using secure platform storage; do
    not store passwords.
-   Never log passwords, access tokens, or sensitive personal/medical
    information.
-   Use HTTPS for production API communication.
-   Treat client-side validation as a usability feature, not an
    authorization or security boundary.
-   Request permissions only when the user invokes the feature that
    needs them.
-   Explain why a permission is needed before requesting it.
-   Do not collect or transmit location, contacts, health details, or
    other sensitive data without a clear purpose and appropriate user
    consent.
-   Clear authentication state and sensitive cached data on logout.
-   Keep mock authentication disabled in release builds.
-   Avoid sending personal or medical data to analytics or
    crash-reporting services.

## Medical safety

AidMate is an information and emergency-support tool. It is not a
medical device, diagnostic service, or replacement for professional
care.

-   Do not present AI output as a diagnosis or a guaranteed treatment.
-   Do not invent first-aid procedures, medication dosages, or clinical
    recommendations.
-   Clearly label placeholder first-aid text as **Demo content --- not
    medical instructions**.
-   Use medically reviewed sources before publishing real first-aid
    guidance.
-   In a potentially life-threatening emergency, direct users to contact
    local emergency services immediately.
-   For India, show **112** as the national emergency number where
    appropriate.
-   Do not imply that the app has contacted an ambulance, hospital,
    doctor, or emergency service unless a verified integration has
    actually completed that action.
-   Keep emergency access prominent and avoid unnecessary steps that
    could delay a call.

## Development workflow

1.  Work from the repository root unless a command specifically requires
    the mobile directory.
2.  For current frontend tasks, make changes inside `apps/mobile/`.
3.  Keep UI, business logic, data models, and data access separated.
4.  Use mock repositories while `USE_MOCK_API=true`.
5.  Do not invent backend behavior; document assumptions clearly.
6.  Add tests for new business logic and important UI flows.
7.  Run formatting, analysis, and tests before committing.
8.  Update documentation when setup steps, configuration, or feature
    status changes.

Suggested commands:

``` bash
cd apps/mobile

# Install dependencies
flutter pub get

# Format Dart files
dart format .

# Static analysis
flutter analyze

# Run tests
flutter test
```

## Testing and build

Run the application on an emulator or connected device:

``` bash
cd apps/mobile
flutter run
```

Build a debug APK for local testing:

``` bash
cd apps/mobile
flutter build apk --debug
```

Expected APK output:

``` text
apps/mobile/build/app/outputs/flutter-apk/app-debug.apk
```

The APK can be transferred to an Android phone for local installation.
Android may ask the user to allow installation from the app used to open
the APK.

Before creating a release build:

-   Disable mock authentication and demo credentials.
-   Verify that production API configuration is used.
-   Confirm that no secrets are embedded in the application.
-   Test permissions, navigation, error states, and offline behavior.
-   Review medical content and emergency wording.
-   Run `flutter analyze` and the full test suite.

## Roadmap

### Phase 1 --- Flutter foundation

-   [ ] Create the Flutter project under `apps/mobile/`.
-   [ ] Establish theme, typography, routing, and state management.
-   [ ] Build reusable UI components.
-   [ ] Implement the main screens and responsive layouts.
-   [ ] Add local mock authentication and clearly labelled sample data.
-   [ ] Add widget and unit tests.

### Phase 2 --- Frontend completion

-   [ ] Complete key user flows.
-   [ ] Add localization support for English, Bengali, and Hindi.
-   [ ] Review accessibility and low-end Android performance.
-   [ ] Validate emergency access and permission flows.
-   [ ] Prepare a frontend integration specification.

### Phase 3 --- Backend implementation

-   [ ] Design and document the API contract.
-   [ ] Implement the Spring Boot service.
-   [ ] Design the MySQL schema and migrations.
-   [ ] Add authentication, authorization, validation, and audit
    controls.
-   [ ] Add integration and security tests.

### Phase 4 --- Integration and release

-   [ ] Connect Flutter repositories to the backend.
-   [ ] Test loading, empty, error, timeout, and offline states.
-   [ ] Complete privacy, security, and medical-content reviews.
-   [ ] Prepare signed Android release builds.
-   [ ] Complete release monitoring and support procedures.

## Contributing

Contributions and reviews are welcome. Before submitting a change:

-   Keep changes focused and explain their purpose.
-   Follow the existing project architecture and formatting.
-   Add or update tests where appropriate.
-   Do not include secrets, private user data, or unreviewed medical
    advice.
-   Update this README or relevant documentation when behavior or setup
    changes.

For substantial changes, open an issue or discuss the proposed approach
before implementation.

## License

No license has been selected yet. Unless and until a license is added to
this repository, all rights are reserved by the project owner. Do not
assume the code is open source or available for redistribution.
#   a i d m a t e  
 