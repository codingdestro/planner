import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/note.dart';

class NoteRepository {
  const NoteRepository(this._db);

  final DatabaseExecutor _db;

  Future<List<Note>> getAll() async {
    final rows = await _db.query(
      AppDatabase.notesTable,
      orderBy: 'updated_at DESC, id DESC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<Note?> getById(int id) async {
    final rows = await _db.query(
      AppDatabase.notesTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return _fromRow(rows.first);
  }

  Future<Note> create({required String body, DateTime? now}) async {
    final timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final id = await _db.insert(AppDatabase.notesTable, {
      'body': body,
      'created_at': timestamp,
      'updated_at': timestamp,
    });

    return Note(
      id: id,
      body: body,
      createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
    );
  }

  Future<Note?> update({
    required int id,
    required String body,
    DateTime? now,
  }) async {
    final existing = await getById(id);
    if (existing == null) {
      return null;
    }

    final timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    await _db.update(
      AppDatabase.notesTable,
      {'body': body, 'updated_at': timestamp},
      where: 'id = ?',
      whereArgs: [id],
    );

    return Note(
      id: id,
      body: body,
      createdAt: existing.createdAt,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
    );
  }

  Future<void> delete(int id) async {
    await _db.delete(AppDatabase.notesTable, where: 'id = ?', whereArgs: [id]);
  }

  Note _fromRow(Map<String, Object?> row) => Note(
    id: row['id'] as int,
    body: row['body'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
  );
}
