# Field Log

A small offline-first Flutter app for logging field visits on a phone.

## Run

Use Flutter 3.50.1 (pinned in `.fvmrc`) with an Android or iOS device/emulator.

```sh
fvm flutter pub get
fvm flutter run
```

If Flutter is installed directly, use `flutter` in place of `fvm flutter`.

## Try offline sync

1. Turn on **Simulate offline** on the visits screen.
2. Tap **Log visit**, enter a shop and outcome, and optionally add a note.
3. Save. The visit appears immediately with **Pending sync**.
4. Close and reopen the app. The visit is still stored on the device. The simulation switch resets on restart, so the stub may sync it immediately.
5. To retry without restarting, turn the switch off or tap **Retry**. The badge changes to **Synced** after the stub acknowledges it.

## Design

SQLite stores visits and their sync state before any send is attempted. The repository loads the current local day's visits and notifies the UI when data changes. The sync service processes pending visits on startup, after saving, on resume and periodically while the app is active. Failures persist a retry time with exponential backoff, capped at five minutes. Concurrent requests are serialized.

The endpoint is an in-process stub that can simulate failure and deduplicates IDs during its lifetime. A real endpoint would need durable idempotency on the server. Sync is not guaranteed while the app is terminated. Earlier visits remain in SQLite even though the screen shows only today.

## Project structure

- `lib/main.dart` initializes storage and dependencies.
- `lib/app/` contains the app shell and lifecycle handling.
- `lib/features/visits/domain/` contains the visit model and outcomes.
- `lib/features/visits/data/` contains storage and API interfaces and implementations.
- `lib/features/visits/application/` contains the repository and sync service.
- `lib/features/visits/presentation/` contains screens and reusable widgets.

Private screen state lives in Dart part files beside its screen, keeping each class in its own file while preserving library privacy.

## Verify

```sh
fvm flutter analyze
fvm flutter test
```

Tests cover retry timing, concurrent sync requests and the offline form flow. The tests use an in-memory store; device restart persistence can be checked using the steps above. Shop photos and screen recording are outside this version's scope.
