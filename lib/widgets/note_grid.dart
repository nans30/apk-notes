import 'package:flutter/material.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/pages/note_detail_page.dart';
import 'package:memory_apk/widgets/note_card.dart';
import 'package:local_auth/local_auth.dart';

class NoteGrid extends StatelessWidget {
  final List<Note> notes;
  final String selectedSort;
  final bool isNameAsc;
  final Function(Note) onDelete;
  final Function(Note) onArchive;
  final Function() onRefresh;

  const NoteGrid({
    super.key,
    required this.notes,
    required this.selectedSort,
    required this.isNameAsc,
    required this.onDelete,
    required this.onArchive,
    required this.onRefresh,
  });

  Future<bool> _authenticate(BuildContext context) async {
    final auth = LocalAuthentication();
    try {
      final isAvailable =
          await auth.canCheckBiometrics && await auth.isDeviceSupported();
      if (!isAvailable) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Biometrik tidak tersedia di perangkat ini')),
        );
        return false;
      }

      final authenticated = await auth.authenticate(
        localizedReason: 'Silakan autentikasi untuk membuka catatan terkunci',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );

      return authenticated;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Autentikasi gagal: $e')),
      );
      return false;
    }
  }

  void _onArchivePressed(BuildContext context, Note note) async {
    if (note.isLocked == 1) {
      final isAuthenticated = await _authenticate(context);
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

        return NoteCard(
          note: note,
          onTap: () async {
            if (note.isLocked == 1) {
              final isAuthenticated = await _authenticate(context);
              if (!isAuthenticated) return;
            }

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
                title: const Text('Actions'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.archive),
                      title: const Text('Archive'),
                      onTap: () {
                        Navigator.pop(context);
                        _onArchivePressed(context, note);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete),
                      title: const Text('Delete'),
                      onTap: () {
                        Navigator.pop(context);
                        onDelete(note);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          onArchivePressed: () => _onArchivePressed(context, note),
        );
      },
    );
  }
}
