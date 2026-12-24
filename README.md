# FitFlow

Offline-first Flutter workout planner and interval timer with configurable exercise/rest durations and rounds.

## Features
- Create and save workouts locally in SQLite.
- Add exercises with individual work and rest durations.
- Configure 1–30 rounds per workout.
- Run an interval timer with start, pause, previous and skip controls.
- Review completed workouts and total training time.
- Dark navy visual theme.

## Run on macOS / iOS Simulator

Requirements: Flutter SDK, Xcode, and an installed iOS Simulator runtime.

```bash
flutter doctor
flutter pub get
open -a Simulator
flutter devices
flutter run -d <SIMULATOR_ID>
```

## Run on Android

Enable USB debugging on the Android phone, connect it to the computer, then:

```bash
flutter devices
flutter run -d <ANDROID_DEVICE_ID>
```

To create an installable Android APK:

```bash
flutter build apk --release
```

The APK will be generated at:

`build/app/outputs/flutter-apk/app-release.apk`

## Notes
- Workout definitions and completed workout history are stored on-device in SQLite.
- The app does not require an internet connection or a backend for normal use.
- The timer recalculates remaining time from a wall-clock deadline, so it does not rely on the accuracy of a decrementing counter.
- This is the first mobile milestone. The FastAPI service, Docker packaging, automated CI tests, and Prometheus/Grafana monitoring will be added as the assignment's separate backend/deployment milestone.
