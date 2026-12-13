import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/log/data/log_repository.dart';
import '../../features/notes/data/note_repository.dart';
import '../../features/planner/data/planner_repository.dart';
import '../../features/planner/data/task_repository.dart';
import '../../features/tags/data/tag_repository.dart';
import 'database_provider.dart';

final taskRepositoryProvider = FutureProvider<TaskRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return TaskRepository(db);
});

final logRepositoryProvider = FutureProvider<LogRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return LogRepository(db);
});

final plannerRepositoryProvider = FutureProvider<PlannerRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return PlannerRepository(db);
});

final noteRepositoryProvider = FutureProvider<NoteRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return NoteRepository(db);
});

final tagsRepositoryProvider = FutureProvider<TagRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return TagRepository(db);
});
