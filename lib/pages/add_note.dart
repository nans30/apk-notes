import 'package:flutter/material.dart';
import 'package:memory_apk/models/category_model.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/services/database_helper.dart';

class AddNotePage extends StatefulWidget {
  final Category category;

  const AddNotePage({super.key, required this.category});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final Color primaryColor = const Color(0xFF6D2DB7);

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'Interesting Idea':
        return Icons.lightbulb_outline;
      case 'Buying Something':
        return Icons.shopping_cart_outlined;
      case 'Goals':
        return Icons.star_border;
      case 'Guidance':
        return Icons.menu_book_outlined;
      case 'Routine Tasks':
        return Icons.task_outlined;
      default:
        return Icons.note;
    }
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _descriptionController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi judul atau isi catatan terlebih dahulu'),
        ),
      );
      return;
    }

    final note = Note(
      title: title.isNotEmpty ? title : '(Tanpa Judul)',
      content: content.isNotEmpty ? content : '(Tanpa Isi)',
      categoryId: widget.category.id!,
      createdAt: DateTime.now(),
    );

    await DatabaseHelper.instance.insertNote(note);

    Navigator.pop(context,
        true); // <- ini penting untuk memberi sinyal ke halaman sebelumnya
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text("Catatan", style: TextStyle(fontSize: 18)),
        centerTitle: false,
        leading: const BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.black),
            onPressed: _saveNote,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // Kategori + Icon
              Row(
                children: [
                  Icon(
                    _getIconForCategory(widget.category.name),
                    color: primaryColor,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.category.name,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Judul
              TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(
                  hintText: 'Judul',
                  hintStyle: TextStyle(
                    color: Colors.grey,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  border: InputBorder.none,
                ),
              ),

              // Deskripsi
              TextField(
                controller: _descriptionController,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
                decoration: const InputDecoration(
                  hintText: 'Catat sesuatu...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                  border: InputBorder.none,
                ),
                maxLines: null,
                keyboardType: TextInputType.multiline,
              ),

              const Spacer(),

              // Bottom Bar
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavIcon(
              icon: Icons.mic_none, label: 'Voicechat', color: primaryColor),
          _BottomNavIcon(
              icon: Icons.text_fields, label: 'Aa', color: primaryColor),
          _BottomNavIcon(
              icon: Icons.camera_alt_outlined,
              label: 'Camera',
              color: primaryColor),
          _BottomNavIcon(
              icon: Icons.check_circle_outline,
              label: 'Checklist',
              color: primaryColor),
          _BottomNavIcon(
              icon: Icons.note_add_outlined,
              label: 'Note',
              color: primaryColor),
        ],
      ),
    );
  }
}

class _BottomNavIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _BottomNavIcon({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: color, fontSize: 12),
        ),
      ],
    );
  }
}
