import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../providers/vehicle_provider.dart';
import '../utils/format.dart';
import '../widgets/date_time_field.dart';
import '../widgets/number_field.dart';
import '../widgets/refuel_tile.dart';
import '../widgets/stat_tile.dart';
import 'refuel_form_screen.dart';

/// Súhrn jazdy: zadanie prejdenej vzdialenosti, kontrola a úprava údajov,
/// automatický výpočet spotreby. Používa sa pri ukončení jazdy aj pri úprave
/// jazdy z rozpisu. Pri uložení vráti Navigator.pop(true).
class TripSummaryScreen extends StatefulWidget {
  final int vehicleId;
  final int tripId;
  final bool finishing; // true = práve ukončujeme jazdu
  final DateTime? endTime;

  const TripSummaryScreen({
    super.key,
    required this.vehicleId,
    required this.tripId,
    this.finishing = false,
    this.endTime,
  });

  @override
  State<TripSummaryScreen> createState() => _TripSummaryScreenState();
}

class _TripSummaryScreenState extends State<TripSummaryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _startOdo;
  late final TextEditingController _endOdo;
  late final TextEditingController _distance;
  late final TextEditingController _note;
  late DateTime _start;
  late DateTime _end;

  @override
  void initState() {
    super.initState();
    final trip = context.read<TripProvider>().tripById(widget.vehicleId, widget.tripId)!;
    _start = trip.startTime;
    _end = widget.endTime ?? trip.endTime ?? DateTime.now();
    _startOdo = TextEditingController(text: numberToField(trip.startOdometer));
    _endOdo = TextEditingController(text: numberToField(trip.endOdometer));
    _distance = TextEditingController(
        text: trip.endOdometer == null ? '' : numberToField(trip.distance));
    _note = TextEditingController(text: trip.note);
  }

  @override
  void dispose() {
    for (final c in [_startOdo, _endOdo, _distance, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  // Vzdialenosť a koncový stav tachometra sa navzájom dopočítavajú.
  void _onDistanceChanged(String text) {
    final start = parseNumber(_startOdo.text);
    final dist = parseNumber(text);
    if (start != null && dist != null) _endOdo.text = numberToField(start + dist);
    setState(() {});
  }

  void _onOdometerChanged(String _) {
    final start = parseNumber(_startOdo.text);
    final end = parseNumber(_endOdo.text);
    if (start != null && end != null && end >= start) {
      _distance.text = numberToField(end - start);
    }
    setState(() {});
  }

  /// Rozpracovaná jazda podľa aktuálnych hodnôt vo formulári.
  Trip _draft(Trip trip) => Trip(
        id: trip.id,
        vehicleId: trip.vehicleId,
        startTime: _start,
        endTime: _end,
        startOdometer: parseNumber(_startOdo.text) ?? trip.startOdometer,
        endOdometer: parseNumber(_endOdo.text),
        note: _note.text.trim(),
        refuels: trip.refuels,
      );

  Future<void> _save(Trip trip) async {
    if (!_formKey.currentState!.validate()) return;
    if (!_end.isAfter(_start)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Koniec jazdy musí byť po jej začiatku.')));
      return;
    }
    final draft = _draft(trip);
    await context.read<TripProvider>().saveTrip(draft);
    if (!mounted) return;
    await context.read<VehicleProvider>().updateOdometer(draft.vehicleId, draft.endOdometer!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.finishing ? 'Jazda bola uložená' : 'Zmeny uložené')));
    Navigator.pop(context, true);
  }

  Future<void> _delete(Trip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zmazať jazdu?'),
        content: const Text('Jazda aj jej tankovania budú vymazané.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Zrušiť')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Zmazať')),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<TripProvider>().deleteTrip(trip);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripProvider>().tripById(widget.vehicleId, widget.tripId);
    if (trip == null) return const Scaffold();

    final draft = _draft(trip);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.finishing ? 'Ukončenie jazdy' : 'Detail jazdy'),
        actions: [
          if (!widget.finishing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Zmazať jazdu',
              onPressed: () => _delete(trip),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.finishing)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('Zadajte prejdenú vzdialenosť alebo konečný stav tachometra '
                    'a skontrolujte údaje.'),
              ),
            Text('Čas jazdy', style: text.titleMedium),
            const SizedBox(height: 8),
            DateTimeField(
              label: 'Začiatok jazdy',
              value: _start,
              onChanged: (d) => setState(() => _start = d),
            ),
            const SizedBox(height: 12),
            DateTimeField(
              label: 'Koniec jazdy',
              value: _end,
              errorText: _end.isAfter(_start) ? null : 'Koniec musí byť po začiatku',
              onChanged: (d) => setState(() => _end = d),
            ),
            const SizedBox(height: 8),
            Text('Trvanie: ${_end.isAfter(_start) ? formatDuration(_end.difference(_start)) : '–'}'),
            const SizedBox(height: 16),
            Text('Vzdialenosť', style: text.titleMedium),
            const SizedBox(height: 8),
            NumberField(
              controller: _distance,
              label: 'Prejdená vzdialenosť',
              suffix: 'km',
              icon: Icons.route,
              min: 0.1,
              max: 5000,
              onChanged: _onDistanceChanged,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: NumberField(
                    controller: _startOdo,
                    label: 'Tachometer – začiatok',
                    suffix: 'km',
                    min: 0,
                    onChanged: _onOdometerChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NumberField(
                    controller: _endOdo,
                    label: 'Tachometer – koniec',
                    suffix: 'km',
                    min: 0,
                    onChanged: _onOdometerChanged,
                    extraValidator: (end) {
                      final start = parseNumber(_startOdo.text);
                      if (start != null && end <= start) return 'Musí byť väčší ako začiatok';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Poznámka (nepovinné)',
                hintText: 'napr. Nitra – Bratislava',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('Tankovania', style: text.titleMedium)),
                TextButton.icon(
                  onPressed: () => openRefuelForm(context, trip),
                  icon: const Icon(Icons.add),
                  label: const Text('Pridať'),
                ),
              ],
            ),
            if (trip.refuels.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Počas jazdy sa netankovalo.'),
              ),
            ...trip.refuels.map((r) => RefuelTile(
                  refuel: r,
                  onEdit: () => openRefuelForm(context, trip, refuel: r),
                  onDelete: () => confirmDeleteRefuel(context, r),
                )),
            const SizedBox(height: 16),
            Text('Vypočítané štatistiky', style: text.titleMedium),
            const SizedBox(height: 8),
            StatRow(
              left: StatTile(
                  icon: Icons.route, label: 'Vzdialenosť', value: formatKm(draft.distance)),
              right: StatTile(
                  icon: Icons.local_gas_station,
                  label: 'Spotreba',
                  value: formatConsumption(draft.consumption)),
            ),
            StatRow(
              left: StatTile(
                  icon: Icons.water_drop, label: 'Natankované', value: formatLiters(draft.liters)),
              right: StatTile(icon: Icons.euro, label: 'Náklady', value: formatEur(draft.cost)),
            ),
            StatRow(
              left: StatTile(
                  icon: Icons.payments,
                  label: 'Cena za km',
                  value: draft.costPerKm == null ? '–' : '${formatNumber(draft.costPerKm!, 3)} €'),
              right: StatTile(
                  icon: Icons.speed,
                  label: 'Priemerná rýchlosť',
                  value: draft.averageSpeed == null
                      ? '–'
                      : '${formatNumber(draft.averageSpeed!, 0)} km/h'),
            ),
            if (trip.refuels.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('Spotreba sa vypočíta po pridaní tankovania.',
                    style: TextStyle(color: Colors.grey)),
              ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _save(trip),
              icon: const Icon(Icons.check),
              label: Text(widget.finishing ? 'Ukončiť a uložiť jazdu' : 'Uložiť zmeny'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
