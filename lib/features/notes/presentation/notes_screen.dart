import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_dimens.dart';
import '../application/notes_provider.dart';
import '../domain/note.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: notesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _NotesError(message: error.toString()),
        data: (notes) => notes.isEmpty
            ? _EmptyNotes(onCreate: () => context.push('/note/new'))
            : _NotesList(notes: notes),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'notes-add-button',
        onPressed: () => context.push('/note/new'),
        tooltip: 'Add note',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _NotesList extends ConsumerWidget {
  const _NotesList({required this.notes});

  final List<Note> notes;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView.separated(
    padding: const EdgeInsets.all(AppDimens.screenPadding),
    itemCount: notes.length,
    separatorBuilder: (context, index) =>
        const SizedBox(height: AppDimens.listItemGap),
    itemBuilder: (context, index) {
      final note = notes[index];
      return Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimens.cardPadding,
            vertical: AppDimens.sm,
          ),
          title: Text(
            _noteHeading(note.body),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (note.body.trim().isNotEmpty) ...[
                const SizedBox(height: AppDimens.xs),
                Text(
                  note.body.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: AppDimens.sm),
              Text(
                'Updated ${DateFormat.yMMMd().format(note.updatedAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          isThreeLine: note.body.trim().isNotEmpty,
          trailing: IconButton(
            tooltip: 'Delete note',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref, note),
          ),
          onTap: () => context.push('/notes/${note.id}'),
        ),
      );
    },
  );

  String _noteHeading(String body) {
    for (final line in body.split('\n')) {
      final heading = line.trim().replaceFirst(RegExp(r'^#{1,6}\s*'), '');
      if (heading.isNotEmpty) {
        return heading;
      }
    }
    return 'Untitled note';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Note note,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This note will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      try {
        await ref.read(notesProvider.notifier).deleteNote(note.id);
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not delete note: $error')),
          );
        }
      }
    }
  }
}

enum _NoteMode { reading, writing }

enum _UnsavedChoice { save, discard, keepWriting }

class NoteDetailScreen extends ConsumerStatefulWidget {
  const NoteDetailScreen({super.key, required this.noteId});

  final int noteId;

  @override
  ConsumerState<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends ConsumerState<NoteDetailScreen> {
  late final TextEditingController _bodyController;
  _NoteMode _mode = _NoteMode.reading;
  String? _savedBody;
  bool _isDirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _bodyController = TextEditingController()..addListener(_handleBodyChanged);
  }

