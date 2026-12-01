import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ObservationPhotoStorage {
  ObservationPhotoStorage({Future<Directory> Function()? documentsDirectory})
    : _documentsDirectory =
          documentsDirectory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _documentsDirectory;

  Future<String> copy(String sourcePath) async {
    final documents = await _documentsDirectory();
    final photoDirectory = Directory(
      p.join(documents.path, 'observation_photos'),
    );
    await photoDirectory.create(recursive: true);
    final extension = p.extension(sourcePath);
    final fileName =
        '${DateTime.now().microsecondsSinceEpoch}'
        '${extension.isEmpty ? '.jpg' : extension}';
    final savedPath = p.join(photoDirectory.path, fileName);
    await File(sourcePath).copy(savedPath);
    return savedPath;
  }

  Future<void> delete(String? photoPath) async {
    if (photoPath == null || photoPath.isEmpty) return;
    final documents = await _documentsDirectory();
    final photoDirectory = p.join(documents.path, 'observation_photos');
    if (!p.isWithin(photoDirectory, photoPath)) return;
    final file = File(photoPath);
    if (await file.exists()) await file.delete();
  }

  Future<void> deleteAll(Iterable<String?> paths) async {
    for (final path in paths.toSet()) {
      await delete(path);
    }
  }
}

class ObservationPhotoDraft {
  ObservationPhotoDraft(this._storage);

  final ObservationPhotoStorage _storage;
  String? _stagedPath;

  Future<void> replace(String path) async {
    final previous = _stagedPath;
    _stagedPath = path;
    if (previous != null && previous != path) await _storage.delete(previous);
  }

  Future<void> remove() async {
    final path = _stagedPath;
    _stagedPath = null;
    await _storage.delete(path);
  }

  void commit() {
    _stagedPath = null;
  }

  Future<void> discard() => remove();
}
