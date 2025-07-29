import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:memory_apk/widgets/audio_recorder_widget.dart';
import 'package:memory_apk/widgets/selectable_item.dart';

class NoteBody extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final Color textColor;
  final File? imageFile;
  final String? audioPath;
  final bool isRecording;
  final RecorderController recorderController;
  final bool isSelectionMode;
  final bool isImageSelected;
  final bool isAudioSelected;
  final VoidCallback onEnterSelectionMode;
  final Function(bool) onImageSelectionChange;
  final Function(bool) onAudioSelectionChange;

  const NoteBody({
    super.key,
    required this.titleController,
    required this.descriptionController,
    required this.textColor,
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
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          TextField(
            controller: titleController,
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
            controller: descriptionController,
            style: const TextStyle(fontSize: 16, color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Write something...',
              hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
              border: InputBorder.none,
            ),
            maxLines: null,
            keyboardType: TextInputType.multiline,
          ),
          if (imageFile != null)
            SelectableItem(
              isSelected: isImageSelected,
              isSelectionMode: isSelectionMode,
              onLongPress: onEnterSelectionMode,
              onTap: () {
                if (isSelectionMode) {
                  onImageSelectionChange(!isImageSelected);
                }
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Image.file(imageFile!),
              ),
            ),
          if (isRecording || audioPath != null)
            SelectableItem(
              isSelected: isAudioSelected,
              isSelectionMode: isSelectionMode,
              onLongPress: onEnterSelectionMode,
              onTap: () {
                if (isSelectionMode) {
                  onAudioSelectionChange(!isAudioSelected);
                }
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: AudioRecorderWidget(
                  recorderController: recorderController,
                  audioPath: audioPath,
                  isRecording: isRecording,
                ),
              ),
            ),
        ],
      ),
    );
  }
}