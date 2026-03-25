# Memo App

Offline-first memo app starter architecture for Flutter, targeting iOS and Android from a single codebase.

## What is included

- Feature-first project layout with lightweight clean boundaries.
- Local SQLite persistence with repository and datasource abstractions.
- Notes, notebooks, tags, search, trash, and settings foundations.
- Future sync seams through `SyncPort`, `SyncCoordinator`, and a local sync queue.
- Basic tests and a minimal GitHub Actions workflow.

## Current user flows

- Create a note from the notes home screen.
- Auto-save note title and content with a short debounce.
- Assign notes to notebooks and bind tags in the editor.
- Pin notes, move them to trash, restore, or delete forever.
- Search local notes by title, content, or tag name.
- Switch theme mode from the settings screen.

## Project layout

```text
lib/
  app/
  core/
  shared/
  features/
```

## Local setup

1. Install Flutter and Dart.
2. From the project root, run `flutter create . --platforms=android,ios` to generate native shells.
3. Run `flutter pub get`.
4. Run `flutter analyze`.
5. Run `flutter test`.
6. Optionally run `flutter test integration_test`.
7. Launch with `flutter run`.

## Notes about the current scaffold

- The repository boundary is ready for a later move to full Drift codegen once the SDK tooling is available.
- UI copy is intentionally simple and English-only to keep the starter ASCII-safe.
- CI generates the native shells on demand, so a fresh clone can stay lightweight.
