# Basalt Development Guidelines

Auto-generated from all feature plans. Last updated: 2025-11-28

## Active Technologies

- Flutter (latest stable), Dart (strict typing)
- flutter_riverpod (v2+)
- go_router (navigation + deep links)
- Google Drive REST API for optional sync and `.basalt_sync.json` manifest support
- mocktail for external service integration tests
- Linux AppImage build targets and Android private storage flows

## Project Structure (high level)

```text
lib/
	├─ src/
	│   ├─ features/
	│   │   ├─ editor/
	│   │   ├─ vault/
	│   │   └─ sync/
	├─ shared/ (theme, widgets, utilities)
```

## Commands

- speckit.plan — scaffolding feature plans aligned to the constitution
- speckit.tasks — generate task lists conforming to the constitution
- speckit.checklist — generate QA checklists referencing the constitution

## Code Style

Dart (latest stable): Follow standard conventions

## Recent Changes

- 001-initial-app-setup: Added Dart (latest stable) + Flutter (latest stable), `flutter_riverpod` (v2+), `go_router`, `watcher`

<!-- MANUAL ADDITIONS START -->
<!-- MANUAL ADDITIONS END -->
