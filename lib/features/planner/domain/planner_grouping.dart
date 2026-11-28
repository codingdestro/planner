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

    final overdue = <Task>[];
    final todayTasks = <Task>[];
    final upcoming = <Task>[];
    final completed = <Task>[];

    for (final task in tasks) {
      if (task.isCompleted) {
        final completedAt = task.completedAt;
        if (completedAt != null && _isSameDay(completedAt, today)) {
          completed.add(task);
        }
        continue;
      }

      final due = task.dueDate;
      if (due == null) {
        todayTasks.add(task);
        continue;
      }

      final dueDay = AppDateUtils.startOfDay(due);
      if (dueDay.isBefore(today)) {
        overdue.add(task);
      } else if (dueDay.isAfter(today)) {
        upcoming.add(task);
      } else {
        todayTasks.add(task);
      }
    }

    overdue.sort((a, b) => _compareNullable(a.dueDate, b.dueDate));
    todayTasks.sort(_compareTask);
    upcoming.sort(_compareTask);
    completed.sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

    return PlannerSections(
      overdue: overdue,
      today: todayTasks,
      upcoming: upcoming,
      completed: completed,
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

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
