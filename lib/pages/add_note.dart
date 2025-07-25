import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memory_apk/models/category_model.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audio_waveforms/audio_waveforms.dart';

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

  late final RecorderController _recorderController;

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
    _recorderController.dispose();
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
                    if (_isRecording || _audioPath != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: AudioRecorderWidget(
                          recorderController: _recorderController,
                          audioPath: _audioPath,
                          isRecording: _isRecording,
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

class AudioRecorderWidget extends StatefulWidget {
  final RecorderController recorderController;
  final String? audioPath;
  final bool isRecording;

  const AudioRecorderWidget({
    super.key,
    required this.recorderController,
    this.audioPath,
    required this.isRecording,
  });

  @override
  State<AudioRecorderWidget> createState() => _AudioRecorderWidgetState();
}

class _AudioRecorderWidgetState extends State<AudioRecorderWidget> {
  late final PlayerController _playerController;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _playerController = PlayerController();
    if (widget.audioPath != null) {
      _preparePlayer();
    }
    _playerController.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  Future<void> _preparePlayer() async {
    await _playerController.preparePlayer(
      path: widget.audioPath!,
      shouldExtractWaveform: true,
      noOfSamples: 100,
      volume: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant AudioRecorderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.audioPath != oldWidget.audioPath && widget.audioPath != null) {
      _preparePlayer();
    }
  }

  @override
  void dispose() {
    _playerController.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _playerController.pausePlayer();
    } else {
      await _playerController.startPlayer(finishMode: FinishMode.pause);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (!widget.isRecording)
            IconButton(
              icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white),
              onPressed: _togglePlay,
            ),
          Expanded(
            child: widget.isRecording
                ? AudioWaveforms(
                    size: const Size(double.infinity, 50.0),
                    recorderController: widget.recorderController,
                    waveStyle: const WaveStyle(
                      waveColor: Colors.white,
                      extendWaveform: true,
                      showMiddleLine: false,
                    ),
                  )
                : AudioFileWaveforms(
                    size: const Size(double.infinity, 50.0),
                    playerController: _playerController,
                    enableSeekGesture: true,
                    waveformType: WaveformType.long,
                    playerWaveStyle: const PlayerWaveStyle(
                      fixedWaveColor: Colors.white54,
                      liveWaveColor: Colors.white,
                      spacing: 6,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
