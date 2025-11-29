# Research: Google Drive Sync Engine

## Linux Loopback OAuth (googleapis_auth + url_launcher)
- **Decision**: Use installed-app loopback flow; launch default browser via `url_launcher`, listen on random high port `http://localhost:<port>`; retry port on EADDRINUSE; exchange code with `googleapis_auth`.
- **Rationale**: Aligns with Google guidance for desktop, avoids GVFS mount dependency, works with default browsers on Pop!_OS.
- **Alternatives considered**: GVFS-mounted Drive (rejected: violates Local-First and portability); Embedded webview (rejected: weaker UX/security, Google discourages).

## Android Auth (google_sign_in)
- **Decision**: Use `google_sign_in` for OAuth; fetch tokens for Drive scope; persist refresh token securely in app-private storage.
- **Rationale**: Native, supported on Android; minimal custom plumbing.
- **Alternatives considered**: Custom OAuth via `googleapis_auth` on Android (rejected: unnecessary complexity; SDK already solves it).

## Token Storage & Refresh
- **Decision**: Store refresh tokens + expiry in app-private dir (`getApplicationDocumentsDirectory` on Android, app config dir on Linux); refresh via `autoRefreshingClient`; never log tokens.
- **Rationale**: Privacy, aligns with Local-First and platform storage rules.
- **Alternatives considered**: Shared prefs/keystore (rejected: file storage suffices; can add keystore later).

## Drive Folder Provisioning
- **Decision**: On first auth, search Drive root for `Basalt_Vault`; if missing, create; cache folder ID locally.
- **Rationale**: Idempotent, prevents duplicates, matches spec.
- **Alternatives considered**: Always create new folder (rejected: duplicates); user-selectable folder (rejected: scope creep).

## File Types & Size Limits
- **Decision**: Sync `.md` + images (png/jpg/jpeg/webp/gif) + PDFs; enforce 25 MB per-file cap; reject others with surfaced warnings.
- **Rationale**: Matches clarification; keeps bandwidth and API usage predictable.
- **Alternatives considered**: All file types (rejected: complexity, quota risk); larger caps (rejected: slower, quota).

## Manifest & Ghost Healing
- **Decision**: Manifest entry per file with Drive file ID, local path, remote ETag/MD5, remote modifiedTime, local lastModified, last sync state, tombstone flag; heal ghost entries by marking stale and reconciling next sync.
- **Rationale**: Enables drift detection and conflict resolution; supports tombstones for local deletions.
- **Alternatives considered**: Path-only mapping (rejected: weak conflict detection); no tombstones (rejected: would resurrect deletions).

## Sync Triggers & Debounce
- **Decision**: Pull on startup; push on local save with debounce (e.g., 1–2s) and coalescing; manual "Sync Now" runs both directions.
- **Rationale**: Reduces redundant uploads; respects Local-First while keeping Drive current.
- **Alternatives considered**: Immediate push per save (rejected: chatty); scheduled polling only (rejected: latency).

## Conflict Handling
- **Decision**: Detect via ETag/modifiedTime; on conflict, preserve both: keep remote intact, create `.conflict-{timestamp}.md` locally and surface conflict status; require user to resolve.
- **Rationale**: Avoids silent overwrites; simple and safe.
- **Alternatives considered**: Last-writer-wins (rejected: data loss); automatic merge (rejected: risky for binary/markdown without merge UX).

## Retry/Backoff & Offline
- **Decision**: Exponential backoff for 429/5xx; queue operations while offline; show "Offline" status; no local data loss.
- **Rationale**: Standard resilience; matches spec.
- **Alternatives considered**: Immediate retry loops (rejected: quota risk); fail-fast (rejected: brittle).

## Status & Logging
- **Decision**: Sync status states: syncing, synced, offline, conflict, error; log sync actions without sensitive data; expose last sync time in UI.
- **Rationale**: Observability and user trust; aligns with UI requirements.
- **Alternatives considered**: Minimal logging (rejected: hard to debug); verbose token logging (rejected: insecure).
