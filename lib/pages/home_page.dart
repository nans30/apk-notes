import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:memory_apk/pages/note_detail_page.dart';
import 'package:memory_apk/widgets/navbar.dart';
import 'package:memory_apk/pages/chose_category_page.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/utils/category_helper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Note>> _notes;
  final AudioPlayer _audioPlayer = AudioPlayer();

  final Map<String, Color> categoryColors = {
    'Interesting Idea': const Color(0xFF6A3EA1),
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
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FB),
      body: SafeArea(
        child: FutureBuilder<List<Note>>(
          future: _notes,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                  child: Text("Terjadi kesalahan: ${snapshot.error}"));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30.0),
                    child: Image.asset(
                      'assets/image/model1.png',
                      height: 220,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'no notes yet',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40.0),
                    child: Text(
                      'Every big step starts with a small step.\nNote your first idea and start your journey!',
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            } else {
              final notes = snapshot.data!;
              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF6A3EA1),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(2),
                        bottomRight: Radius.circular(2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                "Get your Note Today!",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Image.asset(
                          'assets/image/model2.png',
                          height: 100,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ListView.builder(
                        itemCount: notes.length,
                        padding: const EdgeInsets.only(
                            top: 16, left: 8, right: 8, bottom: 120),
                        itemBuilder: (context, index) {
                          final note = notes[index];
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
                                    builder: (_) => NoteDetailPage(note: note)),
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
                                      onPressed: () async {
                                        await DatabaseHelper.instance
                                            .deleteNote(note.id!);
                                        Navigator.pop(context);
                                        _refreshNotes();
                                      },
                                      child: const Text('Hapus'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header bar: Icon kategori, judul, dan icon media
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          note.title,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if ((note.imagePath != null &&
                                              note.imagePath!.isNotEmpty) ||
                                          (note.audioPath != null &&
                                              note.audioPath!.isNotEmpty))
                                        Row(
                                          children: [
                                            if (note.imagePath != null &&
                                                note.imagePath!.isNotEmpty)
                                              const Icon(Icons.image_rounded,
                                                  size: 18, color: Colors.grey),
                                            if (note.audioPath != null &&
                                                note.audioPath!.isNotEmpty)
                                              const Padding(
                                                padding:
                                                    EdgeInsets.only(left: 4),
                                                child: Icon(Icons.mic,
                                                    size: 18,
                                                    color: Colors.grey),
                                              ),
                                          ],
                                        ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  // Isi catatan
                                  Text(
                                    note.content,
                                    style: const TextStyle(
                                        fontSize: 14, color: Colors.black87),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  const SizedBox(height: 14),

                                  // Kategori
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6A3EA1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      categoryName,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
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
        backgroundColor: const Color(0xFF6D2DB7),
        child: const Icon(Icons.add, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const Navbar(),
    );
  }
}
