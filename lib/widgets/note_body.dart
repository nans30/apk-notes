import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:memory_apk/widgets/audio_recorder_widget.dart';

class NoteBody extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final File? imageFile;
  final String? audioPath;
  final bool isRecording;
  final RecorderController recorderController;
  final bool isSelectionMode;
  final bool isImageSelected;
  final bool isAudioSelected;
  final VoidCallback onEnterSelectionMode;
  final ValueChanged<bool> onImageSelectionChange;
  final ValueChanged<bool> onAudioSelectionChange;
  final bool isReadOnly;

  const NoteBody({
    super.key,
    required this.titleController,
    required this.descriptionController,
    this.imageFile,
    this.audioPath,
    required this.isRecording,
    required this.recorderController,
    required this.isSelectionMode,
    required this.isImageSelected,
    required this.isAudioSelected,
    required this.onEnterSelectionMode,
    required this.onImageSelectionChange,
    required this.onAudioSelectionChange,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: titleController,
            readOnly: isReadOnly,
            style: const TextStyle(color: Colors.white, fontSize: 24),
            decoration: const InputDecoration.collapsed(
              hintText: 'Title',
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TextField(
              controller: descriptionController,
              readOnly: isReadOnly,
              style: const TextStyle(color: Colors.white),
              maxLines: null,
              decoration: const InputDecoration.collapsed(
                hintText: 'Description',
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
          ),
          if (imageFile != null)
            GestureDetector(
              onLongPress: onEnterSelectionMode,
              onTap: () {
                if (isSelectionMode) {
                  onImageSelectionChange(!isImageSelected);
                }
              },
              child: Stack(
                children: [
                  Image.file(imageFile!),
                  if (isSelectionMode)
                    Checkbox(
                      value: isImageSelected,
                      onChanged: (value) => onImageSelectionChange(value!),
                    ),
                ],
              ),
            ),
          if (audioPath != null)
            GestureDetector(
              onLongPress: onEnterSelectionMode,
              onTap: () {
                if (isSelectionMode) {
                  onAudioSelectionChange(!isAudioSelected);
                }
              },
              child: Stack(
                children: [
                  AudioRecorderWidget(
                    recorderController: recorderController,
                    audioPath: audioPath,
                    isRecording: isRecording,
                  ),
                  if (isSelectionMode)
                    Checkbox(
                      value: isAudioSelected,
                      onChanged: (value) => onAudioSelectionChange(value!),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
