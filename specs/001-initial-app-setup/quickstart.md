# Quickstart: Initial Application Setup

**Date**: 2025-11-28
**Feature**: Initial Application Setup

This guide provides instructions for running the application and using the features implemented in this phase.

## Prerequisites

-   Flutter SDK installed.
-   An Android emulator or device, or a Linux desktop environment.

## Running the Application

1.  **Get dependencies**:
    ```bash
    flutter pub get
    ```

2.  **Run the app**:
    -   For Android:
        ```bash
        flutter run -d <your_android_device_id>
        ```
    -   For Linux:
        ```bash
        flutter run -d linux
        ```

## Using the Feature

1.  **Select a Vault**: On first launch, the application will prompt you to select a directory. This will be your note "vault".
2.  **View Notes**: The application will scan the selected vault and display a file tree of your markdown (`.md`) notes in the sidebar.
3.  **File Updates**:
    -   **On Linux**: The file tree will update automatically in real-time if you make changes to your vault's files from outside the application.
    -   **On Android**: You will need to trigger a manual refresh (e.g., using a refresh button) to see any changes made to your vault's files.
