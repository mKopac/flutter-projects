/// Záznam o tankovaní.
class Refuel {
  final int? id;
  final int vehicleId;
  final int? tripId; // jazda, počas ktorej sa tankovalo (môže byť null)
  final DateTime date;
  final double liters;
  final double price; // celková cena v €
  final double odometer; // stav tachometra pri tankovaní
  final String station;
  final double? latitude;
  final double? longitude;

  const Refuel({
    this.id,
    required this.vehicleId,
    this.tripId,
    required this.date,
    required this.liters,
    required this.price,
    required this.odometer,
    required this.station,
    this.latitude,
    this.longitude,
  });

  /// Cena za 1 liter.
  double get pricePerLiter => liters > 0 ? price / liters : 0;

  bool get hasLocation => latitude != null && longitude != null;

  Refuel copyWith({
    int? id,
    int? vehicleId,
    int? tripId,
    DateTime? date,
    double? liters,
    double? price,
    double? odometer,
    String? station,
    double? latitude,
    double? longitude,
  }) {
    return Refuel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      tripId: tripId ?? this.tripId,
      date: date ?? this.date,
      liters: liters ?? this.liters,
      price: price ?? this.price,
      odometer: odometer ?? this.odometer,
      station: station ?? this.station,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'vehicle_id': vehicleId,
        'trip_id': tripId,
        'date': date.toIso8601String(),
        'liters': liters,
        'price': price,
        'odometer': odometer,
        'station': station,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory Refuel.fromMap(Map<String, dynamic> map) => Refuel(
        id: map['id'] as int?,
        vehicleId: map['vehicle_id'] as int,
        tripId: map['trip_id'] as int?,
        date: DateTime.parse(map['date'] as String),
        liters: (map['liters'] as num).toDouble(),
        price: (map['price'] as num).toDouble(),
        odometer: (map['odometer'] as num).toDouble(),
        station: map['station'] as String? ?? '',
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
      );
}
