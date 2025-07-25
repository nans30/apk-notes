
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memory_apk/models/note_model.dart';
import 'package:memory_apk/services/database_helper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:audio_waveforms/audio_waveforms.dart';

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

  File? _imageFile;
  String? _audioPath;
  bool _isRecording = false;
  final AudioRecorder _audioRecorder = AudioRecorder();

  final List<String> _undoStack = [];
  final List<String> _redoStack = [];
  bool _isChanged = false;
  bool _isUndoing = false;

  // State untuk mode seleksi hapus
  bool _isSelectionMode = false;
  bool _isImageSelected = false;
  bool _isAudioSelected = false;

  // State untuk Tools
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
    super.dispose();
  }

  // ... (Logika Seleksi & Hapus tetap sama)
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
      color: _selectedColor.value.toString(), // PERBAIKAN: Simpan warna sebagai string integer
    );

    await DatabaseHelper.instance.updateNote(updatedNote);

    setState(() {
      _isChanged = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan berhasil disimpan')),
    );
  }

  AppBar _buildAppBar() {
    if (_isSelectionMode) {
      return AppBar(
        backgroundColor: _selectedColor,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _exitSelectionMode,
        ),
        title: Text('${(_isImageSelected ? 1 : 0) + (_isAudioSelected ? 1 : 0)} Terpilih'),
        actions: [
          IconButton(
            icon: const Icon(Icons.select_all),
            onPressed: _selectAll,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _isImageSelected || _isAudioSelected
                ? _deleteSelectedItems
                : null,
          ),
        ],
      );
    } else {
      return AppBar(
        backgroundColor: _selectedColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Edit Catatan", style: TextStyle(fontSize: 18)),
        leading: const BackButton(color: Colors.white),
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
            onPressed: _isChanged ? _updateNote : null,
          ),
          const SizedBox(width: 8),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _selectedColor, // Terapkan warna latar belakang
      resizeToAvoidBottomInset: false,
      appBar: _buildAppBar(),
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
                        hintText: 'Judul',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                      ),
                    ),
                    TextField(
                      controller: _descriptionController,
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Catat sesuatu...',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                      ),
                      maxLines: null,
                    ),
                    if (_imageFile != null)
                      SelectableItem(
                        isSelected: _isImageSelected,
                        isSelectionMode: _isSelectionMode,
                        onLongPress: _enterSelectionMode,
                        onTap: () {
                          if (_isSelectionMode) {
                            setState(() {
                              _isImageSelected = !_isImageSelected;
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Image.file(_imageFile!),
                        ),
                      ),
                    if (_audioPath != null)
                      SelectableItem(
                        isSelected: _isAudioSelected,
                        isSelectionMode: _isSelectionMode,
                        onLongPress: _enterSelectionMode,
                        onTap: () {
                          if (_isSelectionMode) {
                            setState(() {
                              _isAudioSelected = !_isAudioSelected;
                            });
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: AudioPlayerWidget(audioPath: _audioPath!),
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
      color: Colors.transparent,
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
          _BottomNavIcon(
            icon: Icons.palette_outlined,
            label: 'Tools',
            color: primaryColor,
            onTap: () => _showToolsBottomSheet(context),
          ),
        ],
      ),
    );
  }

  void _showToolsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A1A),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 16.0,
              runSpacing: 16.0,
              alignment: WrapAlignment.center,
              children: [
                _ColorPicker(onColorSelected: (color) {
                  setState(() {
                    _selectedColor = color;
                    _isChanged = true;
                  });
                  Navigator.pop(context);
                }),
                const Divider(color: Colors.grey, height: 20),
                _ToolButton(icon: Icons.check_box_outline_blank, label: 'Checklist', onTap: _insertCheckbox),
                _ToolButton(icon: Icons.format_bold, label: 'Bold', onTap: () => _formatText('**')),
                _ToolButton(icon: Icons.format_italic, label: 'Italic', onTap: () => _formatText('*')),
              ],
            ),
          ),
        );
      },
    );
  }

  void _insertCheckbox() {
    final currentText = _descriptionController.text;
    final selection = _descriptionController.selection;
    final newText = currentText.replaceRange(selection.start, selection.end, '- [ ] ${selection.textInside(currentText)}');
    _descriptionController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.fromPosition(TextPosition(offset: selection.start + 6)),
    );
    setState(() => _isChanged = true);
    Navigator.pop(context);
  }

  void _formatText(String wrapper) {
    final selection = _descriptionController.selection;
    if (selection.isCollapsed) return;

    final currentText = _descriptionController.text;
    final selectedText = selection.textInside(currentText);
    final newText = currentText.replaceRange(selection.start, selection.end, '$wrapper$selectedText$wrapper');
    
    _descriptionController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.fromPosition(
        TextPosition(offset: selection.end + (wrapper.length * 2)),
      ),
    );
    setState(() => _isChanged = true);
    Navigator.pop(context);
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

class AudioPlayerWidget extends StatefulWidget {
  final String audioPath;
  const AudioPlayerWidget({super.key, required this.audioPath});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late final PlayerController _playerController;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _playerController = PlayerController();
    _preparePlayer();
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
      path: widget.audioPath,
      shouldExtractWaveform: true,
      noOfSamples: 100, // Jumlah sampel untuk gelombang
      volume: 1.0,
    );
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
          IconButton(
            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white),
            onPressed: _togglePlay,
          ),
          Expanded(
            child: AudioFileWaveforms(
              size: const Size(double.infinity, 50.0),
              playerController: _playerController,
              enableSeekGesture: true,
              waveformType: WaveformType.long,
              waveformData: _playerController.waveformData,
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

class SelectableItem extends StatelessWidget {
  final Widget child;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const SelectableItem({
    super.key,
    required this.child,
    required this.isSelected,
    required this.isSelectionMode,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        children: [
          child,
          if (isSelectionMode)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (value) => onTap?.call(),
                    checkColor: Colors.black,
                    activeColor: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  final Function(Color) onColorSelected;
  const _ColorPicker({required this.onColorSelected});

  @override
  Widget build(BuildContext context) {
    final colors = [
      Colors.black, Colors.red.shade900, Colors.blue.shade900, 
      Colors.green.shade900, Colors.purple.shade900, Colors.orange.shade900
    ];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: colors.length,
        itemBuilder: (context, index) {
          final color = colors[index];
          return GestureDetector(
            onTap: () => onColorSelected(color),
            child: Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
