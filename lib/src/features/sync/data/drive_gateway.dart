import 'dart:io';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth.dart';
import 'package:path/path.dart' as p;

class RemoteFile {
  final String id;
  final String name;
  final DateTime modifiedTime;
  final String? md5Checksum;

  const RemoteFile({
    required this.id,
    required this.name,
    required this.modifiedTime,
    this.md5Checksum,
  });
}

abstract class DriveGateway {
  Future<String> ensureVaultFolder();
  Future<List<RemoteFile>> listFiles(String folderId);
  Future<void> downloadFile(String fileId, File destination);
  Future<String> uploadFile(String folderId, File file, {String? fileId});
}

class GoogleDriveGateway implements DriveGateway {
  GoogleDriveGateway(this._client);

  final AuthClient _client;
  drive.DriveApi? _api;

  drive.DriveApi get _driveApi => _api ??= drive.DriveApi(_client);

  @override
  Future<String> ensureVaultFolder() async {
    final list = await _driveApi.files.list(
      q: "name='Basalt_Vault' and mimeType='application/vnd.google-apps.folder' and trashed=false",
      $fields: 'files(id, name)',
      spaces: 'drive',
    );
    final existing = list.files?.firstWhere((_) => true, orElse: () => null);
    if (existing != null && existing.id != null) {
      return existing.id!;
    }

    final created = await _driveApi.files.create(
      drive.File()
        ..name = 'Basalt_Vault'
        ..mimeType = 'application/vnd.google-apps.folder',
    );
    if (created.id == null) {
      throw StateError('Unable to create Basalt_Vault folder');
    }
    return created.id!;
  }

  @override
  Future<List<RemoteFile>> listFiles(String folderId) async {
    final response = await _driveApi.files.list(
      q: "'$folderId' in parents and trashed=false and mimeType!='application/vnd.google-apps.folder'",
      $fields: 'files(id, name, modifiedTime, md5Checksum)',
      spaces: 'drive',
    );

    final files = response.files ?? <drive.File>[];
    return files
        .where((f) => f.id != null && f.name != null && f.modifiedTime != null)
        .map(
          (f) => RemoteFile(
            id: f.id!,
            name: f.name!,
            modifiedTime: f.modifiedTime!,
            md5Checksum: f.md5Checksum,
          ),
        )
        .toList();
  }

  @override
  Future<void> downloadFile(String fileId, File destination) async {
    final media = await _driveApi.files.get(
      fileId,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;

    await destination.parent.create(recursive: true);
    final sink = destination.openWrite();
    await media.stream.pipe(sink);
  }

  @override
  Future<String> uploadFile(String folderId, File file, {String? fileId}) async {
    final stream = file.openRead();
    final length = await file.length();
    final metadata = drive.File()
      ..name = p.basename(file.path)
      ..parents = [folderId];
    final media = drive.Media(stream, length);

    final response = fileId == null
        ? await _driveApi.files.create(metadata, uploadMedia: media, $fields: 'id')
        : await _driveApi.files.update(metadata, fileId, uploadMedia: media, $fields: 'id');
    final id = response.id;
    if (id == null) {
      throw StateError('Drive did not return an id for ${file.path}');
    }
    return id;
  }
}
