# Data Model: Google Drive Sync Engine

## DriveAccount
- `email`: String (required)
- `refreshToken`: String (required, stored privately)
- `accessToken`: String (optional cached)
- `expiry`: DateTime (required)
- `scopes`: List<String> (required)
- `platform`: enum {android, linux}

## DriveFolder
- `id`: String (required, Drive folder ID)
- `name`: String (required, default `Basalt_Vault`)
- `path`: String (optional cached display path)
- `createdTime`: DateTime (optional)

## SyncManifestEntry
- `driveFileId`: String (required)
- `localPath`: String (required, vault-relative)
- `remoteEtag`: String (required for change detection)
- `remoteMd5`: String (optional; use if provided)
- `remoteModifiedTime`: DateTime (required)
- `localModifiedTime`: DateTime (required)
- `lastSyncTime`: DateTime (required)
- `tombstone`: bool (default false; true when locally deleted)
- `sizeBytes`: int (optional; enforce 25 MB cap)

## SyncStatus
- `state`: enum {synced, syncing, offline, conflict, error}
- `message`: String (optional human-readable)
- `updatedAt`: DateTime (required)

## SyncJob
- `intent`: enum {pull, push, both}
- `scheduledAt`: DateTime
- `debounceWindow`: Duration
- `retryCount`: int
- `backoffUntil`: DateTime (optional)
- `conflict`: bool (optional flag)

## SyncConfig
- `vaultPath`: String (required, persisted)
- `driveFolderId`: String (required post-provision)
- `debounceDuration`: Duration (default 1–2s)
- `maxFileBytes`: int (default 25 MB)
- `acceptedExtensions`: List<String> (default [.md, .png, .jpg, .jpeg, .webp, .gif, .pdf])
- `pullOnStartup`: bool (default true)
- `pushOnSave`: bool (default true)
