# SleepSanctuary

A peaceful, modern **Mental Wellbeing and Sleep Improvement** mobile application built with **Flutter & Dart**, designed for Android devices in Android Studio and VS Code.

SleepSanctuary features a dark blue, purple, and lavender nighttime theme with custom animated moon-and-stars vector illustrations, offline synthesized sleep sounds, a SQLite sleep diary, real data-driven analysis charts, personalised sleep hygiene tips, and local bedtime screen-time reminder notifications.

---

## Key Features

- **Login & Registration**
  - Calming night-themed onboarding screen with `"Welcome to Your Sleep Sanctuary"`.
  - Full Name, Email, Password, and Confirm Password with strict form validation.
  - Local on-device accounts stored in SQLite using per-user salted multi-round SHA-256 password hashes (no plaintext passwords or hardcoded credentials).
- **Home Dashboard**
  - Time-aware greeting, current date, bedtime goal, wake-up time, target duration, and sleep quality summary derived from actual diary records.
  - Quick wind-down checklist progress banner and navigation cards to Bedtime Routine, Sleep Sounds, Sleep Diary, Sleep Analysis, Healthy Sleep Tips, and Screen Time Reminder.
- **Bedtime Routine**
  - Pick your preferred bedtime and wake-up time.
  - Automatically computes a backwards-scheduled wind-down plan containing **Avoid Screens**, **Dim Lights**, **Quiet Reading**, **Mindful Meditation**, and **4-7-8 Breathing** (with an interactive animated breathing guide!).
  - Add custom wind-down steps, enable/disable steps, set per-activity reminder notifications, and check off items nightly with local SQLite + `SharedPreferences` persistence.
- **Sleep Sounds (100% Offline)**
  - Includes 5 seamlessly looping, royalty-free ambient soundscapes bundled in `assets/audio/`:
    1. **Gentle Rain** (`rain.wav`)
    2. **Ocean Waves** (`ocean_waves.wav`)
    3. **Forest Ambience** (`forest_ambience.wav`)
    4. **Warm White Noise** (`white_noise.wav`)
    5. **Soft Instrumental** (`soft_instrumental.wav`)
  - Play, Pause, Resume, Stop, volume control slider, and sleep timer (Off, 15m, 30m, 45m, 60m, 90m) with live countdown.
- **Sleep Diary (SQLite)**
  - Record date, bedtime, wake-up time, auto-calculated overnight sleep duration, sleep quality rating (1–5 stars), morning mood, night awakenings, and optional notes.
  - View, edit, and delete previous diary entries with confirmation dialogs.
- **Sleep Analysis Dashboard**
  - Toggle between **Weekly (7 days)** and **Monthly (30 days)** windows.
  - Uses actual SQLite diary records only (never fabricates or estimates missing sleep data).
  - Computes average duration, average quality, and circular-mean bedtime/wake-up consistency scores across midnight wrap-around.
  - Interactive `fl_chart` bar chart (duration vs. goal line) and line chart (quality trend), plus plain-English insights.
- **Healthy Sleep Tips**
  - Categorised into **Daily Habits**, **Night Routine**, **Relaxation**, and **Sleep Environment**.
  - Dynamically prioritises personalised recommendations from your actual sleep diary metrics, mood logs, awakenings, routine completion, and screen-time reminder status.
  - Supports bookmarking favourite tips locally.
- **Screen Time Reminder**
  - Schedule gentle local notifications before bedtime (15–90 min lead time or custom time) with rotating encouraging messages and daily repeat option.
  - Includes permission status/request button and a **Send Test Notification** preview.
  - Clearly notes that SleepSanctuary **provides reminders and does not automatically block other apps** unless supported by device permissions / OS Digital Wellbeing settings.

---

## Project Structure

```text
sleep_sanctuary/
├── assets/
│   └── audio/                 # 5 bundled royalty-free looping .wav soundscapes
├── android/                   # Android Gradle config (desugaring + notification permissions)
├── lib/
│   ├── main.dart              # Entry point, system UI overlay & notification init
│   ├── app.dart               # MultiProvider, auth gate & bottom navigation shell
│   ├── theme/
│   │   └── app_theme.dart     # Nighttime dark-blue, purple & lavender theme
│   ├── models/                # UserModel, SleepEntry, RoutineItem, SleepSound, SleepTip, ScreenTimeSettings
│   ├── services/              # SQLite DB, auth hashing, preferences, audio, notifications, analysis & tips engines
│   ├── providers/             # ChangeNotifier state management
│   ├── widgets/               # Moon & stars painter, starfield background, cards, breathing dialog, empty states
│   └── screens/
│       ├── auth/              # Login & registration
│       ├── home/              # Dashboard
│       ├── routine/           # Bedtime routine & checklist
│       ├── sounds/            # Sleep sounds player
│       ├── diary/             # Sleep diary list & entry form
│       ├── analysis/          # Weekly/monthly charts & insights
│       ├── tips/              # Categorised & personalised tips
│       ├── screen_time/       # Reminder notification settings
│       └── settings/          # Profile, privacy info & sign out
├── test/                      # Unit & widget tests
├── pubspec.yaml
└── README.md
```

---

## Getting Started (Android Studio / VS Code)

### Prerequisites
- Flutter SDK (tested with Flutter `3.50.4` / Dart `3.14.4`)
- Android Studio with Android SDK & Emulator (or a physical Android device with USB debugging)

### Setup & Run
1. Open the `sleep_sanctuary/` folder in **Android Studio** or **VS Code**.
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run static analysis & tests:
   ```bash
   flutter analyze
   flutter test
   ```
4. Launch on an Android emulator or device:
   ```bash
   flutter run
   ```

---

## Privacy & Security

- **Zero API keys, passwords, or secret credentials** are included in this repository.
- All user data stays locally on-device inside SQLite (`sleep_sanctuary.db`) and `SharedPreferences`.
- Passwords for the local offline account screen are never stored in plaintext (salted SHA-256 stretching via `package:crypto`).
- All sleep audio files in `assets/audio/` are original procedurally generated royalty-free `.wav` assets safe to commit to GitHub.
