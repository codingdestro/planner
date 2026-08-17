import '../../../core/utils/app_date_utils.dart';
import '../../log/domain/log_entry.dart';
import '../../planner/domain/task.dart';
import 'stats.dart';

abstract final class StatsCalculator {
  static StatsAggregate calculate({
    required List<LogEntry> logs,
    required List<Task> tasks,
    required DateTime rangeStart,
    required int days,
  }) {
    final totalCompletions = logs.length;
    final totalTasks = tasks.length;
    final completionRate = totalTasks == 0 ? 0.0 : totalCompletions / totalTasks;

    final daily = _buildDailyActivity(logs, rangeStart, days);

    final rangeCompletions = daily.fold<int>(0, (sum, d) => sum + d.completions);
    final averagePerDay = days == 0 ? 0.0 : rangeCompletions / days;

    DateTime? mostProductiveDay;
    var maxCompletions = 0;
    for (final day in daily) {
      if (day.completions > maxCompletions) {
        maxCompletions = day.completions;
        mostProductiveDay = day.date;
      }
    }

    return StatsAggregate(
      totalCompletions: totalCompletions,
      completionRate: completionRate,
      averagePerDay: averagePerDay,
      mostProductiveDay: maxCompletions == 0 ? null : mostProductiveDay,
      dailyActivity: daily,
    );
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
