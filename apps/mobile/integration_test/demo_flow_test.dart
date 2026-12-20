import 'package:aidmate/app.dart';
import 'package:aidmate/core/config/app_config.dart';
import 'package:aidmate/core/constants/app_constants.dart';
import 'package:aidmate/core/security/secure_storage.dart';
import 'package:aidmate/features/auth/data/mock_auth_repository.dart';
import 'package:aidmate/shared/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo login -> home -> first aid detail -> logout', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.onboardingSeen: true});
    final prefs = await SharedPreferences.getInstance();
    const config = AppConfig(environment: AppEnvironment.development, useMockApi: true, apiBaseUrl: 'http://localhost:8080/api/v1');
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appConfigProvider.overrideWithValue(config),
      secureStorageProvider.overrideWithValue(_FakeSecureStorage()),
      authRepositoryProvider.overrideWith((ref) => MockAuthRepository(ref.watch(secureStorageProvider), prefs)),
    ]);
    await container.read(authControllerProvider.future);

    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const AidMateApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use demo account'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.textContaining('Hello,'), findsOneWidget);
    expect(find.text('SOS / Emergency help'), findsOneWidget);

    await tester.tap(find.text('First aid').first);
    await tester.pumpAndSettle();
    expect(find.text('First-aid library'), findsOneWidget);

    await tester.tap(find.textContaining('Bleeding').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Demo content'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
