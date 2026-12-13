class DailyActivity {
  const DailyActivity({required this.date, required this.completions});

  final DateTime date;
  final int completions;
}

class StatsTagCount {
  const StatsTagCount({
    required this.tagId,
    required this.label,
    required this.count,
  });

  final int tagId;
  final String label;
  final int count;
}

class StatsAggregate {
  const StatsAggregate({
    required this.totalCompletions,
    required this.completionRate,
    required this.averagePerDay,
    required this.mostProductiveDay,
    required this.dailyActivity,
    this.dueToday = 0,
    this.doneToday = 0,
    this.upcomingDue = 0,
    this.upcomingRangeStart,
    this.upcomingRangeEnd,
    this.completedThisWeek = 0,
    this.completedLastWeek = 0,
    this.onTimeRate,
    this.byTag = const [],
  });

  final int totalCompletions;
  final double completionRate;
  final double averagePerDay;
  final DateTime? mostProductiveDay;
  final List<DailyActivity> dailyActivity;

  final int dueToday;
  final int doneToday;
  final int upcomingDue;
  final DateTime? upcomingRangeStart;
  final DateTime? upcomingRangeEnd;
  final int completedThisWeek;
  final int completedLastWeek;
  final double? onTimeRate;
  final List<StatsTagCount> byTag;

  int get rangeCompletions =>
      dailyActivity.fold<int>(0, (sum, day) => sum + day.completions);

  int get dueTodayTotal => dueToday + doneToday;

  int get weekDelta => completedThisWeek - completedLastWeek;
}
