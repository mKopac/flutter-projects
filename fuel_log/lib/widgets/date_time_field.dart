import 'package:flutter/material.dart';

import '../utils/format.dart';

/// Pole na výber dátumu a času. Dátum aj čas sa dajú meniť zvlášť,
/// nová hodnota sa odovzdá cez callback [onChanged].
class DateTimeField extends StatelessWidget {
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;

  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  Future<void> _pickDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    onChanged(DateTime(date.year, date.month, date.day, value.hour, value.minute));
  }

  Future<void> _pickTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null) return;
    onChanged(DateTime(value.year, value.month, value.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final time =
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextButton.icon(
              onPressed: () => _pickDate(context),
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(formatDate(value)),
            ),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: () => _pickTime(context),
              icon: const Icon(Icons.access_time, size: 18),
              label: Text(time),
            ),
          ),
        ],
      ),
    );
  }
}
