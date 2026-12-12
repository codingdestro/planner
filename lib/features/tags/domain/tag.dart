class Tag {
  const Tag({
    required this.id,
    required this.title,
    required this.colorValue,
    required this.createdAt,
  });

  final int id;
  final String title;
  final int colorValue;
  final DateTime createdAt;

  Tag copyWith({String? title, int? colorValue}) => Tag(
    id: id,
    title: title ?? this.title,
    colorValue: colorValue ?? this.colorValue,
    createdAt: createdAt,
  );
}
