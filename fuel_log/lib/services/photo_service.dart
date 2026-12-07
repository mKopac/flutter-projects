import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Odfotenie / výber fotky a jej uloženie do priečinka aplikácie.
class PhotoService {
  static final _picker = ImagePicker();

  /// Vráti cestu k uloženej fotke alebo null, ak používateľ nič nevybral.
  static Future<String?> pick(ImageSource source) async {
    final file = await _picker.pickImage(source: source, maxWidth: 1200, imageQuality: 80);
    if (file == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(dir.path, 'vehicle_photos'));
    if (!await photosDir.exists()) await photosDir.create(recursive: true);

    final name = 'vehicle_${DateTime.now().millisecondsSinceEpoch}${p.extension(file.path)}';
    final saved = await File(file.path).copy(p.join(photosDir.path, name));
    return saved.path;
  }
}
