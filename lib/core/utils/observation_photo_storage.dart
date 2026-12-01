import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ObservationPhotoStorage {
  static Future<void> delete(String? photoPath) async {
    if (photoPath == null || photoPath.isEmpty) return;
    final documents = await getApplicationDocumentsDirectory();
    final photoDirectory = p.join(documents.path, 'observation_photos');
    if (!p.isWithin(photoDirectory, photoPath)) return;
    final file = File(photoPath);
    if (await file.exists()) await file.delete();
  }

  static Future<void> deleteAll(Iterable<String?> paths) async {
    for (final path in paths.toSet()) {
      await delete(path);
    }
  }
}
