import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../domain/sync_manifest.dart';

class ManifestStorage {
  const ManifestStorage();

  Future<SyncManifest> load(String vaultPath) async {
    try {
      final file = File(_manifestPath(vaultPath));
      if (!await file.exists()) {
        return SyncManifest.empty();
      }
      final contents = await file.readAsString();
      final decoded = jsonDecode(contents) as Map<String, dynamic>;
      return SyncManifest.fromJson(decoded);
    } on FileSystemException catch (e) {
      debugPrint('Failed to read sync manifest: $e');
      return SyncManifest.empty();
    } on FormatException catch (e) {
      debugPrint('Sync manifest format error: $e');
      return SyncManifest.empty();
    }
  }

  Future<void> save(String vaultPath, SyncManifest manifest) async {
    final file = File(_manifestPath(vaultPath));
    try {
      await file.parent.create(recursive: true);
      await file.writeAsString(manifest.toPrettyString());
    } on FileSystemException catch (e) {
      debugPrint('Failed to write sync manifest: $e');
    }
  }

  String _manifestPath(String vaultPath) {
    return p.join(vaultPath, '.basalt_sync_manifest.json');
  }
}
