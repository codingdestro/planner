import 'package:flutter_test/flutter_test.dart';

import 'package:planner/features/log/domain/log_entry.dart';
import 'package:planner/features/log/domain/streak.dart';

LogEntry _entry(DateTime date, {int id = 1}) {
  return LogEntry(
    id: id,
    taskId: null,
    title: 'x',
    completedAt: date,
    durationMinutes: null,
    notes: null,
  );
}

void main() {
  group('StreakCalculator', () {
    test('returns zero streak for no entries', () {
      final result = StreakCalculator.calculate([], DateTime(2026, 8, 17));
      expect(result.currentStreak, 0);
      expect(result.longestStreak, 0);
      expect(result.lastActiveDate, isNull);
    });

    test('keeps streak alive when last activity is today', () {
      final now = DateTime(2026, 8, 17, 12);
      final entries = [
        _entry(DateTime(2026, 8, 15)),
        _entry(DateTime(2026, 8, 16)),
        _entry(DateTime(2026, 8, 17)),
      ];
      final result = StreakCalculator.calculate(entries, now);
      expect(result.currentStreak, 3);
      expect(result.longestStreak, 3);
    });

    test('keeps streak alive when last activity is yesterday', () {
      final now = DateTime(2026, 8, 17, 8);
      final entries = [
        _entry(DateTime(2026, 8, 14)),
        _entry(DateTime(2026, 8, 15)),
        _entry(DateTime(2026, 8, 16)),
      ];
      final result = StreakCalculator.calculate(entries, now);
      expect(result.currentStreak, 3);
    });

    test('breaks streak after a skipped full day', () {
      final now = DateTime(2026, 8, 17, 8);
      final entries = [
        _entry(DateTime(2026, 8, 13)),
        _entry(DateTime(2026, 8, 14)),
      ];
      final result = StreakCalculator.calculate(entries, now);
      expect(result.currentStreak, 0);
      expect(result.longestStreak, 2);
    });

    test('multiple logs on the same day count as one streak day', () {
      final now = DateTime(2026, 8, 17);
      final entries = [
        _entry(DateTime(2026, 8, 17, 9)),
        _entry(DateTime(2026, 8, 17, 10)),
        _entry(DateTime(2026, 8, 16)),
      ];
      final result = StreakCalculator.calculate(entries, now);
      expect(result.currentStreak, 2);
    });

    test('computes longest streak from historical runs', () {
      final now = DateTime(2026, 8, 17);
      final entries = [
        _entry(DateTime(2026, 8, 1)),
        _entry(DateTime(2026, 8, 2)),
        _entry(DateTime(2026, 8, 3)),
        _entry(DateTime(2026, 8, 10)),
        _entry(DateTime(2026, 8, 11)),
        _entry(DateTime(2026, 8, 16)),
      ];
      final result = StreakCalculator.calculate(entries, now);
      expect(result.longestStreak, 3);
      expect(result.currentStreak, 1);
    });
  });
}
