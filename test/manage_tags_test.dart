import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planner/core/database/app_database.dart';
import 'package:planner/core/database/database_provider.dart';
import 'package:planner/core/theme/app_theme.dart';
import 'package:planner/features/tags/presentation/manage_tags_screen.dart';
import 'package:planner/shared/widgets/tag_chip.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpManageTags(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWith((ref) async => db)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ManageTagsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('creating a tag adds it to the existing tags', (tester) async {
    await pumpManageTags(tester);

    expect(find.text('Manage Tags'), findsOneWidget);
    expect(find.text('No tags yet'), findsOneWidget);
    expect(find.byType(TagChip), findsNothing);

    await tester.enterText(find.byType(TextField), 'Work');
    await tester.tap(find.text('Create Tag'));
    await tester.pumpAndSettle();

    expect(find.byType(TagChip), findsOneWidget);
    expect(
      tester.widget<TagChip>(find.byType(TagChip)).label,
      'Work',
    );
    expect(find.text('No tags yet'), findsNothing);
    expect(find.text('1 tag'), findsOneWidget);
  });

  testWidgets('a duplicate title shows an inline message and adds nothing', (
    tester,
  ) async {
    await pumpManageTags(tester);

    await tester.enterText(find.byType(TextField), 'Work');
    await tester.tap(find.text('Create Tag'));
    await tester.pumpAndSettle();
    expect(find.byType(TagChip), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'work');
    await tester.tap(find.text('Create Tag'));
    await tester.pumpAndSettle();

    expect(find.text('A tag named "work" already exists.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(TagChip), findsOneWidget);
    expect(find.text('1 tag'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Personal');
    await tester.pump();

    expect(find.text('A tag named "work" already exists.'), findsNothing);
  });

  testWidgets('an empty title shows an inline message and adds nothing', (
    tester,
  ) async {
    await pumpManageTags(tester);

    await tester.tap(find.text('Create Tag'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a tag title.'), findsOneWidget);
    expect(find.byType(TagChip), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('removing a tag confirms and detaches it from its items', (
    tester,
  ) async {
    final tagId = await db.insert(AppDatabase.tagsTable, {
      'title': 'Review',
      'color': 0xFF146C2E,
      'created_at': DateTime(2026, 1, 1).millisecondsSinceEpoch,
    });
    final taskId = await db.insert(AppDatabase.tasksTable, {
      'title': 'Check the draft',
      'notes': '',
      'is_completed': 0,
      'created_at': DateTime(2026, 1, 1).millisecondsSinceEpoch,
      'updated_at': DateTime(2026, 1, 1).millisecondsSinceEpoch,
    });
    await db.insert(AppDatabase.taskTagsTable, {
      'task_id': taskId,
      'tag_id': tagId,
    });

    await pumpManageTags(tester);

    expect(find.byType(TagChip), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();

    expect(find.text('Remove "Review"?'), findsOneWidget);
    expect(
      find.textContaining('detaches the tag from 1 item'),
      findsOneWidget,
    );

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(find.byType(TagChip), findsNothing);
    expect(find.text('No tags yet'), findsOneWidget);
    final remaining = await db.query(AppDatabase.tagsTable);
    expect(remaining, isEmpty);
  });

  testWidgets('the layout fits a narrow phone without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpManageTags(tester);

    expect(find.text('Color Palette'), findsOneWidget);

    for (final title in ['Work', 'Personal', 'Reading list']) {
      await tester.enterText(find.byType(TextField), title);
      await tester.tap(find.text('Create Tag'));
      await tester.pumpAndSettle();
    }

    expect(find.byType(TagChip), findsNWidgets(3));
    expect(find.text('3 tags'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