  @override
  void dispose() {
    _bodyController
      ..removeListener(_handleBodyChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesProvider);

    return notesAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: _NotesError(message: error.toString()),
      ),
      data: (notes) {
        final note = notes
            .where((item) => item.id == widget.noteId)
            .firstOrNull;
        if (note == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: Text('This note is no longer available.'),
            ),
          );
        }

        _updateSavedBody(note.body);

        return PopScope<Object?>(
          canPop: !_isDirty,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && _isDirty) {
              _confirmExit(note);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Note'),
              actions: [
                if (_mode == _NoteMode.writing)
                  TextButton(
                    onPressed: _isSaving || !_isDirty
                        ? null
                        : () => _save(note, returnToReading: false),
                    child: _isSaving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: AppDimens.sm),
                  child: SegmentedButton<_NoteMode>(
                    segments: const [
                      ButtonSegment(
                        value: _NoteMode.reading,
                        label: Text('Read'),
                        icon: Icon(Icons.menu_book_outlined),
                      ),
                      ButtonSegment(
                        value: _NoteMode.writing,
                        label: Text('Write'),
                        icon: Icon(Icons.edit_outlined),
                      ),
                    ],
                    selected: {_mode},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) =>
                        _changeMode(selection.first, note),
                  ),
                ),
              ],
            ),
            body: _mode == _NoteMode.reading
                ? _buildReadingView(note.body)
                : _buildWritingView(),
          ),
        );
      },
    );
  }

  Widget _buildReadingView(String body) {
    if (body.trim().isEmpty) {
      return const Center(child: Text('This note is empty.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      child: MarkdownBody(
        data: body,
        selectable: true,
        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)),
        onTapLink: (text, href, title) => _openLink(href),
      ),
    );
  }

  Widget _buildWritingView() => Padding(
    padding: const EdgeInsets.all(AppDimens.screenPadding),
    child: TextField(
      controller: _bodyController,
      autofocus: true,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      expands: true,
      maxLines: null,
      textAlignVertical: TextAlignVertical.top,
      decoration: const InputDecoration(
        hintText: 'Write an idea, reminder, or anything you want to remember…',
        border: InputBorder.none,
      ),
    ),
  );

  void _updateSavedBody(String body) {
    if (_savedBody == null) {
      _savedBody = body;
      _bodyController.value = TextEditingValue(
        text: body,
        selection: TextSelection.collapsed(offset: body.length),
      );
      return;
    }

    if (!_isDirty && _savedBody != body) {
      _savedBody = body;
      _bodyController.value = TextEditingValue(
        text: body,
        selection: TextSelection.collapsed(offset: body.length),
      );
    }
  }

  void _handleBodyChanged() {
    final savedBody = _savedBody;
    if (savedBody == null) {
      return;
    }
    final isDirty = _bodyController.text != savedBody;
    if (isDirty != _isDirty && mounted) {
      setState(() => _isDirty = isDirty);
    }
  }

  Future<void> _changeMode(_NoteMode nextMode, Note note) async {
    if (nextMode == _mode) {
      return;
    }

    if (_mode == _NoteMode.reading) {
      _savedBody = note.body;
      _bodyController.value = TextEditingValue(
        text: note.body,
        selection: TextSelection.collapsed(offset: note.body.length),
      );
      setState(() {
        _isDirty = false;
        _mode = _NoteMode.writing;
      });
      return;
    }

    if (!_isDirty) {
      setState(() => _mode = _NoteMode.reading);
      return;
    }

    final choice = await _showUnsavedDialog(
      title: 'Unsaved changes',
      message: 'Save your changes before returning to reading mode?',
      saveLabel: 'Save and read',
    );
    switch (choice) {
      case _UnsavedChoice.save:
        await _save(note, returnToReading: true);
      case _UnsavedChoice.discard:
        _discardChanges(note);
      case _UnsavedChoice.keepWriting:
      case null:
        return;
    }
  }

  Future<void> _save(Note note, {required bool returnToReading}) async {
    final body = _bodyController.text;
    if (body.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('A note cannot be empty.')));
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref
          .read(notesProvider.notifier)
          .updateNote(id: note.id, body: body);
      if (!mounted) {
        return;
      }

      setState(() {
        _savedBody = body;
        _isDirty = false;
        if (returnToReading) {
          _mode = _NoteMode.reading;
        }
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not save note: $error')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _discardChanges(Note note) {
    _bodyController.value = TextEditingValue(
      text: note.body,
      selection: TextSelection.collapsed(offset: note.body.length),
    );
    setState(() {
      _savedBody = note.body;
      _isDirty = false;
      _mode = _NoteMode.reading;
    });
  }

  Future<void> _confirmExit(Note note) async {
    final choice = await _showUnsavedDialog(
      title: 'Leave without saving?',
      message: 'Your changes will be lost if you leave this note.',
      saveLabel: 'Save and leave',
    );
    switch (choice) {
      case _UnsavedChoice.save:
        await _save(note, returnToReading: false);
        if (mounted && !_isDirty) {
          context.pop();
        }
      case _UnsavedChoice.discard:
        if (mounted) {
          context.pop();
        }
      case _UnsavedChoice.keepWriting:
      case null:
        return;
    }
  }

  Future<_UnsavedChoice?> _showUnsavedDialog({
    required String title,
    required String message,
    required String saveLabel,
  }) => showDialog<_UnsavedChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(_UnsavedChoice.keepWriting),
          child: const Text('Keep writing'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_UnsavedChoice.discard),
          child: const Text('Discard'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_UnsavedChoice.save),
          child: Text(saveLabel),
        ),
      ],
    ),
  );

  Future<void> _openLink(String? href) async {
    if (href == null) {
      return;
    }
    final uri = Uri.tryParse(href);
    if (uri == null || !{'http', 'https', 'mailto'}.contains(uri.scheme)) {
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open this link.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open this link: $error')),
        );
      }
    }
  }
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppDimens.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sticky_note_2_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppDimens.md),
          Text('No notes yet', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppDimens.sm),
          Text(
            'Save ideas, reminders, and anything you want to remember.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppDimens.md),
          FilledButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Create a note'),
          ),
        ],
      ),
    ),
  );
}

class _NotesError extends StatelessWidget {
  const _NotesError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      child: Text(
        'Could not load notes: $message',
        textAlign: TextAlign.center,
      ),
    ),
  );
}
