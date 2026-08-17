import '../../../core/utils/app_date_utils.dart';

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.notes,
    required this.dueDate,
    required this.isCompleted,
    required this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String notes;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool isOverdueOn(DateTime today) {
    final due = dueDate;
    if (due == null || isCompleted) {
      return false;
    }
    return AppDateUtils.daysBetween(AppDateUtils.startOfDay(due), today) > 0;
  }

  Task copyWith({
    String? title,
    String? notes,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
