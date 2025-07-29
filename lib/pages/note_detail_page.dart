import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:memory_apk/widgets/note_app_bar.dart';
import 'package:memory_apk/widgets/note_bottom_bar.dart';
import 'package:memory_apk/widgets/note_body.dart';
import 'package:memory_apk/widgets/tools_bottom_sheet.dart';
import 'package:memory_apk/widgets/audio_recorder_widget.dart';

class NoteDetailPage extends StatefulWidget {
  final Note note;
  const NoteDetailPage({super.key, required this.note});

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  final Color primaryColor = const Color.fromARGB(255, 217, 215, 219);
  void _applyTextColor(Color color) {
    final selection = _descriptionController.selection;
    if (selection.isCollapsed) return;

    final text = _descriptionController.text;
    final selectedText = selection.textInside(text);

    final hexColor =
        '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
    final coloredText = '<span style="color:$hexColor;">$selectedText</span>';

    final newText =
        text.replaceRange(selection.start, selection.end, coloredText);

    _descriptionController.value = TextEditingValue(
      text: newText,
      selection:
          TextSelection.collapsed(offset: selection.start + coloredText.length),
    );

    setState(() {
      _isChanged = true;
    });

    Navigator.pop(context); // Tutup bottom sheet setelah memilih warna
  }


  File? _imageFile;
  String? _audioPath;
  bool _isRecording = false;
  final AudioRecorder _audioRecorder = AudioRecorder();
  late final RecorderController _recorderController;

  final List<String> _undoStack = [];
  final List<String> _redoStack = [];
  bool _isChanged = false;
  bool _isUndoing = false;

  bool _isSelectionMode = false;
  bool _isImageSelected = false;
  bool _isAudioSelected = false;

  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _descriptionController = TextEditingController(text: widget.note.content);
    _selectedColor = widget.note.color != null
        ? Color(int.parse(widget.note.color!))
        : Colors.black;

    _undoStack.add(widget.note.content);

    _recorderController = RecorderController();

    _descriptionController.addListener(() {
      if (_isUndoing) return;
      final currentText = _descriptionController.text;

      if (_undoStack.isEmpty || _undoStack.last != currentText) {
        _undoStack.add(currentText);
        _redoStack.clear();
        setState(() {
          _isChanged = true;
        });
      }
    });

    _titleController.addListener(() {
      final isTitleChanged = _titleController.text.trim() != widget.note.title;
      if (isTitleChanged && !_isChanged) {
        setState(() {
          _isChanged = true;
        });
      }
    });

    if (widget.note.imagePath != null) {
      _imageFile = File(widget.note.imagePath!);
    }
    _audioPath = widget.note.audioPath;
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _recorderController.dispose();
    super.dispose();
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

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _isChanged = true;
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
    });
  }

  void _undo() {
    if (_undoStack.length > 1) {
      _isUndoing = true;
      _redoStack.add(_undoStack.removeLast());
      final previous = _undoStack.last;
      _descriptionController.text = previous;
      _descriptionController.selection =
          TextSelection.collapsed(offset: previous.length);
      _isUndoing = false;
      setState(() {});
    }
  }

  void _redo() {
    if (_redoStack.isNotEmpty) {
      _isUndoing = true;
      final next = _redoStack.removeLast();
      _undoStack.add(next);
      _descriptionController.text = next;
      _descriptionController.selection =
          TextSelection.collapsed(offset: next.length);
      _isUndoing = false;
      setState(() {});
    }
  }

  Future<void> _updateNote() async {
    final title = _titleController.text.trim();
    final content = _descriptionController.text.trim();

    final updatedNote = Note(
      id: widget.note.id,
      title: title.isNotEmpty ? title : '(Tanpa Judul)',
      content: content.isNotEmpty ? content : '(Tanpa Isi)',
      categoryId: widget.note.categoryId,
      imagePath: _imageFile?.path,
      audioPath: _audioPath,
      createdAt: widget.note.createdAt,
      color: _selectedColor.value.toString(),
    );

    await DatabaseHelper.instance.updateNote(updatedNote);

    setState(() {
      _isChanged = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan berhasil disimpan')),
    );
  }

 void _showToolsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ToolsBottomSheet(
          onColorSelected: _applyTextColor,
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
    if (selection.isCollapsed) return;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      appBar: NoteAppBar(
        backgroundColor: _selectedColor,
        isSelectionMode: _isSelectionMode,
        selectionCount: (_isImageSelected ? 1 : 0) + (_isAudioSelected ? 1 : 0),
        onBack: () => Navigator.pop(context),
        onUndo: _undo,
        onRedo: _redo,
        onSave: _updateNote,
        onExitSelectionMode: _exitSelectionMode,
        onSelectAll: _selectAll,
        onDeleteSelected: _deleteSelectedItems,
        canUndo: _undoStack.length > 1,
        canRedo: _redoStack.isNotEmpty,
        hasChanges: _isChanged,
        title: 'Edit Note',
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: NoteBody(
                titleController: _titleController,
                descriptionController: _descriptionController,
                textColor: _selectedColor,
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
              primaryColor: primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}