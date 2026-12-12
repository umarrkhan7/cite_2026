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

  static String? name(String? v) {
    if (required(v) != null) return AppStrings.requiredField;
    return v!.trim().length < 2 ? AppStrings.shortName : null;
  }

  static String? Function(String?) confirm(String Function() original) => (v) {
    if (required(v) != null) return AppStrings.requiredField;
    return v != original() ? AppStrings.passwordsDontMatch : null;
  };

  static String? review(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return AppStrings.requiredField;
    if (t.length < 3) return AppStrings.shortReview;
    if (t.length > 500) return AppStrings.longReview;
    return null;
  }

  static String? goal(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    return (n == null || n < 10 || n > 960) ? AppStrings.invalidGoal : null;
  }

  static String? latitude(String? v) {
    final n = double.tryParse(v?.trim() ?? '');
    return (n == null || n < -90 || n > 90) ? AppStrings.invalidLat : null;
  }

  static String? longitude(String? v) {
    final n = double.tryParse(v?.trim() ?? '');
    return (n == null || n < -180 || n > 180) ? AppStrings.invalidLng : null;
  }
}
