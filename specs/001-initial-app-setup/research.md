# Research: File System Watching in Flutter

**Date**: 2025-11-28
**Feature**: Initial Application Setup

## 1. Summary of Findings

The core requirement of providing real-time file system updates for the vault has a significant technical constraint: the chosen method, the `watcher` package (which relies on `dart:io`), is **not supported on the Android platform**. It is, however, functional on Linux.

-   **Linux**: Real-time file system monitoring is feasible and can be implemented as specified.
-   **Android**: Direct, real-time file watching is not possible with pure Dart/Flutter. Workarounds exist but introduce significant trade-offs.

## 2. Decision

-   **For Linux**: The `watcher` package will be implemented to provide real-time, automatic updates to the file tree as specified.
-   **For Android**: A **manual refresh mechanism** will be implemented instead of automatic watching. This could be a pull-to-refresh gesture on the file list or a dedicated refresh button. This provides a reliable way for users to update the view without the complexity and performance cost of unsupported workarounds.

## 3. Rationale

The primary driver for this decision is the platform limitation on Android.

-   **Complexity vs. Value**: The main alternative for real-time watching on Android is to write native Kotlin code using `FileObserver` and integrate it with Flutter via a platform channel. This adds significant complexity, testing overhead, and maintenance burden that is not justified for the initial version of this feature.
-   **Performance**: The other alternative, periodic polling, is highly inefficient and would lead to unacceptable battery drain and CPU usage on mobile devices, violating the principle of a responsive and performant application.
-   **User Experience**: While not fully automatic, a manual refresh is a common and well-understood pattern on mobile apps. It provides a good balance of functionality and technical feasibility for the MVP. The spec's success criteria for real-time updates (`SC-004`) will be considered applicable only to the Linux target.

## 4. Alternatives Considered

-   **Periodic Polling on Android**:
    -   **Description**: The application would periodically re-scan the vault directory at a fixed interval (e.g., every 5 seconds).
    -   **Rejected Because**: Unacceptable impact on battery life and CPU performance. It is not a scalable or efficient solution.

-   **Platform Channels with Native `FileObserver`**:
    -   **Description**: Write native Android code (Kotlin/Java) to implement a `FileObserver` and communicate events back to Flutter.
    -   **Rejected Because**: High implementation complexity and maintenance overhead. This is out of scope for the initial feature but could be considered for a future enhancement.
