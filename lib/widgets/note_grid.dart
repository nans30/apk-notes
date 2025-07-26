
import 'package:flutter/material.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/pages/note_detail_page.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:memory_apk/widgets/note_card.dart';

class NoteGrid extends StatelessWidget {
  final List<Note> notes;
  final String selectedSort;
  final bool isNameAsc;
  final Function(Note) onDelete;
  final Function() onRefresh;

  const NoteGrid({
    super.key,
    required this.notes,
    required this.selectedSort,
    required this.isNameAsc,
    required this.onDelete,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final sortedNotes = [...notes];
    sortedNotes.sort((a, b) {
      if (selectedSort == 'Name') {
        return isNameAsc
            ? a.title.compareTo(b.title)
            : b.title.compareTo(a.title);
      } else {
        return b.createdAt.compareTo(a.createdAt);
      }
    });

    return GridView.builder(
      itemCount: sortedNotes.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final note = sortedNotes[index];
        return NoteCard(
          note: note,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NoteDetailPage(note: note)),
            );
            onRefresh();
          },
          onLongPress: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Hapus Catatan?'),
                content: const Text('Apakah Anda yakin ingin menghapus catatan ini?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal')),
                  TextButton(
                      onPressed: () {
                        onDelete(note);
                        Navigator.pop(context);
                      },
                      child: const Text('Hapus')),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
