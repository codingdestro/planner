import 'package:intl/intl.dart';

class PlannerTask {
  PlannerTask({
    required this.id,
    required this.title,
    required this.notes,
    required this.isCompleted,
    required this.isOverdue,
    required this.dueDate,
    this.completedAt,
  });

  final int id;
  final String title;
  final String notes;
  final bool isCompleted;
  final bool isOverdue;
  final DateTime? dueDate;
  final DateTime? completedAt;

  String get dueLabel {
    if (dueDate == null) {
      return 'No due date';
    }
    return DateFormat('MMM d').format(dueDate!);
  }

  PlannerTask copyWith({
    String? title,
    String? notes,
    bool? isCompleted,
    bool? isOverdue,
    DateTime? dueDate,
    DateTime? completedAt,
  }) {
    return PlannerTask(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      isOverdue: isOverdue ?? this.isOverdue,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

class LogEntry {
  LogEntry({
    required this.taskId,
    required this.title,
    required this.completedAt,
    this.durationMinutes,
    this.notes,
  });

  final int taskId;
  final String title;
  final DateTime completedAt;
  final int? durationMinutes;
  final String? notes;
}
