import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/security/secure_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._secureStorage, this._prefs, {bool? isReleaseMode})
      : _isReleaseMode = isReleaseMode ?? kReleaseMode;
  final SecureStorage _secureStorage;
  final SharedPreferences _prefs;
  final bool _isReleaseMode;

  static const _demoUser = AppUser(
    id: 'demo-user',
    name: 'Demo User',
    identifier: AppConstants.demoEmail,
    isDemo: true,
  );

  @override
  Future<AppUser?> getCurrentUser() async {
    if (_isReleaseMode) return null;
    final active = _prefs.getBool(StorageKeys.demoSession) ?? false;
    if (!active) return null;
    final name = _prefs.getString(StorageKeys.demoUserName) ?? _demoUser.name;
    return AppUser(id: _demoUser.id, name: name, identifier: _demoUser.identifier, isDemo: true);
  }

  @override
  Future<AppUser> login({required String identifier, required String password}) async {
    if (_isReleaseMode) {
      throw const AppException('Demo login is unavailable in release builds.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final normalized = identifier.trim().toLowerCase();
    if (normalized != AppConstants.demoEmail.toLowerCase() || password != AppConstants.demoPassword) {
      throw const ValidationException('Incorrect demo credentials. Use the demo account shown below.');
    }
    await _prefs.setBool(StorageKeys.demoSession, true);
    await _prefs.setString(StorageKeys.demoUserName, _demoUser.name);
    await _secureStorage.clear();
    return _demoUser;
  }

  @override
  Future<AppUser> register({required String name, required String identifier, required String password}) async {
    if (_isReleaseMode) {
      throw const AppException('Demo registration is unavailable in release builds.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final safeName = name.trim().isEmpty ? 'Demo User' : name.trim();
    final user = AppUser(id: 'demo-local-user', name: safeName, identifier: identifier.trim(), isDemo: true);
    await _prefs.setBool(StorageKeys.demoSession, true);
    await _prefs.setString(StorageKeys.demoUserName, safeName);
    await _secureStorage.clear();
    return user;
  }

  @override
  Future<void> logout() async {
    await _prefs.remove(StorageKeys.demoSession);
    await _prefs.remove(StorageKeys.demoUserName);
    await _secureStorage.clear();
  }
}
