import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'features/auth/data/mock_auth_repository.dart';
import 'features/auth/data/remote_auth_repository.dart';
import 'shared/providers/app_providers.dart';

Future<ProviderContainer> bootstrap() async {
  final prefs = await SharedPreferences.getInstance();
  final config = AppConfig.fromEnvironment();
  if (config.useMockApi && kReleaseMode) {
    throw StateError('Mock mode is not allowed in release builds.');
  }
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(config),
      sharedPreferencesProvider.overrideWithValue(prefs),
      authRepositoryProvider.overrideWith((ref) {
        final cfg = ref.watch(appConfigProvider);
        if (cfg.useMockApi) {
          if (kReleaseMode) {
            throw StateError('Mock authentication is disabled in release builds.');
          }
          return MockAuthRepository(ref.watch(secureStorageProvider), prefs);
        }
        return RemoteAuthRepository(ref.watch(apiClientProvider), ref.watch(secureStorageProvider));
      }),
    ],
  );
  // Warm up auth state.
  await container.read(authControllerProvider.future);
  return container;
}
