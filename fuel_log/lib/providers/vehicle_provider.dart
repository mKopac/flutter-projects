import 'package:flutter/foundation.dart';

import '../models/vehicle.dart';
import '../services/database_helper.dart';

/// Stav zoznamu vozidiel.
class VehicleProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  List<Vehicle> _vehicles = [];
  bool _loading = true;

  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);
  bool get loading => _loading;

  Vehicle? byId(int id) {
    for (final v in _vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  Future<void> load() async {
    _vehicles = await _db.getVehicles();
    _loading = false;
    notifyListeners();
  }

  Future<void> add(Vehicle vehicle) async {
    final id = await _db.insertVehicle(vehicle);
    _vehicles.add(vehicle.copyWith(id: id));
    notifyListeners();
  }

  Future<void> update(Vehicle vehicle) async {
    await _db.updateVehicle(vehicle);
    final i = _vehicles.indexWhere((v) => v.id == vehicle.id);
    if (i != -1) _vehicles[i] = vehicle;
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await _db.deleteVehicle(id);
    _vehicles.removeWhere((v) => v.id == id);
    notifyListeners();
  }

  /// Po ukončení jazdy posunie stav tachometra vozidla.
  Future<void> updateOdometer(int vehicleId, double odometer) async {
    final v = byId(vehicleId);
    if (v == null || odometer <= v.odometer) return;
    await update(v.copyWith(odometer: odometer));
  }
}
