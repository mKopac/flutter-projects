import 'package:flutter/foundation.dart';

import '../models/refuel.dart';
import '../models/trip.dart';
import '../models/vehicle.dart';
import '../models/vehicle_stats.dart';
import '../services/database_helper.dart';

/// Stav jázd a tankovaní (pre každé vozidlo zvlášť).
class TripProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  final Map<int, List<Trip>> _trips = {};

  List<Trip> tripsFor(int vehicleId) => _trips[vehicleId] ?? const [];

  List<Trip> finishedTrips(int vehicleId) =>
      tripsFor(vehicleId).where((t) => !t.isActive).toList();

  Trip? activeTrip(int vehicleId) {
    for (final t in tripsFor(vehicleId)) {
      if (t.isActive) return t;
    }
    return null;
  }

  Trip? tripById(int vehicleId, int tripId) {
    for (final t in tripsFor(vehicleId)) {
      if (t.id == tripId) return t;
    }
    return null;
  }

  VehicleStats statsFor(int vehicleId) => VehicleStats.fromTrips(tripsFor(vehicleId));

  /// Posledné tankovanie vozidla pred daným stavom tachometra (na výpočet spotreby).
  Refuel? lastRefuelBefore(int vehicleId, double odometer, {int? excludeId}) {
    Refuel? best;
    for (final t in tripsFor(vehicleId)) {
      for (final r in t.refuels) {
        if (r.id == excludeId || r.odometer >= odometer) continue;
        if (best == null || r.odometer > best.odometer) best = r;
      }
    }
    return best;
  }

  Future<void> loadTrips(int vehicleId) async {
    _trips[vehicleId] = await _db.getTrips(vehicleId);
    notifyListeners();
  }

  // ---------- Jazdy ----------

  Future<Trip> startTrip(Vehicle vehicle) async {
    final trip = Trip(
      vehicleId: vehicle.id!,
      startTime: DateTime.now(),
      startOdometer: vehicle.odometer,
    );
    final id = await _db.insertTrip(trip);
    await loadTrips(vehicle.id!);
    return trip.copyWith(id: id);
  }

  /// Uloží zmeny jazdy (napr. ukončenie alebo ručnú úpravu hodnôt).
  Future<void> saveTrip(Trip trip) async {
    await _db.updateTrip(trip);
    await loadTrips(trip.vehicleId);
  }

  Future<void> deleteTrip(Trip trip) async {
    await _db.deleteTrip(trip.id!);
    await loadTrips(trip.vehicleId);
  }

  // ---------- Tankovania ----------

  Future<void> addRefuel(Refuel refuel) async {
    await _db.insertRefuel(refuel);
    await loadTrips(refuel.vehicleId);
  }

  Future<void> updateRefuel(Refuel refuel) async {
    await _db.updateRefuel(refuel);
    await loadTrips(refuel.vehicleId);
  }

  Future<void> deleteRefuel(Refuel refuel) async {
    await _db.deleteRefuel(refuel.id!);
    await loadTrips(refuel.vehicleId);
  }
}
