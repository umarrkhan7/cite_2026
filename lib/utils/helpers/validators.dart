import '../strings/app_strings.dart';

class Validators {
  Validators._();

  static String? required(String? v) =>
      (v == null || v.trim().isEmpty) ? AppStrings.requiredField : null;

  static String? email(String? v) {
    if (required(v) != null) return AppStrings.requiredField;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim());
    return ok ? null : AppStrings.invalidEmail;
  }

  static String? password(String? v) {
    if (required(v) != null) return AppStrings.requiredField;
    return v!.length < 6 ? AppStrings.shortPassword : null;
  }
}
