import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planner/app.dart';
import 'package:planner/features/log/application/log_provider.dart';
import 'package:planner/features/log/application/streak_provider.dart';
import 'package:planner/features/log/domain/log_entry.dart';
import 'package:planner/features/log/domain/streak.dart';
import 'package:planner/features/notes/application/notes_provider.dart';
import 'package:planner/features/notes/domain/note.dart';
import 'package:planner/features/notes/presentation/note_editor_screen.dart';
import 'package:planner/features/planner/application/planner_provider.dart';
import 'package:planner/features/planner/domain/task.dart';

Widget _buildApp() => PlannerApp(
  overrides: [
    plannerProvider.overrideWith(_EmptyPlannerNotifier.new),
    logProvider.overrideWith(_EmptyLogNotifier.new),
    streakProvider.overrideWith(_EmptyStreakNotifier.new),
    notesProvider.overrideWith(_EmptyNotesNotifier.new),
  ],
);

class _EmptyPlannerNotifier extends PlannerNotifier {
  @override
  Future<List<Task>> build() async => [];
}

class _EmptyLogNotifier extends LogNotifier {
  @override
  Future<List<LogEntry>> build() async => [];
}

class _EmptyStreakNotifier extends StreakNotifier {
  @override
  Future<Streak> build() async =>
      const Streak(currentStreak: 0, longestStreak: 0, lastActiveDate: null);
}

class _EmptyNotesNotifier extends NotesNotifier {
  @override
  Future<List<Note>> build() async => [];
}

void main() {
  testWidgets('note editor builds without a TextField assertion', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: NoteEditorScreen())),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('switching to Notes does not collide with Planner FAB hero', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('opening the new note route builds without an exception', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add note'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('the notes list has no inline composer', (tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();

    expect(find.text('Note heading'), findsNothing);
    expect(find.text('Save Note'), findsNothing);
    expect(find.byTooltip('Add note'), findsOneWidget);
  });
}
