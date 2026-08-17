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
  }) async {
    final now = DateTime.now();
    final id = store.tasks.isEmpty ? 1 : store.tasks.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
    store.tasks = [
      ...store.tasks,
      Task(
        id: id,
        title: title,
        notes: notes,
        dueDate: dueDate,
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
    store.tasks = store.tasks
        .map((task) => task.id == id
            ? Task(
                id: task.id,
                title: task.title,
                notes: task.notes,
                dueDate: task.dueDate,
                isCompleted: true,
                completedAt: completedAt,
                createdAt: task.createdAt,
                updatedAt: completedAt,
              )
            : task)
        .toList();
    store.logs = [
      LogEntry(
        id: store.logs.length + 1,
        taskId: id,
        title: store.tasks.firstWhere((t) => t.id == id).title,
        completedAt: completedAt,
        durationMinutes: null,
        notes: store.tasks.firstWhere((t) => t.id == id).notes.isEmpty
            ? null
            : store.tasks.firstWhere((t) => t.id == id).notes,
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

void main() {
  Widget buildApp(MemoryStore store) {
    return ProviderScope(
      overrides: [
        plannerProvider.overrideWith(() => FakePlannerNotifier(store)),
        logProvider.overrideWith(() => FakeLogNotifier(store)),
        streakProvider.overrideWith(() => FakeStreakNotifier()),
      ],
      child: const PlannerApp(),
    );
  }

  testWidgets('renders Planner screen with empty state', (tester) async {
    await tester.pumpWidget(buildApp(MemoryStore()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('navigating to Log works with real empty state', (tester) async {
    await tester.pumpWidget(buildApp(MemoryStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log'));
    await tester.pumpAndSettle();

    expect(find.text('No activity yet'), findsOneWidget);
  });

  testWidgets('creating a task adds it to the planner', (tester) async {
    await tester.pumpWidget(buildApp(MemoryStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Ship the beta');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Ship the beta'), findsOneWidget);
  });

  testWidgets('completing a task syncs it to the Log screen', (tester) async {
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

    await tester.tap(find.text('Log'));
    await tester.pumpAndSettle();

    expect(find.text('Review project plan'), findsOneWidget);
    expect(find.text('No activity yet'), findsNothing);
  });

  testWidgets('opening new task form works', (tester) async {
    await tester.pumpWidget(buildApp(MemoryStore()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New Task'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });
}
