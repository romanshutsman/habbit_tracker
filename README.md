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

## Web (GitHub Pages)

Live demo: **https://romanshutsman.github.io/habbit_tracker/**

Pushes to `main` run [`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml) (`flutter build web` with base path `/habbit_tracker/`).

One-time in the repo on GitHub: **Settings → Pages → Build and deployment → Source: GitHub Actions**.