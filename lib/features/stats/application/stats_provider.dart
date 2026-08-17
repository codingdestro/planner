import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../log/application/log_provider.dart';
import '../../planner/application/planner_provider.dart';
import '../domain/stats.dart';
import '../domain/stats_calculator.dart';
import '../domain/stats_range.dart';

final statsProvider = AsyncNotifierProvider.family<StatsNotifier, StatsAggregate, StatsRange>(
  StatsNotifier.new,
);

class StatsNotifier extends AsyncNotifier<StatsAggregate> {
  StatsNotifier(this._range);

  final StatsRange _range;

  @override
  Future<StatsAggregate> build() async {
    final logs = await ref.watch(logProvider.future);
    final tasks = await ref.watch(plannerProvider.future);

    final now = DateTime.now();
    final start = _range == StatsRange.week
        ? _startOfWeek(now)
        : _startOfMonth(now);
    final days = _range == StatsRange.week ? 7 : _daysInMonth(start);

    return StatsCalculator.calculate(
      logs: logs,
      tasks: tasks,
      rangeStart: start,
      days: days,
    );
  }

  DateTime _startOfWeek(DateTime now) {
    final day = DateTime(now.year, now.month, now.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  DateTime _startOfMonth(DateTime now) {
    return DateTime(now.year, now.month, 1);
  }

  int _daysInMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0).day;
  }
}
