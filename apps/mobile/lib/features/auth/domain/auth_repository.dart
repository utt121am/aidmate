import 'user.dart';

abstract class AuthRepository {
  Future<AppUser?> getCurrentUser();
  Future<AppUser> login({required String identifier, required String password});
  Future<AppUser> register({required String name, required String identifier, required String password});
  Future<void> logout();
}
