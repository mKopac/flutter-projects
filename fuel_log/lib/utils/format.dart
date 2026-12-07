import 'package:intl/intl.dart';

final _dateTime = DateFormat('d.M.yyyy HH:mm');
final _date = DateFormat('d.M.yyyy');

String formatDateTime(DateTime d) => _dateTime.format(d);
String formatDate(DateTime d) => _date.format(d);

/// Číslo so slovenskou desatinnou čiarkou, napr. 6,45.
String formatNumber(double value, [int decimals = 1]) =>
    value.toStringAsFixed(decimals).replaceAll('.', ',');

String formatKm(double km) => '${formatNumber(km, km % 1 == 0 ? 0 : 1)} km';
String formatEur(double eur) => '${formatNumber(eur, 2)} €';
String formatLiters(double l) => '${formatNumber(l, 2)} l';
String formatConsumption(double? c) => c == null ? '–' : '${formatNumber(c, 2)} l/100 km';

/// Trvanie vo formáte HH:MM:SS.
String formatDuration(Duration d) {
  final h = d.inHours.toString().padLeft(2, '0');
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$h:$m:$s';
}

/// Krátke trvanie, napr. „1 h 25 min“.
String formatDurationShort(Duration d) {
  if (d.inHours > 0) return '${d.inHours} h ${d.inMinutes % 60} min';
  return '${d.inMinutes} min';
}

/// Prevedie text na číslo – akceptuje desatinnú čiarku aj bodku.
double? parseNumber(String? text) {
  if (text == null) return null;
  final cleaned = text.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

/// Hodnota do textového poľa (bez zbytočného „,0“).
String numberToField(double? value) {
  if (value == null) return '';
  if (value % 1 == 0) return value.toStringAsFixed(0);
  return formatNumber(value, 2).replaceAll(RegExp(r',?0+$'), '');
}
