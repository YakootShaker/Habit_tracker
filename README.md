![Smart Habit Tracker](docs/cover.png)

# Smart Habit Tracker

Build better habits, one day at a time — a clean, offline-first Flutter app backed by SQLite, SharedPreferences, and a daily quote API.

## Features

- **Daily Checklist** — Toggle habits done or not done with a live daily progress bar that resets automatically each new day.
- **Habit Management** — Add, edit, and swipe-to-delete habits with form validation, reminder times, frequency (`Daily`, `Weekdays`, `Weekends`), and color tags.
- **Quote of the Day** — Fetches a daily motivational quote from [ZenQuotes](https://zenquotes.io/) with offline daily caching.
- **Personalization** — Display name, dark mode, daily reminder & quote toggles, and manual progress reset persisted with `SharedPreferences`.

## Tech Stack

| Layer | Package / Tool |
| --- | --- |
| UI | Flutter (Material 3) |
| State Management | `provider` |
| Local Database | SQLite (`sqflite`) |
| Preferences & Cache | `shared_preferences` |
| REST API | `http` (ZenQuotes) |

## Structure

```text
lib/
├── db/          # SQLite helper (habits.db)
├── models/      # Habit & Quote models
├── providers/   # HabitProvider, QuoteProvider, SettingsProvider
├── screens/     # Home, Habit Form, Settings
├── services/    # ZenQuotes REST client
└── widgets/     # Habit tile, progress & quote cards, dialogs
```

## Getting Started

```bash
git clone https://github.com/YakootShaker/Habit_tracker.git
cd Habit_tracker
flutter pub get
flutter run
```
