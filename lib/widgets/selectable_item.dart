
import 'package:flutter/material.dart';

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
