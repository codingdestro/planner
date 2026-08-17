abstract final class AppDateUtils {
  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static int daysBetween(DateTime from, DateTime to) {
    final start = DateTime.utc(from.year, from.month, from.day);
    final end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }

  static DateTime startOfWeek(DateTime date) =>
      addDays(startOfDay(date), -(date.weekday - DateTime.monday));

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  static int daysInMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0).day;
}
