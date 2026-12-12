import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/repository_providers.dart';
import '../../log/application/log_provider.dart';
import '../../tags/application/tags_provider.dart';
import '../domain/task.dart';

final plannerProvider =
    AsyncNotifierProvider<PlannerNotifier, List<Task>>(PlannerNotifier.new);

class PlannerNotifier extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() async {
    final repository = await ref.watch(plannerRepositoryProvider.future);
    return repository.getAllTasks();
  }

  Future<void> createTask({
    required String title,
    String notes = '',
    DateTime? dueDate,
    int? dueMinutes,
    List<int> tagIds = const [],
  }) async {
    final repository = await ref.read(plannerRepositoryProvider.future);
    await repository.createTask(
      title: title,
      notes: notes,
      dueDate: dueDate,
      dueMinutes: dueMinutes,
      tagIds: tagIds,
    );
    state = AsyncData(await repository.getAllTasks());
    _invalidateDependents();
  }

  Future<void> updateTask({
    required int id,
    required String title,
    String notes = '',
    DateTime? dueDate,
    int? dueMinutes,
    List<int> tagIds = const [],
  }) async {
    final repository = await ref.read(plannerRepositoryProvider.future);
    await repository.updateTask(
      id: id,
      title: title,
      notes: notes,
      dueDate: dueDate,
      dueMinutes: dueMinutes,
      tagIds: tagIds,
    );
    state = AsyncData(await repository.getAllTasks());
  }

  Future<void> deleteTask(int id) async {
    final repository = await ref.read(plannerRepositoryProvider.future);
    await repository.deleteTask(id);
    state = AsyncData(await repository.getAllTasks());
  }

  Future<void> completeTask({
    required int id,
    required DateTime completedAt,
  }) async {
    final repository = await ref.read(plannerRepositoryProvider.future);
    await repository.completeTask(taskId: id, completedAt: completedAt);
    state = AsyncData(await repository.getAllTasks());
    _invalidateDependents();
  }

  Future<void> reopenTask({
    required int id,
    required DateTime now,
  }) async {
    final repository = await ref.read(plannerRepositoryProvider.future);
    await repository.reopenTask(taskId: id, now: now);
    state = AsyncData(await repository.getAllTasks());
    _invalidateDependents();
  }

  void _invalidateDependents() {
    ref.invalidate(logProvider);
    ref.invalidate(tagsProvider);
  }
}
