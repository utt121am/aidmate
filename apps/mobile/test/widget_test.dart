import 'package:aidmate/app.dart';
import 'package:aidmate/core/config/app_config.dart';
import 'package:aidmate/core/constants/app_constants.dart';
import 'package:aidmate/features/auth/data/mock_auth_repository.dart';
import 'package:aidmate/shared/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aidmate/core/security/secure_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class _FakeSecureStorage extends SecureStorage {
  _FakeSecureStorage() : super(const FlutterSecureStorage());
  final Map<String, String> _store = {};
  @override
  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    _store[SecureStorage.accessTokenKey] = accessToken;
    _store[SecureStorage.refreshTokenKey] = refreshToken;
  }
  @override
  Future<String?> readAccessToken() async => _store[SecureStorage.accessTokenKey];
  @override
  Future<String?> readRefreshToken() async => _store[SecureStorage.refreshTokenKey];
  @override
  Future<void> clear() async => _store.clear();
}

Future<Widget> buildTestApp({Map<String, Object> prefsValues = const {}}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  const config = AppConfig(environment: AppEnvironment.development, useMockApi: true, apiBaseUrl: 'http://localhost:8080/api/v1');
  final container = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    appConfigProvider.overrideWithValue(config),
    secureStorageProvider.overrideWithValue(_FakeSecureStorage()),
    authRepositoryProvider.overrideWith((ref) => MockAuthRepository(ref.watch(secureStorageProvider), prefs)),
  ]);
  await container.read(authControllerProvider.future);
  return UncontrolledProviderScope(container: container, child: const AidMateApp());
}

