import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:planner/app.dart';
import 'package:planner/features/log/application/log_provider.dart';
import 'package:planner/features/log/application/streak_provider.dart';
import 'package:planner/features/log/domain/log_entry.dart';
import 'package:planner/features/log/domain/streak.dart';
import 'package:planner/features/planner/application/planner_provider.dart';
import 'package:planner/features/planner/domain/task.dart';
import 'package:planner/features/tags/application/tags_provider.dart';
import 'package:planner/features/tags/domain/tag.dart';

class MemoryStore {
  List<Task> tasks = [];
  List<LogEntry> logs = [];
}

class FakePlannerNotifier extends PlannerNotifier {
  FakePlannerNotifier(this.store);

  final MemoryStore store;

  @override
  Future<List<Task>> build() async => store.tasks;

  @override
  Future<void> createTask({
    required String title,
    String notes = '',
    DateTime? dueDate,
    int? dueMinutes,
    List<int> tagIds = const [],
  }) async {
    final now = DateTime.now();
    final id = store.tasks.isEmpty
        ? 1
        : store.tasks.map((task) => task.id).reduce((a, b) => a > b ? a : b) + 1;
    store.tasks = [
      ...store.tasks,
      Task(
        id: id,
        title: title,
        notes: notes,
        dueDate: dueDate,
        dueMinutes: dueMinutes,
        isCompleted: false,
        completedAt: null,
        createdAt: now,
        updatedAt: now,
      ),
    ];
    state = AsyncData(store.tasks);
  }

  @override
  Future<void> completeTask({
    required int id,
    required DateTime completedAt,
  }) async {
    final source = store.tasks.firstWhere((task) => task.id == id);
    store.tasks = store.tasks
        .map(
          (task) => task.id == id
              ? Task(
                  id: task.id,
                  title: task.title,
                  notes: task.notes,
                  dueDate: task.dueDate,
                  dueMinutes: task.dueMinutes,
                  isCompleted: true,
                  completedAt: completedAt,
                  createdAt: task.createdAt,
                  updatedAt: completedAt,
                  tags: task.tags,
                )
              : task,
        )
        .toList();
    store.logs = [
      LogEntry(
        id: store.logs.length + 1,
        taskId: id,
        title: source.title,
        completedAt: completedAt,
        durationMinutes: null,
        notes: source.notes.isEmpty ? null : source.notes,
      ),
      ...store.logs,
    ];
    state = AsyncData(store.tasks);
  }
}

class FakeLogNotifier extends LogNotifier {
  FakeLogNotifier(this.store);

  final MemoryStore store;

  @override
  Future<List<LogEntry>> build() async => store.logs;

  @override
  Future<void> deleteEntry(int id) async {
    store.logs = store.logs.where((entry) => entry.id != id).toList();
    state = AsyncData(store.logs);
  }
}

class FakeStreakNotifier extends StreakNotifier {
  @override
  Future<Streak> build() async => const Streak(
    currentStreak: 0,
    longestStreak: 0,
    lastActiveDate: null,
  );
}

class FakeTagsNotifier extends TagsNotifier {
  @override
  Future<List<Tag>> build() async => const [];
}

void main() {
  Widget buildApp(MemoryStore store) {
    return ProviderScope(
      overrides: [
        plannerProvider.overrideWith(() => FakePlannerNotifier(store)),
        logProvider.overrideWith(() => FakeLogNotifier(store)),
        streakProvider.overrideWith(FakeStreakNotifier.new),
        tagsProvider.overrideWith(FakeTagsNotifier.new),
      ],
      child: const PlannerApp(),
    );
  }

  testWidgets('renders the four destinations and the empty state', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(MemoryStore()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Tasks'), findsWidgets);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Logs'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
    expect(find.text('Task title'), findsNothing);
    expect(find.text('Add Task'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('creating a task from the form adds it to the list', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(MemoryStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('New task').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Ship the beta');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Task'));
    await tester.pumpAndSettle();

    expect(find.text('Ship the beta'), findsOneWidget);
    expect(find.text('No tasks yet'), findsNothing);
  });

  testWidgets('completing a task records it in Logs', (tester) async {
    final store = MemoryStore();
    final now = DateTime.now();
    store.tasks = [
      Task(
        id: 1,
        title: 'Review project plan',
        notes: 'Check milestones',
        dueDate: null,
        isCompleted: false,
        completedAt: null,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    await tester.pumpWidget(buildApp(store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mark as complete').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Logs'));
    await tester.pumpAndSettle();

    expect(find.text('Review project plan'), findsOneWidget);
  });
}
