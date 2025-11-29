# Quickstart: Google Drive Sync Engine

## Prerequisites
- Flutter (latest stable), Dart 3.x
- Google Cloud project with OAuth credentials:
  - Android: OAuth client for Android app; package name + SHA-1 set
  - Linux: OAuth client of type “Desktop app” (loopback)
- Drive API enabled on the project

## Configure OAuth
- Android: add the Android OAuth client ID to app config (`google-services.json` flow if applicable for `google_sign_in`).
- Linux: set env var `BASALT_GOOGLE_CLIENT_ID` (desktop client) available to the app; loopback redirect uses `http://localhost:<port>`.

## Running on Linux
```bash
flutter run -d linux
```
- On first sync, the app opens the browser for Google sign-in; accept Drive scope, and the app captures the localhost redirect.
- Tokens and manifest are stored in the app’s config directory; ensure firewall allows localhost loopback.

## Running on Android
```bash
flutter run -d android
```
- Ensure device/emulator has Google Play Services.
- On first sync, `google_sign_in` prompts for Drive access.
- Tokens/manifest stored in `getApplicationDocumentsDirectory()`.

## Manual Sync & Status
- Open Sync Settings to view account, folder ID, last sync time, and tap “Sync Now”.
- Sidebar indicator shows `Syncing…`, `Synced`, `Offline`, `Conflict`, or `Error`.

## Limits & File Types
- Synced types: `.md`, images (png/jpg/jpeg/webp/gif), PDFs.
- Size cap: 25 MB per file; larger/unsupported files are skipped with warnings.
