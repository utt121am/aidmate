class AppConstants {
  const AppConstants._();

  static const appName = 'AidMate';
  static const emergencyNumber = '112';
  static const emergencyNumberDisplay = '112 (India)';
  static const demoEmail = 'demo@aidmate.local';
  static const demoPassword = 'AidMateDemo123!';
  static const demoModeLabel = 'DEMO MODE — local sample data';
  static const demoBannerSemantics = 'Demo mode. Using local sample data only.';
  static const supportedLanguages = ['en', 'bn', 'hi'];
}

class StorageKeys {
  const StorageKeys._();
  static const localeCode = 'locale_code';
  static const themeMode = 'theme_mode';
  static const onboardingSeen = 'onboarding_seen';
  static const demoSession = 'demo_session_active';
  static const demoUserName = 'demo_user_name';
}
