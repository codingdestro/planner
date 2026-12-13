import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../tags/domain/tag.dart';
import '../domain/log_entry.dart';

class LogRepository {
  const LogRepository(this._db);

  final DatabaseExecutor _db;

  Future<List<LogEntry>> getAll() async {
    final rows = await _db.rawQuery('''
      SELECT l.*, t.id AS tag_row_id, t.title AS tag_title,
             t.color AS tag_color, t.created_at AS tag_created_at
      FROM ${AppDatabase.logEntriesTable} l
      LEFT JOIN ${AppDatabase.tagsTable} t ON t.id = l.tag_id
      ORDER BY l.completed_at DESC
    ''');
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
    int? tagId,
    String? notes,
    int? durationMinutes,
  }) async {
    final id = await _db.insert(AppDatabase.logEntriesTable, {
      'task_id': taskId,
      'tag_id': tagId,
      'title': title,
      'completed_at': completedAt.millisecondsSinceEpoch,
      'duration_minutes': durationMinutes,
      'notes': notes,
    });

    Tag? tag;
    if (tagId != null) {
      final rows = await _db.query(
        AppDatabase.tagsTable,
        where: 'id = ?',
        whereArgs: [tagId],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        final row = rows.first;
        tag = Tag(
          id: row['id'] as int,
          title: row['title'] as String,
          colorValue: row['color'] as int,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row['created_at'] as int,
          ),
        );
      }
    }

    return LogEntry(
      id: id,
      taskId: taskId,
      title: title,
      completedAt: completedAt,
      durationMinutes: durationMinutes,
      notes: notes,
      tag: tag,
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
    final tagId = row['tag_row_id'] as int?;

    return LogEntry(
      id: row['id'] as int,
      taskId: row['task_id'] as int?,
      title: row['title'] as String,
      completedAt: DateTime.fromMillisecondsSinceEpoch(
        row['completed_at'] as int,
      ),
      durationMinutes: row['duration_minutes'] as int?,
      notes: row['notes'] as String?,
      tag: tagId == null
          ? null
          : Tag(
              id: tagId,
              title: row['tag_title'] as String,
              colorValue: row['tag_color'] as int,
              createdAt: DateTime.fromMillisecondsSinceEpoch(
                row['tag_created_at'] as int,
              ),
            ),
    );
  }
}
