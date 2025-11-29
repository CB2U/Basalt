# Implementation Plan: Initial Application Setup

**Branch**: `001-initial-app-setup` | **Date**: 2025-11-28 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/mnt/Storage/Documents/Projects/Basalt/specs/001-initial-app-setup/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

This plan outlines the implementation for the initial setup of the Basalt application. The core feature is to allow a user to select a local directory as a "vault" and view the contained markdown notes in a file tree. The implementation will use a platform-specific approach for file system monitoring: real-time automatic updates on Linux using the `watcher` package, and a manual refresh mechanism on Android due to platform limitations.

## Technical Context

**Language/Version**: Dart (latest stable)
**Primary Dependencies**: Flutter (latest stable), `flutter_riverpod` (v2+), `go_router`, `watcher`
**Storage**: Local file system (.md files)
**Testing**: `flutter_test` (unit, widget), `mocktail`
**Target Platform**: Android (mobile) and Linux (desktop)
**Project Type**: Mobile + Desktop Flutter application with a feature-first architecture.
**Performance Goals**:
- Initial scan of 1,000 notes in under 2 seconds.
- Real-time updates on Linux in under 1 second.
- 60 FPS interactive frame rates.
**Constraints**:
- The file system is the single source of truth.
- Android storage will use private app directories.
- Linux vaults will be in user-selected directories.
**Scale/Scope**:
- Performance goals are targeted for vaults up to 1,000 notes.
- The application will manage only one active vault at a time.
- This feature provides a read-only view of notes.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Gates determined based on `.specify/memory/constitution.md` (Project Basalt):

- **UI/UX Gate**: PASS. The plan conforms to the "OLED Dark" style and density rules. It includes adaptive UI for the file tree on mobile vs. desktop.
- **Data Gate**: PASS. All user content is stored as local-first Markdown `.md` files on disk.
- **Technical Gate**: PASS. The plan uses Flutter, Dart, `flutter_riverpod`, and `go_router` as mandated.
- **Sync Gate**: PASS (N/A). Cloud sync is not included in this feature.
- **Testing Gate**: PASS. The plan requires unit and widget tests for all new logic and UI components, including the platform-specific file monitoring logic.
- **Justified Deviation**: The principle of a fully responsive, real-time UI is compromised on Android due to technical limitations of the platform's file system watching capabilities. This is a deliberate and justified tradeoff to avoid the high complexity of a native platform channel implementation in the initial MVP. This is tracked in the Complexity Tracking section.

## Project Structure

### Documentation (this feature)

```text
specs/001-initial-app-setup/
├── plan.md              # This file
├── research.md          # Phase 0 output, detailing file watcher research
├── data-model.md        # Phase 1 output, detailing the Note and Vault models
├── quickstart.md        # Phase 1 output, explaining how to run the app
├── contracts/           # Phase 1 output (empty for this feature)
└── tasks.md             # To be created by /speckit.tasks
```

### Source Code (repository root)

The implementation will add to the existing feature-first project structure:

```text
lib/
└── src/
    ├── features/
    │   ├── vault/
    │   │   ├── data/
    │   │   │   ├── note_model.dart       # (Existing) Will be validated against spec
    │   │   │   └── storage_service.dart  # New: Handles file scanning and watching
    │   │   └── presentation/
    │   │       ├── vault_sidebar.dart    # New: File tree view widget
    │   │       └── refresh_button.dart   # New: Android-specific manual refresh UI
    │   └── editor/
    │       └── presentation/
    │           └── loading_indicator.dart # New: Reusable loading spinner
    └── shared/
        └── theme/
            └── app_theme.dart          # (Existing) To be configured with OLED theme

test/
├── note_model_test.dart        # (Existing) To be updated
└── storage_service_test.dart   # New: Unit tests for the storage service
```

**Structure Decision**: The selected structure integrates new components directly into the existing feature-first architecture, promoting modularity and alignment with project conventions.

## Phase 0: Outline & Research

The research phase was conducted to determine the best approach for real-time file system monitoring.

- **Findings**: The `watcher` package is viable for Linux but not supported on Android.
- **Decision**: A hybrid approach was chosen: automatic watching for Linux and manual refresh for Android.
- **Output**: [`research.md`](./research.md)

## Phase 1: Design & Contracts

This phase will produce the detailed design artifacts based on the feature specification and research.

- **Data Model**: A `data-model.md` will be generated to formalize the `Note` and `Vault` entities.
- **API Contracts**: Not applicable for this local-only feature. The `contracts` directory will be created but remain empty.
- **Quickstart Guide**: A `quickstart.md` will be created to provide instructions for running the application and setting up a vault.
- **Agent Context**: The `update-agent-context.sh` script will be run to add `watcher` as a known technology for future agent interactions.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| Real-time file watching on Android is not supported. | The feature spec requires real-time updates, but this is not technically feasible on Android with pure Dart/Flutter. | Native platform channel integration was rejected due to high complexity for an MVP. Periodic polling was rejected due to poor performance and battery life. |