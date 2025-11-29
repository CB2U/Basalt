# [PROJECT NAME] Development Guidelines

Auto-generated from all feature plans. Last updated: [DATE]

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

[LANGUAGE-SPECIFIC, ONLY FOR LANGUAGES IN USE]

## Recent Changes

[LAST 3 FEATURES AND WHAT THEY ADDED]

<!-- MANUAL ADDITIONS START -->
<!-- MANUAL ADDITIONS END -->
