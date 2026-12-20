class Validators {
  const Validators._();

  static String? emailOrPhone(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your email or phone number.';
    final email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    final phone = RegExp(r'^[0-9+\-\s]{8,15}$');
    if (!email.hasMatch(v) && !phone.hasMatch(v)) {
      return 'Enter a valid email address or phone number.';
    }
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter your password.';
    if (v.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  static String? name(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your name.';
    if (v.length < 2) return 'Name is too short.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Confirm your password.';
    if (value != original) return 'Passwords do not match.';
    return null;
  }
}
