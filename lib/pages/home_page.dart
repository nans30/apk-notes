import 'package:flutter_markdown/flutter_markdown.dart';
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
    'Interesting Idea💡': Icons.lightbulb_outline,
    'Buying Something🛒': Icons.shopping_cart_outlined,
    'Goals✨': Icons.flag_outlined,
    'Guidance📚': Icons.menu_book_outlined,
    'Routine Tasks✅': Icons.check_box_outlined,
  };

  String _selectedSort = 'Date';
  bool _isNameAsc = true;
  DateTimeRange? _selectedDateRange;
  String? _selectedCategory;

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

  void _clearFilters() {
    setState(() {
      _selectedDateRange = null;
      _selectedCategory = null;
    });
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
              return const Center(
                child: Text(
                  "Terjadi kesalahan: \${snapshot.error}",
                  style: TextStyle(color: Colors.white),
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
              List<Note> notes = snapshot.data!;

              // Apply filters
              if (_selectedDateRange != null) {
                notes = notes.where((note) {
                  final date = note.createdAt;
                  return date.isAfter(_selectedDateRange!.start
                          .subtract(const Duration(days: 1))) &&
                      date.isBefore(
                          _selectedDateRange!.end.add(const Duration(days: 1)));
                }).toList();
              }

              if (_selectedCategory != null) {
                notes = notes.where((note) {
                  final categoryName = categoryNames[note.categoryId];
                  return categoryName == _selectedCategory;
                }).toList();
              }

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
                      width: 320,
                      child: Divider(
                          color: Color.fromARGB(255, 255, 255, 255),
                          thickness: 0.3),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              // Name Sort (A-Z / Z-A)
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  setState(() {
                                    _selectedSort = 'Name';
                                    _isNameAsc = value == 'A-Z';
                                  });
                                },
                                color: Colors.white,
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                      value: 'A-Z', child: Text('Sort A-Z')),
                                  PopupMenuItem(
                                      value: 'Z-A', child: Text('Sort Z-A')),
                                ],
                                child: OutlinedButton(
                                  onPressed: null,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: _selectedSort == 'Name'
                                        ? const Color(0xFFFB6A00)
                                        : Colors.transparent,
                                    side: const BorderSide(
                                        color: Color(0xFFFB6A00)),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('Name',
                                          style:
                                              TextStyle(color: Colors.white)),
                                      const SizedBox(width: 4),
                                      Icon(
                                        _isNameAsc
                                            ? Icons.arrow_upward
                                            : Icons.arrow_downward,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Date Range Picker (renamed to "Date" + icon)
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await showDateRangePicker(
                                    context: context,
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _selectedDateRange = picked;
                                      _selectedSort =
                                          ''; // optional: reset sort
                                    });
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: Color(0xFFFB6A00)),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                ),
                                icon: const Icon(Icons.calendar_today,
                                    color: Colors.white, size: 16),
                                label: const Text('Date',
                                    style: TextStyle(color: Colors.white)),
                              ),
                              const SizedBox(width: 8),

                              // Dropdown Category
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: const Color(0xFFFB6A00)),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    isDense: true,
                                    value: _selectedCategory,
                                    hint: const Text(
                                      'Categories',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 12),
                                    ),
                                    dropdownColor: Colors.black87,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 12),
                                    items: categoryNames.values.map((category) {
                                      return DropdownMenuItem(
                                        value: category,
                                        child: Text(category,
                                            style:
                                                const TextStyle(fontSize: 12)),
                                      );
                                    }).toList(),
                                    onChanged: (value) => setState(
                                        () => _selectedCategory = value),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Clear Filters button
                        if (_selectedDateRange != null ||
                            _selectedCategory != null)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: _clearFilters,
                              child: const Text(
                                'Clear Filters',
                                style: TextStyle(color: Colors.white70),
                              ),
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
                              return _isNameAsc
                                  ? a.title.compareTo(b.title)
                                  : b.title.compareTo(a.title);
                            } else {
                              return b.createdAt.compareTo(a.createdAt);
                            }
                          });

                          final note = sortedNotes[index];
                          final categoryName =
                              categoryNames[note.categoryId] ?? 'Unknown';

                          // Logika baru untuk menentukan warna
                          final Color noteColor;
                          if (note.color != null) {
                            noteColor = Color(int.parse(note.color!));
                          } else {
                            noteColor = categoryColors[categoryName] ??
                                Colors.grey.shade300;
                          }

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
                                        child: const Text('Batal')),
                                    TextButton(
                                        onPressed: () {
                                          _deleteNote(note);
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Hapus')),
                                  ],
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(
                                    0xFF1E1E1E), // default dark card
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
                                      styleSheet: MarkdownStyleSheet.fromTheme(
                                              Theme.of(context))
                                          .copyWith(
                                        p: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.white70),
                                        checkbox: const TextStyle(
                                            color: Colors.white70),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    DateFormat('MMM dd, yyyy')
                                        .format(note.createdAt),
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.white54),
                                  ),

                                  const SizedBox(height: 4),

                                  // Tambahkan label warna kategori di bawah tanggal
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: categoryColors[categoryName] ??
                                          Colors.grey,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      categoryName,
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.black),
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
