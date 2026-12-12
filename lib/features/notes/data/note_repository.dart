import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../tags/data/tag_repository.dart';
import '../../tags/domain/tag.dart';
import '../domain/note.dart';

class NoteRepository {
  const NoteRepository(this._db);

  final DatabaseExecutor _db;

  Future<List<Note>> getAll() async {
    final rows = await _db.query(
      AppDatabase.notesTable,
      orderBy: 'updated_at DESC, id DESC',
    );
    if (rows.isEmpty) {
      return const [];
    }

    final tagsByNote = await TagRepository(_db).byOwner(
      joinTable: AppDatabase.noteTagsTable,
      ownerColumn: 'note_id',
      ownerIds: rows.map((row) => row['id'] as int),
    );

    return rows
        .map((row) => _fromRow(row, tagsByNote[row['id'] as int] ?? const []))
        .toList();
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
    final tags = await TagRepository(_db).tagsForOwner(
      joinTable: AppDatabase.noteTagsTable,
      ownerColumn: 'note_id',
      ownerId: id,
    );
    return _fromRow(rows.first, tags);
  }

  Future<Note> create({
    required String body,
    List<int> tagIds = const [],
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final id = await _db.insert(AppDatabase.notesTable, {
      'body': body,
      'created_at': timestamp,
      'updated_at': timestamp,
    });

    final tagRepo = TagRepository(_db);
    await tagRepo.setForOwner(
      joinTable: AppDatabase.noteTagsTable,
      ownerColumn: 'note_id',
      ownerId: id,
      tagIds: tagIds,
    );

    return Note(
      id: id,
      body: body,
      createdAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(timestamp),
      tags: await tagRepo.tagsForOwner(
        joinTable: AppDatabase.noteTagsTable,
        ownerColumn: 'note_id',
        ownerId: id,
      ),
    );
  }

  Future<Note?> update({
    required int id,
    required String body,
    List<int> tagIds = const [],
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

    final tagRepo = TagRepository(_db);
    await tagRepo.setForOwner(
      joinTable: AppDatabase.noteTagsTable,
      ownerColumn: 'note_id',
      ownerId: id,
      tagIds: tagIds,
    );

    return getById(id);
  }

  Future<void> delete(int id) async {
    await _db.delete(AppDatabase.notesTable, where: 'id = ?', whereArgs: [id]);
  }

  Note _fromRow(Map<String, Object?> row, List<Tag> tags) => Note(
    id: row['id'] as int,
    body: row['body'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    tags: tags,
  );
}
