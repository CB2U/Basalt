# Tasks for Feature: Initial Application Setup

**Branch**: `001-initial-app-setup` | **Date**: 2025-11-28
**Spec**: [spec.md](./spec.md) | **Plan**: [plan.md](./plan.md)

This document breaks down the implementation plan into actionable, dependency-ordered tasks.

## Phase 1: Setup

- [x] T001 Add `watcher`, `flutter_riverpod`, and `go_router` dependencies to `pubspec.yaml`.

## Phase 2: Foundational

- [x] T002 Validate and update the `Note` model in `lib/src/features/vault/domain/note_model.dart` to match the data model.
- [x] T003 Create `note_model_test.dart` to add unit tests for `Note` model serialization/deserialization.
- [x] T004 Create `storage_service.dart` in `lib/src/features/vault/data/`.
- [x] T005 [P] Implement `scanVault` method in `storage_service.dart`.
- [x] T006 [P] Implement file watcher logic for Linux in `storage_service.dart`.
- [x] T007 [P] Implement manual refresh logic for Android in `storage_service.dart`.
- [x] T008 Create `storage_service_test.dart` with mock file system tests.
- [ ] T019 Implement vault path storage (persist selected path, handle permission errors) in `./lib/src/features/vault/data/vault_path_storage.dart`.
- [ ] T020 [P] Add tests for vault path storage and permission handling in `./test/vault/vault_path_storage_test.dart`.
- [ ] T021 Implement `[[wiki]]` link parser and integrate with Note model in `./lib/src/features/vault/domain/wiki_link_parser.dart`.
- [ ] T022 [P] Add unit tests for wiki link parsing in `./test/vault/wiki_link_parser_test.dart`.
- [ ] T023 Enforce symlink exclusion in scan/watch in `./lib/src/features/vault/data/storage_service.dart`.
- [ ] T024 [P] Add symlink exclusion tests (files/dirs) in `./test/storage_service_test.dart`.

## Phase 3: User Story 1 - View Notes

- [x] T009 [US1] Create `vault_sidebar.dart` widget in `lib/src/features/vault/presentation/`.
- [x] T010 [US1] Implement the file tree UI in `vault_sidebar.dart` to display notes and directories.
- [x] T011 [US1] Create `loading_indicator.dart` in `lib/src/features/editor/presentation/`.
- [x] T012 [US1] Integrate `StorageService` with `vault_sidebar.dart` using `flutter_riverpod` to provide vault data.
- [x] T013 [US1] Create `refresh_button.dart` in `lib/src/features/vault/presentation/` for the Android manual refresh action.
- [x] T014 [US1] Add the `vault_sidebar` to the main application layout in `lib/src/features/editor/presentation/home_screen.dart`.
- [ ] T025 [US1] Add vault selection UI flow using file_selector/path_provider in `./lib/src/features/vault/presentation/vault_selector.dart`.
- [ ] T026 [US1] Wire vault selector into home screen and persist path before scan in `./lib/src/features/editor/presentation/home_screen.dart`.
- [ ] T027 [US1] Ensure alphabetical sorting of tree nodes in `./lib/src/features/vault/presentation/vault_sidebar.dart`.
- [ ] T028 [P] [US1] Add widget test for vault sidebar sorting order in `./test/vault/vault_sidebar_test.dart`.
- [ ] T029 [P] [US1] Add widget test for vault selection flow/persistence in `./test/vault/vault_selector_test.dart`.

## Phase 4: User Story 2 - Dark Theme

- [x] T015 [US2] Define the 'OLED Dark' theme properties in `lib/src/shared/theme/app_theme.dart`.
- [x] T016 [US2] Apply the dark theme to the `MaterialApp` in `lib/main.dart`.

## Phase 5: Polish & Cross-Cutting Concerns

- [x] T017 Add robust error handling for file system operations in `storage_service.dart`.
- [x] T018 Ensure the UI handles empty or unreadable vaults gracefully, displaying an informative message.
- [ ] T030 Add performance benchmark for vault scan (1k files <2s) in `./test/perf/vault_scan_bench_test.dart`.
- [ ] T031 Validate watcher update latency (<1s) in `./test/perf/vault_watch_latency_test.dart`.

## Dependency Graph

```mermaid
graph TD
    subgraph Phase 1 & 2 - Foundation
        T001[T001: Add Dependencies]
        T002[T002: Update Note Model]
        T004[T004: Create Storage Service]
        T001 --> T002
        T001 --> T004
    end

    subgraph Phase 3 - User Story 1
        T009[T009: Create Vault Sidebar]
        T012[T012: Integrate Service]
        T014[T014: Add to Main Layout]
        T004 --> T009 --> T012 --> T014
    end

    subgraph Phase 4 - User Story 2
        T015[T015: Define Theme]
        T016[T016: Apply Theme]
        T015 --> T016
    end

    subgraph Phase 5 - Polish
        T017[T017: Error Handling]
        T018[T018: UI Graceful Handling]
    end

    T014 --> T017
    T014 --> T018
```

## Parallel Execution

- **User Story 1**: Tasks `T005`, `T006`, and `T007` can be implemented in parallel after the `StorageService` file is created.
- **User Stories**: User Story 1 (Vault Viewing) and User Story 2 (Theming) are largely independent and can be worked on in parallel.

## Implementation Strategy

The implementation will follow an MVP-first approach.
1.  **MVP**: Complete all tasks for **User Story 1**. This will deliver the core value of the feature: allowing users to view their notes from a local directory.
2.  **Incremental Delivery**: Subsequently, complete tasks for **User Story 2** to apply the required visual theme.
3.  **Polish**: The final phase will address cross-cutting concerns like error handling to ensure a robust user experience.
