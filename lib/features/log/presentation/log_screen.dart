import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../shared/widgets/log_entry_tile.dart';

enum LogFilter { today, week, month, all }

class _LogEntry {
  _LogEntry({
    required this.title,
    required this.completedAt,
    this.durationMinutes,
    this.notes,
  });

  final String title;
  final DateTime completedAt;
  final int? durationMinutes;
  final String? notes;
}

class LogScreen extends StatefulWidget {
  const LogScreen({super.key});

  @override
  State<LogScreen> createState() => _LogScreenState();
}

class _LogScreenState extends State<LogScreen> {
  LogFilter _filter = LogFilter.week;

  final List<_LogEntry> _entries = [
    _LogEntry(
      title: 'Write daily log',
      completedAt: DateTime.now().subtract(const Duration(hours: 2)),
      durationMinutes: 15,
    ),
    _LogEntry(
      title: 'Review project plan',
      completedAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
      durationMinutes: 45,
      notes: 'Confirmed milestones',
    ),
    _LogEntry(
      title: 'Prepare weekly stats',
      completedAt: DateTime.now().subtract(const Duration(days: 2)),
      durationMinutes: 30,
    ),
    _LogEntry(
      title: 'Morning planning session',
      completedAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _filterEntries(_entries, _filter);
    final grouped = _groupByDay(filtered);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log'),
        actions: [
          IconButton(
            tooltip: 'Quick log',
            onPressed: _showQuickLogPlaceholder,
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
            child: grouped.isEmpty
                ? const _EmptyLog()
                : ListView(
                    padding: const EdgeInsets.all(AppDimens.screenPadding),
                    children: [
                      for (final group in grouped.entries) ...[
                        _DayHeader(label: group.key),
                        ...group.value.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppDimens.listItemGap,
                            ),
                            child: _buildEntry(entry),
                          ),
                        ),
                        const SizedBox(height: AppDimens.sectionGap),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntry(_LogEntry entry) {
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

  List<_LogEntry> _filterEntries(List<_LogEntry> entries, LogFilter filter) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return entries.where((entry) {
      final day = DateTime(
        entry.completedAt.year,
        entry.completedAt.month,
        entry.completedAt.day,
      );
      final daysAgo = today.difference(day).inDays;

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
    }).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
  }

  Map<String, List<_LogEntry>> _groupByDay(List<_LogEntry> entries) {
    final grouped = <String, List<_LogEntry>>{};

    for (final entry in entries) {
      final day = DateTime(
        entry.completedAt.year,
        entry.completedAt.month,
        entry.completedAt.day,
      );
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      final yesterday = today.subtract(const Duration(days: 1));

      final String label;
      if (day == today) {
        label = 'Today';
      } else if (day == yesterday) {
        label = 'Yesterday';
      } else if (day == tomorrow) {
        label = 'Tomorrow';
      } else {
        label = DateFormat('EEEE, MMM d').format(day);
      }

      grouped.putIfAbsent(label, () => []).add(entry);
    }

    return grouped;
  }

  void _deleteEntry(_LogEntry entry) {
    setState(() {
      _entries.remove(entry);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Log entry deleted')),
    );
  }

  void _showQuickLogPlaceholder() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Quick log coming in a later milestone')),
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
              color: AppColors.upcoming,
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
            Text('No activity yet', style: Theme.of(context).textTheme.titleMedium),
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
