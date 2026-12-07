import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../providers/vehicle_provider.dart';
import '../utils/format.dart';
import '../widgets/stat_tile.dart';

/// Štatistiky vozidla – priemerná spotreba, náklady, graf spotreby jázd.
class StatisticsScreen extends StatelessWidget {
  final int vehicleId;

  const StatisticsScreen({super.key, required this.vehicleId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final vehicle = context.watch<VehicleProvider>().byId(vehicleId);
    final stats = provider.statsFor(vehicleId);
    final withConsumption = provider
        .finishedTrips(vehicleId)
        .where((t) => t.consumption != null)
        .take(10)
        .toList()
        .reversed
        .toList();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Štatistiky ${vehicle?.plate ?? ''}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Spotreba a náklady', style: text.titleMedium),
          const SizedBox(height: 8),
          StatRow(
            left: StatTile(
                icon: Icons.local_gas_station,
                label: 'Priemerná spotreba',
                value: formatConsumption(stats.averageConsumption)),
            right: StatTile(
                icon: Icons.euro, label: 'Náklady spolu', value: formatEur(stats.totalCost)),
          ),
          StatRow(
            left: StatTile(
                icon: Icons.payments,
                label: 'Cena za km',
                value: stats.costPerKm == null ? '–' : '${formatNumber(stats.costPerKm!, 3)} €'),
            right: StatTile(
                icon: Icons.sell,
                label: 'Priemerná cena paliva',
                value: stats.averagePricePerLiter == null
                    ? '–'
                    : '${formatNumber(stats.averagePricePerLiter!, 3)} €/l'),
          ),
          StatRow(
            left: StatTile(
                icon: Icons.water_drop,
                label: 'Natankované spolu',
                value: formatLiters(stats.totalLiters)),
            right: StatTile(
                icon: Icons.receipt_long,
                label: 'Počet tankovaní',
                value: '${stats.refuelCount}'),
          ),
          const SizedBox(height: 16),
          Text('Jazdy', style: text.titleMedium),
          const SizedBox(height: 8),
          StatRow(
            left: StatTile(
                icon: Icons.route, label: 'Najazdené', value: formatKm(stats.totalDistance)),
            right: StatTile(icon: Icons.flag, label: 'Počet jázd', value: '${stats.tripCount}'),
          ),
          StatRow(
            left: StatTile(
                icon: Icons.timer,
                label: 'Čas za volantom',
                value: formatDurationShort(stats.totalDuration)),
            right: StatTile(
                icon: Icons.straighten,
                label: 'Priemerná jazda',
                value: stats.averageTripDistance == null
                    ? '–'
                    : formatKm(stats.averageTripDistance!)),
          ),
          const SizedBox(height: 16),
          Text('Spotreba posledných jázd (l/100 km)', style: text.titleMedium),
          const SizedBox(height: 8),
          withConsumption.isEmpty
              ? const Text('Zatiaľ nie sú jazdy s tankovaním.')
              : _ConsumptionChart(trips: withConsumption),
        ],
      ),
    );
  }
}

/// Jednoduchý stĺpcový graf poskladaný z Row / Column / Expanded.
class _ConsumptionChart extends StatelessWidget {
  final List<Trip> trips;
  const _ConsumptionChart({required this.trips});

  @override
  Widget build(BuildContext context) {
    final maxValue = trips.map((t) => t.consumption!).reduce((a, b) => a > b ? a : b);
    final color = Theme.of(context).colorScheme.primary;
    const chartHeight = 160.0;

    return SizedBox(
      height: chartHeight + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: trips.map((t) {
          final value = t.consumption!;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(formatNumber(value, 1), style: const TextStyle(fontSize: 11)),
                  const SizedBox(height: 2),
                  Container(
                    height: maxValue == 0 ? 0 : value / maxValue * chartHeight,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${t.startTime.day}.${t.startTime.month}.',
                      style: const TextStyle(fontSize: 11)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
