import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/utils/category_helper.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final categoryName = categoryNames[note.categoryId] ?? 'Unknown';

    // Warna teks note (bukan background)
    final textColor =
        note.color != null ? Color(int.parse(note.color!)) : Colors.white;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E), // Tetap dark background
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: MarkdownBody(
                data: note.content,
                styleSheet:
                    MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                  p: TextStyle(
                      fontSize: 13, color: Colors.white.withOpacity(0.85)),
                  checkbox: TextStyle(color: Colors.white.withOpacity(0.85)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              DateFormat('MMM dd, yyyy').format(note.createdAt),
              style: TextStyle(
                  fontSize: 11, color: Colors.white54.withOpacity(0.7)),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: categoryColors[categoryName] ?? Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                categoryName,
                style: const TextStyle(fontSize: 10, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
