# Implementation Plan: Google Drive Sync Engine

**Branch**: `002-google-drive-sync` | **Date**: 2025-11-29 | **Spec**: [spec.md](./spec.md)  
**Input**: Feature specification from `/specs/002-google-drive-sync/spec.md`

**Note**: Prepared manually per `/speckit.plan` workflow. Downstream `/speckit.tasks` will derive tasks.

## Summary

Implement a Google Drive Sync Engine for Linux and Android with platform-specific auth (loopback OAuth on Linux via `googleapis_auth` + `url_launcher`; `google_sign_in` on Android), provisioning a `Basalt_Vault` Drive folder, maintaining a manifest of `DriveFileID ⇄ LocalPath`, and performing two-way sync (pull on startup; push on save with debounce). Provide Sync Settings UI and sidebar status, conflict-safe behavior, size/type filtering (Markdown + images/PDFs up to 25 MB), and Local-First guarantees.

## Technical Context

**Language/Version**: Dart 3.x, Flutter (latest stable)  
**Primary Dependencies**: `flutter_riverpod` (state), `go_router` (nav if needed), `google_sign_in` (Android), `googleapis_auth` + `url_launcher` (Linux loopback OAuth), `googleapis` Drive v3 client, `path_provider`/`file_selector` (storage selection), `watcher` (local FS events), `mocktail` (tests)  
**Storage**: Local file system vault; app-private storage for tokens/manifest (Android: `getApplicationDocumentsDirectory`)  
**Testing**: `flutter_test`, `mocktail`; widget tests for Sync Settings/status; integration tests with mocked Drive client  
**Target Platform**: Android mobile; Linux desktop  
**Project Type**: Cross-platform Flutter (mobile + desktop), feature-first layout  
**Performance Goals**: Loopback OAuth <20s (95%); startup pull 500 files (<=10 MB each) <5s; push latency <=2s post-debounce; status UI updates within 500 ms  
**Constraints**: Local-First (disk is source of truth), 25 MB per-file cap, accepted types = `.md` + images (png/jpg/jpeg/webp/gif) + PDFs; no remote-driven local deletes without confirmation; offline-safe with retries/backoff  
**Scale/Scope**: Target ~500 files (<=10 MB) per startup pull; manifest accuracy ≥99.9% over 10k ops; conflict-safe two-way sync

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **UI/UX Gate**: PASS — OLED dark, high-density UI for Sync Settings and status indicator.  
- **Data Gate**: PASS — Local-First; manifest cached locally; tokens stored privately.  
- **Technical Gate**: PASS — Flutter/Dart 3, Riverpod, GoRouter (if navigation), platform auth libs per spec.  
- **Sync Gate**: PASS — Disk is source of truth; conflict-safe two-way sync; remote deletes not forced locally without consent.  
- **Testing Gate**: PASS — Unit tests for models/services, widget tests for Sync UI, mock-based integration for Drive client.

## Project Structure

```text
specs/002-google-drive-sync/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
└── tasks.md          # via /speckit.tasks (not created here)
```

```text
lib/
└── src/
    ├── features/
    │   ├── sync/
    │   │   ├── data/
    │   │   │   ├── drive_auth.dart
    │   │   │   ├── drive_client.dart
    │   │   │   ├── sync_manifest.dart
    │   │   │   └── sync_service.dart
    │   │   └── presentation/
    │   │       ├── sync_settings_page.dart
    │   │       └── sync_status_indicator.dart
    │   └── vault/… (existing)
    └── shared/
        ├── theme/… (OLED dark)
        └── widgets/… (buttons, status chips)

test/
├── sync/
│   ├── drive_auth_test.dart
│   ├── sync_manifest_test.dart
│   ├── sync_service_test.dart
│   └── sync_status_indicator_test.dart
└── integration/
    └── drive_sync_integration_test.dart   # mocked Drive client
```

**Structure Decision**: Feature-first; dedicated `sync` feature with data + presentation; tests colocated by feature with integration layer using mocked Drive.

## Phase 0: Outline & Research

- Validate Linux loopback OAuth flow (ports, redirect handling, token storage).
- Confirm Drive API usage for folder discovery/creation and file CRUD with ETag/MD5 checks.
- Decide debounce/backoff policies, conflict behavior, and manifest healing (ghost entries).
- Finalize file type/size constraints and local deletion propagation (tombstones + Drive trash).
- Document findings in `research.md` with decisions, rationale, and alternatives.

## Phase 1: Design & Contracts

- Derive entities and validations into `data-model.md` (DriveAccount, DriveFolder, SyncManifestEntry, SyncStatus, SyncJob/SyncConfig).
- Define contracts in `contracts/` (OpenAPI-style) for sync actions (auth start, pull, push, manual sync, status) to guide service boundaries.
- Author `quickstart.md` for running on Linux/Android, including OAuth client setup and env/config instructions.
- Run `.specify/scripts/bash/update-agent-context.sh codex` to record new tech context.
- Re-run Constitution Check; ensure gates remain PASS.

## Phase 2: Development Plan (inputs for /speckit.tasks)

- Implement auth flows (Android `google_sign_in`; Linux loopback with browser launch + localhost listener) with secure token storage.
- Implement Drive folder provisioning and manifest persistence.
- Implement pull-on-startup and push-on-save (debounced) with conflict detection and retries/backoff.
- Build Sync Settings page and sidebar status indicator (OLED dark, high-density).
- Add tests: unit (models/services), widget (settings/status), integration (mock Drive).

## Complexity Tracking

No violations; none recorded.
