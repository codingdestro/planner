import 'package:flutter_test/flutter_test.dart';

import 'package:planner/features/log/domain/log_entry.dart';
import 'package:planner/features/planner/domain/task.dart';
import 'package:planner/features/stats/domain/stats_calculator.dart';

LogEntry _log(DateTime date, {int id = 1}) {
  return LogEntry(
    id: id,
    taskId: null,
    title: 'x',
    completedAt: date,
    durationMinutes: null,
    notes: null,
  );
}

Task _task(int id, {bool completed = false}) {
  return Task(
    id: id,
    title: 't$id',
    notes: '',
    dueDate: null,
    isCompleted: completed,
    completedAt: completed ? DateTime(2026, 8, 17) : null,
    createdAt: DateTime(2026, 8, 1),
    updatedAt: DateTime(2026, 8, 1),
  );
}

void main() {
  group('StatsCalculator', () {
    test('computes all-time total and completion rate', () {
      final logs = [_log(DateTime(2026, 8, 17))];
      final tasks = [
        _task(1, completed: true),
        _task(2),
        _task(3),
      ];

      final result = StatsCalculator.calculate(
        logs: logs,
        tasks: tasks,
        rangeStart: DateTime(2026, 8, 10),
        days: 7,
      );

      expect(result.totalCompletions, 1);
      expect(result.completionRate, 1 / 3);
    });

    test('zero completion rate when there are no tasks', () {
      final result = StatsCalculator.calculate(
        logs: [],
        tasks: [],
        rangeStart: DateTime(2026, 8, 10),
        days: 7,
      );
      expect(result.completionRate, 0);
    });

    test('average per day is range-scoped', () {
      final logs = [
        _log(DateTime(2026, 8, 10)),
        _log(DateTime(2026, 8, 12)),
      ];

      final result = StatsCalculator.calculate(
        logs: logs,
        tasks: [],
        rangeStart: DateTime(2026, 8, 10),
        days: 7,
      );

      expect(result.averagePerDay, 2 / 7);
    });

    test('builds daily activity series with zero-filled days', () {
      final logs = [
        _log(DateTime(2026, 8, 10)),
        _log(DateTime(2026, 8, 10, 15)),
        _log(DateTime(2026, 8, 12)),
      ];

      final result = StatsCalculator.calculate(
        logs: logs,
        tasks: [],
        rangeStart: DateTime(2026, 8, 10),
        days: 4,
      );

      expect(result.dailyActivity.length, 4);
      expect(result.dailyActivity[0].completions, 2);
      expect(result.dailyActivity[1].completions, 0);
      expect(result.dailyActivity[2].completions, 1);
      expect(result.dailyActivity[3].completions, 0);
    });

    test('most productive day is null when there is no activity', () {
      final result = StatsCalculator.calculate(
        logs: [],
        tasks: [],
        rangeStart: DateTime(2026, 8, 10),
        days: 7,
      );
      expect(result.mostProductiveDay, isNull);
    });
  });
}
