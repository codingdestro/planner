import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';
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
  final _todayDateFormat = DateFormat('MMM d');
  final _dueDateFormat = DateFormat('MMM d');

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(plannerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Planner'),
            Text(
              'Today, ${_todayDateFormat.format(DateTime.now())}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppDimens.md),
            child: Center(child: _PlannerStreakAction()),
          ),
        ],
      ),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorState(message: error.toString()),
        data: (tasks) => _buildTaskList(tasks),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openNewTaskForm,
        tooltip: 'Add task',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks) {
    final sections = PlannerGrouping.group(tasks, DateTime.now());
    final rows = <_PlannerSection>[];

    if (sections.overdue.isNotEmpty) {
      rows.add(
        _PlannerSection(
          title: 'Overdue',
          color: Theme.of(context).colorScheme.error,
          tasks: sections.overdue,
        ),
      );
    }
    rows.add(
      _PlannerSection(
        title: 'Today',
        color: Theme.of(context).colorScheme.primary,
        tasks: sections.today,
        gapBefore: sections.overdue.isNotEmpty,
        showEmptyState:
            sections.today.isEmpty &&
            sections.upcoming.isEmpty &&
            sections.completed.isEmpty,
      ),
    );
    if (sections.upcoming.isNotEmpty) {
      rows.add(
        _PlannerSection(
          title: 'Upcoming',
          color: Theme.of(context).colorScheme.outline,
          tasks: sections.upcoming,
          gapBefore: true,
        ),
      );
    }
    if (sections.completed.isNotEmpty) {
      rows.add(
        _PlannerSection(
          title: 'Completed',
          color: Theme.of(context).colorScheme.outline,
          tasks: sections.completed,
          gapBefore: true,
        ),
      );
    }

    final itemCount = rows.fold<int>(1, (count, row) => count + row.itemCount);

    return ListView.builder(
      padding: const EdgeInsets.all(AppDimens.screenPadding),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        var rowIndex = index;
        for (final section in rows) {
          if (rowIndex >= section.itemCount) {
            rowIndex -= section.itemCount;
            continue;
          }

          if (section.gapBefore) {
            if (rowIndex == 0) {
              return const SizedBox(height: AppDimens.sectionGap);
            }
            rowIndex--;
          }
          if (rowIndex == 0) {
            return _SectionHeader(title: section.title, color: section.color);
          }
          rowIndex--;
          if (section.showEmptyState) {
            return const _EmptyPlanner();
          }
          return _buildTile(section.tasks[rowIndex]);
        }

        return const SizedBox(height: 80);
      },
    );
  }

  Widget _buildTile(Task task) {
    final today = DateTime.now();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.listItemGap),
      child: TaskTile(
        title: task.title,
        notes: task.notes,
        isCompleted: task.isCompleted,
        isOverdue: task.isOverdueOn(today),
        dueLabel: _dueLabel(task),
        onComplete: () => _toggleComplete(task),
        onTap: () => _openEditTaskForm(task),
        onEdit: () => _openEditTaskForm(task),
        onDelete: () => _deleteTask(task),
      ),
    );
  }

  String _dueLabel(Task task) {
    final due = task.dueDate;
    if (due == null) {
      return 'No due date';
    }
    return _dueDateFormat.format(due);
  }

  void _toggleComplete(Task task) {
    final notifier = ref.read(plannerProvider.notifier);
    final now = DateTime.now();
    if (task.isCompleted) {
      notifier.reopenTask(id: task.id, now: now);
      _showSnack(task.isCompleted ? 'Task reopened' : 'Task completed');
    } else {
      notifier.completeTask(id: task.id, completedAt: now);
      _showSnack(task.isCompleted ? 'Task reopened' : 'Task completed');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _deleteTask(Task task) {
    ref.read(plannerProvider.notifier).deleteTask(task.id);
  }

  Future<void> _openNewTaskForm() async {
    final result = await context.push<TaskFormResult>('/task/new');

    if (result == null || !mounted) {
      return;
    }

    await ref
        .read(plannerProvider.notifier)
        .createTask(
          title: result.title,
          notes: result.notes ?? '',
          dueDate: result.dueDate,
        );

    if (!mounted) {
      return;
    }
    _showSnack('Task "${result.title}" created');
  }

  Future<void> _openEditTaskForm(Task task) async {
    final result = await context.push<TaskFormResult>(
      '/task/${task.id}/edit',
      extra: TaskFormArgs(
        title: task.title,
        notes: task.notes.isEmpty ? null : task.notes,
        dueDate: task.dueDate,
      ),
    );

    if (result == null || !mounted) {
      return;
    }

    await ref
        .read(plannerProvider.notifier)
        .updateTask(
          id: task.id,
          title: result.title,
          notes: result.notes ?? '',
          dueDate: result.dueDate,
        );

    if (!mounted) {
      return;
    }
    _showSnack('Task "${result.title}" updated');
  }
}

class _PlannerStreakAction extends ConsumerWidget {
  const _PlannerStreakAction();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakAsync = ref.watch(streakProvider);
    return streakAsync.when(
      data: (streak) => StreakBadge(streak: streak.currentStreak),
      loading: () => const StreakBadge(streak: 0),
      error: (_, _) => const StreakBadge(streak: 0),
    );
  }
}

class _PlannerSection {
  const _PlannerSection({
    required this.title,
    required this.color,
    required this.tasks,
    this.gapBefore = false,
    this.showEmptyState = false,
  });

  final String title;
  final Color color;
  final List<Task> tasks;
  final bool gapBefore;
  final bool showEmptyState;

  int get itemCount =>
      (gapBefore ? 1 : 0) + 1 + (showEmptyState ? 1 : tasks.length);
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.sm),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyPlanner extends StatelessWidget {
  const _EmptyPlanner();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppDimens.xl),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(color: colorScheme.outline),
      ),
      child: Column(
        children: [
          Icon(Icons.event_available, size: 48, color: colorScheme.primary),
          const SizedBox(height: AppDimens.md),
          Text('No tasks yet', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppDimens.sm),
          Text(
            'Add your first task to start planning.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colorScheme.onSurface.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.xl),
        child: Text('Something went wrong: $message'),
      ),
    );
  }
}
