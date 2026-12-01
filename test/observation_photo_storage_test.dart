import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:lablog/core/utils/observation_photo_storage.dart';

void main() {
  late Directory documents;
  late ObservationPhotoStorage storage;

  setUp(() async {
    documents = await Directory.systemTemp.createTemp('lablog-photo-test-');
    storage = ObservationPhotoStorage(
      documentsDirectory: () async => documents,
    );
  });

  tearDown(() => documents.delete(recursive: true));

  Future<String> createPhoto(String name) async {
    final source = File(p.join(documents.path, name));
    await source.writeAsBytes([1, 2, 3]);
    return storage.copy(source.path);
  }

  test(
    'replacing and discarding a draft removes unsaved photo copies',
    () async {
      final firstPath = await createPhoto('first.jpg');
      final secondPath = await createPhoto('second.jpg');
      final draft = ObservationPhotoDraft(storage);

      await draft.replace(firstPath);
      await draft.replace(secondPath);
      expect(await File(firstPath).exists(), isFalse);
      expect(await File(secondPath).exists(), isTrue);

      await draft.discard();
      expect(await File(secondPath).exists(), isFalse);
    },
  );

  test('committing a draft preserves the saved photo', () async {
    final path = await createPhoto('saved.jpg');
    final draft = ObservationPhotoDraft(storage);

    await draft.replace(path);
    draft.commit();
    await draft.discard();

    expect(await File(path).exists(), isTrue);
  });
}
