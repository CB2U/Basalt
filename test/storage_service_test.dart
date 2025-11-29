import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:basalt/src/features/vault/data/storage_service.dart';
import 'package:path/path.dart' as p;

void main() {
  group('StorageService Tests', () {
    late Directory tempDir;
    late StorageService storageService;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('basalt_test_');
      storageService = StorageService();
    });

    tearDown(() async {
      await tempDir.delete(recursive: true);
    });

    test('scanVault should return empty list for empty directory', () async {
      final notes = await storageService.scanVault(tempDir.path);
      expect(notes, isEmpty);
    });

    test('scanVault should find markdown files', () async {
      final file1 = File(p.join(tempDir.path, 'note1.md'));
      await file1.writeAsString('# Note 1');

      final file2 = File(p.join(tempDir.path, 'note2.md'));
      await file2.writeAsString('# Note 2\n[[Link]]');

      final notes = await storageService.scanVault(tempDir.path);

      expect(notes.length, 2);
      expect(notes.any((n) => n.path == file1.path), isTrue);
      expect(notes.any((n) => n.path == file2.path), isTrue);
    });

    test('scanVault should ignore non-markdown files', () async {
      final file1 = File(p.join(tempDir.path, 'image.png'));
      await file1.writeAsBytes([0, 1, 2]);

      final file2 = File(p.join(tempDir.path, 'note.md'));
      await file2.writeAsString('# Note');

      final notes = await storageService.scanVault(tempDir.path);

      expect(notes.length, 1);
      expect(notes.first.path, file2.path);
    });

    test('scanVault should scan recursively', () async {
      final subDir = Directory(p.join(tempDir.path, 'subdir'));
      await subDir.create();

      final file1 = File(p.join(subDir.path, 'nested.md'));
      await file1.writeAsString('# Nested Note');

      final notes = await storageService.scanVault(tempDir.path);

      expect(notes.length, 1);
      expect(notes.first.path, file1.path);
    });
  });
}
