import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import '../domain/note_model.dart';

class StorageService {
  Future<String?> getVaultPath() async {
    if (Platform.isAndroid) {
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    } else if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      final String? directoryPath = await getDirectoryPath();
      return directoryPath;
    }
    return null;
  }

  Future<List<Note>> scanVault(String path) async {
    final dir = Directory(path);
    if (!await dir.exists()) {
      return [];
    }

    final List<Note> notes = [];
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File && p.extension(entity.path) == '.md') {
        try {
          final content = await entity.readAsString();
          final stat = await entity.stat();
          notes.add(Note.fromContent(entity.path, content, stat.modified));
        } catch (e) {
          debugPrint('Error reading file: ${entity.path}, $e');
        }
      }
    }
    return notes;
  }

  Future<void> saveNote(String path, String content) async {
    final file = File(path);
    await file.writeAsString(content);
  }

  Future<String?> findImage(String vaultPath, String filename) async {
    final dir = Directory(vaultPath);
    if (!await dir.exists()) return null;

    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File && p.basename(entity.path) == filename) {
        return entity.path;
      }
    }
    return null;
  }
}
