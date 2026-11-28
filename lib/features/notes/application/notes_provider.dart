import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repository_providers.dart';
import '../domain/note.dart';

final notesProvider = AsyncNotifierProvider<NotesNotifier, List<Note>>(
  NotesNotifier.new,
);

class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() async {
    final repository = await ref.watch(noteRepositoryProvider.future);
    return repository.getAll();
  }

  Future<Note> createNote({required String body}) async {
    final repository = await ref.read(noteRepositoryProvider.future);
    final note = await repository.create(body: body);
    state = AsyncData(await repository.getAll());
    return note;
  }

  Future<Note?> updateNote({required int id, required String body}) async {
    final repository = await ref.read(noteRepositoryProvider.future);
    final note = await repository.update(id: id, body: body);
    state = AsyncData(await repository.getAll());
    return note;
  }

  Future<void> deleteNote(int id) async {
    final repository = await ref.read(noteRepositoryProvider.future);
    await repository.delete(id);
    state = AsyncData(await repository.getAll());
  }
}
