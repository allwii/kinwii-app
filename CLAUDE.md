# Kinwii Mobile App

## Product Vision

Kinwii is a private, on-device planner and journal for people working on
something hard (building a business, learning a difficult skill, getting fit).
It connects goals → weekly priorities → daily focus tasks → evening reflection
(learnings, mistakes, improvements) → weekly review.
It follows the KISS (keep it simple and stupid) design principle.

Kinwii is NOT:
- A generic task manager
- A cluttered productivity dashboard
- A Notion clone
- A hustle culture app

Kinwii IS:
- Calm
- Focused
- Minimal
- Private (everything stays on the phone)
- Reflection-driven

Core loop:
Plan → Execute → Reflect → Improve

Clarity > Busyness
Direction > Activity
Reflection > Hustle

Product plan: see PROJECTPLAN.md.

---

# Tech Stack

- Flutter (stable) + Dart
- Riverpod for state management
- GoRouter for navigation
- Drift (SQLite) for all data, on the device
- No backend, no accounts. Do not add network calls for user data.

## AI
- On-device only. `lib/services/ai_service.dart` talks to the `kinwii/ai`
  method channel (iOS: Apple Foundation Models in `ios/Runner/AppDelegate.swift`).
- Android: Gemini Nano via ML Kit's Prompt API in
  `android/app/src/main/kotlin/com/allvii/kinwii/KinwiiAi.kt`, only on phones
  with AICore (recent Pixel, Galaxy and others); other phones use the fallback.
  Google's GenAI terms require 18+ users, so Play's target audience is 18+.
- Every AI feature must work without AI (template / keyword fallback), and must
  never send user text off the device.

## Other services
- Reminders: flutter_local_notifications. Ask for permission only when the user turns reminders on.
- Subscriptions: Superwall. Paywalls are code in `superwall/` (Superwall
  framework), shown by placements registered in `lib/services/subscription_service.dart`
  (`ProAccess.unlock`). Pro status = Superwall's status OR StoreKit's
  current entitlement (read via the `kinwii/store` channel). When Superwall
  can't show a paywall, Apple's own subscription sheet is the fallback: a
  skipped paywall never grants Pro. No RevenueCat, no server.
- Analytics: PostHog, anonymous events only, never user-written text.

---

# Project Structure

```
mobile/lib/
  main.dart, app.dart     startup, router, lifecycle
  core/                   theme, utils (dates), shared widgets
  data/                   Drift database, repositories, backup, providers
  services/               ai, notifications, subscription, analytics, lock, review
  features/               today, week, goals, journal, reflect, onboarding, settings, paywall
```

Feature-first. Screens read data through Riverpod stream providers in
`data/providers.dart`, which wrap repository `watch` queries, so the UI
updates automatically when data changes.

After changing `data/database.dart`, run
`dart run build_runner build --delete-conflicting-outputs`, and bump
`schemaVersion` with a migration once the app has shipped.
