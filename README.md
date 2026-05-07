# Iron Log - Gym Workout Tracker

A fully offline gym workout tracking app built with Flutter. No backend, no login, no ads. Just fast workout logging.

## Features

- **Exercise Library**: 120 built-in exercises across 6 muscle groups with search and filtering
- **Workout Session**: Fast set logging with weight, reps, and completion tracking
- **Rest Timer**: Auto-start after completing a set, with pause/resume/adjust controls
- **Personal Records**: Automatic PR detection for weight, reps, and volume
- **Weight Progression**: Smart suggestions to increase weight when you hit all target reps
- **Workout History**: Browse and review all past workouts
- **Progress Charts**: Track max weight over time for any exercise (fl_chart)
- **Volume Tracking**: Per-exercise and per-workout volume calculation
- **Dark Mode**: Modern dark theme with Material 3

## Tech Stack

| Technology | Purpose |
|---|---|
| Flutter 3.41+ | UI framework |
| Dart 3.11+ | Language |
| Hive | Local database (offline storage) |
| Provider | State management |
| fl_chart | Progress graphs |
| intl | Date formatting |

## Project Structure

```
lib/
├── main.dart                 # App entry point, theme, navigation
├── data/
│   └── exercise_dataset.dart # 120 built-in exercises
├── models/
│   ├── exercise.dart         # Exercise model + Hive adapter
│   ├── workout.dart          # Workout model + Hive adapter
│   ├── workout_exercise.dart # Workout exercise model
│   └── workout_set.dart      # Set model (weight, reps, PR)
├── providers/
│   └── workout_provider.dart # Active workout state + rest timer
├── screens/
│   ├── home_screen.dart
│   ├── exercise_library_screen.dart
│   ├── exercise_detail_screen.dart
│   ├── workout_session_screen.dart
│   ├── history_screen.dart
│   ├── workout_detail_screen.dart
│   ├── progress_screen.dart
│   └── settings_screen.dart
├── services/
│   ├── hive_service.dart         # Hive initialization
│   ├── exercise_service.dart     # Exercise CRUD + search
│   ├── workout_service.dart      # Workout CRUD
│   ├── pr_service.dart           # Personal record detection
│   └── progression_service.dart  # Weight progression suggestions
└── widgets/
    ├── exercise_tile.dart
    ├── set_row.dart
    ├── workout_card.dart
    └── timer_widget.dart
```

## Running Locally

### Prerequisites

- Flutter SDK (3.41+): https://docs.flutter.dev/get-started/install
- Chrome browser (for web preview)

### Steps

```bash
# 1. Get dependencies
flutter pub get

# 2. Run on Chrome (web preview)
flutter run -d chrome

# 3. Or run on a connected Android device
flutter run
```

## Building APK

### Prerequisites

- Android SDK installed
- Set `ANDROID_HOME` environment variable
- Accept Android licenses: `flutter doctor --android-licenses`

### Build Commands

```bash
# Release APK
flutter build apk

# The APK will be at:
# build/app/outputs/flutter-apk/app-release.apk
```

### Install on Android Device

```bash
# Via ADB (device connected via USB with debugging enabled)
adb install build/app/outputs/flutter-apk/app-release.apk

# Or transfer the APK file to your phone and install manually
```

## Data Storage

All data is stored locally using Hive:
- **exercises**: Built-in exercise database (seeded on first launch)
- **workouts**: All completed workout sessions
- **settings**: User preferences (rest timer duration, etc.)

No data leaves the device. No network requests are made.
