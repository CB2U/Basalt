import 'dart:io';
import 'package:basalt/src/features/vault/domain/note_model.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:watcher/watcher.dart';

class StorageService {
  Future<List<Note>> scanVault(String vaultPath) async {
    try {
      final vaultDir = Directory(vaultPath);
      final notes = <Note>[];

      if (await vaultDir.exists()) {
        final files = vaultDir.list(recursive: true);
        await for (final file in files) {
          if (file is File && p.extension(file.path) == '.md') {
            final content = await file.readAsString();
            final lastModified = await file.lastModified();
            notes.add(Note.fromContent(file.path, content, lastModified));
          }
        }
      }

      return notes;
    } on FileSystemException catch (e) {
      // Log the error
      debugPrint('Error scanning vault: $e');
      return [];
    }
  }

  Stream<void> watchVault(String vaultPath) {
    if (kIsWeb || !Platform.isLinux) {
      // Watcher is not supported on web and we are implementing manual refresh for android
      return Stream.empty();
    }

    final watcher = DirectoryWatcher(vaultPath);
    return watcher.events.map((_) => null);
  }

  Future<List<Note>> refreshVault(String vaultPath) {
    return scanVault(vaultPath);
  }
}