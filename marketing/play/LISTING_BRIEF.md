# Brief: Kinwii's Google Play listing, one language at a time

Kinwii (a goal planner and journal app) is launching on Android. Its App Store listing is already written and
translated into every language. Your job: turn each assigned language's App Store text into the Google Play
listing, changing only what is untrue or Apple-specific on Android.

## Inputs
- App Store text per locale: `/Users/ktian/repo/kinwii-app/marketing/appstore/locales/<locale>.json`
  (fields `name`, `promotionalText`, `description`, ...). Read only; do not edit any repo file.
- English reference, already done: `/private/tmp/claude-501/s/143608016956/scratchpad/play/listing/en-US.json`
- The exact English changes made: `/private/tmp/claude-501/s/143608016956/scratchpad/play/en_swaps.json`
  (pairs of [App Store English, Play English]).

## What to produce
For each assigned locale write `/private/tmp/claude-501/s/143608016956/scratchpad/play/listing/<play_language>.json`:

```json
{"play_language": "...", "source_locale": "...", "title": "...", "short": "...", "full": "...", "release_notes": "..."}
```

- `title`: the locale's App Store `name`, unchanged (≤30 characters).
- `full`: the locale's App Store `description`, with the same six changes as in en_swaps.json made in that
  language, and nothing else changed (keep every other character, line break and the URLs as they are):
  1. "on your iPhone" (everything stays / goals, plans and journal stay) → "on your phone" (the language's
     usual word for a phone; never iPhone, never Android device unless natural).
  2. "Optional Face ID lock" → optional fingerprint, face or screen lock.
  3. The on-device AI bullet ("On-device AI on supported iPhones: nothing is sent anywhere") → "Nothing you
     write is sent anywhere". Android has no on-device AI, so no AI claim may remain in that bullet.
  4. In the Kinwii Pro paragraph, drop the "AI week summaries on supported iPhones" item from the list.
  5. The payment paragraph (Apple Account, App Store settings, 24 hours) → the meaning of: "Pro is a monthly or
     yearly auto-renewing subscription, billed through Google Play. It renews automatically unless you cancel
     before the end of the current period. Manage or cancel any time in Google Play under Payments &
     subscriptions." Use Google Play's own local wording for "Payments & subscriptions" if you know it.
  6. Any other mention of iPhone, iOS, Apple, App Store, iCloud, Face ID, Touch ID or Apple Intelligence:
     reword for Android truthfully. Some translations say these without the brand words (e.g. "telefonu",
     "biometrie"); read the whole text, not just keyword hits.
  Must be ≤4000 characters.
- `short`: Play's short description, ≤80 characters (count characters, not bytes), natural in the language:
  the meaning of "Plan your week, focus each day, reflect 5 minutes each evening. No account." You may
  shorten (e.g. drop "5 minutes") to fit. No emoji, no "best/#1/free", no ALL CAPS.
- `release_notes`: ≤500 characters, the meaning of en-US.json's release_notes.

Write natural, native text in the locale's existing tone (same formality, e.g. du/Sie, tu/vous, as its
App Store text uses). Keep "Kinwii" and "Kinwii Pro" untranslated.

## Check before finishing
Run a quick Python check for each file you wrote: valid JSON, title ≤30, short ≤80, full ≤4000,
release_notes ≤500, and no iPhone|iOS|Apple|App Store|iCloud|Face ID|Touch ID in short/full/release_notes.
Report the files written and anything you were unsure of, in a few lines.

## Locale → play_language mapping
ar-SA→ar, bn-BD→bn-BD, ca→ca, cs→cs-CZ, da→da-DK, de-DE→de-DE, el→el-GR, en-AU→en-AU, en-CA→en-CA,
en-GB→en-GB, es-ES→es-ES, es-MX→es-419, fi→fi-FI, fr-CA→fr-CA, fr-FR→fr-FR, gu-IN→gu, he→iw-IL, hi→hi-IN,
hr→hr, hu→hu-HU, id→id, it→it-IT, ja→ja-JP, kn-IN→kn-IN, ko→ko-KR, ml-IN→ml-IN, mr-IN→mr-IN, ms→ms,
nl-NL→nl-NL, no→no-NO, or-IN→or, pa-IN→pa, pl→pl-PL, pt-BR→pt-BR, pt-PT→pt-PT, ro→ro, ru→ru-RU, sk→sk,
sl-SI→sl, sv→sv-SE, ta-IN→ta-IN, te-IN→te-IN, th→th, tr→tr-TR, uk→uk, ur-PK→ur, vi→vi, zh-Hans→zh-CN,
zh-Hant→zh-TW
