import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:memory_apk/pages/note_detail_page.dart';

import 'package:memory_apk/pages/chose_category_page.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/utils/category_helper.dart';
import 'package:intl/intl.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Note>> _notes;
  final AudioPlayer _audioPlayer = AudioPlayer();

  final Map<String, Color> categoryColors = {
    'Interesting Idea': const Color(0xFFFFAB91),
    'Buying Something': const Color(0xFFFFE082),
    'Goals': const Color(0xFFF8C715),
    'Guidance': const Color(0xFFCE3A54),
    'Routine Tasks': const Color(0xFFDEDC52),
  };

  final Map<String, IconData> categoryIcons = {
    'Interesting Idea': Icons.lightbulb_outline,
    'Buying Something': Icons.shopping_cart_outlined,
    'Goals': Icons.flag_outlined,
    'Guidance': Icons.menu_book_outlined,
    'Routine Tasks': Icons.check_box_outlined,
  };

  String _selectedSort = 'Date';

  @override
  void initState() {
    super.initState();
    _refreshNotes();
  }

  void _refreshNotes() {
    setState(() {
      _notes = DatabaseHelper.instance.getNotes();
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playAudio(String path) async {
    try {
      await _audioPlayer.setFilePath(path);
      _audioPlayer.play();
    } catch (e) {}
  }

  void _deleteNote(Note note) async {
    await DatabaseHelper.instance.deleteNote(note.id!);
    _refreshNotes();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Note deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            _undoDelete(note);
          },
        ),
      ),
    );
  }

  void _undoDelete(Note note) async {
    await DatabaseHelper.instance.insertNote(note);
    _refreshNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: SafeArea(
        child: FutureBuilder<List<Note>>(
          future: _notes,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Text(
                  "Terjadi kesalahan: ${snapshot.error}",
                  style: const TextStyle(color: Colors.white),
                ),
              );
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30.0),
                    child: Image.asset('assets/image/model1.png', height: 220),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'no notes yet',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40.0),
                    child: Text(
                      'Every big step starts with a small step.\nNote your first idea and start your journey!',
                      style: TextStyle(fontSize: 14, color: Colors.white54),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            } else {
              final notes = snapshot.data!;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Welcome back,',
                                style: TextStyle(
                                    fontSize: 14, color: Colors.white54),
                              ),
                              Text(
                                'Your Notes',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.search, color: Colors.white),
                          onPressed: () {},
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings, color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  const Center(
                    child: SizedBox(
                      width: 320, // atur lebar divider
                      child: Divider(
                        color: Color.fromARGB(255, 255, 255, 255),
                        thickness: 0.3,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        OutlinedButton(
                          onPressed: () =>
                              setState(() => _selectedSort = 'Name'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _selectedSort == 'Name'
                                ? const Color(0xFFFB6A00)
                                : Colors.transparent,
                            side: const BorderSide(color: Color(0xFFFB6A00)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Row(
                            children: const [
                              Text(
                                'Name',
                                style: TextStyle(color: Colors.white),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.swap_vert, // icon atas bawah gabung
                                color: Colors.white,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: () =>
                              setState(() => _selectedSort = 'Date'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _selectedSort == 'Date'
                                ? const Color(0xFFFB6A00)
                                : Colors.transparent,
                            side: const BorderSide(color: Color(0xFFFB6A00)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Row(
                            children: const [
                              Text(
                                'Date',
                                style: TextStyle(color: Colors.white),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.calendar_today, // icon tanggal
                                color: Colors.white,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: GridView.builder(
                        itemCount: notes.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.95,
                        ),
                        itemBuilder: (context, index) {
                          final sortedNotes = [...notes];
                          sortedNotes.sort((a, b) {
                            if (_selectedSort == 'Name') {
                              return a.title.compareTo(b.title);
                            } else {
                              return b.createdAt.compareTo(a.createdAt);
                            }
                          });

                          final note = sortedNotes[index];
                          final categoryName =
                              categoryNames[note.categoryId] ?? 'Unknown';
                          final color = categoryColors[categoryName] ??
                              Colors.grey.shade300;
                          final icon = categoryIcons[categoryName] ??
                              Icons.note_outlined;

                          return GestureDetector(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NoteDetailPage(note: note),
                                ),
                              );
                              _refreshNotes();
                            },
                            onLongPress: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Hapus Catatan?'),
                                  content: const Text(
                                      'Apakah Anda yakin ingin menghapus catatan ini?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('Batal'),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        _deleteNote(note);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('Hapus'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: color,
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
                                      color: Colors.black,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 10),
                                  Expanded(
                                    child: Text(
                                      note.content,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black87,
                                      ),
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    DateFormat('MMM dd, yyyy')
                                        .format(note.createdAt),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChooseCategoryPage()),
          );
          _refreshNotes();
        },
        backgroundColor: const Color(0xFFFB6A00),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}
