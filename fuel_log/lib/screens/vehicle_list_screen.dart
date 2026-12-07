import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/vehicle.dart';
import '../providers/trip_provider.dart';
import '../providers/vehicle_provider.dart';
import '../widgets/vehicle_card.dart';
import 'vehicle_detail_screen.dart';
import 'vehicle_form_screen.dart';

/// Úvodná obrazovka – výber vozidla.
class VehicleListScreen extends StatefulWidget {
  const VehicleListScreen({super.key});

  @override
  State<VehicleListScreen> createState() => _VehicleListScreenState();
}

class _VehicleListScreenState extends State<VehicleListScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Načíta vozidlá z databázy a ku každému jeho jazdy (kvôli označeniu „Na ceste“).
  Future<void> _loadData() async {
    final vehicles = context.read<VehicleProvider>();
    final trips = context.read<TripProvider>();
    await vehicles.load();
    for (final v in vehicles.vehicles) {
      await trips.loadTrips(v.id!);
    }
  }

  Future<void> _addVehicle(BuildContext context) async {
    // Formulár vráti nové vozidlo cez Navigator.pop(vehicle).
    final vehicle = await Navigator.push<Vehicle>(
      context,
      MaterialPageRoute(builder: (_) => const VehicleFormScreen()),
    );
    if (vehicle != null && context.mounted) {
      await context.read<VehicleProvider>().add(vehicle);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Vozidlo ${vehicle.plate} pridané')));
      }
    }
  }

  void _openVehicle(BuildContext context, Vehicle vehicle) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VehicleDetailScreen(vehicleId: vehicle.id!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VehicleProvider>();
    final trips = context.watch<TripProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('FuelLog – moje vozidlá')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addVehicle(context),
        icon: const Icon(Icons.add),
        label: const Text('Nové vozidlo'),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.vehicles.isEmpty
              ? const _EmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  itemCount: provider.vehicles.length,
                  itemBuilder: (context, i) {
                    final v = provider.vehicles[i];
                    return VehicleCard(
                      vehicle: v,
                      hasActiveTrip: trips.activeTrip(v.id!) != null,
                      onTap: () => _openVehicle(context, v),
                    );
                  },
                ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_car_outlined, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text('Zatiaľ nemáte žiadne vozidlo.', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            const Text('Pridajte ho tlačidlom „Nové vozidlo“.', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
