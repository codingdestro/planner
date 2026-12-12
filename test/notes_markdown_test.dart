import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planner/core/theme/app_palette.dart';
import 'package:planner/core/theme/app_theme.dart';
import 'package:planner/features/notes/application/notes_provider.dart';
import 'package:planner/features/notes/domain/note.dart';
import 'package:planner/features/notes/presentation/notes_screen.dart';

void main() {
  const source = '''
# Ideas

- [x] remember this

**bold text** and *italic text*.

- first item
- second item

''';

  testWidgets('reading renders Markdown and writing preserves the source', (
    tester,
  ) async {
    await tester.pumpWidget(_buildNoteApp(source));
    await tester.pumpAndSettle();

    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(_findRenderedText('Ideas'), findsOneWidget);
    expect(_findRenderedText('bold text'), findsOneWidget);
    expect(_findRenderedText('first item'), findsOneWidget);
    expect(_findRenderedText('# Ideas'), findsNothing);

    await tester.tap(find.byTooltip('Writing mode'));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, source);

    const changed = '$source\nNew thought';
    await tester.enterText(find.byType(TextField), changed);
    await tester.tap(find.byTooltip('Reading mode'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);

    await tester.tap(find.text('Keep writing'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      changed,
    );

    await tester.tap(find.byTooltip('Reading mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(_findRenderedText('Ideas'), findsOneWidget);
    expect(_findRenderedText('New thought'), findsNothing);
  });

  testWidgets('malformed Markdown still renders without an exception', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildNoteApp('## Heading\n\n**unclosed emphasis\n- [ ] open task'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Markdown text styling follows the dark theme', (tester) async {
    await tester.pumpWidget(_buildNoteApp(source, dark: true));
    await tester.pumpAndSettle();

    final markdown = tester.widget<MarkdownBody>(find.byType(MarkdownBody));
    expect(markdown.styleSheet!.p!.color, AppPalette.dark.ink);
    expect(markdown.builders.containsKey('pre'), isTrue);
    expect(markdown.builders.containsKey('code'), isTrue);
  });

  testWidgets('fenced code and tables render without exceptions', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildNoteApp('''
```dart
int value = 1;
```

| Range | Count |
| --- | --- |
| Week | 3 |
'''),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short notes stay left aligned', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_buildNoteApp('# Short\n\nHi.'));
    await tester.pumpAndSettle();

    final heading = tester.getTopLeft(find.byType(SelectableText).first);
    expect(heading.dx, lessThan(60));
  });

  testWidgets('unsupported link schemes are ignored safely', (tester) async {
    await tester.pumpWidget(
      _buildNoteApp('[unsafe link](javascript:alert(1))'),
    );
    await tester.pumpAndSettle();

    await tester.tap(_findRenderedText('unsafe link'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsNothing);
  });
}

Widget _buildNoteApp(String body, {bool dark = false}) {
  final now = DateTime(2026, 1, 1);
  final note = Note(id: 1, body: body, createdAt: now, updatedAt: now);

  return ProviderScope(
    overrides: [notesProvider.overrideWith(() => _SeededNotesNotifier(note))],
    child: MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      home: NoteDetailScreen(noteId: 1),
    ),
  );
}

Finder _findRenderedText(String text) => find.byWidgetPredicate(
  (widget) =>
      widget is SelectableText &&
      (widget.textSpan?.toPlainText().contains(text) ?? false),
);

class _SeededNotesNotifier extends NotesNotifier {
  _SeededNotesNotifier(this.note);

  final Note note;

  @override
  Future<List<Note>> build() async => [note];
}
