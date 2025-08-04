import 'package:flutter/material.dart';

class ToolsBottomSheet extends StatelessWidget {
  final VoidCallback onInsertCheckbox;
  final ValueChanged<String> onFormatBold;
  final ValueChanged<String> onFormatItalic;

  const ToolsBottomSheet({
    super.key,
    required this.onInsertCheckbox,
    required this.onFormatBold,
    required this.onFormatItalic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[900],
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.check_box_outline_blank, color: Colors.white),
            title: const Text('Insert Checkbox', style: TextStyle(color: Colors.white)),
            onTap: onInsertCheckbox,
          ),
          ListTile(
            leading: const Icon(Icons.format_bold, color: Colors.white),
            title: const Text('Bold', style: TextStyle(color: Colors.white)),
            onTap: () => onFormatBold('**'),
          ),
          ListTile(
            leading: const Icon(Icons.format_italic, color: Colors.white),
            title: const Text('Italic', style: TextStyle(color: Colors.white)),
            onTap: () => onFormatItalic('_'),
          ),
        ],
      ),
    );
  }
}
