import 'package:flutter/material.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:memory_apk/widgets/note_card.dart';
import 'package:memory_apk/pages/note_detail_page.dart';
import 'package:memory_apk/services/local_auth_service.dart';

class ArchivePage extends StatefulWidget {
  const ArchivePage({super.key});

  @override
  State<ArchivePage> createState() => _ArchivePageState();
}

class _ArchivePageState extends State<ArchivePage> {
  late Future<List<Note>> _archivedNotes;

  @override
  void initState() {
    super.initState();
    _refreshArchivedNotes();
  }

  void _refreshArchivedNotes() {
    setState(() {
      _archivedNotes = DatabaseHelper.instance.getArchivedNotes();
    });
  }

  void _unarchiveNote(Note note) async {
    await DatabaseHelper.instance.toggleArchiveStatus(note.id!, false);
    _refreshArchivedNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        title: const Text('Archived Notes'),
      ),
      body: FutureBuilder<List<Note>>(
        future: _archivedNotes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No archived notes.'));
          } else {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.95,
                ),
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final note = snapshot.data![index];
                  return NoteCard(
                    note: note,
                    isSelected: false,
                    onTap: () async {
                      final isAuthenticated = await LocalAuthService.authenticate();
                      if (isAuthenticated) {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NoteDetailPage(note: note, isReadOnly: true),
                          ),
                        );
                        _refreshArchivedNotes();
                      }
                    },
                    onLongPress: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Unarchive Note'),
                          content: const Text(
                              'Are you sure you want to unarchive this note?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                _unarchiveNote(note);
                                Navigator.pop(context);
                              },
                              child: const Text('Unarchive'),
                            ),
                          ],
                        ),
                      );
                    },
                    onArchivePressed: () {},
                  );
                },
              ),
            );
          }
        },
      ),
      backgroundColor: const Color(0xFF000000),
    );
  }
}
