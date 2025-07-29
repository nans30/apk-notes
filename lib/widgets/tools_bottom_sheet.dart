
import 'package:flutter/material.dart';

class ToolsBottomSheet extends StatelessWidget {
  final Function(Color) onColorSelected;
  final VoidCallback onInsertCheckbox;
final void Function(String wrapper) onFormatBold;
final void Function(String wrapper) onFormatItalic;

  const ToolsBottomSheet({
    super.key,
    required this.onColorSelected,
    required this.onInsertCheckbox,
    required this.onFormatBold,
    required this.onFormatItalic,
  });

  @override
  Widget build(BuildContext context) {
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
            _ColorPicker(onColorSelected: onColorSelected),
            const Divider(color: Colors.grey, height: 20),
            _ToolButton(icon: Icons.check_box_outline_blank, label: 'Checklist', onTap: onInsertCheckbox),
            _ToolButton(icon: Icons.format_bold, label: 'Bold', onTap: () => onFormatBold('**')),
            _ToolButton(icon: Icons.format_italic, label: 'Italic', onTap: () => onFormatItalic('_')),
          ],
        ),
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
