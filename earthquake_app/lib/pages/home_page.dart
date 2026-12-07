
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_data_provider.dart';
import '../utils/helper_functions.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  // Show sorting dialog
  void _showSortingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sort by'),
        content: Consumer<AppDataProvider>(
          builder: (context, provider, child) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioGroup(
                groupValue: provider.orderBy,
                value: 'magnitude',
                label: 'Magnitude-Desc',
                onChange: (value) {
                  provider.setOrder(value!);
                },
              ),
              RadioGroup(
                groupValue: provider.orderBy,
                value: 'magnitude-asc',
                label: 'Magnitude-Asc',
                onChange: (value) {
                  provider.setOrder(value!);
                },
              ),
              RadioGroup(
                groupValue: provider.orderBy,
                value: 'time',
                label: 'Time-Desc',
                onChange: (value) {
                  provider.setOrder(value!);
                },
              ),
              RadioGroup(
                groupValue: provider.orderBy,
                value: 'time-asc',
                label: 'Time-Asc',
                onChange: (value) {
                  provider.setOrder(value!);
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Earthquake App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortingDialog,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsPage(),
                ),
              );
            },
          ),
        ],
      ),

      body: Consumer<AppDataProvider>(
        builder: (context, provider, child) {
          // Data is loading
          if (!provider.hasDataLoaded && provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(provider.errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: provider.getEarthquakeData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!provider.hasDataLoaded) {
            return const Center(
              child: Text('Please wait ...'),
            );
          }

          // No records found
          if (provider.earthquakeModel!.features.isEmpty) {
            return const Center(
              child: Text('No record found'),
            );
          }

          // Display earthquake records
          return ListView.builder(
            itemCount: provider.earthquakeModel!.features.length,
            itemBuilder: (context, index) {
              final data = provider
                  .earthquakeModel!
                  .features[index]
                  .properties;

              return ListTile(
                title: Text(
                  data.place,
                ),
                subtitle: Text(
                  getFormattedDateTime(
                    data.time,
                    'EEE MMM dd yyyy hh:mm a',
                  ),
                ),
                trailing: Chip(
                  avatar: data.alert == null
                      ? null
                      : CircleAvatar(
                          backgroundColor:
                              provider.getAlertColor(data.alert!),
                        ),
                  label: Text('${data.mag}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Custom RadioGroup widget
class RadioGroup extends StatelessWidget {
  final String groupValue;
  final String value;
  final String label;
  final Function(String?) onChange;

  const RadioGroup({
    super.key,
    required this.groupValue,
    required this.value,
    required this.label,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Radio<String>(
          value: value,
          groupValue: groupValue,
          onChanged: onChange,
        ),
        Text(label),
      ],
    );
  }
}
