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
    bool _isSelectionMode = false;
    final Set<Note> _selectedNotes = {};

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

    void _enterSelectionMode() {
      setState(() {
        _isSelectionMode = true;
      });
    }

    void _exitSelectionMode() {
      setState(() {
        _isSelectionMode = false;
        _selectedNotes.clear();
      });
    }

    void _toggleNoteSelection(Note note) {
      setState(() {
        if (_selectedNotes.contains(note)) {
          _selectedNotes.remove(note);
          if (_selectedNotes.isEmpty) {
            _exitSelectionMode();
          }
        } else {
          _selectedNotes.add(note);
        }
      });
    }

    void _archiveSelectedNotes() async {
      for (var note in _selectedNotes) {
        await DatabaseHelper.instance.toggleArchiveStatus(note.id!, true);
      }
      _exitSelectionMode();
      _refreshNotes();
    }

    void _deleteSelectedNotes() async {
      for (var note in _selectedNotes) {
        await DatabaseHelper.instance.deleteNote(note.id!);
      }
      _exitSelectionMode();
      _refreshNotes();
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: const Color(0xFF000000),
        appBar: HomeAppBar(
          isSelectionMode: _isSelectionMode,
          selectionCount: _selectedNotes.length,
          onArchivePressed: () async {
            final isAuthenticated = await LocalAuthService.authenticate();
            if (isAuthenticated) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ArchivePage()),
              ).then((_) => _refreshNotes());
            }
          },
          onExitSelectionMode: _exitSelectionMode,
          onArchiveSelected: _archiveSelectedNotes,
          onDeleteSelected: _deleteSelectedNotes,
        ),
        body: HomePageBody(
          notes: _notes,
          selectedSort: _selectedSort,
          isNameAsc: _isNameAsc,
          selectedDateRange: _selectedDateRange,
          selectedCategory: _selectedCategory,
          isSelectionMode: _isSelectionMode,
          selectedNotes: _selectedNotes,
          onSortChange: (sort) => setState(() => _selectedSort = sort),
          onSortOrderChange: (isAsc) => setState(() => _isNameAsc = isAsc),
          onDateRangeChange: (dateRange) =>
              setState(() => _selectedDateRange = dateRange),
          onCategoryChange: (category) =>
              setState(() => _selectedCategory = category),
          onClearFilters: _clearFilters,
          onDeleteNote: _deleteNote,
          onArchiveNote: _archiveNote,
          onRefresh: _refreshNotes,
          onEnterSelectionMode: _enterSelectionMode,
          onToggleNoteSelection: _toggleNoteSelection,
        ),
        floatingActionButton: _isSelectionMode
            ? null
            : FloatingActionButton(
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

class HomePageBody extends StatelessWidget {
  final Future<List<Note>> notes;
  final String selectedSort;
  final bool isNameAsc;
  final DateTimeRange? selectedDateRange;
  final String? selectedCategory;
  final bool isSelectionMode;
  final Set<Note> selectedNotes;
  final ValueChanged<String> onSortChange;
  final ValueChanged<bool> onSortOrderChange;
  final ValueChanged<DateTimeRange?> onDateRangeChange;
  final ValueChanged<String?> onCategoryChange;
  final VoidCallback onClearFilters;
  final Function(Note) onDeleteNote;
  final Function(Note) onArchiveNote;
  final VoidCallback onRefresh;
  final VoidCallback onEnterSelectionMode;
  final Function(Note) onToggleNoteSelection;

  const HomePageBody({
    super.key,
    required this.notes,
    required this.selectedSort,
    required this.isNameAsc,
    required this.selectedDateRange,
    required this.selectedCategory,
    required this.isSelectionMode,
    required this.selectedNotes,
    required this.onSortChange,
    required this.onSortOrderChange,
    required this.onDateRangeChange,
    required this.onCategoryChange,
    required this.onClearFilters,
    required this.onDeleteNote,
    required this.onArchiveNote,
    required this.onRefresh,
    required this.onEnterSelectionMode,
    required this.onToggleNoteSelection,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<Note>>(
        future: notes,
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

            if (selectedDateRange != null) {
              notes = notes.where((note) {
                final date = note.createdAt;
                return date.isAfter(selectedDateRange!.start
                        .subtract(const Duration(days: 1))) &&
                    date.isBefore(
                        selectedDateRange!.end.add(const Duration(days: 1)));
              }).toList();
            }

            if (selectedCategory != null) {
              notes = notes.where((note) {
                final categoryName = categoryNames[note.categoryId];
                return categoryName == selectedCategory;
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
                    selectedSort: selectedSort,
                    isNameAsc: isNameAsc,
                    selectedDateRange: selectedDateRange,
                    selectedCategory: selectedCategory,
                    onSortChange: onSortChange,
                    onSortOrderChange: onSortOrderChange,
                    onDateRangeChange: onDateRangeChange,
                    onCategoryChange: onCategoryChange,
                    onClearFilters: onClearFilters,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: NoteGrid(
                      notes: notes,
                      selectedSort: selectedSort,
                      isNameAsc: isNameAsc,
                      onDelete: onDeleteNote,
                      onArchive: onArchiveNote,
                      onRefresh: onRefresh,
                      isSelectionMode: isSelectionMode,
                      selectedNotes: selectedNotes,
                      onEnterSelectionMode: onEnterSelectionMode,
                      onToggleNoteSelection: onToggleNoteSelection,
                    ),
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}