import 'package:flutter/material.dart';

final Map<String, Color> categoryColors = {
  'Interesting Idea': Color(0xFF6A3EA1),
  'Buying Something': Color(0xFF60D889),
  'Goals': Color(0xFFF8C715),
  'Guidance': Color(0xFFCE3A54),
  'Routine Tasks': Color(0xFFDEDC52),
};

final Map<int, String> categoryNames = {
  1: 'Interesting Idea',
  2: 'Buying Something',
  3: 'Goals',
  4: 'Guidance',
  5: 'Routine Tasks',
};

final Map<String, IconData> categoryIcons = {
  'Interesting Idea💡': Icons.lightbulb_outline,
  'Buying Something🛒': Icons.shopping_cart_outlined,
  'Goals✨': Icons.flag_outlined,
  'Guidance📚': Icons.menu_book_outlined,
  'Routine Tasks✅': Icons.task_alt_outlined,
};
