import '../../../core/utils/app_date_utils.dart';
import 'log_entry.dart';

class Streak {
  const Streak({
    required this.currentStreak,
    required this.longestStreak,
    required this.lastActiveDate,
  });

  final int currentStreak;
  final int longestStreak;
  final DateTime? lastActiveDate;
}

abstract final class StreakCalculator {
  static Streak calculate(List<LogEntry> entries, DateTime now) {
    final activeDays =
        entries
            .map((entry) => AppDateUtils.startOfDay(entry.completedAt))
            .toSet()
            .toList()
          ..sort();
    return calculateFromSortedActivityDays(activeDays, now);
  }

  static Streak calculateFromSortedActivityDays(
    List<DateTime> activeDays,
    DateTime now,
  ) {
    if (activeDays.isEmpty) {
      return const Streak(
        currentStreak: 0,
        longestStreak: 0,
        lastActiveDate: null,
      );
    }

    final lastActiveDate = activeDays.last;
    final today = AppDateUtils.startOfDay(now);
    final yesterday = AppDateUtils.addDays(today, -1);

    var currentStreak = 0;
    if (AppDateUtils.isSameDay(lastActiveDate, today) ||
        AppDateUtils.isSameDay(lastActiveDate, yesterday)) {
      currentStreak = _countBackward(activeDays, lastActiveDate);
    }

    final longestStreak = _longestRun(activeDays);

    return Streak(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastActiveDate: lastActiveDate,
    );
  }

  static int _countBackward(List<DateTime> activeDays, DateTime anchor) {
    var count = 0;
    var expected = anchor;
    for (var i = activeDays.length - 1; i >= 0; i--) {
      final day = activeDays[i];
      final diff = AppDateUtils.daysBetween(day, expected);
      if (diff == 0) {
        count++;
        expected = AppDateUtils.addDays(expected, -1);
      } else if (diff < 0) {
        break;
      }
    }
    return count;
  }

  static int _longestRun(List<DateTime> activeDays) {
    var longest = 0;
    var current = 0;
    DateTime? previous;

    for (final day in activeDays) {
      if (previous == null || AppDateUtils.daysBetween(previous, day) == 1) {
        current++;
      } else if (!AppDateUtils.isSameDay(previous, day)) {
        current = 1;
      }
      if (current > longest) {
        longest = current;
      }
      previous = day;
    }

    return longest;
  }
}
