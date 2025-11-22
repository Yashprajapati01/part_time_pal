import 'package:flutter/material.dart';

/// Widget for selecting a job category from predefined options.
///
/// Displays a dropdown menu with job categories and validates selection.
class JobCategorySelector extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? errorText;

  static const List<String> categories = [
    'Home Services',
    'Tutoring',
    'Delivery',
    'Event Help',
    'Tech Support',
    'Other',
  ];

  const JobCategorySelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: 'Category',
        hintText: 'Select a category',
        errorText: errorText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: const Icon(Icons.category),
      ),
      items: categories.map((category) {
        return DropdownMenuItem<String>(value: category, child: Text(category));
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select a category';
        }
        return null;
      },
    );
  }
}
