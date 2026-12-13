import 'package:flutter_test/flutter_test.dart';

import 'package:planner/features/log/domain/log_entry.dart';
import 'package:planner/features/planner/domain/task.dart';
import 'package:planner/features/stats/domain/stats.dart';
import 'package:planner/features/stats/domain/stats_calculator.dart';
import 'package:planner/features/tags/domain/tag.dart';

final DateTime _now = DateTime(2026, 8, 19, 12);
final DateTime _weekStart = DateTime(2026, 8, 17);

LogEntry _log({required int id, required DateTime at, Tag? tag}) {
  return LogEntry(
    id: id,
    taskId: null,
    title: 'entry $id',
    completedAt: at,
    durationMinutes: null,
    notes: null,
    tag: tag,
  );
}

Task _task({required int id, DateTime? dueDate, DateTime? completedAt}) {
  return Task(
    id: id,
    title: 'task $id',
    notes: '',
    dueDate: dueDate,
    isCompleted: completedAt != null,
    completedAt: completedAt,
    createdAt: DateTime(2026, 8, 1),
    updatedAt: DateTime(2026, 8, 1),
  );
}

Tag _tag(int id, String title) {
  return Tag(
    id: id,
    title: title,
    colorValue: 0xFF0064E0,
    createdAt: DateTime(2026, 8, 1),
  );
}

