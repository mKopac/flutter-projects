import 'trip.dart';

/// Súhrnné štatistiky pre jedno vozidlo (počítané z ukončených jázd).
class VehicleStats {
  final int tripCount;
  final int refuelCount;
  final double totalDistance;
  final double totalLiters;
  final double totalCost;
  final Duration totalDuration;

  const VehicleStats({
    required this.tripCount,
    required this.refuelCount,
    required this.totalDistance,
    required this.totalLiters,
    required this.totalCost,
    required this.totalDuration,
  });

  factory VehicleStats.fromTrips(List<Trip> trips) {
    final finished = trips.where((t) => !t.isActive).toList();
    return VehicleStats(
      tripCount: finished.length,
      refuelCount: finished.fold(0, (s, t) => s + t.refuels.length),
      totalDistance: finished.fold(0.0, (s, t) => s + t.distance),
      totalLiters: finished.fold(0.0, (s, t) => s + t.liters),
      totalCost: finished.fold(0.0, (s, t) => s + t.cost),
      totalDuration: finished.fold(Duration.zero, (s, t) => s + t.duration),
    );
  }

  /// Priemerná spotreba l/100 km.
  double? get averageConsumption =>
      totalDistance > 0 && totalLiters > 0 ? totalLiters / totalDistance * 100 : null;

  double? get costPerKm => totalDistance > 0 && totalCost > 0 ? totalCost / totalDistance : null;

  double? get averagePricePerLiter => totalLiters > 0 ? totalCost / totalLiters : null;

  double? get averageTripDistance => tripCount > 0 ? totalDistance / tripCount : null;
}
