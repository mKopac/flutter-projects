import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/format.dart';

/// Textové pole pre čísla s validáciou (desatinná čiarka aj bodka).
class NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? suffix;
  final IconData? icon;
  final bool required;
  final double? min;
  final double? max;
  final bool decimal;
  final ValueChanged<String>? onChanged;

  /// Doplnková validácia (napr. porovnanie s iným poľom).
  final String? Function(double value)? extraValidator;

  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.icon,
    this.required = true,
    this.min,
    this.max,
    this.decimal = true,
    this.onChanged,
    this.extraValidator,
  });

  String? _validate(String? text) {
    if (text == null || text.trim().isEmpty) {
      return required ? 'Zadajte hodnotu' : null;
    }
    final value = parseNumber(text);
    if (value == null) return 'Neplatné číslo';
    if (!decimal && value % 1 != 0) return 'Zadajte celé číslo';
    if (min != null && value < min!) return 'Minimum je ${numberToField(min)}';
    if (max != null && value > max!) return 'Maximum je ${numberToField(max)}';
    return extraValidator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        prefixIcon: icon == null ? null : Icon(icon),
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]')),
      ],
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: _validate,
      onChanged: onChanged,
    );
  }
}
