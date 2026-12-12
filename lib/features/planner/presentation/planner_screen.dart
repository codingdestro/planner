import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/streak_badge.dart';
import '../../../shared/widgets/task_tile.dart';
import '../../log/application/streak_provider.dart';
import '../application/planner_provider.dart';
import '../domain/planner_grouping.dart';
import '../domain/task.dart';
import 'task_form_screen.dart';

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  final DateFormat _subtitleFormat = DateFormat('MMM d');
  final DateFormat _dayHeaderFormat = DateFormat('EEE, MMM d');
  final DateFormat _timeFormat = DateFormat('h:mm a');

  int _tileEpoch = 0;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tasksAsync = ref.watch(plannerProvider);
    final now = DateTime.now();
    final tabular = const [FontFeature.tabularFigures()];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: _headerHeight(context),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tasks', style: AppType.screenTitle(palette.inkDeep)),
            Text(
              'Today · ${_subtitleFormat.format(now)}',
              style: AppType.bodySmall(palette.steel)
                  .copyWith(fontFeatures: tabular),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Manage tags',
            onPressed: () => context.push('/tags'),
            icon: const Icon(Icons.sell_outlined),
          ),
          const Padding(
            padding: EdgeInsets.only(right: AppDimens.screenPadding),
            child: _PlannerStreakBadge(),
          ),
        ],
      ),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _PlannerError(message: error.toString()),
        data: (tasks) => _buildTaskArea(tasks, now),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'planner-add-task',
        onPressed: _openNewTask,
        tooltip: 'New task',
        elevation: 0,
        highlightElevation: 0,
        shape: const CircleBorder(),
        backgroundColor: palette.inkButton,
        foregroundColor: palette.onInkButton,
        child: const Icon(Icons.add),
      ),
    );
  }

  double _headerHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return scaler.scale(24) * 1.25 + scaler.scale(14) * 1.43 + AppDimens.base;
  }

  Widget _buildTaskArea(List<Task> tasks, DateTime now) {
    if (tasks.isEmpty) {
      return _buildEmptyState();
    }

    final groups = _buildGroups(PlannerGrouping.group(tasks, now), now);

    return CustomScrollView(
      slivers: [
        for (var groupIndex = 0; groupIndex < groups.length; groupIndex++) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                groupIndex == 0 ? 0 : AppDimens.xs,
                AppDimens.screenPadding,
                0,
              ),
              child: SectionHeader(
                title: groups[groupIndex].title,
                count: groups[groupIndex].tasks.length,
              ),
            ),
          ),
          SliverList.builder(
            itemCount: groups[groupIndex].tasks.length,
            itemBuilder: (context, itemIndex) => Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                0,
                AppDimens.screenPadding,
                AppDimens.listItemGap,
              ),
              child: _buildTile(groups[groupIndex].tasks[itemIndex], now),
            ),
          ),
        ],
        const SliverToBoxAdapter(
          child: SizedBox(height: AppDimens.xxxl + AppDimens.xxl),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: AppEmptyState(
              icon: Icons.event_available,
              headline: 'No tasks yet',
              message: 'Add your first task to start planning your day.',
              action: PillButton(
                label: 'Create Task',
                icon: Icons.add,
                onPressed: _openNewTask,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<_TaskGroup> _buildGroups(PlannerSections sections, DateTime now) {
    final groups = <_TaskGroup>[];

    if (sections.overdue.isNotEmpty) {
      groups.add(_TaskGroup(title: 'Overdue', tasks: sections.overdue));
    }
    if (sections.today.isNotEmpty) {
      groups.add(
        _TaskGroup(
          title: 'Today · ${_subtitleFormat.format(now)}',
          tasks: sections.today,
        ),
      );
    }

    final upcomingByDay = <DateTime, List<Task>>{};
    for (final task in sections.upcoming) {
      final day = AppDateUtils.startOfDay(task.dueDate ?? now);
      upcomingByDay.putIfAbsent(day, () => <Task>[]).add(task);
    }
    final days = upcomingByDay.keys.toList()..sort();
    for (final day in days) {
      groups.add(
        _TaskGroup(
          title: _dayHeaderFormat.format(day),
          tasks: upcomingByDay[day]!,
        ),
      );
    }

    if (sections.completed.isNotEmpty) {
      groups.add(
        _TaskGroup(title: 'Completed today', tasks: sections.completed),
      );
    }

    return groups;
  }

  Widget _buildTile(Task task, DateTime now) {
    return TaskTile(
      keyId: '${task.id}-$_tileEpoch',
      title: task.title,
      isCompleted: task.isCompleted,
      isOverdue: task.isOverdueOn(now),
      timeLabel: _timeLabel(task),
      tag: task.tags.isEmpty ? null : task.tags.first,
      onComplete: () => _toggleComplete(task),
      onTap: () => _openEditTask(task),
      onEdit: () => _openEditTask(task),
      onDelete: () => _deleteTask(task),
    );
  }

  String? _timeLabel(Task task) {
    final dueAt = task.dueAt;
    if (dueAt == null || task.dueMinutes == null) {
      return null;
    }
    return _timeFormat.format(dueAt);
  }

  Future<void> _toggleComplete(Task task) async {
    final notifier = ref.read(plannerProvider.notifier);
    final now = DateTime.now();
    final wasCompleted = task.isCompleted;

    if (wasCompleted) {
      await notifier.reopenTask(id: task.id, now: now);
    } else {
      await notifier.completeTask(id: task.id, completedAt: now);
    }

    if (!mounted) {
      return;
    }
    _showSnack(wasCompleted ? 'Task reopened' : 'Task completed');
  }

  Future<void> _deleteTask(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text('This task will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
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
      setState(() => _tileEpoch++);
      return;
    }

    await ref.read(plannerProvider.notifier).deleteTask(task.id);
    if (!mounted) {
      return;
    }
    _showSnack('Task deleted');
  }

  Future<void> _openNewTask() async {
    final result = await context.push<TaskFormResult>('/task/new');
    if (result == null || !mounted) {
      return;
    }

    try {
      await ref
          .read(plannerProvider.notifier)
          .createTask(
            title: result.title,
            notes: result.notes ?? '',
            dueDate: result.dueDate,
            dueMinutes: result.dueMinutes,
            tagIds: result.tagIds,
          );
    } catch (error) {
      if (mounted) {
        _showSnack('Could not create task: $error');
      }
      return;
    }

    if (!mounted) {
      return;
    }
    _showSnack('Task "${result.title}" created');
  }

  Future<void> _openEditTask(Task task) async {
    final result = await context.push<TaskFormResult>(
      '/task/${task.id}/edit',
      extra: TaskFormArgs(
        taskId: task.id,
        title: task.title,
        notes: task.notes.isEmpty ? null : task.notes,
        dueDate: task.dueDate,
        dueMinutes: task.dueMinutes,
        tagIds: task.tags.map((tag) => tag.id).toList(),
      ),
    );
    if (result == null || !mounted) {
      return;
    }

    try {
      await ref
          .read(plannerProvider.notifier)
          .updateTask(
            id: task.id,
            title: result.title,
            notes: result.notes ?? '',
            dueDate: result.dueDate,
            dueMinutes: result.dueMinutes,
            tagIds: result.tagIds,
          );
    } catch (error) {
      if (mounted) {
        _showSnack('Could not update task: $error');
      }
      return;
    }

    if (!mounted) {
      return;
    }
    _showSnack('Task "${result.title}" updated');
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}

class _TaskGroup {
  const _TaskGroup({required this.title, required this.tasks});

  final String title;
  final List<Task> tasks;
}

class _PlannerStreakBadge extends ConsumerWidget {
  const _PlannerStreakBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(streakProvider)
        .when(
          data: (streak) => StreakBadge(streak: streak.currentStreak),
          loading: () => const StreakBadge(streak: 0),
          error: (_, _) => const StreakBadge(streak: 0),
        );
  }
}

class _PlannerError extends StatelessWidget {
  const _PlannerError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.screenPadding),
        child: Text(
          'Could not load tasks: $message',
          textAlign: TextAlign.center,
          style: AppType.bodySmall(palette.critical),
        ),
      ),
    );
  }
}
