import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../utils/format.dart';

/// Karta jazdy v rozpise jázd.
class TripTile extends StatelessWidget {
  final Trip trip;
  final VoidCallback onTap;

  const TripTile({super.key, required this.trip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(formatDateTime(trip.startTime), style: text.titleSmall),
                  ),
                  if (trip.isActive)
                    const Text('prebieha', style: TextStyle(color: Colors.orange))
                  else
                    Text(formatKm(trip.distance), style: text.titleMedium),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _Info(icon: Icons.timer_outlined, text: formatDurationShort(trip.duration)),
                  _Info(
                      icon: Icons.local_gas_station_outlined,
                      text: trip.liters > 0 ? formatLiters(trip.liters) : '–'),
                  _Info(icon: Icons.euro, text: trip.cost > 0 ? formatEur(trip.cost) : '–'),
                ],
              ),
              if (trip.consumption != null) ...[
                const SizedBox(height: 4),
                Text('Spotreba: ${formatConsumption(trip.consumption)}', style: text.bodySmall),
              ],
              if (trip.note.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(trip.note, style: text.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Info({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Flexible(child: Text(text, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
