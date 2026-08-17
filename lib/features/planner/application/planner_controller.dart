import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/planner_models.dart';

class PlannerState {
  const PlannerState({this.tasks = const []});

  final List<PlannerTask> tasks;

  List<LogEntry> get logEntries {
    final completed = tasks
        .where((task) => task.isCompleted && task.completedAt != null)
        .toList()
      ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

    return completed.map((task) {
      return LogEntry(
        taskId: task.id,
        title: task.title,
        completedAt: task.completedAt!,
        notes: task.notes.isEmpty ? null : task.notes,
      );
    }).toList();
  }
}

class PlannerNotifier extends Notifier<PlannerState> {
  static final _initialTasks = <PlannerTask>[
    PlannerTask(
      id: 1,
      title: 'Review project plan',
      notes: 'Check milestones',
      isCompleted: false,
      isOverdue: true,
      dueDate: null,
    ),
    PlannerTask(
      id: 2,
      title: 'Write daily log',
      notes: '',
      isCompleted: false,
      isOverdue: false,
      dueDate: null,
    ),
    PlannerTask(
      id: 3,
      title: 'Prepare weekly stats',
      notes: 'Summarize progress',
      isCompleted: false,
      isOverdue: false,
      dueDate: null,
    ),
  ];

  @override
  PlannerState build() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return PlannerState(
      tasks: _initialTasks.map((task) {
        if (task.id == 1) {
          return task.copyWith(dueDate: today.subtract(const Duration(days: 1)));
        }
        if (task.id == 2) {
          return task.copyWith(dueDate: today);
        }
        if (task.id == 3) {
          return task.copyWith(dueDate: today.add(const Duration(days: 1)));
        }
        return task;
      }).toList(),
    );
  }

  void toggleComplete(int taskId) {
    final tasks = state.tasks;
    final index = tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) {
      return;
    }

    final task = tasks[index];
    final wasCompleted = task.isCompleted;
    final now = DateTime.now();

    final updated = List<PlannerTask>.from(tasks);
    updated[index] = PlannerTask(
      id: task.id,
      title: task.title,
      notes: task.notes,
      isCompleted: !wasCompleted,
      isOverdue: task.isOverdue,
      dueDate: task.dueDate,
      completedAt: wasCompleted ? null : now,
    );

    state = PlannerState(tasks: updated);
  }

  void addTask({
    required String title,
    String? notes,
    DateTime? dueDate,
  }) {
    final task = PlannerTask(
      id: DateTime.now().millisecondsSinceEpoch,
      title: title,
      notes: notes ?? '',
      isCompleted: false,
      isOverdue: false,
      dueDate: dueDate,
    );

    state = PlannerState(tasks: [...state.tasks, task]);
  }

  void updateTask({
    required int taskId,
    required String title,
    String? notes,
    DateTime? dueDate,
  }) {
    final tasks = state.tasks;
    final index = tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) {
      return;
    }

    final updated = List<PlannerTask>.from(tasks);
    updated[index] = PlannerTask(
      id: taskId,
      title: title,
      notes: notes ?? '',
      isCompleted: tasks[index].isCompleted,
      isOverdue: tasks[index].isOverdue,
      dueDate: dueDate,
      completedAt: tasks[index].completedAt,
    );

    state = PlannerState(tasks: updated);
  }

  void deleteTask(int taskId) {
    state = PlannerState(
      tasks: state.tasks.where((task) => task.id != taskId).toList(),
    );
  }
}

final plannerProvider =
    NotifierProvider<PlannerNotifier, PlannerState>(PlannerNotifier.new);
