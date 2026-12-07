import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/refuel.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../services/location_service.dart';
import '../utils/format.dart';
import '../widgets/date_time_field.dart';
import '../widgets/number_field.dart';

/// Otvorí formulár tankovania pre jazdu [trip] a výsledok uloží cez provider.
/// Ak je zadaný [refuel], ide o úpravu existujúceho záznamu.
Future<void> openRefuelForm(BuildContext context, Trip trip, {Refuel? refuel}) async {
  final result = await Navigator.push<Refuel>(
    context,
    MaterialPageRoute(
      builder: (_) => RefuelFormScreen(
        vehicleId: trip.vehicleId,
        tripId: trip.id,
        initialOdometer: trip.refuels.isEmpty
            ? trip.startOdometer
            : trip.refuels.map((r) => r.odometer).reduce((a, b) => a > b ? a : b),
        minOdometer: trip.startOdometer,
        refuel: refuel,
      ),
    ),
  );
  if (result == null || !context.mounted) return;
  final provider = context.read<TripProvider>();
  if (refuel == null) {
    await provider.addRefuel(result);
  } else {
    await provider.updateRefuel(result);
  }
}

/// Potvrdenie a zmazanie tankovania.
Future<void> confirmDeleteRefuel(BuildContext context, Refuel refuel) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Zmazať tankovanie?'),
      content: Text('${refuel.station} – ${formatLiters(refuel.liters)}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Zrušiť')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Zmazať')),
      ],
    ),
  );
  if (ok == true && context.mounted) {
    await context.read<TripProvider>().deleteRefuel(refuel);
  }
}

/// Formulár tankovania s validáciou čísel a GPS polohou čerpacej stanice.
/// Výsledok (Refuel) sa vráti cez Navigator.pop.
class RefuelFormScreen extends StatefulWidget {
  final int vehicleId;
  final int? tripId;
  final double initialOdometer;
  final double? minOdometer;
  final Refuel? refuel; // null = nové tankovanie

  const RefuelFormScreen({
    super.key,
    required this.vehicleId,
    required this.initialOdometer,
    this.tripId,
    this.minOdometer,
    this.refuel,
  });

  @override
  State<RefuelFormScreen> createState() => _RefuelFormScreenState();
}

class _RefuelFormScreenState extends State<RefuelFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _station;
  late final TextEditingController _liters;
  late final TextEditingController _price;
  late final TextEditingController _odometer;
  late DateTime _date;
  double? _lat;
  double? _lon;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    final r = widget.refuel;
    _station = TextEditingController(text: r?.station);
    _liters = TextEditingController(text: numberToField(r?.liters));
    _price = TextEditingController(text: numberToField(r?.price));
    _odometer = TextEditingController(text: numberToField(r?.odometer ?? widget.initialOdometer));
    _date = r?.date ?? DateTime.now();
    _lat = r?.latitude;
    _lon = r?.longitude;
  }

  @override
  void dispose() {
    for (final c in [_station, _liters, _price, _odometer]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _getLocation() async {
    setState(() => _locating = true);
    try {
      final pos = await LocationService.currentPosition();
      setState(() {
        _lat = pos.latitude;
        _lon = pos.longitude;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final refuel = Refuel(
      id: widget.refuel?.id,
      vehicleId: widget.vehicleId,
      tripId: widget.refuel?.tripId ?? widget.tripId,
      date: _date,
      liters: parseNumber(_liters.text)!,
      price: parseNumber(_price.text)!,
      odometer: parseNumber(_odometer.text)!,
      station: _station.text.trim(),
      latitude: _lat,
      longitude: _lon,
    );
    Navigator.pop(context, refuel);
  }

  @override
  Widget build(BuildContext context) {
    final liters = parseNumber(_liters.text);
    final price = parseNumber(_price.text);
    final odometer = parseNumber(_odometer.text);
    final pricePerLiter =
        (liters != null && liters > 0 && price != null) ? price / liters : null;

    // Automatický výpočet spotreby od posledného tankovania.
    double? consumption;
    double? sinceKm;
    if (liters != null && odometer != null) {
      final last = context
          .read<TripProvider>()
          .lastRefuelBefore(widget.vehicleId, odometer, excludeId: widget.refuel?.id);
      if (last != null) {
        sinceKm = odometer - last.odometer;
        if (sinceKm > 0) consumption = liters / sinceKm * 100;
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.refuel == null ? 'Nové tankovanie' : 'Upraviť tankovanie')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DateTimeField(
              label: 'Dátum a čas tankovania',
              value: _date,
              onChanged: (d) => setState(() => _date = d),
            ),
            const SizedBox(height: 4),
            const SizedBox(height: 8),
            TextFormField(
              controller: _station,
              decoration: const InputDecoration(
                labelText: 'Čerpacia stanica',
                hintText: 'napr. Slovnaft Nitra',
                prefixIcon: Icon(Icons.local_gas_station),
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Zadajte názov stanice' : null,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: NumberField(
                    controller: _liters,
                    label: 'Natankované',
                    suffix: 'l',
                    min: 0.1,
                    max: 200,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NumberField(
                    controller: _price,
                    label: 'Cena spolu',
                    suffix: '€',
                    min: 0.01,
                    max: 2000,
                    onChanged: (_) => setState(() {}),
                    extraValidator: (value) {
                      final l = parseNumber(_liters.text);
                      if (l == null || l <= 0) return null;
                      final ppl = value / l;
                      if (ppl < 0.3 || ppl > 5) return 'Cena/liter je nereálna';
                      return null;
                    },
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
              min: widget.minOdometer ?? 0,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Automatický výpočet', style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Text('Cena za liter: '
                        '${pricePerLiter == null ? '–' : '${formatNumber(pricePerLiter, 3)} €/l'}'),
                    Text(sinceKm != null && sinceKm > 0
                        ? 'Od posledného tankovania: ${formatKm(sinceKm)}'
                        : 'Od posledného tankovania: –'),
                    Text('Spotreba: ${formatConsumption(consumption)}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.location_on),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(_lat == null
                          ? 'Poloha stanice nie je zaznamenaná'
                          : 'GPS: ${_lat!.toStringAsFixed(5)}, ${_lon!.toStringAsFixed(5)}'),
                    ),
                    _locating
                        ? const SizedBox(
                            width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                        : TextButton.icon(
                            onPressed: _getLocation,
                            icon: const Icon(Icons.my_location),
                            label: const Text('Zistiť'),
                          ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Uložiť tankovanie'),
            ),
          ],
        ),
      ),
    );
  }
}
