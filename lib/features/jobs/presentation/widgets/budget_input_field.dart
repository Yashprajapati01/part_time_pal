import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widget for inputting a budget amount with currency formatting.
///
/// Validates that the budget is a positive number and supports decimal input.
class BudgetInputField extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;

  const BudgetInputField({super.key, required this.controller, this.errorText});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: 'Budget',
        hintText: 'Enter budget amount',
        errorText: errorText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: const Icon(Icons.attach_money),
        prefixText: '\$ ',
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => controller.clear(),
              )
            : null,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a budget';
        }

        final budget = double.tryParse(value);
        if (budget == null) {
          return 'Please enter a valid number';
        }

        if (budget < 0) {
          return 'Budget must be a positive number';
        }

        return null;
      },
    );
  }
}
