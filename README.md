# Kinwii

A private, on-device planner and journal for people working on something hard:
building a business, learning a difficult skill, getting fit.

**Goal → weekly priorities → daily focus → evening reflection → weekly review.**

There's no server and no account. Everything lives on the phone.

---

## Tech stack

| Layer | Technology |
|-------|-----------|
| App | Flutter 3.41 · Dart 3.11 · Riverpod · GoRouter |
| Storage | Drift (SQLite) on the device |
| AI | On-device only: Apple Foundation Models (iOS 26+, Apple Intelligence devices), with a template fallback everywhere else |
| Reminders | flutter_local_notifications |
| Subscriptions | RevenueCat (entitlements checked on the device) |
| Analytics | PostHog (anonymous; never user text; opt-out in Settings) |
| Lock | local_auth (Face ID / fingerprint / passcode) |

## Project structure

```
mobile/
├── lib/
│   ├── main.dart, app.dart        # startup, router, lifecycle
│   ├── core/                      # theme, date helpers, shared widgets
│   ├── data/
│   │   ├── database.dart          # Drift schema (+ database.g.dart, generated)
│   │   ├── repositories/          # goals, weeks, tasks, journal, settings
│   │   ├── backup_service.dart    # JSON export / import
│   │   ├── demo_seed.dart         # debug-only demo data
│   │   └── providers.dart         # Riverpod providers
│   ├── services/                  # AI, notifications, subscription, analytics, lock, review
│   └── features/                  # today, week, goals, journal, reflect, onboarding, settings, paywall
├── ios/Runner/AppDelegate.swift   # on-device AI bridge (`kinwii/ai` channel)
└── test/                          # repository, backup and AI-fallback tests
```

## Run

```bash
cd mobile
flutter pub get
flutter run
```

Optional `--dart-define`s:

| Define | Purpose |
|---|---|
| `REVENUECAT_IOS_KEY`, `REVENUECAT_ANDROID_KEY` | Enable purchases |
| `POSTHOG_KEY` (+ `POSTHOG_HOST`) | Enable analytics |
| `KINWII_PRO=true` | Treat the user as Pro (testing) |
| `KINWII_DEMO=true` | Debug builds only: fill an empty database with a demo week and skip onboarding |

Open a specific screen on launch with `--route`, e.g. `flutter run --route /week/review`.

## Develop

```bash
cd mobile
dart run build_runner build --delete-conflicting-outputs   # after changing database.dart
flutter analyze
flutter test
```

Requirements: Xcode 26+ (Foundation Models SDK), iOS deployment target 16.0.
PostHog's iOS plugin uses Swift Package Manager, enabled for this project in `pubspec.yaml`.

## Design

| Token | Value |
|-------|-------|
| Background | #F8F9F6 |
| Accent | #78C850 (kiwi green) |
| Font | Inter |
| Card radius | 16px |

See [PROJECTPLAN.md](PROJECTPLAN.md) for the product plan.
