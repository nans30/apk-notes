import 'package:flutter/material.dart';
import 'package:memory_apk/widgets/navbar.dart';
import 'package:memory_apk/pages/chose_category_page.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/utils/category_helper.dart';
import 'package:memory_apk/models/category_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Note>> _notes;

  // Warna untuk kategori
  final Map<String, Color> categoryColors = {
    'Interesting Idea': const Color(0xFF6A3EA1),
    'Buying Something': const Color(0xFFFFE082),
    'Goals': const Color(0xFFF8C715),
    'Guidance': const Color(0xFFCE3A54),
    'Routine Tasks': const Color(0xFFDEDC52),
  };

  // Ikon untuk kategori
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
    _notes = DatabaseHelper.instance.getNotes();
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
              // Empty state UI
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
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF6A3EA1),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12),
                        bottomRight: Radius.circular(12),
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

                  // Grid View of Notes
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: GridView.builder(
                        itemCount: notes.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                        itemBuilder: (context, index) {
                          final note = notes[index];

// Ambil nama kategori dari ID
                          final categoryName =
                              categoryNames[note.categoryId] ?? 'Unknown';

// Ambil warna dan ikon berdasarkan nama kategori
                          final color = categoryColors[categoryName] ??
                              Colors.grey.shade300;
                          final icon = categoryIcons[categoryName] ??
                              Icons.note_outlined;

// Atur background
                          final bgColor = index % 2 == 0
                              ? Colors.white
                              : color.withOpacity(0.1);

                          return Container(
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(icon, color: color, size: 24),
                                const SizedBox(height: 8),
                                Text(
                                  note.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                if (note.imagePath != null &&
                                    note.imagePath!.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      note.imagePath!,
                                      height: 80,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Expanded(
                                  child: Text(
                                    note.content,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black87,
                                    ),
                                    overflow: TextOverflow.fade,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    categoryNames[note.categoryId] ?? 'Unknown',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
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
          setState(() {
            _notes = DatabaseHelper.instance.getNotes();
          });
        },
        backgroundColor: const Color(0xFF6D2DB7),
        child: const Icon(Icons.add, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const Navbar(),
    );
  }
}
