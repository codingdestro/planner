import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/task.dart';

class TaskRepository {
  const TaskRepository(this._db);

  final DatabaseExecutor _db;

  Future<List<Task>> getAll() async {
    final rows = await _db.query(
      AppDatabase.tasksTable,
      orderBy: 'created_at ASC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<Task?> getById(int id) async {
    final rows = await _db.query(
      AppDatabase.tasksTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return _fromRow(rows.first);
  }

  Future<Task> create({
    required String title,
    required String notes,
    DateTime? dueDate,
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final id = await _db.insert(AppDatabase.tasksTable, {
      'title': title,
      'notes': notes,
      'due_date': dueDate == null ? null : _dayOnly(dueDate).millisecondsSinceEpoch,
      'is_completed': 0,
      'completed_at': null,
      'created_at': timestamp,
      'updated_at': timestamp,
    });

    return Task(
      id: id,
      title: title,
      notes: notes,
      dueDate: dueDate == null ? null : _dayOnly(dueDate),
      isCompleted: false,
      completedAt: null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
    );
  }

  Future<Task?> update({
    required int id,
    required String title,
    required String notes,
    DateTime? dueDate,
    DateTime? now,
  }) async {
    final existing = await getById(id);
    if (existing == null) {
      return null;
    }

    final timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    await _db.update(
      AppDatabase.tasksTable,
      {
        'title': title,
        'notes': notes,
        'due_date': dueDate == null ? null : _dayOnly(dueDate).millisecondsSinceEpoch,
        'updated_at': timestamp,
      },
      where: 'id = ?',
      whereArgs: [id],
    );

    return Task(
      id: id,
      title: title,
      notes: notes,
      dueDate: dueDate == null ? null : _dayOnly(dueDate),
      isCompleted: existing.isCompleted,
      completedAt: existing.completedAt,
      createdAt: existing.createdAt,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
    );
  }

  Future<Task> complete({
    required int id,
    required DateTime completedAt,
  }) async {
    final timestamp = completedAt.millisecondsSinceEpoch;
    await _db.update(
      AppDatabase.tasksTable,
      {
        'is_completed': 1,
        'completed_at': timestamp,
        'updated_at': timestamp,
      },
      where: 'id = ?',
      whereArgs: [id],
    );

    final task = await getById(id);
    if (task == null) {
      throw StateError('Task $id not found after completing');
    }
    return task;
  }

  Future<Task> reopen({
    required int id,
    required DateTime now,
  }) async {
    final timestamp = now.millisecondsSinceEpoch;
    await _db.update(
      AppDatabase.tasksTable,
      {
        'is_completed': 0,
        'completed_at': null,
        'updated_at': timestamp,
      },
      where: 'id = ?',
      whereArgs: [id],
    );

    final task = await getById(id);
    if (task == null) {
      throw StateError('Task $id not found after reopening');
    }
    return task;
  }

  Future<void> delete(int id) async {
    await _db.delete(
      AppDatabase.tasksTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  DateTime _dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  Task _fromRow(Map<String, Object?> row) {
    final dueMillis = row['due_date'] as int?;
    final completedMillis = row['completed_at'] as int?;

    return Task(
      id: row['id'] as int,
      title: row['title'] as String,
      notes: row['notes'] as String? ?? '',
      dueDate: dueMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(dueMillis),
      isCompleted: (row['is_completed'] as int? ?? 0) == 1,
      completedAt: completedMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(completedMillis),
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    );
  }
}
