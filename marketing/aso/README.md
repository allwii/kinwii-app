# ASO for Kinwii

Keyword research for the App Store, started 21 Dec 2026. The working copy is the Google Sheet "Kinwii ASO V1" in Drive;
`Kinwii_ASO_V1.xlsx` here is the same workbook. Nothing here changes App Store Connect.

| File | What |
|---|---|
| `keywords/en-US-brainstorm.txt` | 739 English phrases brainstormed for the US store (plus 90 tracked before). |
| `keywords/<locale>.csv` | Native phrases per store language: keyword, English gloss, relevance 1-5. |
| `proposals/2026-12-21/<locale>.json` | Proposed name, subtitle and keywords per language, with targets and reasons. |
| `astro_lib.py` | Small client for Astro, the local keyword tool (http://127.0.0.1:8089/mcp, Kinwii app id 6762843003). Astro must be running. |
| `analyze.py` | Coverage check, score (popularity × (100 − difficulty)/100 × relevance/5), top-3/top-10 rules, keyword-field optimizer. |
| `rel_us.py` | Relevance ratings for the US phrases with volume. |
| `stores.py` | Store language → App Store country code. |

Rules: name and subtitle ≤ 30 characters, keywords ≤ 100; a word counts once across the three fields; no competitor
names; title weighs most, then subtitle, then keywords. Top-3 goal: relevance 4+, popularity 20+, difficulty ≤ 25.

## V2 (21 Dec 2026): checked against the real top 10

V1 chose targets from Astro difficulty alone. V2 searched every relevant phrase (relevance 4+, popularity 10+;
587 searches in 39 stores, `serp/2026-12-21-top10.json`) and judged each on its actual top 10:

- intent: good / mixed / wrong (wrong = the searchers want a bank, a fitness trainer, child growth, focus timers…)
- open top-4 slots: apps in the top 4 with under 100 ratings (they rank on an exact name match, so a new app can take the slot)
- value = popularity × intent (good 1, mixed 0.5) × chance (2+ open slots 1, one slot 0.7, top-10 only 0.3)

Files: `Kinwii_ASO_V2.xlsx` (Google Sheet "Kinwii ASO V2"), `proposals/2026-12-21-v2/` (one JSON per locale,
with intent notes), `us_v2.py` (US judgments and scoring), `PROP2_BRIEF.md` (the per-locale method).
Rebuild: `fetch_serp.py` (needs Astro on 127.0.0.1:8089; sequential, it gets throttled in parallel),
`serp_pack.py`, then `build_xlsx2.py`.

### Decisions
- 2026-12-21, US approved: name "Kinwii: Goal Planner & Journal" (unchanged), subtitle "Weekly Reflection & AI Coach",
  keywords "life,2027,diary,day,smart,simple,tracker,prompts,self,daily,personal,growth,work,yearly,progress,okr".
  Saved in `marketing/appstore/metadata.json` and set on 2.2.0 in App Store Connect while it waits for review (21 Dec).
- 2026-12-21, all languages approved (China and Taiwan name/subtitle written by the owner) and set on 2.2.0 in App
  Store Connect while it waits for review. Keyword fields were trimmed to Apple's 100-byte limit (`trim_bytes.py`
  drops the words with the least target value per byte; only Japan lost value, 225 → 222). Indian regional
  languages unchanged. Google Sheet: "Kinwii ASO V2 (approved)".
