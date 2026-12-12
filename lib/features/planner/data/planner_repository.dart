import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../log/domain/log_entry.dart';
import '../../tags/domain/tag.dart';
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
    int? dueMinutes,
    List<int> tagIds = const [],
  }) => TaskRepository(_db).create(
    title: title,
    notes: notes,
    dueDate: dueDate,
    dueMinutes: dueMinutes,
    tagIds: tagIds,
  );

  Future<Task?> updateTask({
    required int id,
    required String title,
    required String notes,
    DateTime? dueDate,
    int? dueMinutes,
    List<int> tagIds = const [],
  }) => TaskRepository(_db).update(
    id: id,
    title: title,
    notes: notes,
    dueDate: dueDate,
    dueMinutes: dueMinutes,
    tagIds: tagIds,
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
        'tag_id': task.tags.isEmpty ? null : task.tags.first.id,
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
    final rows = await _db.rawQuery('''
      SELECT l.*, t.id AS tag_row_id, t.title AS tag_title,
             t.color AS tag_color, t.created_at AS tag_created_at
      FROM ${AppDatabase.logEntriesTable} l
      LEFT JOIN ${AppDatabase.tagsTable} t ON t.id = l.tag_id
      ORDER BY l.completed_at DESC
    ''');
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
            tag: _tagFromRow(row),
          ),
        )
        .toList();
  }

  Tag? _tagFromRow(Map<String, Object?> row) {
    final id = row['tag_row_id'] as int?;
    if (id == null) {
      return null;
    }
    return Tag(
      id: id,
      title: row['tag_title'] as String,
      colorValue: row['tag_color'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row['tag_created_at'] as int,
      ),
    );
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
