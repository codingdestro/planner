import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../shared/widgets/streak_badge.dart';
import '../../../shared/widgets/task_tile.dart';
import '../application/planner_controller.dart';
import '../domain/planner_models.dart';
import 'task_form_screen.dart';

class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(plannerProvider).tasks;

    final overdue = tasks.where((task) => task.isOverdue && !task.isCompleted).toList();
    final today = tasks.where((task) => !task.isOverdue && !task.isCompleted).toList();
    final completed = tasks.where((task) => task.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Planner'),
            Text(
              'Today, ${DateFormat('MMM d').format(DateTime.now())}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppDimens.md),
            child: Center(child: StreakBadge(streak: 3)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimens.screenPadding),
        children: [
          if (overdue.isNotEmpty) ...[
            _SectionHeader(title: 'Overdue', color: Theme.of(context).colorScheme.error),
            ...overdue.map((task) => _buildTile(task)),
            const SizedBox(height: AppDimens.sectionGap),
          ],
          _SectionHeader(title: 'Today', color: Theme.of(context).colorScheme.primary),
          if (today.isEmpty && completed.isEmpty)
            const _EmptyPlanner()
          else ...[
            ...today.map((task) => _buildTile(task)),
          ],
          if (completed.isNotEmpty) ...[
            const SizedBox(height: AppDimens.sectionGap),
            _SectionHeader(title: 'Completed', color: Theme.of(context).colorScheme.outline),
            ...completed.map((task) => _buildTile(task)),
          ],
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewTaskForm(),
        tooltip: 'Add task',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTile(PlannerTask task) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.listItemGap),
      child: TaskTile(
        title: task.title,
        notes: task.notes,
        isCompleted: task.isCompleted,
        isOverdue: task.isOverdue,
        dueLabel: task.dueLabel,
        onComplete: () => _toggleComplete(task),
        onTap: () => _openEditTaskForm(task),
        onEdit: () => _openEditTaskForm(task),
        onDelete: () => _deleteTask(task),
      ),
    );
  }

  void _toggleComplete(PlannerTask task) {
    ref.read(plannerProvider.notifier).toggleComplete(task.id);
    final nowCompleted = !task.isCompleted;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(nowCompleted ? 'Task completed' : 'Task reopened'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteTask(PlannerTask task) {
    ref.read(plannerProvider.notifier).deleteTask(task.id);
  }

  Future<void> _openNewTaskForm() async {
    final result = await context.push<TaskFormResult>('/task/new');

    if (result == null || !mounted) {
      return;
    }

    ref.read(plannerProvider.notifier).addTask(
          title: result.title,
          notes: result.notes,
          dueDate: result.dueDate,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Task "${result.title}" created')),
    );
  }

  Future<void> _openEditTaskForm(PlannerTask task) async {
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

    ref.read(plannerProvider.notifier).updateTask(
          taskId: task.id,
          title: result.title,
          notes: result.notes,
          dueDate: result.dueDate,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Task "${result.title}" updated')),
    );
  }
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
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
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
          Text(
            'No tasks yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            'Add your first task to start planning.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
          ),
        ],
      ),
    );
  }
}
