"""Check translated ARB files against app_en.arb.

    python3 tool/l10n_check.py            # all languages
    python3 tool/l10n_check.py de ja      # some

Reports missing/extra keys, placeholder mismatches, lost brand names, and
values left identical to English (often an untranslated string).
"""
import json, re, sys
from pathlib import Path

L10N = Path(__file__).resolve().parent.parent / "lib" / "l10n"
en = json.loads((L10N / "app_en.arb").read_text())
keys = [k for k in en if not k.startswith("@")]
# Strings that may legitimately equal English.
SAME_OK = {"appTitle", "listSeparator"}
# Reviewed: these are the normal word in that language, spelled as in English.
SAME_OK_BY_LANG = {
    "ca": {"entryKindNotes", "entryKindDecisions", "tasksNotesHint"},
    "de": {"settingsSupport", "shellTabJournal", "journalSectionJournal", "journalTitle", "weekJournalButton"},
    "es": {"todaySectionPlan"},
    "fr": {"shellTabJournal", "journalSectionJournal", "journalTitle", "entryKindNote", "entryKindNotes",
           "tasksNotesHint", "routinesTitle", "proBenefitRoutinesShort", "weekIntentionLabel", "weekJournalButton"},
    "hr": {"onboardingLoopPlan"},
    "it": {"settingsPrivacy", "reflectFocusDone", "todayFocusTitle"},
    "ms": {"reflectMoodSemantics", "journalEditReflection", "journalMood", "todayEdit", "goalsMenuEdit"},
    "nl": {"settingsPrivacy", "shellTabWeek", "reflectFocusDone", "todayFocusTitle", "todayOverdueLater",
           "tasksLater", "routinesTitle", "proBenefitRoutinesShort", "weekOpen", "weekLaterHeader", "reviewPlanTitle"},
    "pl": {"onboardingLoopPlan"},
    "pt": {"proBenefitInsightsShort"},
}

def placeholders(text):
    # Top-level {name} and {name, plural, ...} arguments.
    names, depth, i = set(), 0, 0
    for m in re.finditer(r"[{}]|[^{}]+", text):
        t = m.group()
        if t == "{":
            depth += 1
            nm = re.match(r"\s*([A-Za-z_]\w*)", text[m.end():])
            if depth % 2 == 1 and nm:
                names.add(nm.group(1))
        elif t == "}":
            depth -= 1
    return names

def check(code):
    f = L10N / f"app_{code}.arb"
    if not f.exists():
        return [f"{code}: file missing"]
    try:
        d = json.loads(f.read_text())
    except Exception as e:
        return [f"{code}: invalid JSON: {e}"]
    errs = []
    tk = {k for k in d if not k.startswith("@")}
    for k in keys:
        if k not in d:
            errs.append(f"{code}: missing {k}")
            continue
        v, e = d[k], en[k]
        if not isinstance(v, str) or not v.strip():
            errs.append(f"{code}: empty {k}")
            continue
        if placeholders(v) != placeholders(e):
            errs.append(f"{code}: placeholders differ in {k}: {sorted(placeholders(v))} vs {sorted(placeholders(e))}")
        for brand in ("Kinwii Pro", "Kinwii"):
            if brand in e and brand not in v:
                errs.append(f"{code}: lost '{brand}' in {k}")
                break
        if v == e and re.search(r'[^\W\d_]', re.sub(r'\{[^}]*\}', '', e)) and k not in SAME_OK and k not in SAME_OK_BY_LANG.get(code, ()) and len(e) > 3 and not k.startswith("aiKeywords") and code not in ("en",):
            errs.append(f"{code}: same as English: {k} = {e[:50]!r}")
    for k in tk - set(keys) - {"@@locale"}:
        errs.append(f"{code}: extra key {k}")
    return errs

codes = sys.argv[1:] or sorted(p.stem[4:] for p in L10N.glob("app_*.arb") if p.stem != "app_en")
total = 0
for c in codes:
    e = check(c)
    total += len(e)
    print(f"{c}: {'ok' if not e else str(len(e)) + ' issue(s)'}")
    for x in e[:40]:
        print("   ", x)
sys.exit(1 if total else 0)
