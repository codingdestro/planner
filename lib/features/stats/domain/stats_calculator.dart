import '../../../core/utils/app_date_utils.dart';
import '../../log/domain/log_entry.dart';
import '../../planner/domain/task.dart';
import 'stats.dart';

abstract final class StatsCalculator {
  static const int onTimeWindowDays = 30;

  static StatsAggregate calculate({
    required List<LogEntry> logs,
    required List<Task> tasks,
    required DateTime rangeStart,
    required int days,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final today = AppDateUtils.startOfDay(reference);
    final rangeEnd = AppDateUtils.addDays(rangeStart, days);

    final totalCompletions = logs.length;
    final totalTasks = tasks.length;
    final completionRate = totalTasks == 0
        ? 0.0
        : totalCompletions / totalTasks;

    final daily = _buildDailyActivity(logs, rangeStart, days);
    final rangeCompletions = daily.fold<int>(
      0,
      (sum, d) => sum + d.completions,
    );
    final averagePerDay = days == 0 ? 0.0 : rangeCompletions / days;

    DateTime? mostProductiveDay;
    var maxCompletions = 0;
    for (final day in daily) {
      if (day.completions > maxCompletions) {
        maxCompletions = day.completions;
        mostProductiveDay = day.date;
      }
    }

    final due = _dueSummary(tasks, today);
    final week = _weekSummary(logs, today);
    final onTimeRate = _onTimeRate(tasks, today);
    final byTag = _tagCounts(logs, rangeStart, rangeEnd);

    return StatsAggregate(
      totalCompletions: totalCompletions,
      completionRate: completionRate,
      averagePerDay: averagePerDay,
      mostProductiveDay: maxCompletions == 0 ? null : mostProductiveDay,
      dailyActivity: daily,
      dueToday: due.dueToday,
      doneToday: due.doneToday,
      upcomingDue: due.upcomingDue,
      upcomingRangeStart: due.upcomingStart,
      upcomingRangeEnd: due.upcomingEnd,
      completedThisWeek: week.completedThisWeek,
      completedLastWeek: week.completedLastWeek,
      onTimeRate: onTimeRate,
      byTag: byTag,
    );
  }

  static _DueSummary _dueSummary(List<Task> tasks, DateTime today) {
    var dueToday = 0;
    var doneToday = 0;
    var upcomingDue = 0;
    DateTime? upcomingStart;
    DateTime? upcomingEnd;

    for (final task in tasks) {
      final dueDate = task.dueDate;
      if (dueDate == null) {
        continue;
      }
      final dueDay = AppDateUtils.startOfDay(dueDate);
      if (AppDateUtils.isSameDay(dueDay, today)) {
        if (task.isCompleted) {
          doneToday++;
        } else {
          dueToday++;
        }
        continue;
      }
      if (task.isCompleted || !dueDay.isAfter(today)) {
        continue;
      }
      upcomingDue++;
      final start = upcomingStart;
      if (start == null || dueDay.isBefore(start)) {
        upcomingStart = dueDay;
      }
      final end = upcomingEnd;
      if (end == null || dueDay.isAfter(end)) {
        upcomingEnd = dueDay;
      }
    }

    return _DueSummary(
      dueToday: dueToday,
      doneToday: doneToday,
      upcomingDue: upcomingDue,
      upcomingStart: upcomingStart,
      upcomingEnd: upcomingEnd,
    );
  }

  static _WeekSummary _weekSummary(List<LogEntry> logs, DateTime today) {
    final thisWeekStart = AppDateUtils.startOfWeek(today);
    final nextWeekStart = AppDateUtils.addDays(thisWeekStart, 7);
    final lastWeekStart = AppDateUtils.addDays(thisWeekStart, -7);

    var completedThisWeek = 0;
    var completedLastWeek = 0;

    for (final log in logs) {
      final completedAt = log.completedAt;
      if (!completedAt.isBefore(thisWeekStart) &&
          completedAt.isBefore(nextWeekStart)) {
        completedThisWeek++;
      } else if (!completedAt.isBefore(lastWeekStart) &&
          completedAt.isBefore(thisWeekStart)) {
        completedLastWeek++;
      }
    }

    return _WeekSummary(
      completedThisWeek: completedThisWeek,
      completedLastWeek: completedLastWeek,
    );
  }

  static double? _onTimeRate(List<Task> tasks, DateTime today) {
    final windowStart = AppDateUtils.addDays(today, -(onTimeWindowDays - 1));
    final windowEnd = AppDateUtils.addDays(today, 1);

    var onTime = 0;
    var dated = 0;

    for (final task in tasks) {
      final dueDate = task.dueDate;
      final completedAt = task.completedAt;
      if (!task.isCompleted || dueDate == null || completedAt == null) {
        continue;
      }
      if (completedAt.isBefore(windowStart) ||
          !completedAt.isBefore(windowEnd)) {
        continue;
      }
      dated++;
      final dueEnd = AppDateUtils.addDays(AppDateUtils.startOfDay(dueDate), 1);
      if (completedAt.isBefore(dueEnd)) {
        onTime++;
      }
    }

    return dated == 0 ? null : onTime / dated;
  }

  static List<StatsTagCount> _tagCounts(
    List<LogEntry> logs,
    DateTime rangeStart,
    DateTime rangeEnd,
  ) {
    final counts = <int, int>{};
    final labels = <int, String>{};

    for (final log in logs) {
      final tag = log.tag;
      if (tag == null) {
        continue;
      }
      final completedAt = log.completedAt;
      if (completedAt.isBefore(rangeStart) || !completedAt.isBefore(rangeEnd)) {
        continue;
      }
      counts[tag.id] = (counts[tag.id] ?? 0) + 1;
      labels[tag.id] = tag.title;
    }

    final byTag = [
      for (final entry in counts.entries)
        StatsTagCount(
          tagId: entry.key,
          label: labels[entry.key] ?? '',
          count: entry.value,
        ),
    ];

    byTag.sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : a.label.compareTo(b.label);
    });

    return byTag;
  }

  static List<DailyActivity> _buildDailyActivity(
    List<LogEntry> logs,
    DateTime rangeStart,
    int days,
  ) {
    final counts = <DateTime, int>{};
    for (final log in logs) {
      final day = AppDateUtils.startOfDay(log.completedAt);
      counts[day] = (counts[day] ?? 0) + 1;
    }

    return List.generate(days, (index) {
      final date = AppDateUtils.addDays(rangeStart, index);
      return DailyActivity(date: date, completions: counts[date] ?? 0);
    });
  }
}

class _DueSummary {
  const _DueSummary({
    required this.dueToday,
    required this.doneToday,
    required this.upcomingDue,
    required this.upcomingStart,
    required this.upcomingEnd,
  });

  final int dueToday;
  final int doneToday;
  final int upcomingDue;
  final DateTime? upcomingStart;
  final DateTime? upcomingEnd;
}

class _WeekSummary {
  const _WeekSummary({
    required this.completedThisWeek,
    required this.completedLastWeek,
  });

  final int completedThisWeek;
  final int completedLastWeek;
}
