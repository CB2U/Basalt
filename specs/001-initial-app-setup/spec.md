# Feature Specification: Initial Application Setup

**Feature Branch**: `001-initial-app-setup`
**Created**: 2025-11-28
**Status**: Draft

## Clarifications
### Session 2025-11-28
- Q: How should the application handle changes to notes in the vault *after* the initial scan? → A: Watch for changes automatically: The application will actively watch the vault directory for any file changes (create, update, delete) and update the file tree in real-time.
- Q: What should the user see while the application is scanning the vault for notes? → A: Loading indicator: Display a prominent loading spinner or progress bar.
- Q: Can a user select more than one vault, or is the application limited to a single, persistent vault path? → A: Single vault only: The application will only manage one active vault at a time, whose path is persistently stored.
- Q: Is creating, editing, or deleting notes explicitly out of scope for this initial feature? → A: Out of scope for initial feature: Creating, editing, and deleting notes will be handled in future features.
- Q: How should the application handle symbolic links (symlinks) within the vault directory? → A: Ignore symlinks: The application will not follow or process symbolic links within the vault.
- Q: What should be the default sort order for notes displayed in the file tree within a directory? → A: Alphabetical by name: Notes will be sorted alphabetically by their file name.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - View Notes From a Local Folder (Priority: P1)

As a user, I want to select a folder on my device and see a list of all the notes inside it, so I can quickly find and access my information.

**Why this priority**: This is the most fundamental feature of a note-taking application. Without the ability to see a list of notes, no other functionality is possible.

**Independent Test**: Can be fully tested by providing a local folder path to the application and verifying that the application's UI displays a hierarchical list of all the `.md` files found within that folder and its subdirectories.

**Acceptance Scenarios**:

1.  **Given** a user has a local folder containing several markdown (`.md`) files,
    **When** the user launches the application and selects that folder as their "vault",
    **Then** a loading indicator is displayed while the vault is being scanned.
2.  **Given** a user has selected a vault,
    **When** the scan is complete,
    **Then** the application displays a file tree in a sidebar showing the names of all the markdown files, sorted alphabetically by name within each directory.
3.  **Given** the selected vault folder contains subdirectories with markdown files,
    **When** the user views the file tree,
    **Then** the tree displays the notes within their respective folders, preserving the directory structure.
4.  **Given** the application is running and actively watching the vault,
    **When** a new markdown file is added, an existing file is updated, or a file is deleted in the vault,
    **Then** the file tree in the sidebar automatically updates to reflect the change within 1 second.

---

### User Story 2 - Comfortable Dark Theme (Priority: P2)

As a user, I want the application to use a high-contrast dark theme by default, so that it is comfortable to use for extended periods, especially in low-light conditions.

**Why this priority**: A good visual theme is critical for user experience and accessibility. An 'OLED dark' theme reduces eye strain and can conserve battery on applicable devices.

**Independent Test**: Can be tested by launching the application and visually inspecting all UI elements (backgrounds, text, buttons, sidebars) to ensure they conform to the specified dark theme colors.

**Acceptance Scenarios**:

1.  **Given** the application is launched for the first time,
    **When** the user views any screen or UI component,
    **Then** all elements are rendered using a consistent and high-contrast 'OLED Dark' theme.

---

### Edge Cases

-   What happens when a user selects a folder that contains no markdown files? (The file tree should appear empty).
-   How does the system handle a folder that the application does not have permission to read? (An informative error message should be displayed to the user).
-   What happens if a note file contains content that is not valid UTF-8 text? (The system should handle the error gracefully, potentially flagging the file in the UI).
-   What happens if the vault contains a very large number of files or deeply nested directories (e.g., >10,000 files)? (The file watcher performance should not degrade significantly).
-   How does the system handle symbolic links in the vault? (Symbolic links are ignored and not displayed).

## Requirements *(mandatory)*

### Functional Requirements

-   **FR-001**: The system MUST allow a user to select and persist a single local directory on their filesystem to be used as their "vault".
-   **FR-002**: The system MUST display a loading indicator while scanning the vault.
-   **FR-003**: The system MUST recursively scan the entire directory structure of the selected vault upon initial load.
-   **FR-004**: The system MUST actively watch the selected vault directory for changes (creation, modification, deletion of files/directories) and automatically update the displayed file tree in real-time.
-   **FR-005**: The system MUST identify and process all files ending with the `.md` extension within the vault.
-   **FR-006**: The system MUST ignore symbolic links within the vault.
-   **FR-007**: The system MUST display the discovered `.md` files in a hierarchical tree view in a sidebar, accurately reflecting the vault's folder structure.
-   **FR-008**: The files and directories within the tree view MUST be sorted alphabetically by name.
-   **FR-009**: The application's user interface MUST use an 'OLED Dark' theme by default on all screens.
-   **FR-010**: For each discovered note, the system MUST model its file path, last modified timestamp, and its full text content.
-   **FR-011**: The system MUST be able to parse `[[wiki-style]]` links from the content of a note to identify relationships between notes.

### Out of Scope
- Creating, editing, and deleting notes are not within the scope of this feature and will be handled in subsequent features.

### Testing Requirements *(mandatory)*

The specification MUST include a testing plan aligned with the constitution: unit tests for logic/models, widget tests for UI interactions where applicable, and mock-based integration tests for external services.
-   Unit tests for the `Note` data model MUST verify that it can be correctly serialized to and deserialized from a storable format.
-   Unit tests for the storage service MUST use a mock file system to verify that the vault scanning logic correctly discovers all `.md` files, including those in nested subdirectories, and ignores other file types and symbolic links.
-   Unit tests for the file watching mechanism MUST verify that it accurately detects file system events (create, update, delete) within the vault and triggers appropriate updates to the in-memory representation of the vault.

## Constitution Compliance *(mandatory)*

-   **Local-First**: This feature is fundamentally local-first. It operates directly on files within a single, user-selected directory on the local filesystem. All note data remains on the user's device. The real-time file watching capability further enhances the local-first experience by ensuring the application always reflects the current state of the user's files.
-   **UI**: This feature establishes the core UI layout, including a main content area and a sidebar for the file tree. It also implements the 'OLED Dark' theme, setting the visual standard for the application.
-   **Sync**: Sync behavior is not part of this feature.
-   **Testing**: The testing strategy aligns with the constitution by mandating unit tests for the data model (`Note`), business logic (the storage service's vault scanning), and the real-time file watching mechanism.

### Key Entities *(include if feature involves data)*

-   **Vault**: A single, user-specified directory on the local filesystem that serves as the root container for all markdown notes. The path to this vault is persisted by the application.
-   **Note**: A data entity representing a single markdown file within the vault. It is defined by the following attributes:
    -   `path`: The unique, absolute path to the `.md` file on the filesystem.
    -   `lastModified`: The date and time the file was last changed.
    -   `content`: The full, raw text content of the markdown file.
    -   `links`: A list of all `[[wiki-style]]` links found within the note's content, used to represent connections to other notes.

## Success Criteria *(mandatory)*

### Measurable Outcomes

-   **SC-001**: For a vault containing 1,000 notes across 50 nested directories, the initial scan and display of the file tree MUST complete in under 2 seconds.
-   **SC-002**: The 'OLED Dark' theme MUST be applied consistently across 100% of the application's UI elements, with no components appearing in a different theme.
-   **SC-003**: The vault scan MUST achieve 100% accuracy in identifying all `.md` files within a directory structure, confirmed by comparing the file tree display against the actual directory contents.
-   **SC-004**: When changes (add, edit, delete) occur within the vault, the displayed file tree MUST reflect these changes within 1 second for vaults up to 1,000 notes.
