# Tasks: Google Drive Sync Engine

**Input**: Design documents from `/specs/002-google-drive-sync/`
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/
**Tests**: Tests are required per project standards.
**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Ensure dependencies and structure are ready.

- [ ] T001 Update dependencies in `./pubspec.yaml` with sync stack (`google_sign_in`, `googleapis_auth`, `googleapis` Drive v3, `url_launcher`, `watcher`, `path_provider`, `file_selector`, `mocktail`).
- [ ] T002 Create sync feature scaffold directories `lib/src/features/sync/{data,presentation}` and test scaffold `test/sync/`.
- [ ] T003 [P] Add lint/analysis rules for new sync code in `./analysis_options.yaml` (strict typing, no `dynamic`).

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before any user story.

- [ ] T004 Define sync config/constants (file type allowlist, 25 MB cap, debounce defaults) in `lib/src/features/sync/data/sync_config.dart`.
- [ ] T005 [P] Implement `SyncManifestEntry` model with JSON persistence in `lib/src/features/sync/data/sync_manifest.dart`.
- [ ] T006 [P] Implement local storage utility for tokens/manifest in `lib/src/features/sync/data/sync_storage.dart` (uses app-private dirs).
- [ ] T007 [P] Stub Drive client abstraction with Drive v3 types in `lib/src/features/sync/data/drive_client.dart` (list/create folder, list files, download/upload, trash).
- [ ] T008 Establish logging hooks for sync actions in `lib/src/features/sync/data/sync_logging.dart`.
- [ ] T009 Add test fixtures/helpers for Drive mocks in `test/sync/drive_fakes.dart`.

---

## Phase 3: User Story 1 - Sign In and Vault Provisioning (Priority: P1) 🎯 MVP

**Goal**: User can authenticate (Linux loopback / Android google_sign_in) and provision/reuse `Basalt_Vault`, persisting folder ID and tokens.

**Independent Test**: Complete auth on Linux via browser redirect and on Android via `google_sign_in`; verify tokens saved privately and `Basalt_Vault` folder ID persisted without duplicates.

### Tests for User Story 1

- [ ] T010 [P] [US1] Unit test Drive auth flows (loopback + google_sign_in) in `test/sync/drive_auth_test.dart`.
- [ ] T011 [P] [US1] Unit test folder provisioning (search/create idempotent) in `test/sync/drive_client_test.dart`.

### Implementation for User Story 1

- [ ] T012 [US1] Implement Linux loopback auth flow with browser launch and localhost listener in `lib/src/features/sync/data/drive_auth.dart`.
- [ ] T013 [US1] Implement Android `google_sign_in` auth flow in `lib/src/features/sync/data/drive_auth.dart`.
- [ ] T014 [US1] Implement folder discovery/creation for `Basalt_Vault` and cache folder ID in `lib/src/features/sync/data/drive_client.dart`.
- [ ] T015 [US1] Persist tokens/Drive folder ID securely via storage utility in `lib/src/features/sync/data/sync_storage.dart`.

**Checkpoint**: Auth + provisioning works independently.

---

## Phase 4: User Story 2 - Pull Remote Changes to Local (Priority: P1)

**Goal**: On startup, pull newer/missing files from Drive into local vault, update manifest, handle ghosts/offline safely.

**Independent Test**: Populate Drive with newer/missing files; start app offline/online; verify newer files download, missing files created locally, ghost entries handled, offline shows status without local deletion.

### Tests for User Story 2

- [ ] T016 [P] [US2] Unit test pull logic (newer/missing files, ghost handling) in `test/sync/sync_service_pull_test.dart`.
- [ ] T017 [P] [US2] Integration test pull with mocked Drive client and manifest in `test/integration/drive_sync_pull_integration_test.dart`.

### Implementation for User Story 2

- [ ] T018 [US2] Implement manifest load/save and ghost healing in `lib/src/features/sync/data/sync_manifest.dart`.
- [ ] T019 [US2] Implement pull pipeline (list Drive, compare ETag/modifiedTime, download) in `lib/src/features/sync/data/sync_service.dart`.
- [ ] T020 [US2] Enforce file filters and 25 MB cap on download in `lib/src/features/sync/data/sync_service.dart`.
- [ ] T021 [US2] Surface pull status updates to UI state in `lib/src/features/sync/presentation/sync_status_provider.dart`.

