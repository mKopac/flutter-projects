import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../utils/format.dart';
import 'vehicle_photo.dart';

/// Karta vozidla v zozname. Kliknutie sa odovzdáva cez callback [onTap].
class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final bool hasActiveTrip;
  final VoidCallback onTap;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onTap,
    this.hasActiveTrip = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              VehiclePhoto(path: vehicle.photoPath, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.title, style: text.titleMedium),
                    const SizedBox(height: 4),
                    _PlateBadge(plate: vehicle.plate),
                    const SizedBox(height: 4),
                    Text('${formatKm(vehicle.odometer)} · ${vehicle.fuelType}',
                        style: text.bodySmall),
                  ],
                ),
              ),
              if (hasActiveTrip)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Chip(
                    label: Text('Na ceste'),
                    avatar: Icon(Icons.timer, size: 16),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlateBadge extends StatelessWidget {
  final String plate;
  const _PlateBadge({required this.plate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black54),
        borderRadius: BorderRadius.circular(4),
        color: Colors.white,
      ),
      child: Text(
        plate.toUpperCase(),
        style: const TextStyle(
            fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.black87),
      ),
    );
  }
}
