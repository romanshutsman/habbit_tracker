# Habbit Tracker — Architecture Overview

A Flutter app for daily habits (Web, iOS, Android). There is no backend — data is stored locally in Hive. Screens only show state and call services; all logic lives in the services.

---

## Layer Diagram

| Color | Layer |
|-------|-------|
| Blue | Presentation (screens) |
| Green | Services |
| Yellow | Hive keys |
| Purple | Storage box |

```mermaid
flowchart TB
  subgraph presentation["Presentation"]
    direction LR
    shell["ShellApp"]
    home["Home"]
    history["History"]
    results["Results"]
  end

  subgraph services["Services"]
    direction LR
    habbitSvc["HabbitService"]
    logSvc["LogService"]
    resultsSvc["ResultsService"]
    notifySvc["NotificationService"]
    hiveSvc["HiveService"]
  end

  subgraph persistence["Persistence"]
    direction LR
    hive[("Hive habbitStore")]
    habbitsKey["habbits"]
    logsKey["logs"]
  end

  shell --> home & history & results
  home --> habbitSvc & notifySvc
  history --> logSvc
  results --> resultsSvc

  habbitSvc --> hiveSvc
  logSvc --> hiveSvc
  resultsSvc --> habbitSvc & logSvc
  habbitSvc -.-> logSvc

  hiveSvc --> hive
  hive --> habbitsKey & logsKey

  classDef presentation fill:#DBEAFE,stroke:#2563EB,stroke-width:2px,color:#1E3A5F
  classDef services fill:#D1FAE5,stroke:#059669,stroke-width:2px,color:#064E3B
  classDef persistence fill:#FEF3C7,stroke:#D97706,stroke-width:2px,color:#78350F
  classDef store fill:#EDE9FE,stroke:#7C3AED,stroke-width:2px,color:#4C1D95

  class shell,home,history,results presentation
  class habbitSvc,logSvc,resultsSvc,notifySvc,hiveSvc services
  class habbitsKey,logsKey persistence
  class hive store
```

---

## Components

| Layer | Component | Responsibility |
|-------|-----------|----------------|
| UI | **ShellApp** | App shell: navigation between screens and **Add** for a new habit. |
| UI | **Home** | View and manage habits: complete, delete, edit; today’s progress and list filter. |
| UI | **History** | Completion audit log with date filter and manual **System log** entries. |
| UI | **Results** | Per-habit success rate over the last 10 days. |
| Service | **HabbitService** | CRUD and one-time completion of habits; writes User logs and syncs reminders. |
| Service | **LogService** | Store and query completion logs; filtered history and system backfill. |
| Service | **ResultsService** | Compute success % from logs (unique days in the last 10 days). |
| Service | **NotificationService** | Daily local reminders per habit (mobile only). |
| Service | **HiveService** | Single access to local storage; `listenable` updates for the UI. |
| Data | **Hive `habbitStore`** | Persistent box: `habbits` and `logs` (see *Database (Hive)*). |

Code structure:

```
lib/
  main.dart       # app start: opens Hive, sets up reminders, runs the app
  core/           # constants, validators, helpers (ids, time format)
  domain/models/  # Habbit, HabbitLog (plain data classes)
  data/local/     # Hive adapters that convert models to bytes and back
  services/       # business logic (the services above)
  presentation/   # screens and reusable widgets
```

---

## Database (Hive)

**What is Hive?** A small database that lives inside the app: no server, no SQL, no network. Data is saved on the user's device (in the app's storage on mobile, in browser storage on web) and is still there after the app restarts.

**How data is organized.** Hive stores data in a *box* — a persistent dictionary of `key → value`. The app uses one box, `habbitStore`, with two keys:

| Key | Value | Meaning |
|-----|-------|---------|
| `habbits` | `List<Habbit>` | All habits the user created |
| `logs` | `List<HabbitLog>` | History: one record for each completion |

To change data, a service reads the list, modifies it and writes the whole list back under the same key.

**What is inside.** One habit has many logs; each log points to its habit through `habbitId`.

```mermaid
erDiagram
  HABBIT ||--o{ HABBIT_LOG : has
  HABBIT {
    string id PK
    string name
    string description
    int color
    datetime remindAt
    bool isCompleted
  }
  HABBIT_LOG {
    string id PK
    string habbitId FK
    datetime day
    bool completed
    datetime createdAt
    bool isManual
  }
```

**Habbit** — a habit the user tracks

| Field | Meaning |
|-------|---------|
| `id` | Unique id (UUID), created together with the habit |
| `name` | Title shown on Home, History and Results |
| `description` | Short text under the title; also the text of the reminder notification |
| `color` | Habit color saved as a number (ARGB); used for the dot on Home and the ring in Results |
| `remindAt` | Reminder time — only hour and minute matter; the reminder repeats every day |
| `isCompleted` | `true` once the habit is completed (cannot be undone); completed habits have no reminder |

**HabbitLog** — one history record

| Field | Meaning |
|-------|---------|
| `id` | Unique id of the record |
| `habbitId` | The habit this record belongs to (`Habbit.id`) |
| `day` | Calendar day of the completion (time cut off); Results counts each day once |
| `completed` | Always `true` for now; History shows only completed records |
| `createdAt` | Exact date and time of the completion; History filters and sorts by it |
| `isManual` | Who created the record: `true` → **User** (completed in the app), `false` → **System** (added with the System log dialog) |

**Good to know**

- **Link between habit and log** is logical only: Hive has no foreign keys, so the services guard it (for example, `createSystemLog` rejects an unknown habit). Deleting a habit does not delete its logs.
- **Type adapters.** Hive stores only basic types, so `Habbit` and `HabbitLog` each have a `TypeAdapter` (in `data/local/`) that writes and reads their fields as bytes. Each adapter has a fixed `typeId` (`Habbit` = 0, `HabbitLog` = 2; 1 is reserved for future settings) that must never change, otherwise saved data becomes unreadable.
- **Live updates.** Screens do not poll the database: they listen to a key (`box.listenable`) through `ValueListenableBuilder`, so after a service writes new data every screen that shows it refreshes by itself.

---

## Technologies

| Package | Purpose |
|---------|---------|
| `flutter` (Dart ^3.13.7) | UI framework — one codebase for Web, iOS and Android. |
| `hive`, `hive_flutter` | Local database inside the app, no server. Stores habits and logs and refreshes the UI when data changes. |
| `uuid` | Unique ids for habits and logs. |
| `flex_color_picker` | Color picker in the habit form. |
| `flutter_local_notifications` | Daily reminders on the device, no server needed (mobile only). |
| `timezone`, `flutter_timezone` | Make reminders fire at the right local time. |
| `cupertino_icons` | iOS-style icons from the Flutter template (not used yet). |
| dev: `flutter_test` | Unit and widget tests. |
| dev: `flutter_lints` | Code-style checks (`flutter analyze`). |
| dev: `path_provider_platform_interface` | Lets Hive run in tests without a device. |

---

## Platforms and Tests

- **Web:** Hive works in the browser, data stays in the user's browser; reminders are disabled (`kIsWeb`). Build: `flutter build web` → static files in `build/web`, no backend needed.
- **iOS / Android:** full functionality, including reminders.
- **Tests** (`flutter test`): one file per service or screen — `log_service_test`, `results_service_test`, `history_screen_test` (tap scenarios); shared Hive setup — `hive_test_support`.
