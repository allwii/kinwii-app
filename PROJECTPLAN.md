# Kinwii — Project Plan (v2: on-device, journal-first)

## What Kinwii is

A private, on-device planner and journal for people working on something hard:
building a business, learning a difficult skill, getting fit.

It replaces the "write paragraphs in a journal app" habit with the same freedom
to write, plus the structure a journal can't give you:

- **Weekly planning**: a few priorities per goal, and an intention for the week.
- **Daily planning**: today's focus tasks, chosen from this week's priorities.
- **Task tracking**: done / carried / dropped, linked to priorities and goals.
- **Daily reflection**: learnings, mistakes and improvements, written freely
  and kept as items you can find later.
- **Weekly review**: the week's entries in one place, recurring mistakes
  surfaced, next week planned from them.

Core loop:

```
Goal ─▶ Week (priorities + intention) ─▶ Day (plan ▸ do ▸ reflect) ─▶ Weekly review ─┐
  ▲                                                                                   │
  └──────────────── improvements become tomorrow's / next week's tasks ◀──────────────┘
```

Why this beats a plain journal:

| In a journal app | In Kinwii |
|---|---|
| A plan is a paragraph; nothing tracks it | Plan items are tasks you can check off and carry over |
| "What did I learn this month?" means scrolling | Learnings / mistakes / improvements are items, filterable by type and goal |
| The same mistake repeats unnoticed | Weekly review groups mistakes and points out repeats |
| An improvement idea stays an idea | One tap turns an improvement into tomorrow's task |
| Journal and goals are separate | Every entry can belong to a goal; each goal page shows what you've learned on it |

Principles: calm, minimal, writing-friendly, private. Everything stays on the
phone. Nothing is gamified beyond a quiet "days reflected this week" row of dots.

---

## Architecture (no backend)

```
Flutter app
 ├─ Drift (SQLite) ............ all user data, on the device
 ├─ AiService ................. on-device AI (Apple Foundation Models / Gemini Nano)
 │                              → falls back to templates when unavailable
 ├─ flutter_local_notifications  morning / evening / Sunday reminders
 ├─ local_auth ................ optional Face ID / biometric lock
 ├─ Superwall SDK ............. paywalls (code in superwall/), placements, purchases
 ├─ StoreKit (kinwii/store) ... plan, trial and renewal for Settings; Apple's sheet as fallback
 └─ PostHog ................... anonymous product analytics (opt-out in settings)
```

- No accounts, no login, no server. `backend/` gets deleted.
- Data layer: one repository per feature, exposed via Riverpod providers.
- Backup: the database lives in a folder the OS backs up (iOS Application Support
  → iCloud device backup; Android Auto Backup). Plus manual JSON **Export / Import**
  through the share sheet. Settings says plainly: "Your data lives only on this phone."
- Feedback: `mailto:`.
- Packages to remove: `dio`, `google_sign_in`, `flutter_secure_storage`,
  `flutter_dotenv` (if only used for API config), Hive (if nothing else uses it).
- Packages to add: `drift` + `sqlite3_flutter_libs`, `local_auth`, `posthog_flutter`,
  an on-device AI wrapper (evaluate `flutter_native_ai`; otherwise our own
  thin platform channel: one Swift file using guided generation, one Kotlin file).

### On-device AI

AI is an enhancement. Every screen works fully without it.

`AiService` interface → `OnDeviceAiService` (used only when the platform reports the
model ready) or `TemplateAiService` (rules and per-category templates).

Supported devices: Apple-Intelligence iPhones with Apple Intelligence on (iPhone 15 Pro+).
Android (Gemini Nano via ML Kit Prompt API) is not implemented yet. The `kinwii/ai`
channel is missing there, so Android uses templates.
Model context is small (~4K tokens), so prompts take compact inputs and return short
JSON.

