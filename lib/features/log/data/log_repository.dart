import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/log_entry.dart';

class LogRepository {
  const LogRepository(this._db);

  final DatabaseExecutor _db;

  Future<List<LogEntry>> getAll() async {
    final rows = await _db.query(
      AppDatabase.logEntriesTable,
      orderBy: 'completed_at DESC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<List<DateTime>> getSortedActivityDays() async {
    final rows = await _db.rawQuery('''
      SELECT date(completed_at / 1000.0, 'unixepoch', 'localtime') AS activity_day
      FROM ${AppDatabase.logEntriesTable}
      GROUP BY activity_day
      ORDER BY activity_day ASC
    ''');
    return rows
        .map((row) => DateTime.parse(row['activity_day'] as String))
        .toList();
  }

  Future<LogEntry> create({
    required String title,
    required DateTime completedAt,
    int? taskId,
    String? notes,
    int? durationMinutes,
  }) async {
    final id = await _db.insert(AppDatabase.logEntriesTable, {
      'task_id': taskId,
      'title': title,
      'completed_at': completedAt.millisecondsSinceEpoch,
      'duration_minutes': durationMinutes,
      'notes': notes,
    });

    return LogEntry(
      id: id,
      taskId: taskId,
      title: title,
      completedAt: completedAt,
      durationMinutes: durationMinutes,
      notes: notes,
    );
  }

  Future<void> delete(int id) async {
    await _db.delete(
      AppDatabase.logEntriesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int?> findEntryIdForTask(int taskId) async {
    final rows = await _db.query(
      AppDatabase.logEntriesTable,
      columns: ['id'],
      where: 'task_id = ?',
      whereArgs: [taskId],
      orderBy: 'completed_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['id'] as int?;
  }

  LogEntry _fromRow(Map<String, Object?> row) {
    final duration = row['duration_minutes'] as int?;

    return LogEntry(
      id: row['id'] as int,
      taskId: row['task_id'] as int?,
      title: row['title'] as String,
      completedAt: DateTime.fromMillisecondsSinceEpoch(
        row['completed_at'] as int,
      ),
      durationMinutes: duration,
      notes: row['notes'] as String?,
    );
  }
}
