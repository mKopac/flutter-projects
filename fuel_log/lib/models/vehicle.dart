/// Vozidlo – auto, ktorému vedieme knihu jázd.
class Vehicle {
  final int? id;
  final String plate; // EČV
  final String brand;
  final String model;
  final int? year;
  final String fuelType;
  final double odometer; // aktuálny stav tachometra (km)
  final String? photoPath;

  const Vehicle({
    this.id,
    required this.plate,
    required this.brand,
    required this.model,
    this.year,
    this.fuelType = 'Benzín',
    this.odometer = 0,
    this.photoPath,
  });

  String get title => '$brand $model';

  Vehicle copyWith({
    int? id,
    String? plate,
    String? brand,
    String? model,
    int? year,
    String? fuelType,
    double? odometer,
    String? photoPath,
  }) {
    return Vehicle(
      id: id ?? this.id,
      plate: plate ?? this.plate,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      fuelType: fuelType ?? this.fuelType,
      odometer: odometer ?? this.odometer,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'plate': plate,
        'brand': brand,
        'model': model,
        'year': year,
        'fuel_type': fuelType,
        'odometer': odometer,
        'photo_path': photoPath,
      };

  factory Vehicle.fromMap(Map<String, dynamic> map) => Vehicle(
        id: map['id'] as int?,
        plate: map['plate'] as String,
        brand: map['brand'] as String,
        model: map['model'] as String,
        year: map['year'] as int?,
        fuelType: map['fuel_type'] as String? ?? 'Benzín',
        odometer: (map['odometer'] as num?)?.toDouble() ?? 0,
        photoPath: map['photo_path'] as String?,
      );
}
