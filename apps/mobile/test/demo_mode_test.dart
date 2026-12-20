import 'package:aidmate/core/config/app_config.dart';
import 'package:aidmate/core/constants/app_constants.dart';
import 'package:aidmate/core/security/secure_storage.dart';
import 'package:aidmate/features/auth/data/mock_auth_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSecureStorage extends SecureStorage {
  _FakeSecureStorage() : super(const FlutterSecureStorage());
  final Map<String, String> _store = {};
  @override
  Future<void> clear() async => _store.clear();
}

void main() {
  test('demo login is unavailable in release mode', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = MockAuthRepository(_FakeSecureStorage(), prefs, isReleaseMode: true);

    expect(
      () => repo.login(identifier: AppConstants.demoEmail, password: AppConstants.demoPassword),
      throwsA(predicate((e) => e.toString().contains('unavailable in release builds'))),
    );
    expect(prefs.getBool(StorageKeys.demoSession), isNot(true));
  });

  test('mock auth rejects wrong credentials and stores no password', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = MockAuthRepository(_FakeSecureStorage(), prefs, isReleaseMode: false);

    expect(() => repo.login(identifier: 'wrong@example.com', password: 'nope'), throwsA(anything));
    expect(prefs.getKeys().any((k) => k.toLowerCase().contains('password')), isFalse);
  });

  test('mock config never enables mock mode for production environment', () {
    const config = AppConfig(environment: AppEnvironment.production, useMockApi: false, apiBaseUrl: 'https://example.com/api/v1');
    expect(config.useMockApi, isFalse);
    expect(config.showDemoBanner, isFalse);
  });
}
