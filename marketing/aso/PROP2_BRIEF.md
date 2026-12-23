# Brief V2: App Store name/subtitle/keywords for Kinwii, checked against the real top 4

You are an App Store Optimization specialist and a native-level writer of each language you're given.

## Why V2
V1 picked targets from Astro difficulty alone. A check of the real US search results showed that many "easy"
phrases bring the wrong searchers (e.g. "reflect" = a bank and a notes app; "growth tracker" = child height;
"check in app" = event check-in), and that difficulty doesn't say whether a top-4 spot is open. V2 judges every
phrase on the actual top 10.

## The goal (the owner's words)
"Maximize our total traffic for the highly related keywords to our Kinwii app; we need to rank top 4 for a good
number of keywords that are related to our app."

## What Kinwii is (only claim this)
Kinwii (App Store id 6762843003, 2 ratings): a calm, private iPhone goal planner + journal. Long-term goals →
weekly priorities → 3 daily focus tasks → 5-minute evening reflection (what I learned, mistakes, what to improve)
→ weekly review. Custom reflection prompts. On-device AI weekly coach and summaries (private, no account; on
iPhones without Apple Intelligence the coach uses templates). Reminders, passcode lock. NOT a habit tracker,
mood tracker, calendar, focus timer, notes app, team/OKR software or fitness coach.

## Inputs
`/private/tmp/claude-501/s/143608016956/scratchpad/aso/pack2/<locale>.json`: store, current_listing (version
2.2.0, in review), rows = tracked phrases with pop (Astro popularity; 5 = floor), diff, rank (Kinwii now; 1000 =
not ranked), relevance (1-5), gloss. Phrases with relevance >= 4 and pop >= 10 also have:
- serp: the current top 10 ("rank. name | subtitle | ratings | genre"),
- weak4: how many of the top 4 have under 100 ratings (open slots a new app can take),
- kinwii_pos: Kinwii's position if in the top 10.
Shared stores: en-CA + fr-CA (Canada), es-ES + ca (Spain). Plan them together; never repeat a word across them.

## Step 1: judge each searched phrase
- intent: "good" if most of the top 10 are apps a Kinwii user would choose between (goal planners, journals,
  diaries, reflection, self-improvement planners); "mixed" if about half are; "wrong" if the searcher clearly
  wants something else (a brand, a bank, fitness training, child growth, event check-in, a game, team software…).
- A phrase is a **top-4 target** when relevance >= 4, intent good (or mixed with weak4 >= 2), and weak4 >= 1
  (or kinwii_pos <= 4). A **top-10 target** is the same with weak4 = 0 but at least two apps under 100 ratings in
  the top 10.
- value = pop × intent (good 1, mixed 0.5, wrong 0) × chance (weak4 >= 2: 1, weak4 = 1: 0.7, top-10 only: 0.3).

## Step 2: propose name, subtitle, keywords
Maximise the summed value of covered targets, top-4 targets first.
- Apps with almost no ratings reach the top 4 because the phrase is in their NAME. Kinwii has 2 ratings, so put
  the highest-value target phrases in the name, then subtitle; the keyword field only helps where the top 4 is
  very weak (weak4 >= 2).
- Name <= 30 characters and starts with "Kinwii: " (or "Kinwii " plus a separator natural for the script).
  Subtitle <= 30. Keywords <= 100, comma-separated, no spaces, single words preferred. Check with python len().
- The App Store combines words across name + subtitle + keywords. Never repeat a word. English plurals match
  singulars; elsewhere add an inflected form only if a target needs it.
- No competitor/brand names, no "Kinwii" in keywords, no "free" or prices, no claims Kinwii can't back, no
  habit/mood/fitness words.
- Name and subtitle must read as natural, calm copy a native speaker would accept, keeping the meaning
  "goal planner + journal / reflection".
- PROTECT: any phrase where rank <= 50 must stay covered.
- If no phrase in the locale has pop >= 10, relevance >= 4 and intent good, return "proposal": null (keep current).

## Output
Write `/private/tmp/claude-501/s/143608016956/scratchpad/aso/prop2/<locale>.json`:
{"locale":..., "proposal":{"name":...,"subtitle":...,"keywords":...} or null, "name_en":..., "subtitle_en":...,
 "judgments":{"<phrase>":{"intent":"good|mixed|wrong","note":"<=12 words on who the top results serve"}},
 "top4_targets":[...], "top10_targets":[...], "wrong_intent":[...], "value_now":<value covered by current
 listing>, "value_proposal":<value covered by proposal>, "dropped":[{"word":...,"why":...}],
 "rationale":"2-4 sentences", "relevance_changes":{"<phrase>":[new,"why"]}}
"Covered" means every word of the phrase (plural-insensitive) appears somewhere in name+subtitle+keywords; for
Chinese, Japanese and Thai, the phrase is covered if it can be split into pieces of 2+ characters found in the fields.
Edit no other files and call no network service or Astro.
Reply with one line per locale: name | subtitle | top-4 targets now → proposal | value now → proposal.
