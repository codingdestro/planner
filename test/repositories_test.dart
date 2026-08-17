import 'package:flutter_test/flutter_test.dart';

import 'package:planner/features/log/data/log_repository.dart';
import 'package:planner/features/planner/data/planner_repository.dart';

import 'helpers/in_memory_database.dart';

void main() {
  test('completing a task inserts a log entry transactionally', () async {
    final db = await openInMemoryDatabase();
    addTearDown(db.close);

    final plannerRepo = PlannerRepository(db);
    final task = await plannerRepo.createTask(
      title: 'Ship beta',
      notes: 'notes',
    );

    final completedAt = DateTime(2026, 8, 17, 10);
    final completed = await plannerRepo.completeTask(
      taskId: task.id,
      completedAt: completedAt,
    );

    expect(completed, isNotNull);
    expect(completed!.isCompleted, isTrue);
    expect(completed.completedAt, completedAt);

    final logs = await plannerRepo.getLogEntries();
    expect(logs.length, 1);
    expect(logs.first.taskId, task.id);
    expect(logs.first.title, 'Ship beta');
    expect(logs.first.notes, 'notes');
  });

  test('completing an already completed task is a no-op', () async {
    final db = await openInMemoryDatabase();
    addTearDown(db.close);

    final plannerRepo = PlannerRepository(db);
    final task = await plannerRepo.createTask(title: 'Ship beta', notes: '');
    await plannerRepo.completeTask(taskId: task.id, completedAt: DateTime(2026, 8, 17, 10));
    final result = await plannerRepo.completeTask(taskId: task.id, completedAt: DateTime(2026, 8, 17, 11));

    final logs = await plannerRepo.getLogEntries();
    expect(logs.length, 1);
    expect(result!.completedAt, DateTime(2026, 8, 17, 10));
  });

  test('reopening a task deletes its log entry', () async {
    final db = await openInMemoryDatabase();
    addTearDown(db.close);

    final plannerRepo = PlannerRepository(db);
    final task = await plannerRepo.createTask(title: 'Ship beta', notes: '');
    await plannerRepo.completeTask(taskId: task.id, completedAt: DateTime(2026, 8, 17, 10));
    final reopened = await plannerRepo.reopenTask(taskId: task.id, now: DateTime(2026, 8, 17, 12));

    expect(reopened!.isCompleted, isFalse);
    expect(reopened.completedAt, isNull);

    final logs = await plannerRepo.getLogEntries();
    expect(logs, isEmpty);
  });

  test('deleting a task keeps its historical log entry', () async {
    final db = await openInMemoryDatabase();
    addTearDown(db.close);

    final plannerRepo = PlannerRepository(db);
    final task = await plannerRepo.createTask(title: 'Ship beta', notes: '');
    await plannerRepo.completeTask(taskId: task.id, completedAt: DateTime(2026, 8, 17, 10));
    await plannerRepo.deleteTask(task.id);

    final logs = await plannerRepo.getLogEntries();
    expect(logs.length, 1);
    expect(logs.first.title, 'Ship beta');
    expect(logs.first.taskId, isNull);
  });

  test('quick log creates an entry with null taskId', () async {
    final db = await openInMemoryDatabase();
    addTearDown(db.close);

    final logRepo = LogRepository(db);
    final entry = await logRepo.create(
      title: 'Ad-hoc activity',
      completedAt: DateTime(2026, 8, 17, 12),
      notes: 'optional',
    );

    expect(entry.taskId, isNull);
    expect(entry.title, 'Ad-hoc activity');

    final all = await logRepo.getAll();
    expect(all.length, 1);
  });
}
