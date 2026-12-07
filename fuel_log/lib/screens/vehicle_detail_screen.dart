import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/vehicle.dart';
import '../providers/trip_provider.dart';
import '../providers/vehicle_provider.dart';
import '../utils/format.dart';
import '../widgets/stat_tile.dart';
import '../widgets/vehicle_photo.dart';
import 'active_trip_screen.dart';
import 'statistics_screen.dart';
import 'trip_list_screen.dart';
import 'vehicle_form_screen.dart';

/// Detail vozidla – začatie jazdy, rozpis jázd, štatistiky.
class VehicleDetailScreen extends StatefulWidget {
  final int vehicleId;

  const VehicleDetailScreen({super.key, required this.vehicleId});

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TripProvider>().loadTrips(widget.vehicleId);
  }

  Future<void> _startOrContinueTrip(Vehicle vehicle) async {
    final trips = context.read<TripProvider>();
    var trip = trips.activeTrip(vehicle.id!);
    trip ??= await trips.startTrip(vehicle);
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ActiveTripScreen(vehicleId: vehicle.id!)),
    );
  }

  Future<void> _edit(Vehicle vehicle) async {
    final updated = await Navigator.push<Vehicle>(
      context,
      MaterialPageRoute(builder: (_) => VehicleFormScreen(vehicle: vehicle)),
    );
    if (updated != null && mounted) {
      await context.read<VehicleProvider>().update(updated);
    }
  }

  Future<void> _delete(Vehicle vehicle) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zmazať vozidlo?'),
        content: Text('Vozidlo ${vehicle.plate} a všetky jeho jazdy budú vymazané.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Zrušiť')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Zmazať')),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<VehicleProvider>().delete(vehicle.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = context.watch<VehicleProvider>().byId(widget.vehicleId);
    if (vehicle == null) return const Scaffold();

    final trips = context.watch<TripProvider>();
    final stats = trips.statsFor(vehicle.id!);
    final active = trips.activeTrip(vehicle.id!);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(vehicle.plate),
        actions: [
          IconButton(
              icon: const Icon(Icons.edit), tooltip: 'Upraviť', onPressed: () => _edit(vehicle)),
          IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Zmazať',
              onPressed: () => _delete(vehicle)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              VehiclePhoto(path: vehicle.photoPath, size: 110, radius: 16),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vehicle.title, style: text.headlineSmall),
                    const SizedBox(height: 4),
                    Text('EČV: ${vehicle.plate}'),
                    if (vehicle.year != null) Text('Rok výroby: ${vehicle.year}'),
                    Text('Palivo: ${vehicle.fuelType}'),
                    Text('Tachometer: ${formatKm(vehicle.odometer)}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 64,
            child: FilledButton.icon(
              onPressed: () => _startOrContinueTrip(vehicle),
              style: active != null
                  ? FilledButton.styleFrom(backgroundColor: Colors.orange.shade700)
                  : null,
              icon: Icon(active != null ? Icons.timer : Icons.play_arrow, size: 28),
              label: Text(active != null ? 'Pokračovať v jazde' : 'Zadať jazdu',
                  style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => TripListScreen(vehicleId: vehicle.id!)),
                    ),
                    icon: const Icon(Icons.list_alt),
                    label: const Text('Rozpis jázd'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => StatisticsScreen(vehicleId: vehicle.id!)),
                    ),
                    icon: const Icon(Icons.bar_chart),
                    label: const Text('Štatistiky'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Prehľad', style: text.titleMedium),
          const SizedBox(height: 8),
          StatRow(
            left: StatTile(
                icon: Icons.route, label: 'Najazdené', value: formatKm(stats.totalDistance)),
            right: StatTile(
                icon: Icons.local_gas_station,
                label: 'Priemerná spotreba',
                value: formatConsumption(stats.averageConsumption)),
          ),
          StatRow(
            left: StatTile(
                icon: Icons.euro, label: 'Náklady spolu', value: formatEur(stats.totalCost)),
            right: StatTile(
                icon: Icons.flag, label: 'Počet jázd', value: '${stats.tripCount}'),
          ),
        ],
      ),
    );
  }
}
