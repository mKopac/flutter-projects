import 'package:flutter/material.dart';

import '../models/refuel.dart';
import '../utils/format.dart';

/// Riadok so záznamom o tankovaní. Úprava a mazanie cez callbacky.
class RefuelTile extends StatelessWidget {
  final Refuel refuel;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const RefuelTile({super.key, required this.refuel, this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final station = refuel.station.isEmpty ? 'Tankovanie' : refuel.station;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(child: Icon(Icons.local_gas_station)),
      title: Text('$station · ${formatLiters(refuel.liters)}'),
      subtitle: Text(
        '${formatDateTime(refuel.date)}\n'
        '${formatEur(refuel.price)} (${formatNumber(refuel.pricePerLiter, 3)} €/l) · '
        '${formatKm(refuel.odometer)}'
        '${refuel.hasLocation ? '\nGPS: ${refuel.latitude!.toStringAsFixed(5)}, ${refuel.longitude!.toStringAsFixed(5)}' : ''}',
      ),
      isThreeLine: true,
      onTap: onEdit,
      trailing: onDelete == null
          ? null
          : IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Zmazať',
              onPressed: onDelete,
            ),
    );
  }
}
