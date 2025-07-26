
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/utils/category_helper.dart';

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const NoteCard({super.key, 
    required this.note,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final categoryName = categoryNames[note.categoryId] ?? 'Unknown';
    final noteColor = note.color != null
        ? Color(int.parse(note.color!))
        : categoryColors[categoryName] ?? Colors.grey.shade300;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E), // default dark card
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: MarkdownBody(
                data: note.content,
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                    .copyWith(
                  p: const TextStyle(fontSize: 13, color: Colors.white70),
                  checkbox: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              DateFormat('MMM dd, yyyy').format(note.createdAt),
              style: const TextStyle(fontSize: 11, color: Colors.white54),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: noteColor,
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
