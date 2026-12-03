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

Pushes to `main` build web and update the `gh-pages` branch (see [deploy workflow](.github/workflows/deploy-web.yml)).

**One-time (required or you get 404):**

1. [Settings → Pages](https://github.com/romanshutsman/habbit_tracker/settings/pages)
2. **Build and deployment → Source:** *Deploy from a branch*
3. **Branch:** `gh-pages` / folder `/ (root)` → **Save**
4. Wait 1–2 minutes after the latest [Actions](https://github.com/romanshutsman/habbit_tracker/actions) run is green.