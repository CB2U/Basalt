# Implementation Plan: Initial Application Setup

**Branch**: `001-initial-app-setup` | **Date**: 2025-11-28 | **Spec**: [spec.md](./spec.md)  
**Input**: Feature specification from `/specs/001-initial-app-setup/spec.md`

## Summary

Deliver the first Basalt experience: user selects and persists a single local vault, the app scans markdown notes recursively (ignoring symlinks), displays an alphabetically sorted file tree with real-time updates (watcher on Linux, manual refresh on Android), and applies the OLED Dark theme across the UI. Local disk is the source of truth; no editing in this feature.

## Technical Context

**Language/Version**: Dart 3.x, Flutter (latest stable)  
**Primary Dependencies**: `flutter_riverpod` (state), `go_router` (nav), `watcher` (Linux FS events), `file_selector` (Linux vault pick), `path_provider` (Android private storage), `mocktail` (tests)  
**Storage**: Local file system; vault path persisted locally; Android uses app-private directory  
**Testing**: `flutter_test`, `mocktail`; unit tests for models/services; widget tests for sidebar and loading indicator  
**Target Platform**: Linux desktop, Android mobile  
**Project Type**: Cross-platform Flutter (mobile + desktop), feature-first layout  
**Performance Goals**: Initial scan of 1k notes <2s; watcher updates reflected <1s; UI 60 fps  
**Constraints**: OLED Dark theme; ignore symlinks; single vault only; Local-First (disk source of truth); no remote sync in this feature  
**Scale/Scope**: ~1k notes, 50 directories; single active vault

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **UI/UX Gate**: PASS — OLED dark, high-density UI.  
- **Data Gate**: PASS — Local-only storage; disk is truth.  
- **Technical Gate**: PASS — Flutter/Dart 3, Riverpod, GoRouter, watcher/file_selector/path_provider per stack.  
- **Sync Gate**: PASS (N/A) — No cloud sync in this feature.  
- **Testing Gate**: PASS — Unit/widget tests mandated for new logic/UI.

## Project Structure

### Documentation (this feature)

```text
specs/001-initial-app-setup/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/          # not used for this feature
└── tasks.md
```

### Source Code (repository root)

```text
lib/
└── src/
    ├── features/
    │   ├── vault/
    │   │   ├── domain/        # note_model, wiki_link_parser
    │   │   ├── data/          # storage_service, vault_path_storage
    │   │   └── presentation/  # vault_sidebar, refresh_button, vault_selector
    │   └── editor/
    │       └── presentation/  # loading_indicator, home_screen wiring
    └── shared/
        └── theme/             # app_theme.dart (OLED dark)

test/
├── vault/            # model/link parser, vault selector tests
├── storage_service_test.dart
├── vault_sidebar_test.dart
└── perf/             # scan/watch performance checks
```

**Structure Decision**: Feature-first; vault feature contains domain/data/presentation; shared theme under `lib/src/shared/theme`; tests organized by feature with perf checks separated.

## Phase 0: Outline & Research

- Validate file watching approach: `watcher` on Linux; manual refresh on Android.  
- Confirm symlink handling strategy (ignore).  
- Determine perf strategy to hit <2s scan / <1s watcher update targets.  
- Document findings in `research.md`.

## Phase 1: Design & Contracts

- Refine data model for `Note` (path, lastModified, content, links), `Vault` path persistence.  
- Specify wiki-link parsing behavior.  
- Draft quickstart (run on Linux/Android, vault selection).  
- No external contracts for this local-only feature.

## Phase 2: Development Plan

- Implement vault selection/persistence, storage service (scan/watch/refresh, symlink ignore), wiki-link parser, OLED Dark theme, sidebar UI, loading indicator, refresh control, and performance validation.

## Complexity Tracking

None; no constitution violations.
