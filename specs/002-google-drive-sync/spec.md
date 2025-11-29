# Feature Specification: Google Drive Sync Engine

**Feature Branch**: `002-google-drive-sync`  
**Created**: 2025-11-29  
**Status**: Draft  
**Input**: User description: "Implement the Google Drive Sync Engine for Linux and Android. Linux uses loopback OAuth via googleapis_auth + url_launcher; Android uses google_sign_in. Initialize or locate a Basalt_Vault folder, maintain DriveFileID <-> LocalPath manifest, support two-way sync (pull on startup, push on save), and show sync settings/status UI."

## User Scenarios & Testing *(mandatory)*

## Clarifications

### Session 2025-11-29

- Q: What file types should sync handle in this first cut? → A: Sync `.md` plus images (png/jpg/jpeg/webp/gif) and PDFs up to 25 MB each.
- Q: How should local deletions propagate to Drive? → A: When a file is deleted locally, delete its Drive copy (move to Drive trash) and mark a manifest tombstone.

### User Story 1 - Sign In and Vault Provisioning (Priority: P1)

As a user, I want to sign in with my Google account and have Basalt automatically locate or create its Drive folder so that my vault can sync to Drive without manual setup.

**Why this priority**: No sync can occur without auth and a known Drive folder; this is the entry point for all other stories.

**Independent Test**: On Linux, trigger the sign-in flow, complete the browser auth, and verify the app captures the localhost redirect, obtains tokens, and stores the Basalt_Vault folder ID. On Android, verify google_sign_in completes and the same folder ID is stored or created.

**Acceptance Scenarios**:

1. **Given** a first-time Linux user starts sync, **When** the app opens the browser and the user signs in, **Then** the app receives the localhost redirect code, exchanges it for tokens, and persists the Drive refresh token + expiry.
2. **Given** an authenticated user with no Basalt_Vault folder, **When** sync initializes, **Then** the app creates the folder at the Drive root and records its folder ID in local config.
3. **Given** an authenticated user who already has Basalt_Vault, **When** sync initializes, **Then** the app reuses the existing folder ID without creating duplicates.
4. **Given** sign-in is cancelled or the loopback port is blocked, **When** auth fails, **Then** the app surfaces a clear error and leaves local vault data untouched.

---

### User Story 2 - Pull Remote Changes to Local (Priority: P1)

As a user, I want Basalt to pull newer or missing files from Drive into my local vault on startup so my local notes stay current across devices.

**Why this priority**: Ensures the Local-First vault is up to date when the app starts, preventing data loss and enabling offline work.

**Independent Test**: Populate Basalt_Vault on Drive with files newer than local copies or absent locally; start the app and verify newer files are downloaded, manifest is updated, and local content matches Drive.

**Acceptance Scenarios**:

1. **Given** a remote file newer than the local version, **When** startup sync runs, **Then** the file is downloaded, local content matches Drive, and manifest stores the Drive file ID + ETag/MD5.
2. **Given** a file exists on Drive but not locally, **When** startup sync runs, **Then** the file is created locally in the mapped path, respecting folder hierarchy.
3. **Given** the app is offline at startup, **When** sync tries to pull, **Then** it retries later and shows "Offline" status without deleting or modifying local files.
4. **Given** the manifest points to a Drive file that was deleted remotely, **When** pull runs, **Then** the app marks the entry as deleted and optionally prompts the user before removing the local copy (configurable default: keep local).

---

### User Story 3 - Push Local Changes to Drive (Priority: P2)

As a user, I want Basalt to upload my local changes to Drive (debounced) when I save files so the Drive copy stays in sync.

**Why this priority**: Protects user edits by propagating local changes to Drive while honoring Local-First semantics.

**Independent Test**: Edit a local file, wait for debounce, verify upload occurs only when content differs, and Drive reflects the new content with updated version metadata.

**Acceptance Scenarios**:

1. **Given** a local file change, **When** the debounce timer expires and connectivity is available, **Then** the app uploads the new content to the mapped Drive file ID (or creates it) and records the returned version/ETag.
2. **Given** the Drive version is newer than the local copy, **When** a push is attempted, **Then** the app detects the conflict (via ETag or modifiedTime) and defers push until after a pull/merge, surfacing a conflict status.
3. **Given** a push fails (quota, 429/5xx), **When** retry policy triggers, **Then** the app backs off exponentially and surfaces a non-blocking warning while keeping local data intact.
4. **Given** a user signs out or removes Drive permissions, **When** a push is scheduled, **Then** the app cancels pending uploads and prompts re-auth without losing local edits.

---

### User Story 4 - Sync Controls and Status (Priority: P3)

As a user, I want to view my account, trigger a manual sync, and see the current sync state so I can trust the system status.

**Why this priority**: Provides transparency and user control, reducing anxiety about background sync behavior.

**Independent Test**: Open Sync Settings, confirm account email is shown, press "Sync Now" and observe transitions between "Syncing…", "Synced", and "Offline" based on simulated conditions.

**Acceptance Scenarios**:

1. **Given** an authenticated session, **When** the Sync Settings page is opened, **Then** it displays the Google account email and a manual "Sync Now" action.
2. **Given** sync is running, **When** the user views the sidebar indicator, **Then** it shows "Syncing…" and reverts to "Synced" upon completion, or "Offline" when network/auth fails.
3. **Given** the user taps "Sync Now", **When** there are pending pull/push operations, **Then** the app runs both directions immediately, respecting conflict rules and updating status in UI.
4. **Given** a sign-out action, **When** the user confirms, **Then** the app revokes tokens, clears cached manifest auth bindings, and sets status to "Offline" until re-auth.

