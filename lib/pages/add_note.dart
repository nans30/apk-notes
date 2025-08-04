import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memory_apk/models/category_model.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:memory_apk/widgets/note_app_bar.dart';
import 'package:memory_apk/widgets/note_bottom_bar.dart';
import 'package:memory_apk/widgets/note_body.dart';
import 'package:memory_apk/widgets/tools_bottom_sheet.dart';
import 'package:path/path.dart' as p;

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
  String? _backgroundImagePath; // State untuk background

  bool _isRecording = false;
  bool _isSaved = false;
  bool _isChanged = false;

  late final RecorderController _recorderController;

  final List<String> _undoStack = [];
  final List<String> _redoStack = [];

  bool _isSelectionMode = false;
  bool _isImageSelected = false;
  bool _isAudioSelected = false;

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
    _recorderController = RecorderController();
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

  @override
  void dispose() {
    _recorderController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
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
      await _recorderController.record(path: path);
      setState(() {
        _isRecording = true;
      });
    }
  }

  Future<void> _stopRecording() async {
    final path = await _recorderController.stop();
    setState(() {
      _isRecording = false;
      _audioPath = path;
      _isChanged = true;
      _isSaved = false;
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
      _isImageSelected = false;
      _isAudioSelected = false;
    });
  }

  void _selectAll() {
    setState(() {
      _isImageSelected = _imageFile != null;
      _isAudioSelected = _audioPath != null;
    });
  }

  void _deleteSelectedItems() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item?'),
        content:
            const Text('Apakah Anda yakin ingin menghapus item yang dipilih?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                if (_isImageSelected) {
                  _imageFile = null;
                }
                if (_isAudioSelected) {
                  _audioPath = null;
                }
                _isChanged = true;
              });
              _exitSelectionMode();
              Navigator.pop(context);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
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
      backgroundImagePath: _backgroundImagePath, // Simpan path background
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
      Navigator.pop(context);
    }
  }

  void _showToolsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ToolsBottomSheet(
          onInsertCheckbox: _insertCheckbox,
          onFormatBold: (wrapper) => _formatText(wrapper),
          onFormatItalic: (wrapper) => _formatText(wrapper),
        );
      },
    );
  }

  void _insertCheckbox() {
    final currentText = _descriptionController.text;
    final selection = _descriptionController.selection;
    final newText = currentText.replaceRange(selection.start, selection.end,
        '- [ ] ${selection.textInside(currentText)}');
    _descriptionController.value = TextEditingValue(
      text: newText,
      selection:
          TextSelection.fromPosition(TextPosition(offset: selection.start + 6)),
    );
    setState(() => _isChanged = true);
    Navigator.pop(context);
  }

  void _formatText(String wrapper) {
    final selection = _descriptionController.selection;
    if (selection.isCollapsed) return; // Tidak ada teks yang dipilih

    final currentText = _descriptionController.text;
    final selectedText = selection.textInside(currentText);
    final newText = currentText.replaceRange(
        selection.start, selection.end, '$wrapper$selectedText$wrapper');

    _descriptionController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.fromPosition(
        TextPosition(offset: selection.end + (wrapper.length * 2)),
      ),
    );
    setState(() => _isChanged = true);
    Navigator.pop(context);
  }

  // --- Start of Background Picker ---
  void _showBackgroundPicker() {
    final defaultImages = [
      'assets/image/bg1.png',
      'assets/image/bg2.jpg',
      'assets/image/model1.png',
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pilih Latar Belakang',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    // Tombol untuk memilih dari galeri
                    _buildPickerItem(
                      icon: Icons.photo_library,
                      label: 'Galeri',
                      onTap: () {
                        Navigator.pop(context);
                        _pickBackgroundImageFromGallery();
                      },
                    ),
                    // Tombol untuk menghapus background
                     _buildPickerItem(
                      icon: Icons.no_photography,
                      label: 'Hapus',
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _backgroundImagePath = null;
                          _isChanged = true;
                        });
                      },
                    ),
                    // Daftar gambar default
                    ...defaultImages.map((path) {
                      return _buildPickerItem(
                        imagePath: path,
                        onTap: () {
                          Navigator.pop(context);
                          setState(() {
                            _backgroundImagePath = path;
                            _isChanged = true;
                          });
                        },
                      );
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPickerItem({IconData? icon, String? label, String? imagePath, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
          image: imagePath != null
              ? DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover)
              : null,
        ),
        child: (icon != null && label != null)
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 30),
                  const SizedBox(height: 4),
                  Text(label, style: const TextStyle(fontSize: 12)),
                ],
              )
            : null,
      ),
    );
  }

  Future<void> _pickBackgroundImageFromGallery() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    final appDir = await getApplicationDocumentsDirectory();
    final fileName = p.basename(pickedFile.path);
    final savedImage = await File(pickedFile.path).copy('${appDir.path}/$fileName');

    setState(() {
      _backgroundImagePath = savedImage.path;
      _isChanged = true;
    });
  }
  // --- End of Background Picker ---

  @override
  Widget build(BuildContext context) {
    BoxDecoration getPageDecoration() {
      if (_backgroundImagePath != null && _backgroundImagePath!.isNotEmpty) {
        final isAsset = _backgroundImagePath!.startsWith('assets/');
        return BoxDecoration(
          image: DecorationImage(
            image: (isAsset
                ? AssetImage(_backgroundImagePath!)
                : FileImage(File(_backgroundImagePath!))) as ImageProvider,
            fit: BoxFit.cover,
          ),
        );
      } else {
        return const BoxDecoration(color: Color(0xFF121212));
      }
    }

    return Container(
      decoration: getPageDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        appBar: NoteAppBar(
          backgroundColor: Colors.black.withOpacity(0.3),
          isSelectionMode: _isSelectionMode,
          selectionCount: (_isImageSelected ? 1 : 0) + (_isAudioSelected ? 1 : 0),
          onBack: _handleBack,
          onUndo: _undo,
          onRedo: _redo,
          onSave: _saveNote,
          onExitSelectionMode: _exitSelectionMode,
          onSelectAll: _selectAll,
          onDeleteSelected: _deleteSelectedItems,
          canUndo: _undoStack.length > 1,
          canRedo: _redoStack.isNotEmpty,
          hasChanges: _isChanged,
          title: 'Add Note',
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: NoteBody(
                  titleController: _titleController,
                  descriptionController: _descriptionController,
                  imageFile: _imageFile,
                  audioPath: _audioPath,
                  isRecording: _isRecording,
                  recorderController: _recorderController,
                  isSelectionMode: _isSelectionMode,
                  isImageSelected: _isImageSelected,
                  isAudioSelected: _isAudioSelected,
                  onEnterSelectionMode: _enterSelectionMode,
                  onImageSelectionChange: (isSelected) {
                    setState(() {
                      _isImageSelected = isSelected;
                    });
                  },
                  onAudioSelectionChange: (isSelected) {
                    setState(() {
                      _isAudioSelected = isSelected;
                    });
                  },
                ),
              ),
              NoteBottomBar(
                isRecording: _isRecording,
                onRecord: () {
                  if (_isRecording) {
                    _stopRecording();
                  } else {
                    _startRecording();
                  }
                },
                onPickFromCamera: () => _pickImage(ImageSource.camera),
                onPickFromGallery: () => _pickImage(ImageSource.gallery),
                onShowTools: () => _showToolsBottomSheet(context),
                onShowBackgroundPicker: _showBackgroundPicker,
                primaryColor: primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}