void main() {
  group('on-time rate', () {
    test('counts completions on or before the end of the due day', () {
      final tasks = [
        _task(
          id: 1,
          dueDate: DateTime(2026, 8, 18),
          completedAt: DateTime(2026, 8, 18, 23, 30),
        ),
        _task(
          id: 2,
          dueDate: DateTime(2026, 8, 18, 9),
          completedAt: DateTime(2026, 8, 19, 0, 5),
        ),
        _task(
          id: 3,
          dueDate: DateTime(2026, 8, 12),
          completedAt: DateTime(2026, 8, 10, 8),
        ),
      ];

      final result = StatsCalculator.calculate(
        logs: const [],
        tasks: tasks,
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.onTimeRate, closeTo(2 / 3, 1e-9));
    });

    test('excludes tasks without a due date from both sides', () {
      final tasks = [
        _task(
          id: 1,
          dueDate: DateTime(2026, 8, 18),
          completedAt: DateTime(2026, 8, 18, 12),
        ),
        _task(id: 2, completedAt: DateTime(2026, 8, 18, 12)),
        _task(id: 3, completedAt: DateTime(2026, 8, 17, 12)),
      ];

      final result = StatsCalculator.calculate(
        logs: const [],
        tasks: tasks,
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.onTimeRate, 1.0);
    });

    test('excludes completions older than the window', () {
      final tasks = [
        _task(
          id: 1,
          dueDate: DateTime(2026, 6, 1),
          completedAt: DateTime(2026, 6, 1, 9),
        ),
        _task(
          id: 2,
          dueDate: DateTime(2026, 8, 18),
          completedAt: DateTime(2026, 8, 19, 9),
        ),
      ];

      final result = StatsCalculator.calculate(
        logs: const [],
        tasks: tasks,
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.onTimeRate, 0.0);
    });
  });

  group('due summary', () {
    test('separates today, upcoming, and overdue work', () {
      final tasks = [
        _task(id: 1, dueDate: DateTime(2026, 8, 19)),
        _task(id: 2, dueDate: DateTime(2026, 8, 19, 17)),
        _task(
          id: 3,
          dueDate: DateTime(2026, 8, 19),
          completedAt: DateTime(2026, 8, 19, 9),
        ),
        _task(id: 4, dueDate: DateTime(2026, 8, 25)),
        _task(id: 5, dueDate: DateTime(2026, 8, 21)),
        _task(id: 6, dueDate: DateTime(2026, 8, 18)),
        _task(
          id: 7,
          dueDate: DateTime(2026, 8, 27),
          completedAt: DateTime(2026, 8, 19, 10),
        ),
      ];

      final result = StatsCalculator.calculate(
        logs: const [],
        tasks: tasks,
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.dueToday, 2);
      expect(result.doneToday, 1);
      expect(result.dueTodayTotal, 3);
      expect(result.upcomingDue, 2);
      expect(result.upcomingRangeStart, DateTime(2026, 8, 21));
      expect(result.upcomingRangeEnd, DateTime(2026, 8, 25));
    });
  });

  group('week summary', () {
    test('counts this Monday to Sunday week and the week before', () {
      final logs = [
        _log(id: 1, at: DateTime(2026, 8, 17, 8)),
        _log(id: 2, at: DateTime(2026, 8, 19, 8)),
        _log(id: 3, at: DateTime(2026, 8, 23, 23)),
        _log(id: 4, at: DateTime(2026, 8, 10, 8)),
        _log(id: 5, at: DateTime(2026, 8, 16, 23)),
        _log(id: 6, at: DateTime(2026, 8, 24, 1)),
      ];

      final result = StatsCalculator.calculate(
        logs: logs,
        tasks: const [],
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.completedThisWeek, 3);
      expect(result.completedLastWeek, 2);
      expect(result.weekDelta, 1);
      expect(result.rangeCompletions, 3);
    });
  });

  group('per-tag counts', () {
    test('counts range completions per tag, largest first', () {
      final work = _tag(1, 'Work');
      final design = _tag(2, 'Design');
      final logs = [
        _log(id: 1, at: DateTime(2026, 8, 17, 9), tag: work),
        _log(id: 2, at: DateTime(2026, 8, 18, 9), tag: work),
        _log(id: 3, at: DateTime(2026, 8, 19, 9), tag: design),
        _log(id: 4, at: DateTime(2026, 8, 19, 10)),
        _log(id: 5, at: DateTime(2026, 8, 3, 9), tag: design),
      ];

      final result = StatsCalculator.calculate(
        logs: logs,
        tasks: const [],
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.byTag.length, 2);
      expect(result.byTag.first.tagId, work.id);
      expect(result.byTag.first.label, 'Work');
      expect(result.byTag.first.count, 2);
      expect(result.byTag.last.tagId, design.id);
      expect(result.byTag.last.count, 1);
    });

    test('empty range has no tag counts', () {
      final result = StatsCalculator.calculate(
        logs: [_log(id: 1, at: DateTime(2026, 8, 3, 9), tag: _tag(1, 'Work'))],
        tasks: const [],
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.byTag, isEmpty);
    });
  });

  group('empty aggregate', () {
    test('reports zeros and a null on-time rate with no data', () {
      final result = StatsCalculator.calculate(
        logs: const [],
        tasks: const [],
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.onTimeRate, isNull);
      expect(result.byTag, isEmpty);
      expect(result.dueToday, 0);
      expect(result.doneToday, 0);
      expect(result.upcomingDue, 0);
      expect(result.upcomingRangeStart, isNull);
      expect(result.upcomingRangeEnd, isNull);
      expect(result.completedThisWeek, 0);
      expect(result.completedLastWeek, 0);
      expect(result.rangeCompletions, 0);
      expect(result.totalCompletions, 0);
      expect(result.completionRate, 0);
      expect(result.mostProductiveDay, isNull);
      expect(result.dailyActivity.length, 7);
      expect(result.dailyActivity.every((day) => day.completions == 0), isTrue);
    });

    test('returns a null on-time rate when every completion is undated', () {
      final result = StatsCalculator.calculate(
        logs: const [],
        tasks: [
          _task(id: 1, completedAt: DateTime(2026, 8, 18, 9)),
          _task(id: 2, completedAt: DateTime(2026, 8, 19, 9)),
        ],
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.onTimeRate, isNull);
    });
  });

  group('existing aggregate fields', () {
    test('keep total, rate, average, best day, and daily series', () {
      final logs = [
        _log(id: 1, at: DateTime(2026, 8, 17, 9)),
        _log(id: 2, at: DateTime(2026, 8, 17, 15)),
        _log(id: 3, at: DateTime(2026, 8, 19, 9)),
      ];
      final tasks = [
        _task(id: 1, dueDate: DateTime(2026, 8, 19)),
        _task(id: 2),
      ];

      final StatsAggregate result = StatsCalculator.calculate(
        logs: logs,
        tasks: tasks,
        rangeStart: _weekStart,
        days: 7,
        now: _now,
      );

      expect(result.totalCompletions, 3);
      expect(result.completionRate, 1.5);
      expect(result.averagePerDay, closeTo(3 / 7, 1e-9));
      expect(result.mostProductiveDay, DateTime(2026, 8, 17));
      expect(result.dailyActivity[0].completions, 2);
      expect(result.dailyActivity[1].completions, 0);
      expect(result.dailyActivity[2].completions, 1);
    });
  });
}
