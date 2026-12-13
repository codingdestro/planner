import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/composer_field.dart';
import '../../../shared/widgets/log_entry_tile.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../log/application/log_provider.dart';
import '../../log/application/streak_provider.dart';
import '../../log/domain/log_entry.dart';

enum LogFilter { today, week, month, all }

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key});

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  LogFilter _filter = LogFilter.today;
  int _listToken = 0;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final entriesAsync = ref.watch(logProvider);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LogHeader(onQuickLog: _showQuickLogSheet),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding,
                vertical: AppDimens.md,
              ),
              child: Wrap(
                spacing: AppDimens.xs,
                runSpacing: AppDimens.xs,
                children: [
                  for (final filter in LogFilter.values)
                    PillButton(
                      label: _filterLabel(filter),
                      variant: PillButtonVariant.tab,
                      selected: _filter == filter,
                      onPressed: () => setState(() => _filter = filter),
                    ),
                ],
              ),
            ),
            Expanded(
              child: entriesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Text(
                    '$error',
                    style: AppType.bodySmall(palette.steel),
                  ),
                ),
                data: (entries) => _buildList(_filterEntries(entries)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<LogEntry> visible) {
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.screenPadding,
          ),
          child: SectionHeader(title: 'Completed Tasks', count: visible.length),
        ),
        if (visible.isEmpty)
          Expanded(
            child: SingleChildScrollView(
              child: AppEmptyState(
                icon: Icons.history,
                headline: 'No activity yet',
                message: _emptyMessage(_filter),
              ),
            ),
          )
        else
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                0,
                AppDimens.screenPadding,
                AppDimens.screenPadding,
              ),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: palette.canvas,
                  borderRadius: BorderRadius.circular(AppDimens.rXl),
                  border: Border.all(color: palette.hairlineSoft),
                ),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final entry = visible[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.cardPadding,
                      ),
                      decoration: BoxDecoration(
                        border: index == visible.length - 1
                            ? null
                            : Border(
                                bottom: BorderSide(color: palette.hairlineSoft),
                              ),
                      ),
                      child: LogEntryTile(
                        key: ValueKey('log-entry-${entry.id}-$_listToken'),
                        title: entry.title,
                        timeLabel: DateFormat('MMM d · h:mm a')
                            .format(entry.completedAt),
                        tag: entry.tag,
                        notes: entry.notes,
                        onDelete: () => _deleteEntry(entry),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<LogEntry> _filterEntries(List<LogEntry> entries) {
    final today = AppDateUtils.startOfDay(DateTime.now());
    final weekStart = AppDateUtils.startOfWeek(today);
    final weekEnd = AppDateUtils.addDays(weekStart, 7);
    final monthStart = AppDateUtils.startOfMonth(today);
    final monthEnd = DateTime(today.year, today.month + 1, 1);

    return entries.where((entry) {
      final completedAt = entry.completedAt;
      switch (_filter) {
        case LogFilter.today:
          return AppDateUtils.isSameDay(completedAt, today);
        case LogFilter.week:
          return !completedAt.isBefore(weekStart) &&
              completedAt.isBefore(weekEnd);
        case LogFilter.month:
          return !completedAt.isBefore(monthStart) &&
              completedAt.isBefore(monthEnd);
        case LogFilter.all:
          return true;
      }
    }).toList();
  }

  String _filterLabel(LogFilter filter) {
    switch (filter) {
      case LogFilter.today:
        return 'Today';
      case LogFilter.week:
        return 'This Week';
      case LogFilter.month:
        return 'This Month';
      case LogFilter.all:
        return 'All';
    }
  }

  String _emptyMessage(LogFilter filter) {
    switch (filter) {
      case LogFilter.today:
        return 'Complete a task today and it will land here.';
      case LogFilter.week:
        return 'Complete a task this week and it will land here.';
      case LogFilter.month:
        return 'Complete a task this month and it will land here.';
      case LogFilter.all:
        return 'Completed tasks will show up here.';
    }
  }

  Future<void> _deleteEntry(LogEntry entry) async {
    final palette = AppPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete entry?'),
        content: Text('"${entry.title}" will leave your activity log.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: palette.critical),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted) {
      return;
    }

    if (confirmed != true) {
      setState(() => _listToken++);
      return;
    }

    await ref.read(logProvider.notifier).deleteEntry(entry.id);

    if (!mounted) {
      return;
    }

    ref.invalidate(streakProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Log entry deleted')));
  }

  Future<void> _showQuickLogSheet() async {
    final result = await showModalBottomSheet<QuickLogResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _QuickLogSheet(),
    );

    if (result == null || !mounted) {
      return;
    }

    await ref
        .read(logProvider.notifier)
        .createQuickLog(title: result.title, notes: result.notes);

    if (!mounted) {
      return;
    }

    ref.invalidate(streakProvider);
    setState(() => _listToken++);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Logged "${result.title}"')));
  }
}

class _LogHeader extends StatelessWidget {
  const _LogHeader({required this.onQuickLog});

  final VoidCallback onQuickLog;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final subtitle = AppType.screenSubtitle(palette.steel)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.lg,
        AppDimens.screenPadding,
        AppDimens.base,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Logs', style: AppType.screenTitle(palette.inkDeep)),
                const SizedBox(height: AppDimens.xxs),
                Text(
                  'Today ${DateFormat('MMM d').format(DateTime.now())}',
                  style: subtitle,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Quick log',
            onPressed: onQuickLog,
            icon: const Icon(Icons.playlist_add),
          ),
        ],
      ),
    );
  }
}

class QuickLogResult {
  const QuickLogResult({required this.title, this.notes});

  final String title;
  final String? notes;
}

class _QuickLogSheet extends StatefulWidget {
  const _QuickLogSheet();

  @override
  State<_QuickLogSheet> createState() => _QuickLogSheetState();
}

class _QuickLogSheetState extends State<_QuickLogSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.screenPadding,
        AppDimens.screenPadding,
        bottomInset + AppDimens.screenPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Quick log', style: AppType.cardTitle(palette.inkDeep)),
          const SizedBox(height: AppDimens.xs),
          Text(
            'Record something that is not a task.',
            style: AppType.bodySmall(palette.steel),
          ),
          const SizedBox(height: AppDimens.base),
          ComposerField(
            controller: _titleController,
            hint: 'What did you get done?',
            autofocus: true,
          ),
          const SizedBox(height: AppDimens.xs),
          ComposerField(
            controller: _notesController,
            hint: 'Notes (optional)',
            maxLines: 2,
          ),
          const SizedBox(height: AppDimens.lg),
          Row(
            children: [
              Expanded(
                child: PillButton(
                  label: 'Cancel',
                  variant: PillButtonVariant.ghost,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: PillButton(label: 'Log activity', onPressed: _submit),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      return;
    }
    final notes = _notesController.text.trim();
    Navigator.of(context)
        .pop(QuickLogResult(title: title, notes: notes.isEmpty ? null : notes));
  }
}
