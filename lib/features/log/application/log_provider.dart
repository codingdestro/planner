import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repository_providers.dart';
import '../domain/log_entry.dart';

final logProvider = AsyncNotifierProvider<LogNotifier, List<LogEntry>>(
  LogNotifier.new,
);

class LogNotifier extends AsyncNotifier<List<LogEntry>> {
  @override
  Future<List<LogEntry>> build() async {
    final repository = await ref.watch(logRepositoryProvider.future);
    return repository.getAll();
  }

  Future<void> createQuickLog({
    required String title,
    String? notes,
    int? tagId,
  }) async {
    final repository = await ref.read(logRepositoryProvider.future);
    await repository.create(
      title: title,
      notes: notes,
      tagId: tagId,
      completedAt: DateTime.now(),
    );
    state = AsyncData(await repository.getAll());
  }

  Future<void> deleteEntry(int id) async {
    final repository = await ref.read(logRepositoryProvider.future);
    await repository.delete(id);
    state = AsyncData(await repository.getAll());
  }
}
