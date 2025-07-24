import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memory_apk/models/category_model.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';

class AddNotePage extends StatefulWidget {
  final Category category;

  const AddNotePage({super.key, required this.category});

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final Color primaryColor = const Color.fromARGB(255, 217, 215, 219);

  File? _imageFile;
  String? _audioPath;
  bool _isRecording = false;
  bool _isSaved = false;
  bool _isChanged = false;

  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<String> _undoStack = [];
  final List<String> _redoStack = [];

  final Map<String, String> categorySuggestions = {
    'Interesting Idea': 'Write down your interesting idea here🛋️.',
    'Buying Something': 'What do you want to buy today? ✨',
    'Goals': 'What are your short-term or long-term goals? 🎯',
    'Guidance': 'Write a quote or advice that inspires you. 💡',
    'Routine Tasks': 'List your routine tasks to complete today. ✅',
  };

  @override
  void initState() {
    super.initState();
    final suggestion = categorySuggestions[widget.category.name];
    if (suggestion != null) {
      _titleController.text = widget.category.name;
      _descriptionController.text = suggestion;
    }

    _undoStack.add(_descriptionController.text);

    _descriptionController.addListener(() {
      if (_undoStack.isEmpty ||
          _undoStack.last != _descriptionController.text) {
        setState(() {
          _undoStack.add(_descriptionController.text);
          _isChanged = true;
          _isSaved = false;
        });
      }
    });

    _titleController.addListener(() {
      if (!_isChanged) {
        setState(() {
          _isChanged = true;
          _isSaved = false;
        });
      }
    });
  }

  void _undo() {
    if (_undoStack.length > 1) {
      setState(() {
        _redoStack.add(_undoStack.removeLast());
        final previous = _undoStack.last;
        _descriptionController.text = previous;
        _descriptionController.selection = TextSelection.fromPosition(
          TextPosition(offset: previous.length),
        );
      });
    }
  }

  void _redo() {
    if (_redoStack.isNotEmpty) {
      setState(() {
        final next = _redoStack.removeLast();
        _undoStack.add(next);
        _descriptionController.text = next;
        _descriptionController.selection = TextSelection.fromPosition(
          TextPosition(offset: next.length),
        );
      });
    }
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _isChanged = true;
        _isSaved = false;
      });
    }
  }

  Future<void> _startRecording() async {
    if (await Permission.microphone.request().isGranted) {
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/recording.m4a';
      await _audioRecorder.start(const RecordConfig(), path: path);
      setState(() {
        _isRecording = true;
      });
    }
  }

  Future<void> _stopRecording() async {
    final path = await _audioRecorder.stop();
    setState(() {
      _isRecording = false;
      _audioPath = path;
      _isChanged = true;
      _isSaved = false;
    });
  }

  Future<void> _playRecording() async {
    if (_audioPath != null) {
      await _audioPlayer.setFilePath(_audioPath!);
      _audioPlayer.play();
    }
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _descriptionController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi judul atau deskripsi dulu ya!')),
      );
      return;
    }

    final note = Note(
      title: title.isNotEmpty ? title : '(No Title)',
      content: content.isNotEmpty ? content : '(No Content)',
      categoryId: widget.category.id!,
      imagePath: _imageFile?.path,
      audioPath: _audioPath,
      createdAt: DateTime.now(),
    );

    await DatabaseHelper.instance.insertNote(note);

    if (!mounted) return;
    setState(() {
      _isSaved = true;
      _isChanged = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan berhasil disimpan')),
    );
  }

  void _handleBack() {
    if (_isSaved) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    } else {
      Navigator.pop(context); // Kembali ke halaman kategori
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Add Note", style: TextStyle(fontSize: 18)),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBack,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.undo,
                color: _undoStack.length > 1 ? Colors.white : Colors.grey),
            onPressed: _undoStack.length > 1 ? _undo : null,
          ),
          IconButton(
            icon: Icon(Icons.redo,
                color: _redoStack.isNotEmpty ? Colors.white : Colors.grey),
            onPressed: _redoStack.isNotEmpty ? _redo : null,
          ),
          IconButton(
            icon: Icon(Icons.save,
                color: _isChanged ? Colors.white : Colors.grey),
            onPressed: _isChanged ? _saveNote : null,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    TextField(
                      controller: _titleController,
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Title',
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                    TextField(
                      controller: _descriptionController,
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Write something...',
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                        border: InputBorder.none,
                      ),
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                    ),
                    if (_imageFile != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Image.file(_imageFile!),
                      ),
                    if (_audioPath != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.play_arrow,
                                  color: Colors.white),
                              onPressed: _playRecording,
                            ),
                            const Text("Play Recording",
                                style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: _buildBottomBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: const Color.fromARGB(255, 0, 0, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavIcon(
            icon: _isRecording ? Icons.stop : Icons.mic_none,
            label: _isRecording ? 'Stop' : 'Voicechat',
            color: primaryColor,
            onTap: () {
              if (_isRecording) {
                _stopRecording();
              } else {
                _startRecording();
              }
            },
          ),
          _BottomNavIcon(
            icon: Icons.camera_alt_outlined,
            label: 'Camera',
            color: primaryColor,
            onTap: () => _pickImage(ImageSource.camera),
          ),
          _BottomNavIcon(
            icon: Icons.photo_library_outlined,
            label: 'Gallery',
            color: primaryColor,
            onTap: () => _pickImage(ImageSource.gallery),
          ),
        ],
      ),
    );
  }
}

class _BottomNavIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _BottomNavIcon({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
