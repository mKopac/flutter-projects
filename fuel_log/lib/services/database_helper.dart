import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/refuel.dart';
import '../models/trip.dart';
import '../models/vehicle.dart';

/// Práca s lokálnou SQLite databázou (vozidlá, jazdy, tankovania).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'fuel_log.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE vehicles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            plate TEXT NOT NULL,
            brand TEXT NOT NULL,
            model TEXT NOT NULL,
            year INTEGER,
            fuel_type TEXT,
            odometer REAL NOT NULL DEFAULT 0,
            photo_path TEXT
          )''');
        await db.execute('''
          CREATE TABLE trips (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicle_id INTEGER NOT NULL REFERENCES vehicles(id) ON DELETE CASCADE,
            start_time TEXT NOT NULL,
            end_time TEXT,
            start_odometer REAL NOT NULL,
            end_odometer REAL,
            note TEXT
          )''');
        await db.execute('''
          CREATE TABLE refuels (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicle_id INTEGER NOT NULL REFERENCES vehicles(id) ON DELETE CASCADE,
            trip_id INTEGER REFERENCES trips(id) ON DELETE CASCADE,
            date TEXT NOT NULL,
            liters REAL NOT NULL,
            price REAL NOT NULL,
            odometer REAL NOT NULL,
            station TEXT,
            latitude REAL,
            longitude REAL
          )''');
      },
    );
  }

  // ---------- Vozidlá ----------

  Future<List<Vehicle>> getVehicles() async {
    final db = await database;
    final rows = await db.query('vehicles', orderBy: 'brand, model');
    return rows.map(Vehicle.fromMap).toList();
  }

  Future<int> insertVehicle(Vehicle v) async {
    final db = await database;
    final map = v.toMap()..remove('id');
    return db.insert('vehicles', map);
  }

  Future<void> updateVehicle(Vehicle v) async {
    final db = await database;
    await db.update('vehicles', v.toMap(), where: 'id = ?', whereArgs: [v.id]);
  }

  Future<void> deleteVehicle(int id) async {
    final db = await database;
    await db.delete('vehicles', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Jazdy ----------

  /// Všetky jazdy vozidla aj s ich tankovaniami (najnovšie prvé).
  Future<List<Trip>> getTrips(int vehicleId) async {
    final db = await database;
    final tripRows = await db.query('trips',
        where: 'vehicle_id = ?', whereArgs: [vehicleId], orderBy: 'start_time DESC');
    final refuelRows = await db.query('refuels',
        where: 'vehicle_id = ?', whereArgs: [vehicleId], orderBy: 'date');
    final refuels = refuelRows.map(Refuel.fromMap).toList();

    return tripRows.map((row) {
      final id = row['id'] as int;
      return Trip.fromMap(row, refuels: refuels.where((r) => r.tripId == id).toList());
    }).toList();
  }

  Future<int> insertTrip(Trip t) async {
    final db = await database;
    final map = t.toMap()..remove('id');
    return db.insert('trips', map);
  }

  Future<void> updateTrip(Trip t) async {
    final db = await database;
    await db.update('trips', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<void> deleteTrip(int id) async {
    final db = await database;
    await db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Tankovania ----------

  Future<int> insertRefuel(Refuel r) async {
    final db = await database;
    final map = r.toMap()..remove('id');
    return db.insert('refuels', map);
  }

  Future<void> updateRefuel(Refuel r) async {
    final db = await database;
    await db.update('refuels', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
  }

  Future<void> deleteRefuel(int id) async {
    final db = await database;
    await db.delete('refuels', where: 'id = ?', whereArgs: [id]);
  }
}