**Checkpoint**: Pull works independently.

---

## Phase 5: User Story 3 - Push Local Changes to Drive (Priority: P2)

**Goal**: On local save (debounced), upload changed files, detect conflicts, respect tombstones, and retry with backoff.

**Independent Test**: Edit local files and observe debounced uploads; simulate remote-newer conflicts, quota/5xx errors, tombstones; ensure Drive reflects changes without overwriting newer remote versions.

### Tests for User Story 3

- [ ] T022 [P] [US3] Unit test push logic (debounce, ETag conflict, tombstones) in `test/sync/sync_service_push_test.dart`.
- [ ] T023 [P] [US3] Integration test push with mocked Drive client (429/5xx backoff) in `test/integration/drive_sync_push_integration_test.dart`.

### Implementation for User Story 3

- [ ] T024 [US3] Implement debounce + queue for push triggers (local saves) in `lib/src/features/sync/data/sync_service.dart`.
- [ ] T025 [US3] Implement push pipeline (create/update, conflict detection via ETag/modifiedTime) in `lib/src/features/sync/data/sync_service.dart`.
- [ ] T026 [US3] Implement local deletion handling (tombstone + Drive trash) in `lib/src/features/sync/data/sync_service.dart`.
- [ ] T027 [US3] Implement exponential backoff/retry for 429/5xx in `lib/src/features/sync/data/sync_service.dart`.

**Checkpoint**: Push works independently.

---

## Phase 6: User Story 4 - Sync Controls and Status (Priority: P3)

**Goal**: Provide Sync Settings page, manual “Sync Now”, and sidebar status indicator reflecting sync states.

**Independent Test**: Open settings to view account and folder ID; trigger Sync Now to run pull+push; observe status transitions (Syncing, Synced, Offline, Conflict, Error) in UI.

### Tests for User Story 4

- [ ] T028 [P] [US4] Widget test for Sync Settings page (account, folder ID, Sync Now) in `test/sync/sync_settings_page_test.dart`.
- [ ] T029 [P] [US4] Widget test for status indicator state transitions in `test/sync/sync_status_indicator_test.dart`.

### Implementation for User Story 4

- [ ] T030 [US4] Build Sync Settings page UI in `lib/src/features/sync/presentation/sync_settings_page.dart` (OLED dark, dense).
- [ ] T031 [US4] Implement manual “Sync Now” action wiring to pull+push in `lib/src/features/sync/presentation/sync_settings_page.dart`.
- [ ] T032 [US4] Implement status provider/state and sidebar indicator in `lib/src/features/sync/presentation/sync_status_indicator.dart`.
- [ ] T033 [US4] Add go_router/Navigator route and sidebar entry for settings in `lib/src/features/sync/presentation/sync_routes.dart`.

**Checkpoint**: Sync controls and status UI work independently.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Hardening and refinements across all stories.

- [ ] T034 [P] Add log redaction and error surfacing for sync in `lib/src/features/sync/data/sync_logging.dart`.
- [ ] T035 [P] Optimize sync batching/tuning constants in `lib/src/features/sync/data/sync_service.dart`.
- [ ] T036 Documentation update for OAuth setup and limits in `specs/002-google-drive-sync/quickstart.md`.
- [ ] T037 [P] Final end-to-end mocked integration run script in `test/integration/drive_sync_end_to_end_test.dart`.

---

## Dependencies & Execution Order

- Setup (Phase 1) → Foundational (Phase 2) → User Stories (Phases 3–6) → Polish (Phase 7).
- User story dependencies: US1 auth/provisioning should complete before US2/US3/US4; US2 pull and US3 push can proceed after US1; US4 depends on status providers from US2/US3 wiring.

## Parallel Opportunities

- [P] tasks in Phases 1–2 (dependencies permitting) can run concurrently.
- Within a story, [P] tests can run in parallel; manifest/auth vs. UI are parallel across stories once shared dependencies are done.
- Different user stories can proceed in parallel after foundational work, except where explicitly dependent (e.g., US2/US3 need auth/provisioning outputs).

## Implementation Strategy

- MVP = US1 (auth + provisioning) to unblock subsequent sync flows.
- Build in increments: US2 (pull) → US3 (push) → US4 (UI controls/status).
- Keep Local-First: never delete local data due to remote state without confirmation; enforce file type/size filters throughout.
