# habbit_tracker

Flutter habit tracker (Web, iOS, Android). Local storage with Hive — no backend.

## Run

```bash
flutter pub get
flutter run
```

## Docs

See [ARCHITECTURE.md](ARCHITECTURE.md) for structure, data model, and tech stack.

## Test

```bash
flutter test
```

## Build

```
flutter build ios --release
flutter build apk --release
flutter build web --release

flutter build macos --release
flutter build windows --release
flutter build linux --release
```

## Web (GitHub Pages)

Live demo: **https://romanshutsman.github.io/habbit_tracker/**

Pushes to `main` build web and update the `gh-pages` branch (see [deploy workflow](.github/workflows/deploy-web.yml)).

