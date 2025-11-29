# Project Basalt Constitution
<!--
	Sync Impact Report
	- Version change: NONE → 1.0.0
	- Modified principles: Added Vision & UI Philosophy; Local-First Mandate; Technical Architecture; Synchronization Protocol; Editor Experience
	- Added sections: Vision & UI Philosophy, Local-First, Technical Architecture, Synchronization Controls, Editor Experience
	- Removed sections: placeholder examples
	- Templates requiring updates:
		- ✅ .specify/templates/plan-template.md
		- ✅ .specify/templates/spec-template.md
		- ✅ .specify/templates/tasks-template.md
		- ⚠ .specify/templates/agent-file-template.md (manual review suggested)
	- Follow-up TODOs:
		- RATIFICATION_DATE is unknown and is marked TODO(RATIFICATION_DATE).
		- Manual review of `agent-file-template.md` for active technology extraction.
-->

## Core Principles

### I. Vision & UI Philosophy (Clean, Intuitive, Responsive)
The UI and interaction model MUST follow a consistent, highly polished "OLED Dark" aesthetic (Background: #111111, Surface: #222222, Accent: #7D53DE) and adopt a desktop-grade visual hierarchy that scales gracefully to mobile.
- Visual Hierarchy: The UI MUST be dense but uncluttered, with 4px corner radius across primary components and minimal padding to increase information density for desktop use. On mobile the UI MUST adapt to a single-column focused layout with a bottom-sheet navigation or modal drawer.
- Responsiveness: Desktop builds MUST support a multi-column layout (File Tree | Editor | Graph/Preview) and a browser-style tab system with a configurable limit (default 10 tabs). Mobile builds MUST present a single-column editor with adaptive navigation.
- Cleanliness & Interactions: UI elements such as Markdown toolbar and metadata MUST be unobtrusive (sticky headers or context-aware controls). Desktop MUST support standard keyboard shortcuts (e.g., Ctrl+P, Ctrl+O). Mobile MUST provide familiar touch gestures.
- Accessibility & Intuition: Keyboard and touch accessibility MUST be preserved; focus order and semantic labels MUST be implemented for assistive tech compatibility.

### II. The Local-First Mandate (Source of Truth: Disk)
Project Basalt MUST remain local-first: the file system is the single source of truth and the application's runtime state is a cache of disk contents.
- Data Format: All user content MUST be plain-text Markdown files (.md). No proprietary, binary, or database formats MAY be used for content storage.
- Storage Location: Android: Private App Storage (getExternalFilesDir) is REQUIRED to ensure user privacy and minimize permission scope. Linux: Vaults MUST be stored at a user-selected directory, eg. ~/Documents/BasaltVault.
- Local-only first: Sync and cloud integration MUST be optional. Local edits MUST be immediately persisted to disk and be the primary source of truth for the app.

### III. Technical Architecture (Framework & Patterns)
The project MUST use Flutter (latest stable) and Dart with strict typing. The app's core architecture MUST follow the feature-first layout present in the repository.
- State Management: Use `flutter_riverpod` (v2+) for state; business logic MUST live in Notifiers/Providers or dedicated services—not inside UI Widgets.
- Navigation: Use `go_router` for deep-linking, file path navigation, and URI handling.
- File I/O: All I/O operations MUST be non-blocking and handle permission, missing file, or path errors gracefully.
- Testing: Unit tests for all model and logic (e.g., regex, parsing) are REQUIRED. Widget tests MUST validate UI flows with mocked rendering where appropriate. Integration tests MUST mock external services (Google Drive) using `mocktail` or similar.
- Platform Targets: Android (mobile, private storage) and Linux (desktop AppImage packaging). Desktop MUST support multi-column layouts and tabs; mobile MUST be single-column with adaptive navigation.

### IV. Synchronization Protocol (Bring Your Own Cloud)
Cloud sync is supported via the Google Drive REST API (BYOC). Sync is optional, and the system MUST favor local data in the event of conflict unless the user explicitly triggers a cloud sync.
- Sync Manifest: A file named `.basalt_sync.json` located at the vault root MUST be used to map local file paths to Google Drive file IDs. The manifest MUST support renames and move operations without data loss.
- Conflict Resolution: Last-Write-Wins (LWW) strategy is the MVP conflict policy. Implementations MUST log conflicts and provide a UI for users to resolve them in future feature iterations.
- Privacy: No user data should be transmitted without explicit user consent; no hidden telemetry or crash logs should be sent by default.

### V. Editor Experience (UX & Rendering)
The editor MUST provide a distraction-minimizing yet powerful authoring environment:
- Rendering: Use "Dimmed Syntax" mode — structural characters (e.g., #, **, [[) are visible but rendered in low-contrast grey; content text remains bright white for readability.
- Tabs & Windows: Desktop MUST support tabs (default limit 10; configurable) and side-by-side split panes for editor & preview. Mobile MUST be single-pane.
- Smart Typing: Bracket-pair auto-complete (including wiki links [[]]) and proper Tab behavior (insert 2 or 4 spaces) is REQUIRED.
- Navigation: Wiki-links `[[Note Name]]` MUST function as internal links that open the target note; unresolved links MUST show as lightweight inline prompts to create the note.
- Media: `![[image.png]]` references MUST be resolved by recursively searching the vault path for media with that filename.

## Additional Constraints & Security Requirements
- Privacy & Storage: Android storage MUST use app-private directories returned by the platform APIs; Linux vaults MUST be stored in user-owned directories. The app MUST not request more permissions than required.
- Performance: Desktop editors SHOULD maintain interactive frame rates (60 fps) when rendering documents and side-by-side previews. Memory usage should be bounded to avoid large file OOM.
- Observability: Implement structured logging for sync and file I/O operations. Errors MUST be surfaced to the user with actionable guidance.
- Licensing: Open-source compatible licensing MUST be documented in `LICENSE.md` at the root of repository.

## Development Workflow & Quality Gates
- PR Workflow: All code changes MUST be code-reviewed, include unit tests for logic, and include widget tests for UI where applicable. Any feature that touches storage or sync MUST include tests that validate the persistence and manifest behavior.
- CI Gates: A PR must pass unit, widget, and selected integration tests (where cloud integration is mocked) before merging.
- Release: Both Android and Linux release artifacts MUST be reproducible and documented in release notes with known behavior, migration considerations, and user-visible changes.
- Observability & Telemetry: Telemetry is opt-in only and clearly described in settings; debug logging MUST be toggleable by the user.

## Governance
The constitution is the project's single normative source for cross-cutting rules and standards. Changes to the constitution follow the amendment procedure below.

### Amendment Procedure
- Minor edits (clarifications, typos): MAY be performed by a maintainer and recorded in the change log. Bump: PATCH.
- New principles or material changes (substantive policy changes): MUST be proposed as a PR and discussed. Bump: MINOR.
- Breaking changes to governance (e.g., removing or redefining a principle): MUST go through wider review and maintainers vote; Bump: MAJOR.

### Versioning Policy
- Use semantic versioning for the constitution: MAJOR.MINOR.PATCH.
- Increment appropriately per the amendment procedure and include a brief rationale in the PR.

### Compliance Review
- All feature plans and PRs MUST include a `Constitution Check` section that explicitly calls out how the feature complies with the constitution. Any conflicts MUST be resolved either by: adjusting the proposal to align with the constitution OR proposing a separate constitutional amendment.

**Version**: 1.0.0 | **Ratified**: TODO(RATIFICATION_DATE) | **Last Amended**: 2025-11-28
