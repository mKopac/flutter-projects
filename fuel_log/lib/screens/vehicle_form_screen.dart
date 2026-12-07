import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/vehicle.dart';
import '../services/photo_service.dart';
import '../utils/format.dart';
import '../widgets/number_field.dart';
import '../widgets/vehicle_photo.dart';

/// Formulár na pridanie alebo úpravu vozidla (aj s fotkou).
/// Výsledok sa vráti cez Navigator.pop(vehicle).
class VehicleFormScreen extends StatefulWidget {
  final Vehicle? vehicle; // null = nové vozidlo

  const VehicleFormScreen({super.key, this.vehicle});

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  static const fuelTypes = ['Benzín', 'Nafta', 'LPG', 'Hybrid'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plate;
  late final TextEditingController _brand;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _odometer;
  late String _fuelType;
  String? _photoPath;

  bool get _isEdit => widget.vehicle != null;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _plate = TextEditingController(text: v?.plate);
    _brand = TextEditingController(text: v?.brand);
    _model = TextEditingController(text: v?.model);
    _year = TextEditingController(text: v?.year?.toString());
    _odometer = TextEditingController(text: numberToField(v?.odometer));
    _fuelType = v?.fuelType ?? fuelTypes.first;
    _photoPath = v?.photoPath;
  }

  @override
  void dispose() {
    for (final c in [_plate, _brand, _model, _year, _odometer]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Odfotiť'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Vybrať z galérie'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final path = await PhotoService.pick(source);
      if (path != null) setState(() => _photoPath = path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Fotku sa nepodarilo načítať: $e')));
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final vehicle = Vehicle(
      id: widget.vehicle?.id,
      plate: _plate.text.trim().toUpperCase(),
      brand: _brand.text.trim(),
      model: _model.text.trim(),
      year: int.tryParse(_year.text.trim()),
      fuelType: _fuelType,
      odometer: parseNumber(_odometer.text) ?? 0,
      photoPath: _photoPath,
    );
    Navigator.pop(context, vehicle);
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Povinné pole' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Upraviť vozidlo' : 'Nové vozidlo')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  children: [
                    VehiclePhoto(path: _photoPath, size: 140, radius: 16),
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: CircleAvatar(
                        radius: 18,
                        child: Icon(
                            _photoPath == null ? Icons.add_a_photo : Icons.edit, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(onPressed: _pickPhoto, child: const Text('Nahrať fotku')),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _plate,
              decoration: const InputDecoration(
                labelText: 'EČV (evidenčné číslo)',
                hintText: 'napr. NR123AB',
                prefixIcon: Icon(Icons.badge_outlined),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (v) {
                final r = _required(v);
                if (r != null) return r;
                final plate = v!.replaceAll(RegExp(r'[\s-]'), '');
                if (!RegExp(r'^[A-Za-z0-9]{5,8}$').hasMatch(plate)) {
                  return 'EČV musí mať 5 – 8 znakov (písmená a číslice)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _brand,
                    decoration: const InputDecoration(
                        labelText: 'Značka', border: OutlineInputBorder()),
                    textCapitalization: TextCapitalization.words,
                    validator: _required,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _model,
                    decoration: const InputDecoration(
                        labelText: 'Model', border: OutlineInputBorder()),
                    textCapitalization: TextCapitalization.words,
                    validator: _required,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: NumberField(
                    controller: _year,
                    label: 'Rok výroby',
                    decimal: false,
                    required: false,
                    min: 1950,
                    max: DateTime.now().year + 1,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _fuelType,
                    decoration: const InputDecoration(
                        labelText: 'Palivo', border: OutlineInputBorder()),
                    items: fuelTypes
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (v) => setState(() => _fuelType = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            NumberField(
              controller: _odometer,
              label: 'Stav tachometra',
              suffix: 'km',
              icon: Icons.speed,
              min: 0,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Uložiť'),
            ),
          ],
        ),
      ),
    );
  }
}
