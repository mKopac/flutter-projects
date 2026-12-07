import 'dart:io';

import 'package:flutter/material.dart';

/// Fotka vozidla alebo ikonka auta, ak fotka chýba.
class VehiclePhoto extends StatelessWidget {
  final String? path;
  final double size;
  final double radius;

  const VehiclePhoto({super.key, this.path, this.size = 64, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasPhoto = path != null && File(path!).existsSync();

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: colors.primaryContainer,
        child: hasPhoto
            ? Image.file(File(path!), fit: BoxFit.cover)
            : Icon(Icons.directions_car, size: size * 0.5, color: colors.onPrimaryContainer),
      ),
    );
  }
}
