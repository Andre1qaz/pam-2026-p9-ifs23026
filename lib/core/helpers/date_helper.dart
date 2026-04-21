import 'package:intl/intl.dart';

class DateHelper {
  /// Format ISO string menjadi tampilan yang lebih ramah
  /// Contoh: "2026-04-11T11:35:35.327888" → "11 Apr 2026, 11:35"
  static String format(String isoDate) {
    try {
      final parsed = DateTime.parse(isoDate);
      return DateFormat('dd MMM yyyy, HH:mm').format(parsed);
    } catch (_) {
      return isoDate;
    }
  }
}