| AI job | Input | Output | Without AI |
|---|---|---|---|
| Sort a free-write | Tonight's paragraph(s) | Suggested learning / mistake / improvement items to confirm | User writes in the three sections directly |
| Improvement → task | One improvement | Short actionable task title | User edits the improvement text into a task |
| Weekly summary | The week's entries (titles only, chunked) + task stats | 2–3 sentence summary + "repeated this week" mistakes | Entries grouped by type; stats only |
| Draft priorities | Goal + why + weekly hours | 1–3 priority suggestions | Category templates |

---

## Screens

Bottom tabs: **Today · Week · Goals · Journal**. Settings sits behind a gear on Today.

### Today: one page per day, three parts

The page changes emphasis by time of day: Plan in the morning, Do during the
day, Reflect in the evening. All three are always reachable.

```
┌─────────────────────────────────┐
│ Thu, Nov 28            ●●●○○○○ ⚙ │  ← dots = days reflected this week
│ This week: Ship landing page ·   │  ← priorities as chips
│            10 sales calls        │
├─────────────────────────────────┤
│ PLAN                             │
│ Intention  "Finish the pricing   │  ← optional one-liner or paragraph
│            section before noon"  │
│ Focus (max 3)                    │
│ ☐ Write pricing copy   [Landing] │
│ ☐ 2 sales calls        [Sales]   │
│ Other                            │
│ ☐ Reply to accountant            │
│ + Add task                       │
│ ↻ 1 carried from yesterday       │
├─────────────────────────────────┤
│ CAPTURE  + Learning  + Mistake   │  ← jot during the day, one tap
├─────────────────────────────────┤
│ REFLECT (evening)                │
│ [Start reflection →]             │
└─────────────────────────────────┘
```

**Daily planning** (≈2 min, morning reminder opens here)
- Yesterday's unfinished tasks are offered first: Today / Later / Drop.
- Up to 3 **Focus** tasks, each tagged to a weekly priority; any number of **Other** tasks.
- Optional intention (one line or a paragraph).

**Task tracking**
- Tap to complete; swipe for Carry to tomorrow / Move to a day / Drop.
- Task detail: notes, priority, date. Nothing else (no energy types, no time blocks).
- Carried tasks keep a link to where they came from, so carrying the same task
  again and again is visible ("carried 3×").

**Daily reflection** (≈5 min, evening reminder opens here; a full-screen writing flow)
1. **Close the day**: each open task gets done / carry / drop, with an optional one-line reason.
2. **Write**. Two modes, set in onboarding and switchable any time:
   - *Prompts* (default): three writing areas, each with room for paragraphs:
     **What did I learn?** · **What went wrong / what mistake did I make?** · **What will I do differently?**
   - *Free write*: one blank page, like the Journal app. On AI phones,
     "Sort my entry" suggests items for the three types, and the user confirms them.
     Without AI, the user can highlight text and tag it.
   - Each section can hold several items; each item can be tagged to a goal.
   - Big, comfortable text area, autosave, works with keyboard dictation. No save button.
3. **Set up tomorrow**: each improvement can become a task for tomorrow with one tap.
   Carried tasks are already there. Tomorrow's page opens pre-filled.

Daytime **Capture** adds a learning or mistake the moment it happens. These
items show up in the evening reflection, already filled in.

### Week: priorities, the week at a glance, and the Sunday review

```
┌─────────────────────────────────┐
│ ‹  Nov 24 – 30  ›                │
│ Intention: "Get the first 3      │
│            paying customers"     │
│ Priorities                       │
│ ◐ Ship landing page   2/4 tasks  │
│ ○ 10 sales calls      3/10       │
│ M T W T F S S                    │
│ ● ● ● ◐ ○ ○ ○  (focus done/day)  │
│ [Selected day's tasks]           │
│ [Weekly review & plan → ]        │  ← highlighted from Sunday
└─────────────────────────────────┘
```

**Weekly review & plan** (≈15 min, Sunday reminder; one guided flow)
1. **Look back**: focus tasks done vs planned, by priority; tasks carried most often.
2. **Your week in entries**: every learning, mistake and improvement from the 7 days,
   grouped by type. Repeated mistakes are flagged (AI summary on supported phones).
