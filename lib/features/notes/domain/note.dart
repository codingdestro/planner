import '../../tags/domain/tag.dart';

class Note {
  const Note({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
  });

  final int id;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Tag> tags;

  String get heading {
    for (final line in body.split('\n')) {
      final text = line.trim().replaceFirst(RegExp(r'^#{1,6}\s*'), '');
      if (text.isNotEmpty) {
        return text;
      }
    }
    return 'Untitled note';
  }
}
