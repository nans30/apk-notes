import 'package:flutter/material.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isSelectionMode;
  final int selectionCount;
  final VoidCallback onArchivePressed;
  final VoidCallback onExitSelectionMode;
  final VoidCallback onArchiveSelected;
  final VoidCallback onDeleteSelected;

  const HomeAppBar({
    super.key,
    required this.isSelectionMode,
    required this.selectionCount,
    required this.onArchivePressed,
    required this.onExitSelectionMode,
    required this.onArchiveSelected,
    required this.onDeleteSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      leading: isSelectionMode
          ? IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: onExitSelectionMode,
            )
          : null,
      title: isSelectionMode
          ? Text('$selectionCount selected', style: const TextStyle(color: Colors.white))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Welcome back,',
                  style: TextStyle(fontSize: 14, color: Colors.white54),
                ),
                Text(
                  'Your Notes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
      actions: isSelectionMode
          ? [
              IconButton(
                icon: const Icon(Icons.archive, color: Colors.white),
                onPressed: onArchiveSelected,
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                onPressed: onDeleteSelected,
              ),
            ]
          : [
              IconButton(
                icon: const Icon(Icons.archive, color: Colors.white),
                onPressed: onArchivePressed,
              ),
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () {},
              ),
            ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
