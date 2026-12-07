import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../utils/format.dart';
import '../widgets/date_time_field.dart';
import '../widgets/refuel_tile.dart';
import 'refuel_form_screen.dart';
import 'trip_summary_screen.dart';

/// Prebiehajúca jazda – stopky, tankovanie počas jazdy a ukončenie.
class ActiveTripScreen extends StatefulWidget {
  final int vehicleId;

  const ActiveTripScreen({super.key, required this.vehicleId});

  @override
  State<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends State<ActiveTripScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Čas jazdy sa počíta z času začiatku, timer len prekresľuje obrazovku.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _finish(Trip trip) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TripSummaryScreen(
          vehicleId: trip.vehicleId,
          tripId: trip.id!,
          finishing: true,
          endTime: DateTime.now(),
        ),
      ),
    );
    if (saved == true && mounted) Navigator.pop(context);
  }

  /// Úprava času začiatku prebiehajúcej jazdy (napr. ak ste zabudli stlačiť štart).
  Future<void> _editStart(Trip trip) async {
    var value = trip.startTime;
    final result = await showDialog<DateTime>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final inFuture = value.isAfter(DateTime.now());
          return AlertDialog(
            title: const Text('Začiatok jazdy'),
            content: DateTimeField(
              label: 'Dátum a čas začiatku',
              value: value,
              errorText: inFuture ? 'Začiatok nemôže byť v budúcnosti' : null,
              onChanged: (d) => setDialogState(() => value = d),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Zrušiť')),
              FilledButton(
                onPressed: inFuture ? null : () => Navigator.pop(context, value),
                child: const Text('Uložiť'),
              ),
            ],
          );
        },
      ),
    );
    if (result != null && mounted) {
      await context.read<TripProvider>().saveTrip(trip.copyWith(startTime: result));
    }
  }

  Future<void> _cancel(Trip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zrušiť jazdu?'),
        content: const Text('Jazda aj tankovania zadané počas nej budú zmazané.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Nie')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Áno, zrušiť')),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<TripProvider>().deleteTrip(trip);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripProvider>().activeTrip(widget.vehicleId);
    if (trip == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Žiadna aktívna jazda')));
    }
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jazda prebieha'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cancel_outlined),
            tooltip: 'Zrušiť jazdu',
            onPressed: () => _cancel(trip),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: theme.colorScheme.primaryContainer,
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                const Icon(Icons.timer, size: 32),
                const SizedBox(height: 8),
                Text(
                  formatDuration(trip.duration),
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _editStart(trip),
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text('Začiatok: ${formatDateTime(trip.startTime)}'),
                ),
                Text('Tachometer na začiatku: ${formatKm(trip.startOdometer)}'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                    child: Text('Tankovania počas jazdy', style: theme.textTheme.titleMedium)),
                TextButton.icon(
                  onPressed: () => openRefuelForm(context, trip),
                  icon: const Icon(Icons.add),
                  label: const Text('Pridať'),
                ),
              ],
            ),
          ),
          Expanded(
            child: trip.refuels.isEmpty
                ? const Center(child: Text('Zatiaľ ste netankovali.'))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: trip.refuels.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final r = trip.refuels[i];
                      return RefuelTile(
                        refuel: r,
                        onEdit: () => openRefuelForm(context, trip, refuel: r),
                        onDelete: () => confirmDeleteRefuel(context, r),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: () => openRefuelForm(context, trip),
                        icon: const Icon(Icons.local_gas_station),
                        label: const Text('Tankovanie'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
                        onPressed: () => _finish(trip),
                        icon: const Icon(Icons.stop),
                        label: const Text('Ukončiť jazdu'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
