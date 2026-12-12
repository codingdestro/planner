import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/tag.dart';

class TagRepository {
  const TagRepository(this._db);

  final DatabaseExecutor _db;

  Future<List<Tag>> getAll() async {
    final rows = await _db.query(
      AppDatabase.tagsTable,
      orderBy: 'title COLLATE NOCASE ASC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<Tag> create({
    required String title,
    required int colorValue,
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final id = await _db.insert(AppDatabase.tagsTable, {
      'title': title,
      'color': colorValue,
      'created_at': timestamp,
    });

    return Tag(
      id: id,
      title: title,
      colorValue: colorValue,
      createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
    );
  }

  Future<bool> titleExists(String title, {int? excludingId}) async {
    final rows = await _db.query(
      AppDatabase.tagsTable,
      columns: ['id'],
      where: excludingId == null ? 'title = ?' : 'title = ? AND id != ?',
      whereArgs: excludingId == null ? [title] : [title, excludingId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> delete(int id) async {
    await _db.delete(AppDatabase.tagsTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<int, List<Tag>>> byOwner({
    required String joinTable,
    required String ownerColumn,
    required Iterable<int> ownerIds,
  }) async {
    if (ownerIds.isEmpty) {
      return const {};
    }
    final placeholders = List.filled(ownerIds.length, '?').join(',');
    final rows = await _db.rawQuery(
      '''
      SELECT j.$ownerColumn AS owner_id, t.id, t.title, t.color, t.created_at
      FROM $joinTable j
      JOIN ${AppDatabase.tagsTable} t ON t.id = j.tag_id
      WHERE j.$ownerColumn IN ($placeholders)
      ORDER BY t.title COLLATE NOCASE ASC
      ''',
      ownerIds.toList(),
    );

    final result = <int, List<Tag>>{};
    for (final row in rows) {
      final ownerId = row['owner_id'] as int;
      (result[ownerId] ??= <Tag>[]).add(_fromRow(row));
    }
    return result;
  }

  Future<List<Tag>> tagsForOwner({
    required String joinTable,
    required String ownerColumn,
    required int ownerId,
  }) async {
    final map = await byOwner(
      joinTable: joinTable,
      ownerColumn: ownerColumn,
      ownerIds: [ownerId],
    );
    return map[ownerId] ?? const [];
  }

  Future<void> setForOwner({
    required String joinTable,
    required String ownerColumn,
    required int ownerId,
    required List<int> tagIds,
  }) async {
    await _db.delete(
      joinTable,
      where: '$ownerColumn = ?',
      whereArgs: [ownerId],
    );
    for (final tagId in tagIds.toSet()) {
      await _db.insert(joinTable, {
        ownerColumn: ownerId,
        'tag_id': tagId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<int> countForTag(int tagId) async {
    final taskCount =
        Sqflite.firstIntValue(
          await _db.rawQuery(
            'SELECT COUNT(*) FROM ${AppDatabase.taskTagsTable} WHERE tag_id = ?',
            [tagId],
          ),
        ) ??
        0;
    final noteCount =
        Sqflite.firstIntValue(
          await _db.rawQuery(
            'SELECT COUNT(*) FROM ${AppDatabase.noteTagsTable} WHERE tag_id = ?',
            [tagId],
          ),
        ) ??
        0;
    return taskCount + noteCount;
  }

  Tag _fromRow(Map<String, Object?> row) => Tag(
    id: row['id'] as int,
    title: row['title'] as String,
    colorValue: row['color'] as int,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
  );
}
