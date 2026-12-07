import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../widgets/trip_tile.dart';
import 'active_trip_screen.dart';
import 'trip_summary_screen.dart';

/// Rozpis jázd vozidla. Po kliknutí je možné jazdu upraviť.
class TripListScreen extends StatelessWidget {
  final int vehicleId;

  const TripListScreen({super.key, required this.vehicleId});

  Future<void> _open(BuildContext context, Trip trip) async {
    final route = trip.isActive
        ? MaterialPageRoute(builder: (_) => ActiveTripScreen(vehicleId: vehicleId))
        : MaterialPageRoute<bool>(
            builder: (_) => TripSummaryScreen(vehicleId: vehicleId, tripId: trip.id!));
    await Navigator.push(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripProvider>().tripsFor(vehicleId);

    return Scaffold(
      appBar: AppBar(title: const Text('Rozpis jázd')),
      body: trips.isEmpty
          ? const Center(child: Text('Zatiaľ žiadne jazdy.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: trips.length,
              itemBuilder: (context, i) => TripTile(
                trip: trips[i],
                onTap: () => _open(context, trips[i]),
              ),
            ),
    );
  }
}
