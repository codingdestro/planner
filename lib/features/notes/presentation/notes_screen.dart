import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/theme/markdown_theme.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tag_chip.dart';
import '../application/notes_provider.dart';
import '../domain/note.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final notesAsync = ref.watch(notesProvider);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _NotesHeader(),
            Expanded(
              child: notesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) =>
                    _NotesError(message: error.toString()),
                data: (notes) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.lg,
                    AppDimens.xl,
                    AppDimens.lg,
                    AppDimens.buttonHeight + AppDimens.xl,
                  ),
                  children: [
                    SectionHeader(title: 'All Notes', count: notes.length),
                    if (notes.isEmpty)
                      _EmptyNotes(onCreate: () => context.push('/note/new'))
                    else
                      for (final note in notes)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppDimens.md),
                          child: _NoteCard(note: note),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'notes-add-note',
        tooltip: 'Add note',
        backgroundColor: palette.inkButton,
        foregroundColor: palette.onInkButton,
        elevation: 0,
        shape: const CircleBorder(),
        onPressed: () => context.push('/note/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _NotesHeader extends StatelessWidget {
  const _NotesHeader();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final now = DateTime.now();

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.lg,
        AppDimens.lg,
        AppDimens.lg,
        AppDimens.base,
      ),
      decoration: BoxDecoration(
        color: palette.canvas,
        border: Border(bottom: BorderSide(color: palette.hairlineSoft)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Notes', style: AppType.screenTitle(palette.inkDeep)),
          const SizedBox(height: AppDimens.xxs),
          Text(
            'Today ${DateFormat('MMM d').format(now)}',
            style: AppType.screenSubtitle(palette.steel)
                .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  const _NoteCard({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final firstTag = note.tags.isEmpty ? null : note.tags.first;

    return Material(
      color: palette.canvas,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.rXl),
        side: BorderSide(color: palette.hairlineSoft),
      ),
      child: InkWell(
        onTap: () => context.push('/notes/${note.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: firstTag == null
                          ? const SizedBox.shrink()
                          : TagChip(
                              label: firstTag.title,
                              color: Color(firstTag.colorValue),
                            ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Note options',
                    icon: Icon(Icons.more_vert, color: palette.steel),
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmDelete(context, ref);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: AppType.bodySmall(palette.critical),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.xs),
              Text(
                note.heading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.cardTitle(palette.inkDeep),
              ),
              const SizedBox(height: AppDimens.xs),
              Text(
                '${DateFormat('h:mm a').format(note.updatedAt)} · '
                '${DateFormat('MMM d').format(note.updatedAt)}',
                style: AppType.caption(
                  palette.steel,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final palette = AppPalette.of(context);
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
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: palette.critical),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) {
      return;
    }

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
    final palette = AppPalette.of(context);
    final notesAsync = ref.watch(notesProvider);

    return notesAsync.when(
      loading: () => Scaffold(
        backgroundColor: palette.canvas,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        backgroundColor: palette.canvas,
        appBar: AppBar(),
        body: _NotesError(message: error.toString()),
      ),
      data: (notes) {
        final note = notes
            .where((item) => item.id == widget.noteId)
            .firstOrNull;
        if (note == null) {
          return Scaffold(
            backgroundColor: palette.canvas,
            appBar: AppBar(title: const Text('Note')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimens.screenPadding),
                child: Text(
                  'This note is no longer available.',
                  textAlign: TextAlign.center,
                  style: AppType.body(palette.steel),
                ),
              ),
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
            backgroundColor: palette.canvas,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leadingWidth: AppDimens.minTapTarget + AppDimens.md,
              leading: Center(
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: IconButton.styleFrom(
                    backgroundColor: palette.surfaceSoft,
                    foregroundColor: palette.inkDeep,
                    fixedSize: const Size.square(AppDimens.minTapTarget),
                    shape: const CircleBorder(),
                  ),
                  icon: const Icon(Icons.arrow_back, size: 20),
                ),
              ),
              titleSpacing: AppDimens.md,
              title: const Text('Note'),
              actions: [
                _ModeToggle(
                  mode: _mode,
                  onChanged: (mode) => _changeMode(mode, note),
                ),
                const SizedBox(width: AppDimens.lg),
              ],
              shape: Border(bottom: BorderSide(color: palette.hairlineSoft)),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _mode == _NoteMode.reading
                      ? _buildReadingView(note.body)
                      : _buildWritingView(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.lg,
                    AppDimens.xs,
                    AppDimens.lg,
                    AppDimens.base,
                  ),
                  child: PillButton(
                    label: 'Save Note',
                    expand: true,
                    busy: _isSaving,
                    onPressed:
                        _mode == _NoteMode.writing && _isDirty && !_isSaving
                        ? () => _save(note, returnToReading: false)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReadingView(String body) {
    final palette = AppPalette.of(context);

    if (body.trim().isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.screenPadding),
          child: Text(
            'This note is empty.',
            textAlign: TextAlign.center,
            style: AppType.body(palette.steel),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.lg,
        AppDimens.xl,
        AppDimens.lg,
        AppDimens.xxxl,
      ),
      child: MarkdownBody(
        data: body,
        selectable: true,
        styleSheet: MarkdownTheme.styleSheet(context),
        builders: MarkdownTheme.builders(context),
        onTapLink: (text, href, title) => _openLink(href),
      ),
    );
  }

  Widget _buildWritingView() {
    final palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.lg,
        AppDimens.xl,
        AppDimens.lg,
        AppDimens.base,
      ),
      child: TextField(
        controller: _bodyController,
        autofocus: true,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        expands: true,
        maxLines: null,
        minLines: null,
        textAlignVertical: TextAlignVertical.top,
        style: AppType.body(palette.inkDeep),
        cursorColor: palette.primary,
        decoration: InputDecoration(
          hintText: 'Write in Markdown…',
          hintStyle: AppType.body(palette.steel),
          filled: false,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
        ),
      ),
    );
  }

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

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onChanged});

  final _NoteMode mode;
  final ValueChanged<_NoteMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimens.xxs),
      decoration: BoxDecoration(
        color: palette.surfaceSoft,
        borderRadius: BorderRadius.circular(AppDimens.rFull),
        border: Border.all(color: palette.hairlineSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeOption(
            icon: Icons.edit,
            label: 'Writing mode',
            selected: mode == _NoteMode.writing,
            onTap: () => onChanged(_NoteMode.writing),
          ),
          const SizedBox(width: AppDimens.xxs),
          _ModeOption(
            icon: Icons.visibility,
            label: 'Reading mode',
            selected: mode == _NoteMode.reading,
            onTap: () => onChanged(_NoteMode.reading),
          ),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? palette.inkDeep : palette.surfaceSoft,
          shape: const StadiumBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: SizedBox(
              width: AppDimens.xxxl,
              height: AppDimens.xxxl,
              child: Icon(
                icon,
                size: 20,
                color: selected ? palette.canvas : palette.steel,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppDimens.xxl),
    child: AppEmptyState(
      icon: Icons.description_outlined,
      headline: 'No notes yet',
      message: 'Save ideas, reminders, and anything worth remembering.',
      action: PillButton(
        label: 'Create a note',
        icon: Icons.add,
        onPressed: onCreate,
      ),
    ),
  );
}

class _NotesError extends StatelessWidget {
  const _NotesError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.screenPadding),
        child: Text(
          'Could not load notes: $message',
          textAlign: TextAlign.center,
          style: AppType.bodySmall(palette.steel),
        ),
      ),
    );
  }
}
