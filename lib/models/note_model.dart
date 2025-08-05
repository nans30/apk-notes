class Note {
  final int? id;
  final String title;
  final String content;
  final int categoryId;
  final String? imagePath;
  final String? audioPath;
  final DateTime createdAt;
  final String? backgroundImagePath;
  final bool isArchived;
  final bool isLocked; // Tambahkan properti ini

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.categoryId,
    this.imagePath,
    this.audioPath,
    required this.createdAt,
    this.backgroundImagePath,
    this.isArchived = false,
    this.isLocked = false, // Tambahkan default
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
      'backgroundImagePath': backgroundImagePath,
      'is_archived': isArchived ? 1 : 0,
      'is_locked': isLocked ? 1 : 0, // Tambahkan ke map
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
      backgroundImagePath: map['backgroundImagePath'],
      isArchived: map['is_archived'] == 1,
      isLocked: map['is_locked'] == 1, 
    );
  }
}
