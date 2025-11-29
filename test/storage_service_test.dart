import 'dart:io';
import 'package:basalt/src/features/vault/data/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('StorageService Tests', () {
    late Directory tempDir;
    late StorageService storageService;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('test_vault');
      storageService = StorageService();
    });

    tearDown(() async {
      await tempDir.delete(recursive: true);
    });

    test('should return empty list when vault does not exist', () async {
      final notes = await storageService.scanVault('non_existent_dir');
      expect(notes, isEmpty);
    });

    test('should return empty list for an empty vault', () async {
      final notes = await storageService.scanVault(tempDir.path);
      expect(notes, isEmpty);
    });

    test('should find all markdown files in the vault', () async {
      // Create mock files
      await File(p.join(tempDir.path, 'note1.md')).writeAsString('content1');
      await File(p.join(tempDir.path, 'note2.md')).writeAsString('content2');
      await File(p.join(tempDir.path, 'not_a_note.txt')).writeAsString('ignore');

      final notes = await storageService.scanVault(tempDir.path);

      expect(notes.length, 2);
      expect(notes.any((n) => n.path.endsWith('note1.md')), isTrue);
      expect(notes.any((n) => n.path.endsWith('note2.md')), isTrue);
    });

    test('should find markdown files in subdirectories', () async {
      final subDir = Directory(p.join(tempDir.path, 'subdir'));
      await subDir.create();
      await File(p.join(subDir.path, 'note3.md')).writeAsString('content3');

      final notes = await storageService.scanVault(tempDir.path);

      expect(notes.length, 1);
      expect(notes.first.path.endsWith('note3.md'), isTrue);
    });
  });
}