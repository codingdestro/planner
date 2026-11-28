class Note {
  const Note({
    required this.id,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
}