void main() {
  testWidgets('login screen shows demo credentials and validates input', (tester) async {
    final app = await buildTestApp(prefsValues: {StorageKeys.onboardingSeen: true});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.textContaining(AppConstants.demoEmail), findsOneWidget);
    expect(find.textContaining(AppConstants.demoPassword), findsOneWidget);

    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Enter your email or phone number.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('demo login navigates to home and shows SOS', (tester) async {
    final app = await buildTestApp(prefsValues: {StorageKeys.onboardingSeen: true});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final demoBtn = find.text('Use demo account');
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pump();
    final loginBtn = find.widgetWithText(ElevatedButton, 'Log in');
    await tester.ensureVisible(loginBtn);
    await tester.tap(loginBtn);
    await tester.pump(); // start loading
    await tester.pump(const Duration(milliseconds: 400)); // complete mock login
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 300)); // resolve home providers
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Hello,'), findsOneWidget);
    expect(find.text('SOS / Emergency help'), findsOneWidget);
    expect(find.text('DEMO MODE — local sample data'), findsWidgets);
    await tester.pumpAndSettle();
  });

  testWidgets('hospital preview cards including Community Health Center render without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final firstCard = find.text('City Care Hospital (Sample)');
    await tester.scrollUntilVisible(firstCard, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    final target = find.text('Community Health Center (Sample)');
    final horizontalScrollable = find.ancestor(of: firstCard, matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(target, 200, scrollable: horizontalScrollable);
    await tester.pumpAndSettle();

    expect(target, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping home green heart spawns floating hearts and cleans up', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final heart = find.byIcon(Icons.favorite_rounded);
    expect(heart, findsOneWidget);

    await tester.tap(heart);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // Original heart plus floating heart overlay particles.
    expect(find.byIcon(Icons.favorite_rounded).evaluate().length, greaterThan(1));

    await tester.pumpAndSettle();
    // All floating hearts should clean themselves up once done.
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching shell tabs does not throw duplicate GlobalKey error', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.emergency_outlined));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.medical_services_outlined).last);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('home header vanishes when scrolling down and reappears when scrolling back', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final searchHint = find.text('What happened? How can we help?');
    expect(searchHint, findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(searchHint, findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(searchHint, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('toggling dark and bright mode updates theme and persists preference', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    // Default is bright/light mode (shows moon icon to switch to dark).
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();

    // Now in dark mode (shows sun icon to switch back to bright).
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageKeys.themeMode), 'dark');

    await tester.tap(find.byIcon(Icons.light_mode_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
    expect(prefs.getString(StorageKeys.themeMode), 'light');
    expect(tester.takeException(), isNull);
  });

  testWidgets('emergency screen shows categories and filters first-aid library on tap', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.emergency_outlined));
    await tester.pumpAndSettle();

    final categoryCard = find.text('Heart & Neuro');
    await tester.scrollUntilVisible(categoryCard, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(categoryCard, findsOneWidget);

    await tester.tap(categoryCard);
    await tester.pumpAndSettle();

    expect(find.text('First-aid library'), findsOneWidget);
    expect(find.text('Heart & Neuro (3)'), findsOneWidget);
    expect(find.text('Chest Pain (demo)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home search placeholder rotates smoothly vertically', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('What happened? How can we help?'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2650));
    await tester.pumpAndSettle();

    expect(find.text('Search "bleeding" or "burns"...'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('continue with Google redirects to signup page and signup works', (tester) async {
    final app = await buildTestApp(prefsValues: {StorageKeys.onboardingSeen: true});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    final googleBtn = find.text('Continue with Google');
    await tester.ensureVisible(googleBtn);
    await tester.tap(googleBtn);
    await tester.pumpAndSettle();

    expect(find.text('Create your AidMate account'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Full name'), 'Test User');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email or phone number'), 'test@aidmate.local');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'SecurePass123!');
    await tester.enterText(find.widgetWithText(TextFormField, 'Confirm password'), 'SecurePass123!');

    final createBtn = find.widgetWithText(ElevatedButton, 'Create account');
    await tester.ensureVisible(createBtn);
    await tester.tap(createBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hello, Test'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hospital finder shows nearest hospital GPS CTA and filters facilities', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hospitals').first);
    await tester.pumpAndSettle();

    expect(find.text('Find nearest hospital (GPS)'), findsOneWidget);
    expect(find.text('City Care Hospital (Sample)'), findsOneWidget);

    final clinicChip = find.widgetWithText(ChoiceChip, 'Clinic');
    await tester.scrollUntilVisible(clinicChip, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(clinicChip);
    await tester.pumpAndSettle();

    expect(find.text('Green Valley Clinic (Sample)'), findsOneWidget);
    expect(find.text('City Care Hospital (Sample)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lab finder shows nearest lab GPS CTA and filters by test type', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Labs').first);
    await tester.pumpAndSettle();

    expect(find.text('Find nearest lab (GPS)'), findsOneWidget);
    expect(find.text('City Path Lab (Sample)'), findsOneWidget);

    final allChip = find.widgetWithText(ChoiceChip, 'All');
    await tester.scrollUntilVisible(allChip, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    final xrayChip = find.widgetWithText(ChoiceChip, 'X-Ray');
    final chipScrollable = find.ancestor(of: allChip, matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(xrayChip, 150, scrollable: chipScrollable);
    await tester.pumpAndSettle();
    await tester.tap(xrayChip);
    await tester.pumpAndSettle();

    expect(find.text('Metro Imaging & Diagnostics (Sample)'), findsOneWidget);
    expect(find.text('City Path Lab (Sample)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('featured care carousel swipes across assistant, hospital, and lab cards', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('Ask AidMate assistant'), findsOneWidget);
    final carousel = find.byType(PageView);
    expect(carousel, findsOneWidget);

    await tester.drag(carousel, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Nearest hospital'), findsOneWidget);

    await tester.drag(carousel, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Diagnostic test labs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ai assistant answers urgent and lab queries with action chips', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.support_agent_outlined).last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'chest pain');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    expect(find.text('Urgent'), findsOneWidget);
    expect(find.text('Call 112 (India)'), findsOneWidget);
    expect(find.text('Open Chest Pain guide'), findsOneWidget);
    expect(find.text('Nearest hospital'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'blood test lab');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    expect(find.text('Diagnostic labs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('animated scroll progress and back-to-top button work on home', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    final backToTop = find.byIcon(Icons.keyboard_arrow_up_rounded);
    expect(backToTop, findsOneWidget);

    await tester.tap(backToTop);
    await tester.pumpAndSettle();

    expect(find.textContaining('Hello,'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('emergency symptom detail screen shows hero, actions, and checkable steps without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.emergency_outlined));
    await tester.pumpAndSettle();

    final quickPill = find.text('Chest Pain');
    await tester.scrollUntilVisible(quickPill, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(quickPill);
    await tester.pumpAndSettle();

    expect(find.text('Chest Pain (demo)'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.text('Call 112'), findsOneWidget);
    expect(find.text('Hospital'), findsOneWidget);
    expect(find.text('Ask AI'), findsOneWidget);

    final redFlagsTitle = find.text('When to call 112 immediately');
    await tester.scrollUntilVisible(redFlagsTitle, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(redFlagsTitle, findsOneWidget);

    final doTitle = find.text('What to do (demo)');
    await tester.scrollUntilVisible(doTitle, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(doTitle, findsOneWidget);

    final dontTitle = find.text('What NOT to do (demo)');
    await tester.scrollUntilVisible(dontTitle, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(dontTitle, findsOneWidget);

    final progressText = find.text('0 / 3 done');
    await tester.scrollUntilVisible(progressText, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(progressText, findsOneWidget);

    final step1 = find.text('Demo step 1: Have the person stop activity and rest safely.');
    await tester.scrollUntilVisible(step1, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(step1);
    await tester.pumpAndSettle();

    final doneText = find.text('1 / 3 done');
    await tester.scrollUntilVisible(doneText, -150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(doneText, findsOneWidget);

    final operatorTitle = find.text('What to tell the 112 operator');
    await tester.scrollUntilVisible(operatorTitle, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(operatorTitle, findsOneWidget);
    expect(find.text('Copy template'), findsOneWidget);

    final waitingTitle = find.text('While waiting for help');
    await tester.scrollUntilVisible(waitingTitle, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(waitingTitle, findsOneWidget);

    final itemsTitle = find.text('Helpful items to keep handy');
    await tester.scrollUntilVisible(itemsTitle, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(itemsTitle, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('first-aid list shows category hero banner, reset, and urgent badge', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.emergency_outlined));
    await tester.pumpAndSettle();

    final categoryCard = find.text('Heart & Neuro');
    await tester.scrollUntilVisible(categoryCard, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(categoryCard);
    await tester.pumpAndSettle();

    expect(find.text('3 demo topics'), findsOneWidget);
    expect(find.text('Showing 3 of 24 demo situations'), findsOneWidget);
    expect(find.text('Urgent'), findsWidgets);

    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();

    expect(find.text('Showing 24 of 24 demo situations'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('animated footer shifts smoothly across tabs and supports rapid switching without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    // Tap Emergency (move right)
    await tester.tap(find.byIcon(Icons.emergency_outlined));
    await tester.pump(const Duration(milliseconds: 120)); // mid-flight stretch
    expect(tester.takeException(), isNull);

    // Rapidly retarget mid-animation to Profile (far right)
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.person_rounded), findsWidgets);

    // Move back left to Home
    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pump(const Duration(milliseconds: 140));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('need urgent help card expands and collapses smoothly without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.emergency_outlined));
    await tester.pumpAndSettle();

    // Starts expanded.
    expect(find.text('Tap to expand urgent call options'), findsNothing);
    expect(find.text('112'), findsNothing);

    // Tap header to collapse.
    await tester.tap(find.text('Need urgent help?'));
    await tester.pumpAndSettle();
    expect(find.text('Tap to expand urgent call options'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap header to expand again.
    await tester.tap(find.text('Need urgent help?'));
    await tester.pumpAndSettle();
    expect(find.text('Tap to expand urgent call options'), findsNothing);
    expect(find.text('112'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pull-to-refresh reloads data cleanly on home and emergency screens', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    // Pull down from top on Home screen.
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 320), 800);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(RefreshIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Switch to Emergency tab and pull down to refresh.
    await tester.tap(find.byIcon(Icons.emergency_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(RefreshIndicator), findsOneWidget);

    await tester.fling(find.byType(ListView).first, const Offset(0, 320), 800);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Need urgent help?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo notice banner dismisses via top-right close button and stays dismissed across tabs', (tester) async {
    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('DEMO MODE — local sample data'), findsOneWidget);

    await tester.tap(find.byTooltip('Dismiss demo notice'));
    await tester.pumpAndSettle();
    expect(find.text('DEMO MODE — local sample data'), findsNothing);

    await tester.tap(find.byIcon(Icons.emergency_outlined));
    await tester.pumpAndSettle();
    expect(find.text('DEMO MODE — local sample data'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ai assistant welcome hero, prompt cards, and collapsible notice work without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.support_agent_outlined).last);
    await tester.pumpAndSettle();

    expect(find.text('How can I help you right now?'), findsOneWidget);
    expect(find.text('Demo guidance only — not medical advice'), findsOneWidget);

    // Toggle collapsible safety notice open, verify text, then close.
    await tester.tap(find.text('Demo guidance only — not medical advice'));
    await tester.pumpAndSettle();
    expect(find.textContaining('AI guidance can be wrong'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Demo guidance only — not medical advice'));
    await tester.pumpAndSettle();

    final quickTopics = find.text('Quick topics to ask');
    await tester.scrollUntilVisible(quickTopics, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(quickTopics, findsOneWidget);

    // Tap a quick prompt card to launch chat.
    final chestCard = find.text('Chest pain');
    await tester.scrollUntilVisible(chestCard, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(chestCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    expect(find.text('Urgent'), findsOneWidget);
    expect(find.text('Open Chest Pain guide'), findsOneWidget);
    expect(find.byTooltip('Clear chat'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile screen shows animated hero, theme toggle, and interactive blood group readiness', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Demo User'), findsOneWidget);
    expect(find.text('0% • 0/3'), findsOneWidget);
    expect(find.text('Hospitals'), findsOneWidget);
    expect(find.text('Test labs'), findsOneWidget);

    // Toggle inline Bright/Dark switch.
    final themeSwitch = find.byType(Switch);
    await tester.scrollUntilVisible(themeSwitch, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(themeSwitch);
    await tester.pumpAndSettle();

    // Pick a blood group and verify readiness updates to 33% • 1/3.
    final bloodTile = find.text('Blood group');
    await tester.scrollUntilVisible(bloodTile, 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(bloodTile);
    await tester.pumpAndSettle();

    await tester.tap(find.text('O+'));
    await tester.pumpAndSettle();

    final updatedReadiness = find.text('33% • 1/3');
    await tester.scrollUntilVisible(updatedReadiness, -200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(updatedReadiness, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home quick actions open dialer confirmation and India helplines sheets without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    // Tap Call 112 quick action -> opens dialer confirmation sheet.
    await tester.tap(find.byTooltip('Dismiss demo notice'));
    await tester.pumpAndSettle();
    final call112 = find.text('Call 112');
    await tester.scrollUntilVisible(call112, 180, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(call112);
    await tester.pumpAndSettle();

    expect(find.text('Open phone dialer'), findsOneWidget);
    expect(find.text('Call 112 now'), findsOneWidget);
    Navigator.of(tester.element(find.text('Open phone dialer'))).pop();
    await tester.pumpAndSettle();

    // Drag directly on the Quick actions row (starting on Ambulance) to reveal Helplines.
    final helplines = find.text('Helplines');
    await tester.drag(find.text('Ambulance'), const Offset(-360, 0));
    await tester.pumpAndSettle();
    if (helplines.evaluate().isEmpty) {
      await tester.drag(find.text('Uber / Rapido'), const Offset(-260, 0));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(helplines);
    await tester.pumpAndSettle();
    await tester.tap(helplines);
    await tester.pumpAndSettle();

    expect(find.text('India Emergency Helplines'), findsOneWidget);
    expect(find.text('Ambulance'), findsWidgets);
    expect(find.text('108'), findsWidgets);
    expect(find.text('Police'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ambulance and Uber/Rapido quick actions open transport sheets without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    // Tap Ambulance quick action on Home.
    final ambulanceCard = find.text('Ambulance');
    await tester.scrollUntilVisible(ambulanceCard, 180, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(ambulanceCard);
    await tester.pumpAndSettle();

    expect(find.text('Call an ambulance'), findsOneWidget);
    expect(find.text('Emergency Ambulance'), findsOneWidget);
    expect(find.text('Maternal & Child Ambulance'), findsOneWidget);
    Navigator.of(tester.element(find.text('Call an ambulance'))).pop();
    await tester.pumpAndSettle();

    // Tap Uber / Rapido quick action on Home.
    final rideCard = find.text('Uber / Rapido');
    final hScroll = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
    ).last;
    await tester.scrollUntilVisible(rideCard, 120, scrollable: hScroll);
    await tester.pumpAndSettle();
    await tester.tap(rideCard);
    await tester.pumpAndSettle();

    expect(find.text('Book a ride (Uber / Rapido)'), findsOneWidget);
    expect(find.text('Open Uber'), findsOneWidget);
    expect(find.text('Open Rapido'), findsOneWidget);
    expect(find.text('Call 108'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('order meds quick action opens pharmacy apps sheet without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    final ambulanceCard = find.text('Ambulance');
    await tester.scrollUntilVisible(ambulanceCard, 180, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    final orderMeds = find.text('Order meds');
    final rowY = tester.getCenter(ambulanceCard).dy;
    for (var i = 0; i < 6 && orderMeds.evaluate().isEmpty; i++) {
      await tester.dragFrom(Offset(310, rowY), const Offset(-260, 0));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(orderMeds);
    await tester.pumpAndSettle();
    await tester.tap(orderMeds);
    await tester.pumpAndSettle();

    expect(find.text('Order medicines & health items'), findsOneWidget);
    expect(find.text('Tata 1mg'), findsOneWidget);
    expect(find.text('PharmEasy'), findsOneWidget);

    final apollo = find.text('Apollo 24|7');
    final sheetScroll = find.ancestor(of: find.text('Tata 1mg'), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(apollo, 180, scrollable: sheetScroll);
    expect(apollo, findsOneWidget);

    final nearestPharmacy = find.text('Nearest pharmacy');
    await tester.scrollUntilVisible(nearestPharmacy, 240, scrollable: sheetScroll);
    expect(nearestPharmacy, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('book doctor quick action opens appointment sheet with specialties without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final app = await buildTestApp(prefsValues: {
      StorageKeys.onboardingSeen: true,
      StorageKeys.demoSession: true,
      StorageKeys.demoUserName: 'Demo User',
    });
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: app,
    ));
    await tester.pumpAndSettle();

    final ambulanceCard = find.text('Ambulance');
    await tester.scrollUntilVisible(ambulanceCard, 180, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    final bookDoctor = find.text('Book doctor');
    final rowY = tester.getCenter(ambulanceCard).dy;
    for (var i = 0; i < 8 && bookDoctor.evaluate().isEmpty; i++) {
      await tester.dragFrom(Offset(310, rowY), const Offset(-260, 0));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(bookDoctor);
    await tester.pumpAndSettle();
    await tester.tap(bookDoctor);
    await tester.pumpAndSettle();

    expect(find.text('Book doctor appointment'), findsOneWidget);
    expect(find.text('Choose specialty'), findsOneWidget);

    final cardioChip = find.widgetWithText(ChoiceChip, 'Cardiologist');
    final sheetScroll = find.ancestor(of: find.text('Choose specialty'), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(cardioChip, 160, scrollable: sheetScroll);
    await tester.tap(cardioChip);
    await tester.pumpAndSettle();

    final practo = find.text('Practo');
    await tester.scrollUntilVisible(practo, 220, scrollable: sheetScroll);
    expect(practo, findsOneWidget);

    final esanjeevani = find.text('eSanjeevani (Govt.)');
    await tester.scrollUntilVisible(esanjeevani, 220, scrollable: sheetScroll);
    expect(esanjeevani, findsOneWidget);

    final nearestClinic = find.text('Nearest clinic');
    await tester.scrollUntilVisible(nearestClinic, 240, scrollable: sheetScroll);
    expect(nearestClinic, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
