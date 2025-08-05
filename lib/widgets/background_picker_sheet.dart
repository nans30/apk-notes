import 'dart:io';
import 'package:flutter/material.dart';

class BackgroundPickerSheet extends StatelessWidget {
  final Function(String) onBackgroundSelected;
  final VoidCallback onPickFromGallery;
  final VoidCallback onRemoveBackground;

  const BackgroundPickerSheet({
    super.key,
    required this.onBackgroundSelected,
    required this.onPickFromGallery,
    required this.onRemoveBackground,
  });

  @override
  Widget build(BuildContext context) {
    final defaultImages = [
      'assets/image/bg1.png',
      'assets/image/bg2.jpg',
      'assets/image/model1.png',
    ];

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
                _buildPickerItem(
                  icon: Icons.photo_library,
                  label: 'Galeri',
                  onTap: () {
                    Navigator.pop(context);
                    onPickFromGallery();
                  },
                ),
                _buildPickerItem(
                  icon: Icons.no_photography,
                  label: 'Hapus',
                  onTap: () {
                    Navigator.pop(context);
                    onRemoveBackground();
                  },
                ),
                ...defaultImages.map((path) {
                  return _buildPickerItem(
                    imagePath: path,
                    onTap: () {
                      Navigator.pop(context);
                      onBackgroundSelected(path);
                    },
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickerItem(
      {IconData? icon, String? label, String? imagePath, required VoidCallback onTap}) {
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
}
