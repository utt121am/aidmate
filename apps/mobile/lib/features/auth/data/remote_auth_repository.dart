import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/security/secure_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';

class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this._apiClient, this._secureStorage);
  // ignore: unused_field
  final ApiClient _apiClient;
  // ignore: unused_field
  final SecureStorage _secureStorage;

  @override
  Future<AppUser?> getCurrentUser() async {
    // Backend integration will be connected later.
    return null;
  }

  @override
  Future<AppUser> login({required String identifier, required String password}) async {
    throw const AppException('Backend authentication is not connected yet.');
  }

  @override
  Future<AppUser> register({required String name, required String identifier, required String password}) async {
    throw const AppException('Backend registration is not connected yet.');
  }

  @override
  Future<void> logout() async {
    await _secureStorage.clear();
  }
}
