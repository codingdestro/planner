import 'package:flutter_test/flutter_test.dart';

import 'package:planner/core/utils/app_date_utils.dart';

void main() {
  group('AppDateUtils', () {
    test('startOfDay drops time components', () {
      final result = AppDateUtils.startOfDay(DateTime(2026, 8, 17, 15, 30, 45));
      expect(result, DateTime(2026, 8, 17));
    });

    test('addDays uses calendar arithmetic across month boundaries', () {
      expect(AppDateUtils.addDays(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 1));
      expect(AppDateUtils.addDays(DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
    });

    test('daysBetween is DST-safe and ignores time', () {
      final from = DateTime(2026, 8, 17, 23, 59);
      final to = DateTime(2026, 8, 18, 0, 1);
      expect(AppDateUtils.daysBetween(from, to), 1);
    });

    test('isSameDay compares calendar days only', () {
      expect(
        AppDateUtils.isSameDay(DateTime(2026, 8, 17, 1), DateTime(2026, 8, 17, 23)),
        isTrue,
      );
      expect(
        AppDateUtils.isSameDay(DateTime(2026, 8, 17), DateTime(2026, 8, 18)),
        isFalse,
      );
    });

    test('startOfWeek anchors on Monday', () {
      final monday = DateTime(2026, 8, 17);
      expect(AppDateUtils.startOfWeek(DateTime(2026, 8, 19)), monday);
      expect(AppDateUtils.startOfWeek(monday), monday);
    });

    test('startOfMonth and daysInMonth', () {
      expect(AppDateUtils.startOfMonth(DateTime(2026, 8, 17)), DateTime(2026, 8, 1));
      expect(AppDateUtils.daysInMonth(DateTime(2026, 8, 1)), 31);
      expect(AppDateUtils.daysInMonth(DateTime(2026, 2, 1)), 28);
    });
  });
}
