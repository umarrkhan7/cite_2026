/// Small formatting helpers (no intl package needed).
class FormatHelper {
  FormatHelper._();

  /// 95 -> (1, 35)
  static (int, int) hoursMinutes(int totalMinutes) =>
      (totalMinutes ~/ 60, totalMinutes % 60);

  /// 14:05 -> "2:05 PM"
  static String time(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }
}
