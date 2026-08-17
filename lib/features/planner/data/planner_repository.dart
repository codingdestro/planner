import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../log/domain/log_entry.dart';
import '../domain/task.dart';
import 'task_repository.dart';

class PlannerRepository {
  const PlannerRepository(this._db);

  final Database _db;

  Future<List<Task>> getAllTasks() => TaskRepository(_db).getAll();

  Future<Task> createTask({
    required String title,
    required String notes,
    DateTime? dueDate,
  }) =>
      TaskRepository(_db).create(title: title, notes: notes, dueDate: dueDate);

  Future<Task?> updateTask({
    required int id,
    required String title,
    required String notes,
    DateTime? dueDate,
  }) =>
      TaskRepository(_db).update(
        id: id,
        title: title,
        notes: notes,
        dueDate: dueDate,
      );

  Future<void> deleteTask(int id) => TaskRepository(_db).delete(id);

  Future<Task?> completeTask({
    required int taskId,
    required DateTime completedAt,
  }) async {
    return _db.transaction((txn) async {
      final taskRepo = TaskRepository(txn);
      final task = await taskRepo.getById(taskId);
      if (task == null || task.isCompleted) {
        return task;
      }

      await txn.insert(AppDatabase.logEntriesTable, {
        'task_id': taskId,
        'title': task.title,
        'completed_at': completedAt.millisecondsSinceEpoch,
        'duration_minutes': null,
        'notes': task.notes.isEmpty ? null : task.notes,
      });

      return taskRepo.complete(id: taskId, completedAt: completedAt);
    });
  }

  Future<Task?> reopenTask({
    required int taskId,
    required DateTime now,
  }) async {
    return _db.transaction((txn) async {
      final taskRepo = TaskRepository(txn);
      final task = await taskRepo.getById(taskId);
      if (task == null || !task.isCompleted) {
        return task;
      }

      final logId = await _findLatestLogId(txn, taskId);
      if (logId != null) {
        await txn.delete(
          AppDatabase.logEntriesTable,
          where: 'id = ?',
          whereArgs: [logId],
        );
      }

      return taskRepo.reopen(id: taskId, now: now);
    });
  }

  Future<List<LogEntry>> getLogEntries() async {
    final rows = await _db.query(
      AppDatabase.logEntriesTable,
      orderBy: 'completed_at DESC',
    );
    return rows
        .map(
          (row) => LogEntry(
            id: row['id'] as int,
            taskId: row['task_id'] as int?,
            title: row['title'] as String,
            completedAt: DateTime.fromMillisecondsSinceEpoch(
              row['completed_at'] as int,
            ),
            durationMinutes: row['duration_minutes'] as int?,
            notes: row['notes'] as String?,
          ),
        )
        .toList();
  }

  Future<int?> _findLatestLogId(DatabaseExecutor txn, int taskId) async {
    final rows = await txn.query(
      AppDatabase.logEntriesTable,
      columns: ['id'],
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'completed_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['id'] as int?;
  }
}