3. **Write**: a short weekly reflection paragraph (what moved the needle? what to stop?).
4. **Plan next week**: weekly intention; 1–3 priorities per goal, each with
   "done looks like…"; optionally spread focus tasks across days. Unused improvements
   are offered as tasks.

The week can also be planned any time without the review (first week, missed Sunday).

### Goals

- Unlimited active goals on Pro (free: 1). Each goal has a title, a why, "success looks like",
  and a target date (default 12 weeks out). Status: active / completed / archived.
- Goal page:
  - progress (weeks with priorities done, focus completion trend)
  - timeline of weekly priorities
  - **Lessons on this goal**: all learnings, mistakes and improvements tagged to it

### Journal: what Apple Journal can't do

- A timeline of daily pages (intention, tasks done, reflection text) and weekly reviews.
- Search across all writing.
- Filters: Learnings / Mistakes / Improvements / Weekly reviews; by goal; by date range.
- Every learning in one list is the "playbook" you build while working on the goal.

### Settings

Reminder times (morning plan 8:00, evening reflect 21:00, Sunday review 18:00),
reflection mode (prompts / free write), custom reflection prompts (Pro),
Face ID lock, Export / Import, analytics opt-out, subscription, feedback, privacy.

---

## Data model (Drift)

Single-user database, so there are no user tables or `user_id` columns.

| Table | Columns |
|---|---|
| `goals` | id, title, why, success_criteria, target_date, status (active/completed/archived), sort, created_at |
| `weeks` | id, week_start (unique), intention, review_text, ai_summary, reviewed_at |
| `priorities` | id, week_id → weeks, goal_id → goals (nullable), title, done_definition, status (open/done/dropped), sort |
| `tasks` | id, date (nullable = someday), title, notes, priority_id → priorities (nullable), is_focus, status (open/done/dropped), drop_reason, carried_from_id → tasks (nullable), completed_at, sort, created_at |
| `days` | date (PK), intention, free_write, reflected_at |
| `entries` | id, date, kind (learning/mistake/improvement/note), text, goal_id → goals (nullable), source (typed/captured/ai_sorted), task_id → tasks (nullable; set when turned into a task), created_at |
| `settings` | key (PK), value (JSON) |

Search: case-insensitive matching over entry text, day intentions and free
writes, and weekly review text. A personal journal is small enough that no FTS
index is needed; add FTS5 if it ever gets slow.

---

## Onboarding

Target: under 2 minutes. The flow follows **pain → climax → benefits**: name the
problem, deliver a personal result, then show how Kinwii fixes what they named.
Progress bar from the first question to the first week. No sign-up, and no
permission prompt before the reminder step.

| # | Screen | Purpose |
|---|---|---|
| 0 | **Welcome**: "Working on something hard?" + Get started. Small "Restore from a backup" link. | Hook |
| 1 | **What's been getting in the way?** (multi-select): busy but not getting anywhere · goals fade · plans fall apart midweek · repeating mistakes · journal is a wall of text · no idea where to start | Pain: the user names it |
| 2 | **Mirror**: "You're not lazy. You're missing a loop." + Plan → Do → Reflect → Improve → **Build my plan** | Reframe the pain; introduce the loop |
| 3 | **What are you working toward?** Build a business · Master a skill · Get fit · Grow my career · Money · Something else | Light personalization |
| 4 | **Name your goal**: suggestions for the chosen category; target date defaults to 12 weeks | Smart defaults |
| 5 | **Why it matters** (optional) | Motivation |
| 6 | **How do you like to reflect?** Answer prompts (default) / Write freely | Sets reflection mode |
| 7 | **Your first week**: 1–3 priorities (AI or template), editable, plus today's first focus task → **Commit to this week** | Personalized result, creates real data |
| 8 | **Climax: "Your plan is ready"**: goal → this week → today's focus → tonight's reflection, revealed one by one | The aha moment |
| 9 | **Benefits: "What changes for you"**: each struggle from step 1, crossed out, with what Kinwii does about it | Benefits tied to their own pain |
| 10 | **Reminders**: plan and reflect times, 8:00 / 21:00 defaults → OS permission only after tapping the button | Permission asked in context |
| 11 | **Paywall** (`onboarding_complete`); closable | After the aha and benefits |

