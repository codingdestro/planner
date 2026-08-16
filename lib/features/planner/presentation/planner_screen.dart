import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../shared/widgets/streak_badge.dart';
import '../../../shared/widgets/task_tile.dart';
import 'task_form_screen.dart';

class _PlannerTask {
  _PlannerTask({
    required this.id,
    required this.title,
    required this.notes,
    required this.isCompleted,
    required this.isOverdue,
    required this.dueDate,
  });

  final int id;
  String title;
  String notes;
  bool isCompleted;
  bool isOverdue;
  DateTime? dueDate;

  String get dueLabel {
    if (dueDate == null) {
      return 'No due date';
    }
    return DateFormat('MMM d').format(dueDate!);
  }
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final List<_PlannerTask> _tasks = [
    _PlannerTask(
      id: 1,
      title: 'Review project plan',
      notes: 'Check milestones',
      isCompleted: false,
      isOverdue: true,
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
    ),
    _PlannerTask(
      id: 2,
      title: 'Write daily log',
      notes: '',
      isCompleted: false,
      isOverdue: false,
      dueDate: DateTime.now(),
    ),
    _PlannerTask(
      id: 3,
      title: 'Prepare weekly stats',
      notes: 'Summarize progress',
      isCompleted: false,
      isOverdue: false,
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final overdue = _tasks.where((task) => task.isOverdue && !task.isCompleted).toList();
    final today = _tasks.where((task) => !task.isOverdue && !task.isCompleted).toList();
    final completed = _tasks.where((task) => task.isCompleted).toList();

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

  Widget _buildTile(_PlannerTask task) {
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

  void _toggleComplete(_PlannerTask task) {
    setState(() {
      task.isCompleted = !task.isCompleted;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(task.isCompleted ? 'Task completed' : 'Task reopened'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteTask(_PlannerTask task) {
    setState(() {
      _tasks.remove(task);
    });
  }

  Future<void> _openNewTaskForm() async {
    final result = await context.push<TaskFormResult>('/task/new');

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _tasks.add(
        _PlannerTask(
          id: DateTime.now().millisecondsSinceEpoch,
          title: result.title,
          notes: result.notes ?? '',
          isCompleted: false,
          isOverdue: false,
          dueDate: result.dueDate,
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Task "${result.title}" created')),
    );
  }

  Future<void> _openEditTaskForm(_PlannerTask task) async {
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

    setState(() {
      task.title = result.title;
      task.notes = result.notes ?? '';
      task.dueDate = result.dueDate;
    });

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
