class DailyActivity {
  const DailyActivity({
    required this.date,
    required this.completions,
  });

  final DateTime date;
  final int completions;
}

class StatsAggregate {
  const StatsAggregate({
    required this.totalCompletions,
    required this.completionRate,
    required this.averagePerDay,
    required this.mostProductiveDay,
    required this.dailyActivity,
  });

  final int totalCompletions;
  final double completionRate;
  final double averagePerDay;
  final DateTime? mostProductiveDay;
  final List<DailyActivity> dailyActivity;
}
