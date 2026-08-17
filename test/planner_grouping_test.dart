import 'package:flutter_test/flutter_test.dart';

import 'package:planner/features/planner/domain/planner_grouping.dart';
import 'package:planner/features/planner/domain/task.dart';

Task _task(
  int id, {
  DateTime? dueDate,
  bool completed = false,
  DateTime? completedAt,
}) {
  return Task(
    id: id,
    title: 't$id',
    notes: '',
    dueDate: dueDate,
    isCompleted: completed,
    completedAt: completedAt,
    createdAt: DateTime(2026, 8, 1, id),
    updatedAt: DateTime(2026, 8, 1),
  );
}

void main() {
  group('PlannerGrouping', () {
    final now = DateTime(2026, 8, 17);

    test('groups overdue, today, upcoming, and completed-today', () {
      final tasks = [
        _task(1, dueDate: DateTime(2026, 8, 16)),
        _task(2, dueDate: DateTime(2026, 8, 17)),
        _task(3, dueDate: DateTime(2026, 8, 18)),
        _task(4, completed: true, completedAt: DateTime(2026, 8, 17)),
      ];

      final sections = PlannerGrouping.group(tasks, now);

      expect(sections.overdue.map((t) => t.id), [1]);
      expect(sections.today.map((t) => t.id), [2]);
      expect(sections.upcoming.map((t) => t.id), [3]);
      expect(sections.completed.map((t) => t.id), [4]);
    });

    test('no-due-date tasks land in today', () {
      final sections = PlannerGrouping.group([_task(1)], now);
      expect(sections.today.map((t) => t.id), [1]);
    });

    test('completed tasks are excluded from overdue/today/upcoming', () {
      final tasks = [
        _task(1, dueDate: DateTime(2026, 8, 16), completed: true, completedAt: DateTime(2026, 8, 16)),
        _task(2, dueDate: DateTime(2026, 8, 17), completed: true, completedAt: DateTime(2026, 8, 16)),
        _task(3, dueDate: DateTime(2026, 8, 18), completed: true, completedAt: DateTime(2026, 8, 16)),
      ];

      final sections = PlannerGrouping.group(tasks, now);
      expect(sections.overdue, isEmpty);
      expect(sections.today, isEmpty);
      expect(sections.upcoming, isEmpty);
    });

    test('completed-yesterday tasks do not show in completed-today', () {
      final tasks = [
        _task(1, completed: true, completedAt: DateTime(2026, 8, 16)),
      ];
      final sections = PlannerGrouping.group(tasks, now);
      expect(sections.completed, isEmpty);
    });

    test('orders overdue by due date ascending', () {
      final tasks = [
        _task(1, dueDate: DateTime(2026, 8, 15)),
        _task(2, dueDate: DateTime(2026, 8, 10)),
      ];
      final sections = PlannerGrouping.group(tasks, now);
      expect(sections.overdue.map((t) => t.id), [2, 1]);
    });

    test('orders today and upcoming by due date then createdAt', () {
      final tasks = [
        _task(1, dueDate: DateTime(2026, 8, 19)),
        _task(2, dueDate: DateTime(2026, 8, 18)),
        _task(3, dueDate: DateTime(2026, 8, 18)),
      ];
      final sections = PlannerGrouping.group(tasks, now);
      expect(sections.upcoming.map((t) => t.id), [2, 3, 1]);
    });
  });
}
