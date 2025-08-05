  import 'package:flutter/material.dart';
  import 'package:memory_apk/pages/archive_page.dart';
  import 'package:memory_apk/pages/chose_category_page.dart';
  import 'package:memory_apk/services/database_helper.dart';
  import 'package:memory_apk/models/note_model.dart';
  import 'package:memory_apk/services/local_auth_service.dart';
  import 'package:memory_apk/utils/category_helper.dart';
  import 'package:memory_apk/widgets/empty_notes_view.dart';
  import 'package:memory_apk/widgets/filter_bar.dart';
  import 'package:memory_apk/widgets/home_app_bar.dart';
  import 'package:memory_apk/widgets/note_grid.dart';

  class HomePage extends StatefulWidget {
    const HomePage({super.key});

    @override
    State<HomePage> createState() => _HomePageState();
  }

  class _HomePageState extends State<HomePage> {
    late Future<List<Note>> _notes;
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

    void _archiveNote(Note note) async {
      await DatabaseHelper.instance.toggleArchiveStatus(note.id!, true);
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
        appBar: HomeAppBar(
          onArchivePressed: () async {
            final isAuthenticated = await LocalAuthService.authenticate();
            if (isAuthenticated) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ArchivePage()),
              ).then((_) => _refreshNotes());
            }
          },
        ),
        body: SafeArea(
          child: FutureBuilder<List<Note>>(
            future: _notes,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(
                  child: Text(
                    "An error occurred: ${snapshot.error}",
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const EmptyNotesView();
              } else {
                List<Note> notes = snapshot.data!;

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
                      child: FilterBar(
                        selectedSort: _selectedSort,
                        isNameAsc: _isNameAsc,
                        selectedDateRange: _selectedDateRange,
                        selectedCategory: _selectedCategory,
                        onSortChange: (sort) => setState(() => _selectedSort = sort),
                        onSortOrderChange: (isAsc) =>
                            setState(() => _isNameAsc = isAsc),
                        onDateRangeChange: (dateRange) =>
                            setState(() => _selectedDateRange = dateRange),
                        onCategoryChange: (category) =>
                            setState(() => _selectedCategory = category),
                        onClearFilters: _clearFilters,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: NoteGrid(
                          notes: notes,
                          selectedSort: _selectedSort,
                          isNameAsc: _isNameAsc,
                          onDelete: _deleteNote,
                          onArchive: _archiveNote,
                          onRefresh: _refreshNotes,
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