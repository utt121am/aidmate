import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/security/secure_storage.dart';
import '../../features/auth/data/mock_auth_repository.dart';
import '../../features/auth/data/remote_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/user.dart';
import '../../features/first_aid/data/first_aid_repository.dart';
import '../../features/first_aid/domain/first_aid_guide.dart';
import '../../features/hospitals/data/hospital_repository.dart';
import '../../features/hospitals/domain/hospital.dart';
import '../../features/labs/data/lab_repository.dart';
import '../../features/labs/domain/diagnostic_lab.dart';
import '../../features/ai_assistant/data/ai_repository.dart';
import '../../features/ai_assistant/domain/chat_message.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('SharedPreferences not initialized'));
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());
final secureStorageProvider = Provider<SecureStorage>((ref) => SecureStorage(const FlutterSecureStorage()));

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(appConfigProvider), ref.watch(secureStorageProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.useMockApi) {
    return MockAuthRepository(ref.watch(secureStorageProvider), ref.watch(sharedPreferencesProvider));
  }
  return RemoteAuthRepository(ref.watch(apiClientProvider), ref.watch(secureStorageProvider));
});

class AuthController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    final repo = ref.watch(authRepositoryProvider);
    return repo.getCurrentUser();
  }

  Future<void> login({required String identifier, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.login(identifier: identifier, password: password);
    });
  }

  Future<void> register({required String name, required String identifier, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(authRepositoryProvider);
      return repo.register(name: name, identifier: identifier, password: password);
    });
  }

  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    await repo.logout();
    state = const AsyncData(null);
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AppUser?>(AuthController.new);

final localeProvider = StateNotifierProvider<LocaleController, Locale>((ref) {
  return LocaleController(ref.watch(sharedPreferencesProvider));
});

class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._prefs) : super(_load(_prefs));
  final SharedPreferences _prefs;

  static Locale _load(SharedPreferences prefs) {
    final code = prefs.getString(StorageKeys.localeCode);
    if (code != null && AppConstants.supportedLanguages.contains(code)) {
      return Locale(code);
    }
    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await _prefs.setString(StorageKeys.localeCode, locale.languageCode);
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  return ThemeModeController(ref.watch(sharedPreferencesProvider));
});

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._prefs) : super(_load(_prefs));
  final SharedPreferences _prefs;

  static ThemeMode _load(SharedPreferences prefs) {
    final raw = prefs.getString(StorageKeys.themeMode);
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _prefs.setString(StorageKeys.themeMode, mode.name);
  }

  Future<void> toggleLightDark(Brightness currentBrightness) async {
    final next = currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }
}

class UserLocationState {
  const UserLocationState({
    this.latitude,
    this.longitude,
    this.label,
    this.isGps = false,
  });

  final double? latitude;
  final double? longitude;
  final String? label;
  final bool isGps;

  bool get hasCoordinates => latitude != null && longitude != null;
  bool get hasAnyLocation => hasCoordinates || (label != null && label!.trim().isNotEmpty);
}

final userLocationProvider = StateProvider<UserLocationState?>((ref) => null);

final onboardingSeenProvider = StateProvider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool(StorageKeys.onboardingSeen) ?? false;
});

final demoBannerDismissedProvider = StateProvider<bool>((ref) => false);

final firstAidRepositoryProvider = Provider<FirstAidRepository>((ref) => MockFirstAidRepository());
final hospitalRepositoryProvider = Provider<HospitalRepository>((ref) => MockHospitalRepository());
final labRepositoryProvider = Provider<LabRepository>((ref) => MockLabRepository());
final aiRepositoryProvider = Provider<AiRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.useMockApi) {
    return MockAiRepository();
  }
  return RemoteAiRepository(ref.watch(apiClientProvider));
});

class AssistantState {
  const AssistantState({
    required this.messages,
    this.conversationId,
    this.isSending = false,
  });

  final List<ChatMessage> messages;
  final String? conversationId;
  final bool isSending;

  AssistantState copyWith({
    List<ChatMessage>? messages,
    String? conversationId,
    bool? isSending,
  }) {
    return AssistantState(
      messages: messages ?? this.messages,
      conversationId: conversationId ?? this.conversationId,
      isSending: isSending ?? this.isSending,
    );
  }
}

class AssistantController extends StateNotifier<AssistantState> {
  AssistantController(this._ref) : super(_initialState());
  final Ref _ref;
  int _generation = 0;

  static AssistantState _initialState() {
    return AssistantState(
      messages: [
        ChatMessage(
          id: 'welcome',
          role: ChatRole.assistant,
          text:
              'Hi! Ask me about any situation (e.g., bleeding, burns, choking, chest pain, snake bite, nearest hospital, or blood test labs). This is demo guidance only and not medical advice. For emergencies, call 112 (India) immediately.',
          timestamp: DateTime.now(),
          isDemo: true,
        ),
      ],
    );
  }

  Future<void> ask(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isSending) return;
    final gen = _generation;

    final userMsg = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      role: ChatRole.user,
      text: trimmed,
      timestamp: DateTime.now(),
      isDemo: false,
    );
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isSending: true,
    );

    try {
      final reply = await _ref.read(aiRepositoryProvider).ask(
            prompt: trimmed,
            conversationId: state.conversationId,
          );
      if (gen != _generation) return;
      final botMsg = ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        role: ChatRole.assistant,
        text: reply.text,
        timestamp: DateTime.now(),
        isDemo: reply.isDemo,
        urgency: reply.urgency,
        relatedGuideId: reply.relatedGuideId,
        relatedGuideTitle: reply.relatedGuideTitle,
        suggestHospital: reply.suggestHospital,
        suggestLab: reply.suggestLab,
      );
      state = state.copyWith(
        messages: [...state.messages, botMsg],
        conversationId: reply.conversationId ?? state.conversationId,
        isSending: false,
      );
    } catch (_) {
      if (gen != _generation) return;
      final errMsg = ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        role: ChatRole.assistant,
        text: 'Could not load a response. Please check your connection and try again.',
        timestamp: DateTime.now(),
        isDemo: _ref.read(appConfigProvider).useMockApi,
        isError: true,
        failedPrompt: trimmed,
      );
      state = state.copyWith(
        messages: [...state.messages, errMsg],
        isSending: false,
      );
    }
  }

  void clear() {
    _generation++;
    state = _initialState();
  }
}

final assistantControllerProvider = StateNotifierProvider<AssistantController, AssistantState>((ref) {
  return AssistantController(ref);
});

final firstAidGuidesProvider = FutureProvider<List<FirstAidGuide>>((ref) async {
  return ref.watch(firstAidRepositoryProvider).getGuides();
});

final hospitalsProvider = FutureProvider<List<Hospital>>((ref) async {
  return ref.watch(hospitalRepositoryProvider).getNearbyHospitals();
});

final labsProvider = FutureProvider<List<DiagnosticLab>>((ref) async {
  return ref.watch(labRepositoryProvider).getNearbyLabs();
});
