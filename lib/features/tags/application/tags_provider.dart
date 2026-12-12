import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repository_providers.dart';
import '../../notes/application/notes_provider.dart';
import '../../planner/application/planner_provider.dart';
import '../domain/tag.dart';

final tagsProvider = AsyncNotifierProvider<TagsNotifier, List<Tag>>(
  TagsNotifier.new,
);

class DuplicateTagException implements Exception {
  const DuplicateTagException(this.title);

  final String title;

  @override
  String toString() => 'A tag named "$title" already exists.';
}

class TagInUseException implements Exception {
  const TagInUseException(this.title, this.itemCount);

  final String title;
  final int itemCount;

  @override
  String toString() =>
      '"$title" is attached to $itemCount item${itemCount == 1 ? '' : 's'}.';
}

class TagsNotifier extends AsyncNotifier<List<Tag>> {
  @override
  Future<List<Tag>> build() async {
    final repository = await ref.watch(tagsRepositoryProvider.future);
    return repository.getAll();
  }

  Future<Tag> createTag({
    required String title,
    required int colorValue,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw const DuplicateTagException('');
    }

    final repository = await ref.read(tagsRepositoryProvider.future);
    if (await repository.titleExists(trimmed)) {
      throw DuplicateTagException(trimmed);
    }

    final tag = await repository.create(
      title: trimmed,
      colorValue: colorValue,
    );
    state = AsyncData(await repository.getAll());
    return tag;
  }

  Future<void> deleteTag(int id) async {
    final repository = await ref.read(tagsRepositoryProvider.future);
    await repository.delete(id);
    state = AsyncData(await repository.getAll());
    ref.invalidate(plannerProvider);
    ref.invalidate(notesProvider);
  }

  Future<int> usageCount(int id) async {
    final repository = await ref.read(tagsRepositoryProvider.future);
    return repository.countForTag(id);
  }
}
