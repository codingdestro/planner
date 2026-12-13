import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../shared/widgets/composer_field.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tag_chip.dart';
import '../../tags/application/tags_provider.dart';
import '../../tags/domain/tag.dart';
import '../application/notes_provider.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late final TextEditingController _bodyController;
  late final TextEditingController _tagController;
  late final FocusNode _bodyFocusNode;
  late final FocusNode _tagFocusNode;

  List<Tag> _selectedTags = const [];
  String? _tagError;
  bool _isAddingTag = false;
  bool _isSaving = false;
  bool _hasBody = false;
  bool _allowPop = false;

  bool get _hasDraft => _hasBody || _selectedTags.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _bodyController = TextEditingController()..addListener(_handleBodyChanged);
    _tagController = TextEditingController();
    _bodyFocusNode = FocusNode();
    _tagFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _bodyController
      ..removeListener(_handleBodyChanged)
      ..dispose();
    _tagController.dispose();
    _bodyFocusNode.dispose();
    _tagFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return PopScope<Object?>(
      canPop: _allowPop || !_hasDraft,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmDiscard();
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
          shape: Border(bottom: BorderSide(color: palette.hairlineSoft)),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.lg,
                    AppDimens.base,
                    AppDimens.lg,
                    AppDimens.base,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTagRow(),
                      const SizedBox(height: AppDimens.base),
                      Expanded(child: _buildMarkdownField()),
                    ],
                  ),
                ),
              ),
              _FormatBar(
                onWrap: _wrapSelection,
                onPrefix: _prefixSelection,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.lg,
                  AppDimens.sm,
                  AppDimens.lg,
                  AppDimens.base,
                ),
                child: PillButton(
                  label: 'Save Note',
                  expand: true,
                  busy: _isSaving,
                  onPressed: _hasBody && !_isSaving ? _save : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTagRow() {
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Tags'),
        if (_selectedTags.isNotEmpty) ...[
          Wrap(
            spacing: AppDimens.xs,
            runSpacing: AppDimens.xs,
            children: [
              for (final tag in _selectedTags)
                TagChip(
                  label: tag.title,
                  color: Color(tag.colorValue),
                  onRemove: () => _removeTag(tag),
                ),
            ],
          ),
          const SizedBox(height: AppDimens.sm),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: ComposerField(
                controller: _tagController,
                focusNode: _tagFocusNode,
                hint: 'New tag name',
                onSubmitted: (_) => _addTag(),
              ),
            ),
            const SizedBox(width: AppDimens.xs),
            PillButton(
              label: 'Add',
              variant: PillButtonVariant.brand,
              busy: _isAddingTag,
              onPressed: _isAddingTag ? null : _addTag,
            ),
          ],
        ),
        if (_tagError != null) ...[
          const SizedBox(height: AppDimens.xs),
          Text(_tagError!, style: AppType.caption(palette.critical)),
        ],
      ],
    );
  }

  Widget _buildMarkdownField() {
    final palette = AppPalette.of(context);
    final radius = BorderRadius.circular(AppDimens.rXl);

    return TextField(
      controller: _bodyController,
      focusNode: _bodyFocusNode,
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
        filled: true,
        fillColor: palette.canvas,
        contentPadding: const EdgeInsets.all(AppDimens.base),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.primary, width: 2),
        ),
      ),
    );
  }

  void _handleBodyChanged() {
    final hasBody = _bodyController.text.trim().isNotEmpty;
    if (hasBody != _hasBody && mounted) {
      setState(() => _hasBody = hasBody);
    }
  }

  void _removeTag(Tag tag) {
    setState(() {
      _selectedTags = [
        for (final item in _selectedTags)
          if (item.id != tag.id) item,
      ];
      _tagError = null;
    });
  }

  Future<void> _addTag() async {
    final title = _tagController.text.trim();
    if (title.isEmpty || _isAddingTag) {
      return;
    }

    final colorValue = AppPalette.of(context).primary.toARGB32();
    setState(() {
      _isAddingTag = true;
      _tagError = null;
    });

    try {
      final tag = await ref
          .read(tagsProvider.notifier)
          .createTag(title: title, colorValue: colorValue);
      if (!mounted) {
        return;
      }
      setState(() {
        _selectedTags = [..._selectedTags, tag];
        _isAddingTag = false;
      });
      _tagController.clear();
      _tagFocusNode.requestFocus();
    } on DuplicateTagException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _tagError = error.toString();
        _isAddingTag = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _tagError = 'Could not create tag: $error';
        _isAddingTag = false;
      });
    }
  }

  void _wrapSelection(String marker) {
    final value = _bodyController.value;
    final text = value.text;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final selected = text.substring(start, end);

    _replace(
      text.replaceRange(start, end, '$marker$selected$marker'),
      start + marker.length + selected.length,
    );
  }

  void _prefixSelection(String prefix) {
    final value = _bodyController.value;
    final text = value.text;
    final selection = value.selection;
    final caret = selection.isValid ? selection.start : text.length;
    final lineStart = caret == 0 ? 0 : text.lastIndexOf('\n', caret - 1) + 1;
    final blockEnd = selection.isValid ? selection.end : caret;
    final block = text.substring(lineStart, blockEnd);
    final prefixed = block.split('\n').map((line) => '$prefix$line').join('\n');

    _replace(
      text.replaceRange(lineStart, blockEnd, prefixed),
      lineStart + prefixed.length,
    );
  }

  void _replace(String text, int caret) {
    _bodyController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret.clamp(0, text.length)),
    );
    _bodyFocusNode.requestFocus();
  }

  Future<void> _save() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty || _isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(notesProvider.notifier).createNote(
        body: body,
        tagIds: [for (final tag in _selectedTags) tag.id],
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _allowPop = true;
        _isSaving = false;
      });
      context.pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save note: $error')),
      );
    }
  }

  Future<void> _confirmDiscard() async {
    final palette = AppPalette.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard this note?'),
        content: const Text('Your changes will be lost if you leave now.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep writing'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: palette.critical),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (discard != true || !mounted) {
      return;
    }

    setState(() => _allowPop = true);
    context.pop();
  }
}

class _FormatBar extends StatelessWidget {
  const _FormatBar({required this.onWrap, required this.onPrefix});

  final ValueChanged<String> onWrap;
  final ValueChanged<String> onPrefix;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
      child: Row(
        children: [
          _FormatButton(
            icon: Icons.format_bold,
            label: 'Bold',
            onTap: () => onWrap('**'),
          ),
          const SizedBox(width: AppDimens.xs),
          _FormatButton(
            icon: Icons.format_italic,
            label: 'Italic',
            onTap: () => onWrap('*'),
          ),
          const SizedBox(width: AppDimens.xs),
          _FormatButton(
            icon: Icons.format_list_bulleted,
            label: 'Bulleted list',
            onTap: () => onPrefix('- '),
          ),
          const SizedBox(width: AppDimens.xs),
          _FormatButton(
            icon: Icons.check_box_outlined,
            label: 'Checklist',
            onTap: () => onPrefix('- [ ] '),
          ),
          const SizedBox(width: AppDimens.xs),
          _FormatButton(
            icon: Icons.code,
            label: 'Code',
            onTap: () => onWrap('`'),
          ),
        ],
      ),
    );
  }
}

class _FormatButton extends StatelessWidget {
  const _FormatButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: palette.surfaceSoft,
          shape: const StadiumBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: SizedBox(
              width: AppDimens.xxxl,
              height: AppDimens.xxl,
              child: Icon(icon, size: 20, color: palette.inkDeep),
            ),
          ),
        ),
      ),
    );
  }
}
