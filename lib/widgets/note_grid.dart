import 'package:flutter/material.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/pages/note_detail_page.dart';
import 'package:memory_apk/widgets/note_card.dart';
import 'package:memory_apk/services/local_auth_service.dart';

class NoteGrid extends StatelessWidget {
  final List<Note> notes;
  final String selectedSort;
  final bool isNameAsc;
  final Function(Note) onDelete;
  final Function(Note) onArchive;
  final Function() onRefresh;
  final bool isSelectionMode;
  final Set<Note> selectedNotes;
  final VoidCallback onEnterSelectionMode;
  final Function(Note) onToggleNoteSelection;

  const NoteGrid({
    super.key,
    required this.notes,
    required this.selectedSort,
    required this.isNameAsc,
    required this.onDelete,
    required this.onArchive,
    required this.onRefresh,
    required this.isSelectionMode,
    required this.selectedNotes,
    required this.onEnterSelectionMode,
    required this.onToggleNoteSelection,
  });

  void _onArchivePressed(BuildContext context, Note note) async {
    if (note.isLocked == 1) {
      final isAuthenticated = await LocalAuthService.authenticate();
      if (!isAuthenticated) return;
    }

    onArchive(note);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan diarsipkan')),
    );

    onRefresh();
  }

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
        final isSelected = selectedNotes.contains(note);

        return NoteCard(
          note: note,
          isSelected: isSelected,
          onTap: () async {
            if (isSelectionMode) {
              onToggleNoteSelection(note);
            } else {
              if (note.isLocked == 1) {
                final isAuthenticated = await LocalAuthService.authenticate();
                if (!isAuthenticated) return;
              }

              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NoteDetailPage(note: note)),
              );
              onRefresh();
            }
          },
          onLongPress: () {
            if (!isSelectionMode) {
              onEnterSelectionMode();
              onToggleNoteSelection(note);
            }
          },
          onArchivePressed: () => _onArchivePressed(context, note),
        );
      },
    );
  }
}
