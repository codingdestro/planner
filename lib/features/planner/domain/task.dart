import '../../../core/utils/app_date_utils.dart';
import '../../tags/domain/tag.dart';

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
    this.dueMinutes,
    this.tags = const [],
  });

  final int id;
  final String title;
  final String notes;
  final DateTime? dueDate;
  final int? dueMinutes;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Tag> tags;

  DateTime? get dueAt {
    final due = dueDate;
    if (due == null) {
      return null;
    }
    final minutes = dueMinutes;
    if (minutes == null) {
      return DateTime(due.year, due.month, due.day);
    }
    return DateTime(due.year, due.month, due.day, minutes ~/ 60, minutes % 60);
  }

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
    int? dueMinutes,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Tag>? tags,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDate: dueDate ?? this.dueDate,
      dueMinutes: dueMinutes ?? this.dueMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
    );
  }
}
