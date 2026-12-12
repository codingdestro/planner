import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/tag_chip.dart';
import '../../tags/application/tags_provider.dart';
import '../../tags/domain/tag.dart';

class TaskFormArgs {
  const TaskFormArgs({
    this.taskId,
    this.title,
    this.notes,
    this.dueDate,
    this.dueMinutes,
    this.tagIds = const [],
  });

  final int? taskId;
  final String? title;
  final String? notes;
  final DateTime? dueDate;
  final int? dueMinutes;
  final List<int> tagIds;

  bool get isEditing => taskId != null || title != null;
}

class TaskFormResult {
  const TaskFormResult({
    required this.title,
    this.notes,
    this.dueDate,
    this.dueMinutes,
    this.tagIds = const [],
  });

  final String title;
  final String? notes;
  final DateTime? dueDate;
  final int? dueMinutes;
  final List<int> tagIds;
}

class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.args});

  final TaskFormArgs? args;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final DateFormat _dateFormat = DateFormat('EEE, MMM d, y');
  final DateFormat _timeFormat = DateFormat('h:mm a');
  final DateFormat _dayFormat = DateFormat('EEE, MMM d');
  final Set<int> _selectedTagIds = <int>{};

  DateTime? _dueDate;
  int? _dueMinutes;
  bool _titleHadText = false;

  bool get _isEditing => widget.args?.isEditing ?? false;

  String get _title => _titleController.text.trim();

  bool get _showTitleError => _titleHadText && _title.isEmpty;

  bool get _canSave => _title.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    if (args != null) {
      _titleController.text = args.title ?? '';
      _noteController.text = args.notes ?? '';
      _dueDate = args.dueDate;
      _dueMinutes = args.dueMinutes;
      _selectedTagIds.addAll(args.tagIds);
      _titleHadText = (args.title ?? '').trim().isNotEmpty;
    }
    _titleController.addListener(_handleTitleChanged);
  }

  @override
  void dispose() {
    _titleController
      ..removeListener(_handleTitleChanged)
      ..dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      appBar: AppBar(
        leadingWidth: AppDimens.minTapTarget + AppDimens.base,
        leading: Padding(
          padding: const EdgeInsets.only(left: AppDimens.sm),
          child: IconButton(
            tooltip: 'Back to Tasks',
            onPressed: _cancel,
            style: IconButton.styleFrom(
              backgroundColor: palette.surfaceSoft,
              foregroundColor: palette.inkDeep,
              minimumSize: const Size(
                AppDimens.minTapTarget,
                AppDimens.minTapTarget,
              ),
              shape: const CircleBorder(),
            ),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        title: Text(
          _isEditing ? 'Edit Task' : 'New Task',
          style: AppType.screenTitle(palette.inkDeep),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppDimens.screenPadding,
            0,
            AppDimens.screenPadding,
            AppDimens.xxxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FieldLabel('Title'),
              TextFormField(
                controller: _titleController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.sentences,
                style: AppType.body(palette.inkDeep),
                decoration: _fieldDecoration(
                  palette,
                  hint: 'What needs to get done?',
                ),
              ),
              if (_showTitleError)
                Padding(
                  padding: const EdgeInsets.only(top: AppDimens.xxs),
                  child: Text(
                    'Title is required',
                    style: AppType.caption(palette.critical),
                  ),
                ),
              FieldLabel('Note'),
              TextFormField(
                controller: _noteController,
                maxLines: 4,
                minLines: 4,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                textAlignVertical: TextAlignVertical.top,
                style: AppType.body(palette.inkDeep),
                decoration: _fieldDecoration(
                  palette,
                  hint: 'Add details, links, or context…',
                ),
              ),
              FieldLabel('Due'),
              Wrap(
                spacing: AppDimens.xs,
                runSpacing: AppDimens.xs,
                children: [
                  for (final option in _dueOptions())
                    PillButton(
                      label: option.label,
                      variant: PillButtonVariant.tab,
                      selected: _isSelectedDay(option.date),
                      onPressed: () => _selectDueDay(option.date),
                    ),
                ],
              ),
              const SizedBox(height: AppDimens.md),
              _RowField(
                icon: Icons.calendar_today_outlined,
                label: _dueDate == null
                    ? 'Due date'
                    : 'Due date · ${_dateFormat.format(_dueDate!)}',
                onTap: _pickDate,
                clearTooltip: 'Clear due date',
                onClear: _dueDate == null ? null : _clearDueDate,
              ),
              const SizedBox(height: AppDimens.xs),
              _RowField(
                icon: Icons.schedule_outlined,
                label: _dueMinutes == null
                    ? 'Due time'
                    : 'Due time · ${_formatMinutes(_dueMinutes!)}',
                onTap: _pickTime,
                clearTooltip: 'Clear due time',
                onClear: _dueMinutes == null ? null : _clearDueTime,
              ),
              FieldLabel('Tags'),
              _buildTags(tagsAsync, palette),
              const SizedBox(height: AppDimens.xxl),
              PillButton(
                label: _isEditing ? 'Save Task' : 'Create Task',
                expand: true,
                onPressed: _canSave ? _submit : null,
              ),
              const SizedBox(height: AppDimens.sm),
              PillButton(
                label: 'Cancel',
                variant: PillButtonVariant.ghost,
                expand: true,
                onPressed: _cancel,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(AppPalette palette, {required String hint}) {
    final radius = BorderRadius.circular(AppDimens.rLg);

    return InputDecoration(
      hintText: hint,
      hintStyle: AppType.body(palette.stone),
      filled: true,
      fillColor: palette.canvas,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.md,
      ),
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
    );
  }

  Widget _buildTags(AsyncValue<List<Tag>> tagsAsync, AppPalette palette) {
    return tagsAsync.when(
      loading: () => Text(
        'Loading tags…',
        style: AppType.bodySmall(palette.steel),
      ),
      error: (_, _) => Text(
        'Could not load tags.',
        style: AppType.bodySmall(palette.steel),
      ),
      data: (tags) {
        if (tags.isEmpty) {
          return Text(
            'No tags yet. Create one from the Tags screen.',
            style: AppType.bodySmall(palette.steel),
          );
        }
        return Wrap(
          spacing: AppDimens.xs,
          runSpacing: AppDimens.xs,
          children: [
            for (final tag in tags)
              TagChip(
                label: tag.title,
                color: Color(tag.colorValue),
                selected: _selectedTagIds.contains(tag.id),
                onTap: () => _toggleTag(tag),
              ),
          ],
        );
      },
    );
  }

  List<_DueOption> _dueOptions() {
    final today = AppDateUtils.startOfDay(DateTime.now());
    final nextDay = AppDateUtils.addDays(today, 2);
    return [
      _DueOption(label: 'Today', date: today),
      _DueOption(label: 'Tomorrow', date: AppDateUtils.addDays(today, 1)),
      _DueOption(label: _dayFormat.format(nextDay), date: nextDay),
    ];
  }

  bool _isSelectedDay(DateTime day) {
    final due = _dueDate;
    return due != null && AppDateUtils.isSameDay(due, day);
  }

  String _formatMinutes(int minutes) {
    final date = DateTime(2000, 1, 1, minutes ~/ 60, minutes % 60);
    return _timeFormat.format(date);
  }

  void _handleTitleChanged() {
    setState(() {
      if (_title.isNotEmpty) {
        _titleHadText = true;
      }
    });
  }

  void _toggleTag(Tag tag) {
    setState(() {
      if (!_selectedTagIds.remove(tag.id)) {
        _selectedTagIds.add(tag.id);
      }
    });
  }

  void _selectDueDay(DateTime day) {
    setState(() => _dueDate = day);
  }

  void _clearDueDate() {
    setState(() {
      _dueDate = null;
      _dueMinutes = null;
    });
  }

  void _clearDueTime() {
    setState(() => _dueMinutes = null);
  }

  Future<void> _pickDate() async {
    final today = AppDateUtils.startOfDay(DateTime.now());
    final firstDate = DateTime(today.year - 100);
    final lastDate = DateTime(today.year + 100, 12, 31);
    var initialDate = _dueDate == null
        ? today
        : AppDateUtils.startOfDay(_dueDate!);
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }
    if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (!mounted || picked == null) {
      return;
    }
    setState(() => _dueDate = AppDateUtils.startOfDay(picked));
  }

  Future<void> _pickTime() async {
    final minutes = _dueMinutes;
    final initialTime = minutes == null
        ? TimeOfDay.now()
        : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (!mounted || picked == null) {
      return;
    }
    setState(() {
      _dueMinutes = picked.hour * 60 + picked.minute;
      _dueDate ??= AppDateUtils.startOfDay(DateTime.now());
    });
  }

  void _submit() {
    if (!_canSave) {
      return;
    }
    final note = _noteController.text.trim();
    final due = _dueDate;

    Navigator.of(context).pop(
      TaskFormResult(
        title: _title,
        notes: note.isEmpty ? null : note,
        dueDate: due == null ? null : AppDateUtils.startOfDay(due),
        dueMinutes: due == null ? null : _dueMinutes,
        tagIds: _selectedTagIds.toList(),
      ),
    );
  }

  void _cancel() {
    Navigator.of(context).pop();
  }
}

class _DueOption {
  const _DueOption({required this.label, required this.date});

  final String label;
  final DateTime date;
}

class _RowField extends StatelessWidget {
  const _RowField({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.clearTooltip,
    this.onClear,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String clearTooltip;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final radius = BorderRadius.circular(AppDimens.rLg);

    return Semantics(
      button: true,
      child: Material(
        color: palette.canvas,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimens.minTapTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: palette.hairline),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: palette.steel),
                const SizedBox(width: AppDimens.xs),
                Expanded(
                  child: Text(
                    label,
                    style: AppType.body(palette.inkDeep),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onClear != null)
                  IconButton(
                    tooltip: clearTooltip,
                    onPressed: onClear,
                    icon: const Icon(Icons.close, size: 18),
                    color: palette.steel,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
