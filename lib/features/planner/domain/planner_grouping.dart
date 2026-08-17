import '../../../core/utils/app_date_utils.dart';
import 'task.dart';

class PlannerSections {
  const PlannerSections({
    required this.overdue,
    required this.today,
    required this.upcoming,
    required this.completed,
  });

  final List<Task> overdue;
  final List<Task> today;
  final List<Task> upcoming;
  final List<Task> completed;
}

abstract final class PlannerGrouping {
  static PlannerSections group(List<Task> tasks, DateTime now) {
    final today = AppDateUtils.startOfDay(now);

    final overdue = tasks
        .where((task) => task.isOverdueOn(today))
        .toList()
      ..sort((a, b) => _compareNullable(a.dueDate, b.dueDate));

    final todayTasks = tasks
        .where((task) {
          if (task.isCompleted) {
            return false;
          }
          final due = task.dueDate;
          return due == null || AppDateUtils.isSameDay(due, today);
        })
        .toList()
      ..sort(_compareTask);

    final upcoming = tasks
        .where((task) {
          if (task.isCompleted) {
            return false;
          }
          final due = task.dueDate;
          return due != null && AppDateUtils.daysBetween(today, AppDateUtils.startOfDay(due)) > 0;
        })
        .toList()
      ..sort(_compareTask);

    final completed = tasks
        .where((task) {
          final completedAt = task.completedAt;
          return task.isCompleted &&
              completedAt != null &&
              AppDateUtils.isSameDay(completedAt, today);
        })
        .toList()
      ..sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

    return PlannerSections(
      overdue: overdue,
      today: todayTasks,
      upcoming: upcoming,
      completed: completed,
    );
  }

  static int _compareTask(Task a, Task b) {
    final dueCompare = _compareNullable(a.dueDate, b.dueDate);
    if (dueCompare != 0) {
      return dueCompare;
    }
    return a.createdAt.compareTo(b.createdAt);
  }

  static int _compareNullable(DateTime? a, DateTime? b) {
    if (a == null && b == null) {
      return 0;
    }
    if (a == null) {
      return -1;
    }
    if (b == null) {
      return 1;
    }
    return a.compareTo(b);
  }
}
