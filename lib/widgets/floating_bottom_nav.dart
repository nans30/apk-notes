// lib/widgets/floating_bottom_nav.dart
import 'package:flutter/material.dart';

class FloatingBottomNav extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onMicTap;
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  final Color primaryColor;

  const FloatingBottomNav({
    super.key,
    required this.isRecording,
    required this.onMicTap,
    required this.onCameraTap,
    required this.onGalleryTap,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BottomNavIcon(
            icon: isRecording ? Icons.stop : Icons.mic_none,
            label: isRecording ? 'Stop' : 'Voicechat',
            color: primaryColor,
            onTap: onMicTap,
          ),
          _BottomNavIcon(
            icon: Icons.camera_alt_outlined,
            label: 'Camera',
            color: primaryColor,
            onTap: onCameraTap,
          ),
          _BottomNavIcon(
            icon: Icons.photo_library_outlined,
            label: 'Gallery',
            color: primaryColor,
            onTap: onGalleryTap,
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
          Text(
            label,
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
