import '../localization/languages/lang.dart';

class CalendarHelper {
  CalendarHelper._();

  /// Get localized month name
  static String getMonthName(int month) {
    const keys = [
      'january',
      'february',
      'march',
      'april',
      'may',
      'june',
      'july',
      'august',
      'september',
      'october',
      'november',
      'december',
    ];
    return lang(keys[month - 1]);
  }

  /// Get localized weekday names (short)
  static List<String> getWeekdayNames() {
    return [
      lang('mon'),
      lang('tue'),
      lang('wed'),
      lang('thu'),
      lang('fri'),
      lang('sat'),
      lang('sun'),
    ];
  }

  /// Get number of days in a month
  static int daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  /// Get weekday of first day (0 = Monday, 6 = Sunday)
  static int firstWeekdayOfMonth(int year, int month) {
    return DateTime(year, month, 1).weekday - 1;
  }

  /// Check if same day
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    return isSameDay(date, DateTime.now());
  }

  /// Check if date is in past
  static bool isPast(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return date.isBefore(today);
  }
}