# Sewlect — Flutter app

The mobile client for Sewlect: outfit discovery and virtual try-on on a real fashion catalog. It talks to the Spring Boot backend in `../../Backend/Sewlect`.

**Status:** the Android app is feature-complete and runs against production (`https://sewlect.duckdns.org`): the feed, outfit editing, try-on, the stylist, saved outfits, profile and shared links. The iOS phase is next.

## Prerequisites

- Flutter 3.50.1 (stable), Dart 3.14
- An Android emulator or device
- The backend running locally on port 8080 (see the repository README)

## Run

1. Install dependencies for the whole workspace:
   ```bash
   flutter pub get
   ```
2. Run with the development environment:
   ```bash
   flutter run --dart-define-from-file=env/dev.json
   ```
   In Android Studio, use the shared **Sewlect (dev)** run configuration, which does the same.

`env/dev.json` points the app at `http://10.0.2.2:8080`, the emulator's route to the host machine. The app refuses to start without an environment file.

### Release build

```bash
flutter build apk --release --dart-define-from-file=env/prod.json
```

`env/prod.json` points the app at `https://sewlect.duckdns.org`. The APK is signed with the upload key described in `android/key.properties`:

```properties
storeFile=upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

`storeFile` is relative to `android/`, or absolute. Without `key.properties` the release build is signed with the debug key, and Gradle prints a warning. `key.properties` and keystores are gitignored.

## Code generation

Models, providers and routes are generated, and the generated files are committed. After changing an annotated file:

```bash
dart run build_runner build
```

### API client

`packages/sewlect_api` is generated from a committed snapshot of the backend's OpenAPI spec. After a backend API change, with the backend running locally (rebuild its container first if it runs in Docker):

```bash
cd packages/sewlect_api
dart run tool/refresh_spec.dart
dart run swagger_parser
dart run build_runner build
```

Never edit the generated files by hand.

## Tests

```bash
flutter analyze
flutter test
```

The design system and the gallery have their own suites: run `flutter test` in `packages/sewlect_ui` and in `packages/sewlect_ui/example`. Goldens are tagged `golden` and generated on Windows.

### Integration tests

These run on the emulator against the **local backend** and aren't part of `flutter test`:

```bash
flutter test integration_test --dart-define-from-file=env/dev.json
```

Each test creates a throwaway account and deletes it afterwards. A full run uses about 12 of the backend's 20 sign-in calls allowed per 15 minutes per IP, so wait about 15 minutes between full runs, or you'll get `429`.

### Design gallery

The **Sewlect Gallery** run configuration starts `packages/sewlect_ui/example`, a live catalogue of every design-system piece with toggles for states, reduced motion and blur.

## Project structure

A pub workspace:

| Path | Holds |
|---|---|
| `lib/app/` | bootstrap, router and the bottom-nav shell |
| `lib/core/` | cross-cutting infrastructure: configuration, networking, session, errors |
| `lib/features/` | one folder per feature (`feed`, `outfit`, `stylist`, `social`, `profile`, …), each split into `data`, `domain` and `presentation` |
| `packages/sewlect_ui/` | the Glass Atelier design system |
| `packages/sewlect_api/` | the API client generated from the backend's OpenAPI spec |

Features use each other only through their public file (for example `features/feed/feed.dart`).
