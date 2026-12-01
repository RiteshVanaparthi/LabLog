# LabLog

<img src="assets/brand/lablog-mark.png" width="88" alt="LabLog logo">

LabLog is an offline-first engineering notebook for students and researchers. It stores structured experiments and dated observations locally on Android so notes remain available without a network connection.

## Features

- Dashboard totals, recent records, and quick experiment creation
- Search by experiment title or subject; filter by status and sort by date or title
- Structured experiment records with draft, ongoing, and completed statuses
- Dated observation timeline with optional numeric measurements
- Multiple named measurements per observation and experiment tags
- Starter experiment templates and a persisted light/dark theme preference
- Setup photos attached to observations
- CSV export with experiment and observation headers, saved in app documents and shared through Android's share sheet
- Local SQLite persistence, cascading experiment deletion, and confirmed clear-all action

## Screenshots

The images below are generated mobile UI previews based on the implemented Flutter screens, not screenshots captured from a running Android device. Their example experiment records are illustrative; LabLog does not pre-populate records. A connected Android device or emulator is needed to capture genuine app screenshots.

| Dashboard | Experiment list | Experiment details |
| --- | --- | --- |
| ![LabLog dashboard mobile preview](screenshots/dashboard.png) | ![LabLog experiment list mobile preview](screenshots/experiments.png) | ![LabLog experiment details mobile preview](screenshots/experiment-detail.png) |

## Stack and architecture

Flutter and Dart with Material 3, Provider/ChangeNotifier, sqflite, path_provider, intl, csv, and share_plus. Code follows a feature-oriented MVVM and Repository layout:

- `lib/features/*/models`: database-independent record models
- `lib/features/*/data`: repositories and persistence queries
- `lib/features/*/viewmodels`: dashboard and app state
- `lib/features/*/screens`: user interface and forms
- `lib/core/database`: SQLite opening, schema, indexes, and foreign-key setup

## Database

The local `lablog.db` database contains `experiments` and `observations`. Experiment update time and observation foreign key are indexed. SQLite foreign-key enforcement is enabled at connection configuration. Deleting an experiment cascades to its observations.

## Setup and run

Install Flutter 3.47 or newer with Android tooling, connect an Android device or start an emulator, then run:

```sh
flutter pub get
flutter run
```

The Android Gradle project is included. Flutter creates `android/local.properties` for the local SDK during a normal Flutter build.


## Tests and checks

```sh
dart format lib test
flutter analyze
flutter test
```

The tests cover model serialization, repository create/update/query/export/cascade-delete behavior against in-memory SQLite, and required-field validation in the new-experiment workflow.

## Limitations

Export uses a flat joined CSV (one row per observation; experiments without observations have a blank observation section). Observations can be edited or deleted, including their dates, notes, measurements, and attached photos. Deleting an observation, its experiment, or all notebook data also removes its locally stored photo files. Sample records are not created automatically.
