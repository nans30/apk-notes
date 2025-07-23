class Note {
  final int? id;
  final String title;
  final String content;
  final int categoryId;
  final String? imagePath;
  final String? audioPath;
  final DateTime createdAt;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.imagePath,
    this.audioPath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'categoryId': categoryId,
      'imagePath': imagePath,
      'audioPath': audioPath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      categoryId: map['categoryId'],
      imagePath: map['imagePath'],
      audioPath: map['audioPath'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
