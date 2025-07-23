import 'package:flutter/material.dart';
import 'package:memory_apk/pages/add_note.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:memory_apk/models/category_model.dart';

class ChooseCategoryPage extends StatefulWidget {
  const ChooseCategoryPage({super.key});

  @override
  State<ChooseCategoryPage> createState() => _ChooseCategoryPageState();
}

class _ChooseCategoryPageState extends State<ChooseCategoryPage> {
  List<Category> _categories = [];

  final Map<String, Color> categoryColors = {
    'Interesting Idea': Color(0xFF6A3EA1),
    'Buying Something': Color(0xFF60D889),
    'Goals': Color(0xFFF8C715),
    'Guidance': Color(0xFFCE3A54),
    'Routine Tasks': Color(0xFFDEDC52),
  };

  final Map<String, IconData> categoryIcons = {
    'Interesting Idea': Icons.lightbulb_outline,
    'Buying Something': Icons.shopping_cart_outlined,
    'Goals': Icons.star_outline,
    'Guidance': Icons.menu_book_outlined,
    'Routine Tasks': Icons.task_outlined,
  };

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final dbHelper = DatabaseHelper();
    final categories = await dbHelper.getCategories();
    setState(() {
      _categories = categories;
    });
  }

  Future<void> _navigateToNote(BuildContext context, Category category) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddNotePage(category: category),
      ),
    );

    if (result == true) {
      Navigator.pop(
          context); // ← kembali ke homepage jika note berhasil disimpan
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Notes'),
        leading: BackButton(color: Color.fromARGB(255, 254, 254, 254)),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.black,
      body: _categories.isEmpty
          ? const Center(
              child: Text(
                "No categories found.",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'What Do You Want to Note?',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 20),
                for (var category in _categories)
                  _buildCategoryCard(context, category),
              ],
            ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, Category category) {
    final color = categoryColors[category.name] ?? Colors.grey.shade400;
    final icon = categoryIcons[category.name] ?? Icons.note_outlined;

    return GestureDetector(
      onTap: () => _navigateToNote(context, category),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Tap to write note in this category",
                    style: TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