The user lands on Today with their first focus task. Tonight's first reflection,
ending in a pre-filled tomorrow, is the second aha.

---

## Monetization

- **Free**: 1 active goal and 10 days of planning. A day counts once it has a
  task dated on it or a finished reflection, so days off cost nothing. Everything
  else (journal, search, weekly review, Face ID lock, export) is free.
- **Pro** ($6.99/month, $49.99/year; no free trial): unlimited goals, unlimited
  planning days, weekly insights (most-carried tasks), custom reflection prompts,
  and the AI weekly summary on supported phones.
- The paywall appears after onboarding, when adding a 2nd goal, on an 11th
  planning day, and from Pro-only features. It's always closable. Today shows a
  quiet note when 3 or fewer free days are left.
- Paywalls run on Superwall, like ScanMojo: the Kinwii Pro paywall is code in
  `superwall/paywalls/kinwii-pro` (its headline follows the placement), and the
  **Kinwii Pro** campaign (121748) shows it on `onboarding_complete`,
  `goal_limit`, `planning_limit`, `settings_upgrade`, `custom_prompts`,
  `weekly_insights` and `today_note`. Apple's server notifications go to
  Superwall. Pro status is Superwall's status or StoreKit's entitlement, read
  on the device; nothing is stored on a server.

## Analytics (PostHog, anonymous, never includes user text)

Events:
- `onboarding_step_viewed` / `onboarding_step_completed` {step}
- `onboarding_skipped` {step}
- `onboarding_struggles` {struggles, count}
- `aha_committed`
- `notif_permission_result`
- `paywall_shown` / `trial_started`
- `day_planned`, `task_completed`, `task_carried`
- `reflection_completed` {mode, entry_counts}
- `improvement_to_task`
- `weekly_review_completed`
- `ai_used` {job}
- `ai_unavailable`

Key metrics:
- completion rate at each onboarding step
- the share of new users who reach `aha_committed`
- the share of users who finish a first reflection within 24 hours
- D1 / D7 / D30 retention
- reflections per active user per week
- trial conversion

Feature flags for onboarding copy and flow-length tests.

---

## Build order

Status (branch `on-device-journal`): steps 1–10 and the code part of step 11 are
built. Still to do: Android on-device AI; privacy policy and App Store privacy labels;
a PostHog key; Superwall for Android (no Android app or key yet).

1. **Foundation**: branch; Drift schema + FTS; repositories; settings store; remove auth,
   `ApiService`, the cache service, and the Coach / Mission / Analytics screens. Switch to 4 tabs.
2. **Goals & Week**: goals CRUD; week intention and priorities; day strip.
3. **Today**: plan section, task tracking (carry / move / drop with lineage), Capture.
4. **Daily reflection**: close-the-day, both writing modes, improvement → task, tomorrow pre-fill.
5. **Weekly review & plan** flow.
6. **Journal** tab: timeline, search, filters; lessons on the goal page.
7. **Onboarding** (new flow) + reminders moved out of `main.dart` into onboarding.
8. **On-device AI**: `AiService` + templates fallback; the four AI jobs.
9. **Monetization & analytics**: Superwall paywall and placements, StoreKit entitlement reads, PostHog events.
10. **Privacy & backup**: Face ID lock, export/import, backup-included DB location.
11. **Cleanup**: delete `backend/`; rewrite CLAUDE.md; update privacy policy and App Store
    privacy labels ("data not collected"; analytics declared as anonymous usage data).

---

## Design system (unchanged)

| Token | Value |
|-------|-------|
| Background | #F8F9F6 (soft off-white) |
| Primary Accent | #78C850 (kiwi green) |
| Font | Inter (UI); writing areas use a larger size and generous line height |
| Card Radius | 16px |
| Shadows | Soft (0.04 opacity, 8px blur) |

---

## How to run

```bash
cd mobile
export PATH="$PATH:/Users/bytedance/development/flutter/bin"
flutter pub get
flutter run
```