### Edge Cases

- How are filename collisions handled when Drive and local each have a new file with the same relative path but different content? (Default: treat as conflict; create a `.conflict-{timestamp}.md` local copy and keep remote intact.)
- How do we handle files exceeding upload size limits or with unsupported MIME types? (Skip upload, surface warning, keep local file; enforce 25 MB cap; accept only .md plus images (png/jpg/jpeg/webp/gif) and PDFs.)
- What happens if the loopback port is already in use on Linux? (Retry with a different random high port and update the redirect URI accordingly.)
- How do we detect and heal "ghost" manifest entries pointing to missing local files or missing Drive files? (Mark stale entries, reconcile on next sync, prompt if destructive.)
- What is the behavior when tokens expire during a sync cycle? (Attempt refresh; if refresh fails, abort current cycle gracefully and show "Offline".)
- What happens when a file is deleted locally? (Delete/move to trash on Drive and add a manifest tombstone.)

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST authenticate with Google Drive using platform-specific flows: `google_sign_in` on Android, loopback OAuth with `googleapis_auth` + `url_launcher` on Linux, storing refresh tokens securely.
- **FR-002**: The system MUST launch the default browser on Linux for auth, listen on `http://localhost:<port>` for the redirect, and handle user cancellation or port conflicts gracefully.
- **FR-003**: The system MUST discover or create a Drive folder named `Basalt_Vault` at the Drive root and persist its folder ID in local config.
- **FR-004**: The system MUST maintain a manifest mapping `DriveFileID` ⇄ `LocalPath`, including remote ETag/MD5, modifiedTime, and local lastModified to detect drift.
- **FR-005**: The system MUST perform a pull on startup: list Drive files under `Basalt_Vault`, compare against manifest/local files, download newer/missing files, and reconcile deleted remote entries without deleting local data by default.
- **FR-006**: The system MUST perform push on local save events (debounced): compare local content/version to manifest/Drive metadata, upload changes when different, and create files if missing remotely.
- **FR-007**: The system MUST detect conflicts (remote newer than local on push, or local newer than remote on pull) using ETag/modifiedTime and must not overwrite without resolution; default to preserving both with a conflict copy and surfacing status.
- **FR-008**: The system MUST queue sync operations when offline or on transient errors, retry with exponential backoff, and avoid blocking the UI thread (async/await, isolates only if needed).
- **FR-009**: The system MUST expose a Sync Settings page showing the signed-in account, vault folder ID, last sync timestamp, and a "Sync Now" action.
- **FR-010**: The system MUST expose a sidebar/status indicator with states: "Synced", "Syncing…", "Offline", "Conflict", and "Error", aligned to the OLED Dark theme and high-density UI.
- **FR-011**: The system MUST log sync actions (auth events, pulls, pushes, conflicts, retries) for debugging and provide user-visible errors without exposing sensitive tokens.
- **FR-012**: The system MUST ensure Local-First semantics: local files remain the source of truth; no local deletions occur solely due to remote state unless the user confirms.
- **FR-013**: The system MUST store all tokens and manifest data in the app's private directory (Android: `getApplicationDocumentsDirectory`) and protect access with platform storage permissions.
- **FR-014**: The system MUST support manual sign-out that revokes tokens and clears cached Drive state while leaving the local vault intact.
- **FR-015**: The system MUST sync only `.md` files plus images (png/jpg/jpeg/webp/gif) and PDFs, rejecting other types, and enforce a 25 MB per-file upload/download cap with surfaced warnings.
- **FR-016**: The system MUST treat local deletions as authoritative: when a mapped file is deleted locally, delete (Drive trash) the corresponding remote file and record a manifest tombstone to avoid re-creating it on pull.

### Key Entities *(include if feature involves data)*

- **DriveAccount**: Authenticated user identity (email, refresh token, expiry, scopes).
- **DriveFolder**: Represents the `Basalt_Vault` folder with ID, name, and path; cached locally.
- **SyncManifestEntry**: Maps `DriveFileID` to `LocalPath`, storing remote ETag/MD5, remote modifiedTime, local modifiedTime, and last sync state.
- **SyncStatus**: Enum/state machine representing `synced`, `syncing`, `offline`, `conflict`, `error` with timestamps and message.
- **SyncJob**: Scheduled pull/push operation including intent (pull/push), debounce metadata, retry counters, and conflict flags.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Loopback OAuth on Linux completes and returns tokens in under 20 seconds on a 50 Mbps connection with a success rate of ≥95% for first attempts.
- **SC-002**: Startup pull sync for 500 files (<=10 MB each) finishes in under 5 seconds on a 50 Mbps connection, updating all stale or missing files with zero silent conflicts.
- **SC-003**: Push operations upload changed files within 2 seconds after the debounce window on a healthy network and never overwrite a newer remote version without generating a conflict artifact.
- **SC-004**: Manifest accuracy remains ≥99.9% over 10,000 sync operations in tests, with automatic healing of ghost entries detected within one sync cycle.
- **SC-005**: UI reflects status transitions ("Syncing…" → "Synced"/"Offline"/"Conflict") within 500 ms of state changes during simulated sync runs.
