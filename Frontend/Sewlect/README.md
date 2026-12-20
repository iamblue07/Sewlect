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

## Versioning

The app's version is `1.Y.Z`:

- **1** stays, as the app is at its final major version.
- **Y** is the number of the latest feature committed.
- **Z** is the number of revisions committed to that feature since, and goes back to 0 with the next feature.

Only commits that change the app count; backend-only and docs-only commits don't. The number after the `+` in `pubspec.yaml` is only Android's version code, which must keep rising, so it is `Y * 100 + Z`; the app never shows it. Settings shows `1.Y.Z`.

When committing, set the version in `pubspec.yaml` first. A new feature is `1.(Y+1).0`; a revision is `1.Y.(Z+1)`.

| Version | Commit | Change |
|---|---|---|
| 1.1.0 | `f53acaa` | The Flutter app through onboarding (WP1–WP6) |
| 1.2.0 | `d4691e8` | Feed, outfit, try-on, saved, stylist chat and feed search (WP7–WP14) |
| 1.3.0 | `a8a4c77` | Profile completion (WP15) |
| 1.4.0 | `bfc6df0` | Shared outfit links open in the app (WP16) |
| 1.4.1 | `18efa82` | Production deployment: release signing and the production origin |
| 1.5.0 | `63e3fac` | Admin console, profile picture, catalog audit (WP17) |
| 1.5.1 | `3de86d1` | Admin console rebuilt by feature (WP18) |
| 1.5.2 | `387a439` | Confirm every admin job start, tidy the audit review |
| 1.6.0 | `feb1d1f` | Audit scope, bulk retire, manual fixes (WP19) |
| 1.7.0 | `e53b310` | Feed queue, Premium try-on, admin users, ethnic pins, wear profile (WP20) |
| 1.7.1 | `ce6825e` | Bulk-apply confidence 0–100% (WP21) |
| 1.8.0 | `42541c9` | Outfit rules, variety and the season (WP22) |
| 1.9.0 | `c45952b` | Feed mix: new styles, outfits others liked (WP23) |
| 1.9.1 | `14a6047` | Settings redesign, system bar back, tag caption and thread |
| 1.9.2 | `b398c07` | Feed header, trailing rope, this versioning |
| 1.10.0 | next | Code quality: shared paging, debouncer and job starts, translated separators, secrets redacted, architecture and contract tests (WP24) |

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

Two suites guard the structure. Run them from `Frontend/Sewlect`, since they read files relative to it:
- `test/architecture/` checks that domain code imports no data, Flutter or API code; that presentation takes only providers from `data/`; that features use each other only through their public file; that `core` and `sewlect_ui` import no feature; and that there are no raw colours or literal texts outside the design system.
- `test/contract/` checks the app's input limits against `maxLength` in the API spec.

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

Features use each other only through their public file (for example `features/feed/feed.dart`). Shared building blocks live in `lib/core/`: `paging/` (the page model and the load-more mixin), `async/` (the debouncer), `polling/` and `l10n/` (separators and countdowns).
