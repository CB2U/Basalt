# Data Model: Initial Application Setup

**Date**: 2025-11-28
**Feature**: Initial Application Setup

This document outlines the data models for the initial application setup, based on the feature specification.

## Vault

Represents the user's selected note collection.

-   **Type**: A single, user-specified directory on the local filesystem.
-   **Persistence**: The path to this vault is persisted by the application across sessions.

## Note

Represents a single markdown file within the vault.

| Attribute | Type | Description | Constraints |
|---|---|---|---|
| `path` | `String` | The unique, absolute path to the `.md` file. | Required, Unique |
| `lastModified` | `DateTime` | The date and time the file was last changed. | Required |
| `content` | `String` | The full, raw text content of the markdown file. | Required |
| `links` | `List<String>` | A list of all `[[wiki-style]]` links found within the note's content. | - |
