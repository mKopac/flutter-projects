import 'refuel.dart';

/// Jedna jazda vozidlom.
class Trip {
  final int? id;
  final int vehicleId;
  final DateTime startTime;
  final DateTime? endTime; // null = jazda práve prebieha
  final double startOdometer;
  final double? endOdometer;
  final String note;

  /// Tankovania počas jazdy (nenačítavajú sa z tabuľky trips, ale z refuels).
  final List<Refuel> refuels;

  const Trip({
    this.id,
    required this.vehicleId,
    required this.startTime,
    this.endTime,
    required this.startOdometer,
    this.endOdometer,
    this.note = '',
    this.refuels = const [],
  });

  bool get isActive => endTime == null;

  /// Prejdená vzdialenosť v km.
  double get distance =>
      endOdometer == null ? 0 : (endOdometer! - startOdometer).clamp(0, double.infinity);

  /// Trvanie jazdy (pri prebiehajúcej jazde po aktuálny čas).
  Duration get duration => (endTime ?? DateTime.now()).difference(startTime);

  double get liters => refuels.fold(0, (sum, r) => sum + r.liters);
  double get cost => refuels.fold(0, (sum, r) => sum + r.price);

  /// Spotreba v l/100 km (tankované litre / prejdené km × 100).
  double? get consumption => distance > 0 && liters > 0 ? liters / distance * 100 : null;

  /// Náklady na 1 km.
  double? get costPerKm => distance > 0 && cost > 0 ? cost / distance : null;

  /// Priemerná rýchlosť v km/h.
  double? get averageSpeed {
    final hours = duration.inSeconds / 3600;
    return hours > 0 && distance > 0 ? distance / hours : null;
  }

  Trip copyWith({
    int? id,
    int? vehicleId,
    DateTime? startTime,
    DateTime? endTime,
    double? startOdometer,
    double? endOdometer,
    String? note,
    List<Refuel>? refuels,
  }) {
    return Trip(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startOdometer: startOdometer ?? this.startOdometer,
      endOdometer: endOdometer ?? this.endOdometer,
      note: note ?? this.note,
      refuels: refuels ?? this.refuels,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'vehicle_id': vehicleId,
        'start_time': startTime.toIso8601String(),
        'end_time': endTime?.toIso8601String(),
        'start_odometer': startOdometer,
        'end_odometer': endOdometer,
        'note': note,
      };

  factory Trip.fromMap(Map<String, dynamic> map, {List<Refuel> refuels = const []}) => Trip(
        id: map['id'] as int?,
        vehicleId: map['vehicle_id'] as int,
        startTime: DateTime.parse(map['start_time'] as String),
        endTime: map['end_time'] == null ? null : DateTime.parse(map['end_time'] as String),
        startOdometer: (map['start_odometer'] as num).toDouble(),
        endOdometer: (map['end_odometer'] as num?)?.toDouble(),
        note: map['note'] as String? ?? '',
        refuels: refuels,
      );
}
