
import 'package:flutter/material.dart';
import 'package:memory_apk/utils/category_helper.dart';

class FilterBar extends StatelessWidget {
  final String selectedSort;
  final bool isNameAsc;
  final DateTimeRange? selectedDateRange;
  final String? selectedCategory;
  final Function(String) onSortChange;
  final Function(bool) onSortOrderChange;
  final Function(DateTimeRange?) onDateRangeChange;
  final Function(String?) onCategoryChange;
  final VoidCallback onClearFilters;

  const FilterBar({
    super.key,
    required this.selectedSort,
    required this.isNameAsc,
    required this.selectedDateRange,
    required this.selectedCategory,
    required this.onSortChange,
    required this.onSortOrderChange,
    required this.onDateRangeChange,
    required this.onCategoryChange,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  onSortChange('Name');
                  onSortOrderChange(value == 'A-Z');
                },
                color: Colors.white,
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'A-Z', child: Text('Sort A-Z')),
                  PopupMenuItem(value: 'Z-A', child: Text('Sort Z-A')),
                ],
                child: OutlinedButton(
                  onPressed: null,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: selectedSort == 'Name'
                        ? const Color(0xFFFB6A00)
                        : Colors.transparent,
                    side: const BorderSide(color: Color(0xFFFB6A00)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Name', style: TextStyle(color: Colors.white)),
                      const SizedBox(width: 4),
                      Icon(
                        isNameAsc ? Icons.arrow_upward : Icons.arrow_downward,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    onDateRangeChange(picked);
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFB6A00)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
                icon: const Icon(Icons.calendar_today, color: Colors.white, size: 16),
                label: const Text('Date', style: TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFFB6A00)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isDense: true,
                    value: selectedCategory,
                    hint: const Text(
                      'Categories',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    dropdownColor: Colors.black87,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    items: categoryNames.values.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category, style: const TextStyle(fontSize: 12)),
                      );
                    }).toList(),
                    onChanged: (value) => onCategoryChange(value),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (selectedDateRange != null || selectedCategory != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onClearFilters,
              child: const Text(
                'Clear Filters',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
      ],
    );
  }
}
