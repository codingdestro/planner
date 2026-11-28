import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/widgets/log_entry_tile.dart';
import '../../log/application/log_provider.dart';
import '../../log/domain/log_entry.dart';

enum LogFilter { today, week, month, all }

class LogScreen extends ConsumerStatefulWidget {
  const LogScreen({super.key});

  @override
  ConsumerState<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends ConsumerState<LogScreen> {
  LogFilter _filter = LogFilter.week;

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(logProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log'),
        actions: [
          IconButton(
            tooltip: 'Quick log',
            onPressed: _showQuickLogSheet,
            icon: const Icon(Icons.playlist_add),
          ),
          const SizedBox(width: AppDimens.sm),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(
            selected: _filter,
            onSelected: (filter) => setState(() => _filter = filter),
          ),
          Expanded(
            child: entriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (entries) {
                final filtered = _filterEntries(entries, _filter);
                final grouped = _groupByDay(filtered);
                if (grouped.isEmpty) {
                  return const _EmptyLog();
                }
                var itemCount = 0;
                final groupEndIndices = <int>[];
                for (final group in grouped) {
                  itemCount += group.entries.length + 2;
                  groupEndIndices.add(itemCount);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppDimens.screenPadding),
                  itemCount: itemCount,
                  itemBuilder: (context, index) {
                    final groupIndex = _findGroupIndex(groupEndIndices, index);
                    final groupStart = groupIndex == 0
                        ? 0
                        : groupEndIndices[groupIndex - 1];
                    final group = grouped[groupIndex];
                    final indexInGroup = index - groupStart;

                    if (indexInGroup == 0) {
                      return _DayHeader(label: group.label);
                    }
                    if (indexInGroup == group.entries.length + 1) {
                      return const SizedBox(height: AppDimens.sectionGap);
                    }

                    final entry = group.entries[indexInGroup - 1];
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDimens.listItemGap,
                      ),
                      child: _buildEntry(entry),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  int _findGroupIndex(List<int> endIndices, int itemIndex) {
    var low = 0;
    var high = endIndices.length;
    while (low < high) {
      final middle = (low + high) ~/ 2;
      if (itemIndex < endIndices[middle]) {
        high = middle;
      } else {
        low = middle + 1;
      }
    }
    return low;
  }

  Widget _buildEntry(LogEntry entry) {
    return LogEntryTile(
      title: entry.title,
      timeLabel: DateFormat('h:mm a').format(entry.completedAt),
      durationLabel: entry.durationMinutes == null
          ? null
          : '${entry.durationMinutes} min',
      notes: entry.notes,
      onDelete: () => _deleteEntry(entry),
    );
  }

  List<LogEntry> _filterEntries(List<LogEntry> entries, LogFilter filter) {
    if (filter == LogFilter.all) {
      // The repository returns entries in descending completion-time order.
      return entries;
    }

    final today = AppDateUtils.startOfDay(DateTime.now());

    return entries.where((entry) {
      final day = AppDateUtils.startOfDay(entry.completedAt);
      final daysAgo = AppDateUtils.daysBetween(day, today);

      switch (filter) {
        case LogFilter.today:
          return daysAgo == 0;
        case LogFilter.week:
          return daysAgo >= 0 && daysAgo < 7;
        case LogFilter.month:
          return daysAgo >= 0 && daysAgo < 30;
        case LogFilter.all:
          return true;
      }
    }).toList();
  }

  List<_LogGroup> _groupByDay(List<LogEntry> entries) {
    final byDate = <DateTime, List<LogEntry>>{};
    final today = AppDateUtils.startOfDay(DateTime.now());
    final yesterday = AppDateUtils.addDays(today, -1);
    final tomorrow = AppDateUtils.addDays(today, 1);

    for (final entry in entries) {
      final day = AppDateUtils.startOfDay(entry.completedAt);
      byDate.putIfAbsent(day, () => []).add(entry);
    }

    final dateFormat = DateFormat('EEEE, MMM d');
    return byDate.entries.map((group) {
      final day = group.key;
      final String label;
      if (AppDateUtils.isSameDay(day, today)) {
        label = 'Today';
      } else if (AppDateUtils.isSameDay(day, yesterday)) {
        label = 'Yesterday';
      } else if (AppDateUtils.isSameDay(day, tomorrow)) {
        label = 'Tomorrow';
      } else {
        label = dateFormat.format(day);
      }

      return _LogGroup(label: label, entries: group.value);
    }).toList();
  }

  Future<void> _deleteEntry(LogEntry entry) async {
    await ref.read(logProvider.notifier).deleteEntry(entry.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Log entry deleted')));
  }

  Future<void> _showQuickLogSheet() async {
    final result = await showModalBottomSheet<QuickLogResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const QuickLogSheet(),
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
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Logged "${result.title}"')));
  }
}

class _LogGroup {
  const _LogGroup({required this.label, required this.entries});

  final String label;
  final List<LogEntry> entries;
}

class QuickLogResult {
  const QuickLogResult({required this.title, this.notes});

  final String title;
  final String? notes;
}

class QuickLogSheet extends StatefulWidget {
  const QuickLogSheet({super.key});

  @override
  State<QuickLogSheet> createState() => _QuickLogSheetState();
}

class _QuickLogSheetState extends State<QuickLogSheet> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.screenPadding,
        AppDimens.screenPadding,
        bottomInset + AppDimens.screenPadding,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Quick log', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppDimens.md),
            TextFormField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Activity',
                hintText: 'What did you get done?',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Activity is required';
                }
                return null;
              },
            ),
            const SizedBox(height: AppDimens.md),
            TextFormField(
              controller: _notesController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Optional',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            FilledButton(onPressed: _save, child: const Text('Log activity')),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      QuickLogResult(
        title: _titleController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelected});

  final LogFilter selected;
  final ValueChanged<LogFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.screenPadding,
        vertical: AppDimens.sm,
      ),
      child: Row(
        children: LogFilter.values.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: AppDimens.sm),
            child: ChoiceChip(
              label: Text(_labelFor(filter)),
              selected: selected == filter,
              onSelected: (_) => onSelected(filter),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _labelFor(LogFilter filter) {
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
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.sm),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.outline,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyLog extends StatelessWidget {
  const _EmptyLog();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 48, color: colorScheme.primary),
            const SizedBox(height: AppDimens.md),
            Text(
              'No activity yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimens.sm),
            Text(
              'Completed tasks will show up here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
