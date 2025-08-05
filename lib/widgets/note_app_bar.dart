import 'package:flutter/material.dart';

class NoteAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Color backgroundColor;
  final bool isSelectionMode;
  final int selectionCount;
  final VoidCallback onBack;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback? onSave;
  final VoidCallback onExitSelectionMode;
  final VoidCallback onSelectAll;
  final VoidCallback onDeleteSelected;
  final bool canUndo;
  final bool canRedo;
  final bool hasChanges;
  final String title;

  const NoteAppBar({
    super.key,
    required this.backgroundColor,
    required this.isSelectionMode,
    required this.selectionCount,
    required this.onBack,
    required this.onUndo,
    required this.onRedo,
    this.onSave,
    required this.onExitSelectionMode,
    required this.onSelectAll,
    required this.onDeleteSelected,
    required this.canUndo,
    required this.canRedo,
    required this.hasChanges,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    if (isSelectionMode) {
      return AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: onExitSelectionMode,
        ),
        title: Text('$selectionCount Terpilih'),
        actions: [
          IconButton(
            icon: const Icon(Icons.select_all),
            onPressed: onSelectAll,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: selectionCount > 0 ? onDeleteSelected : null,
          ),
        ],
      );
    } else {
      return AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(title, style: const TextStyle(fontSize: 18)),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.undo, color: canUndo ? Colors.white : Colors.grey),
            onPressed: canUndo ? onUndo : null,
          ),
          IconButton(
            icon: Icon(Icons.redo, color: canRedo ? Colors.white : Colors.grey),
            onPressed: canRedo ? onRedo : null,
          ),
          if (onSave != null)
            IconButton(
              icon: Icon(Icons.save,
                  color: hasChanges ? Colors.white : Colors.grey),
              onPressed: hasChanges ? onSave : null,
            ),
          const SizedBox(width: 8),
        ],
      );
    }
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
