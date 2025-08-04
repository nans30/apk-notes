
import 'package:flutter/material.dart';

class NoteBottomBar extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onRecord;
  final VoidCallback onPickFromCamera;
  final VoidCallback onPickFromGallery;
  final VoidCallback onShowTools;
  final VoidCallback onShowBackgroundPicker; // Callback baru
  final Color primaryColor;

  const NoteBottomBar({
    super.key,
    required this.isRecording,
    required this.onRecord,
    required this.onPickFromCamera,
    required this.onPickFromGallery,
    required this.onShowTools,
    required this.onShowBackgroundPicker, // Tambahkan di constructor
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.transparent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavIcon(
            icon: isRecording ? Icons.stop : Icons.mic_none,
            label: isRecording ? 'Stop' : 'Voice',
            color: primaryColor,
            onTap: onRecord,
          ),
          _BottomNavIcon(
            icon: Icons.camera_alt_outlined,
            label: 'Camera',
            color: primaryColor,
            onTap: onPickFromCamera,
          ),
          _BottomNavIcon(
            icon: Icons.photo_library_outlined,
            label: 'Gallery',
            color: primaryColor,
            onTap: onPickFromGallery,
          ),
          _BottomNavIcon(
            icon: Icons.image_outlined, // Ikon untuk background
            label: 'Background',
            color: primaryColor,
            onTap: onShowBackgroundPicker, // Panggil callback baru
          ),
          _BottomNavIcon(
            icon: Icons.brush_outlined, // Ikon baru untuk tools
            label: 'Tools',
            color: primaryColor,
            onTap: onShowTools,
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
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

