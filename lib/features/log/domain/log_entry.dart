import '../../tags/domain/tag.dart';

class LogEntry {
  const LogEntry({
    required this.id,
    required this.taskId,
    required this.title,
    required this.completedAt,
    required this.durationMinutes,
    required this.notes,
    this.tag,
  });

  final int id;
  final int? taskId;
  final String title;
  final DateTime completedAt;
  final int? durationMinutes;
  final String? notes;
  final Tag? tag;
}
