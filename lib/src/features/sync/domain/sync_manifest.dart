import 'dart:convert';

class SyncManifestEntry {
  final String driveFileId;
  final String localPath;
  final DateTime remoteModifiedAt;
  final DateTime localModifiedAt;

  const SyncManifestEntry({
    required this.driveFileId,
    required this.localPath,
    required this.remoteModifiedAt,
    required this.localModifiedAt,
  });

  SyncManifestEntry copyWith({
    String? driveFileId,
    String? localPath,
    DateTime? remoteModifiedAt,
    DateTime? localModifiedAt,
  }) {
    return SyncManifestEntry(
      driveFileId: driveFileId ?? this.driveFileId,
      localPath: localPath ?? this.localPath,
      remoteModifiedAt: remoteModifiedAt ?? this.remoteModifiedAt,
      localModifiedAt: localModifiedAt ?? this.localModifiedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driveFileId': driveFileId,
      'localPath': localPath,
      'remoteModifiedAt': remoteModifiedAt.toIso8601String(),
      'localModifiedAt': localModifiedAt.toIso8601String(),
    };
  }

  factory SyncManifestEntry.fromJson(Map<String, dynamic> json) {
    return SyncManifestEntry(
      driveFileId: json['driveFileId'] as String,
      localPath: json['localPath'] as String,
      remoteModifiedAt: DateTime.parse(json['remoteModifiedAt'] as String),
      localModifiedAt: DateTime.parse(json['localModifiedAt'] as String),
    );
  }
}

class SyncManifest {
  final List<SyncManifestEntry> entries;

  const SyncManifest({required this.entries});

  SyncManifestEntry? forDriveId(String driveId) {
    try {
      return entries.firstWhere((e) => e.driveFileId == driveId);
    } on StateError {
      return null;
    }
  }

  SyncManifestEntry? forLocalPath(String path) {
    try {
      return entries.firstWhere((e) => e.localPath == path);
    } on StateError {
      return null;
    }
  }

  SyncManifest upsert(SyncManifestEntry entry) {
    final updated = [...entries];
    final index = updated.indexWhere((e) => e.driveFileId == entry.driveFileId);
    if (index >= 0) {
      updated[index] = entry;
    } else {
      updated.add(entry);
    }
    return SyncManifest(entries: updated);
  }

  Map<String, dynamic> toJson() {
    return {'entries': entries.map((e) => e.toJson()).toList()};
  }

  String toPrettyString() {
    return const JsonEncoder.withIndent('  ').convert(toJson());
  }

  factory SyncManifest.empty() => const SyncManifest(entries: []);

  factory SyncManifest.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'] as List<dynamic>? ?? [];
    return SyncManifest(
      entries: rawEntries
          .map((e) => SyncManifestEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
