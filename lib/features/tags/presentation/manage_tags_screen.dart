import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/composer_field.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tag_chip.dart';
import '../application/tags_provider.dart';
import '../domain/tag.dart';

const _swatchNames = <String>[
  'Cobalt blue',
  'Purple',
  'Green',
  'Amber',
  'Red',
  'Steel',
];

class ManageTagsScreen extends ConsumerStatefulWidget {
  const ManageTagsScreen({super.key});

  @override
  ConsumerState<ManageTagsScreen> createState() => _ManageTagsScreenState();
}

class _ManageTagsScreenState extends ConsumerState<ManageTagsScreen> {
  final TextEditingController _titleController = TextEditingController();
  final FocusNode _titleFocus = FocusNode();

  Color _selectedColor = AppColors.tagSwatches.first;
  String? _createError;
  String? _removeError;
  bool _isCreating = false;

  @override
  void dispose() {
    _titleController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tagsAsync = ref.watch(tagsProvider);
    final tags = tagsAsync.value ?? const <Tag>[];

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            AppDimens.screenPadding,
            AppDimens.screenPadding,
            AppDimens.screenPadding + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(onClose: () => Navigator.of(context).maybePop()),
              const SizedBox(height: AppDimens.lg),
              const FieldLabel('Tag Title'),
              ComposerField(
                controller: _titleController,
                focusNode: _titleFocus,
                hint: 'e.g. Research',
                textCapitalization: TextCapitalization.words,
                onChanged: _clearCreateError,
                onSubmitted: (_) => _createTag(),
              ),
              if (_createError != null) ...[
                const SizedBox(height: AppDimens.xs),
                Text(
                  _createError!,
                  style: AppType.caption(palette.critical),
                ),
              ],
              const FieldLabel('Color Palette'),
              _ColorPalette(
                selected: _selectedColor,
                onSelected: (color) => setState(() => _selectedColor = color),
              ),
              const SizedBox(height: AppDimens.base),
              PillButton(
                label: 'Create Tag',
                icon: Icons.add,
                expand: true,
                busy: _isCreating,
                onPressed: _isCreating ? null : _createTag,
              ),
              const SizedBox(height: AppDimens.xl),
              Divider(height: 1, color: palette.hairlineSoft),
              SectionHeader(
                title: 'Existing Tags',
                trailing: Text(
                  _tagCountLabel(tags.length),
                  style: AppType.caption(palette.steel),
                ),
              ),
              if (_removeError != null) ...[
                Text(
                  _removeError!,
                  style: AppType.caption(palette.critical),
                ),
                const SizedBox(height: AppDimens.xs),
              ],
              _buildTagList(palette, tagsAsync, tags),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTagList(
    AppPalette palette,
    AsyncValue<List<Tag>> tagsAsync,
    List<Tag> tags,
  ) {
    if (tagsAsync.isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.lg),
        child: Center(
          child: SizedBox.square(
            dimension: AppDimens.xl,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: palette.primary,
            ),
          ),
        ),
      );
    }

    if (tagsAsync.hasError) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.xs),
        child: Text(
          'Could not load tags. Pull back in and try again.',
          style: AppType.bodySmall(palette.critical),
        ),
      );
    }

    if (tags.isEmpty) {
      return AppEmptyState(
        icon: Icons.sell_outlined,
        headline: 'No tags yet',
        message: 'Create one above to organize tasks and notes.',
        action: PillButton(
          label: 'Add a tag',
          variant: PillButtonVariant.ghost,
          onPressed: _focusTitle,
        ),
      );
    }

    return Wrap(
      spacing: AppDimens.xs,
      runSpacing: AppDimens.xs,
      children: [
        for (final tag in tags)
          TagChip(
            key: ValueKey<int>(tag.id),
            label: tag.title,
            color: Color(tag.colorValue),
            onRemove: () => _confirmRemove(tag),
          ),
      ],
    );
  }

  String _tagCountLabel(int count) =>
      count == 1 ? '1 tag' : '$count tags';

  void _focusTitle() => _titleFocus.requestFocus();

  void _clearCreateError(String value) {
    if (_createError != null) {
      setState(() => _createError = null);
    }
  }

  Future<void> _createTag() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _createError = 'Enter a tag title.');
      _focusTitle();
      return;
    }

    setState(() {
      _isCreating = true;
      _createError = null;
      _removeError = null;
    });

    try {
      await ref
          .read(tagsProvider.notifier)
          .createTag(title: title, colorValue: _selectedColor.toARGB32());
      if (!mounted) {
        return;
      }
      _titleController.clear();
      setState(() => _isCreating = false);
      _focusTitle();
    } on DuplicateTagException {
      if (!mounted) {
        return;
      }
      setState(() {
        _isCreating = false;
        _createError = 'A tag named "$title" already exists.';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isCreating = false;
        _createError = 'Could not create that tag. Try again.';
      });
    }
  }

  Future<void> _confirmRemove(Tag tag) async {
    final count = await ref.read(tagsProvider.notifier).usageCount(tag.id);
    if (!mounted) {
      return;
    }

    final message = count == 0
        ? 'This tag is not attached to any tasks or notes yet.'
        : 'This detaches the tag from $count ${count == 1 ? 'item' : 'items'}. '
              'The tasks and notes themselves are kept.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Remove "${tag.title}"?'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppPalette.of(dialogContext).critical,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await ref.read(tagsProvider.notifier).deleteTag(tag.id);
      if (!mounted) {
        return;
      }
      setState(() => _removeError = null);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _removeError = 'Could not remove that tag. Try again.');
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            'Manage Tags',
            style: AppType.screenTitle(palette.inkDeep),
          ),
        ),
        const SizedBox(width: AppDimens.md),
        IconButton(
          tooltip: 'Close',
          onPressed: onClose,
          icon: const Icon(Icons.close),
          iconSize: AppDimens.lg,
          style: IconButton.styleFrom(
            backgroundColor: palette.surfaceSoft,
            foregroundColor: palette.inkDeep,
            minimumSize: const Size(AppDimens.xxxl, AppDimens.xxxl),
            shape: const CircleBorder(),
          ),
        ),
      ],
    );
  }
}

class _ColorPalette extends StatelessWidget {
  const _ColorPalette({required this.selected, required this.onSelected});

  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Wrap(
      spacing: AppDimens.xxs,
      runSpacing: AppDimens.xxs,
      children: [
        for (var index = 0; index < AppColors.tagSwatches.length; index++)
          SizedBox.square(
            dimension: AppDimens.minTapTarget,
            child: Semantics(
              button: true,
              selected: AppColors.tagSwatches[index] == selected,
              label: _swatchNames[index % _swatchNames.length],
              child: InkWell(
                onTap: () => onSelected(AppColors.tagSwatches[index]),
                customBorder: const CircleBorder(),
                child: Center(
                  child: _SwatchDot(
                    color: AppColors.tagSwatches[index],
                    ringColor: palette.inkDeep,
                    checkColor: palette.canvas,
                    selected: AppColors.tagSwatches[index] == selected,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SwatchDot extends StatelessWidget {
  const _SwatchDot({
    required this.color,
    required this.ringColor,
    required this.checkColor,
    required this.selected,
  });

  final Color color;
  final Color ringColor;
  final Color checkColor;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.xxxl,
      height: AppDimens.xxxl,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: selected ? Border.all(color: ringColor, width: 2) : null,
      ),
      child: Center(
        child: Container(
          width: AppDimens.xxl,
          height: AppDimens.xxl,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: selected
              ? Icon(Icons.check, size: AppDimens.base, color: checkColor)
              : null,
        ),
      ),
    );
  }
}
