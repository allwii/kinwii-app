import json, glob, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from analyze import covered, listing as _listing
import subprocess
def listing(loc):
    # 'now' = 2.2.0 as first submitted (git HEAD), before the 21 Dec ASO update
    try:
        raw = subprocess.run(["git","-C","/Users/ktian/repo/kinwii-app","show",f"HEAD:marketing/appstore/locales/{loc}.json"],capture_output=True,text=True,check=True).stdout
        return json.loads(raw)
    except Exception:
        return _listing(loc)
from stores import STORE
from us_v2 import ROWS as USROWS, value as us_value
NAMES = {"en-GB":"UK","en-AU":"Australia","en-CA":"Canada EN","fr-CA":"Canada FR","fr-FR":"France","de-DE":"Germany","es-ES":"Spain","ca":"Catalan, Spain store",
"es-MX":"Mexico","pt-BR":"Brazil","pt-PT":"Portugal","it":"Italy","nl-NL":"Netherlands","da":"Denmark","sv":"Sweden","no":"Norway","fi":"Finland","pl":"Poland",
"cs":"Czechia","sk":"Slovakia","hu":"Hungary","ro":"Romania","hr":"Croatia","sl-SI":"Slovenia","el":"Greece","uk":"Ukraine","ru":"Russia","tr":"Turkey","ja":"Japan",
"ko":"Korea","zh-Hans":"China","zh-Hant":"Taiwan","th":"Thailand","vi":"Vietnam","id":"Indonesia","ms":"Malaysia","hi":"India","ur-PK":"Pakistan","ar-SA":"Saudi Arabia","he":"Israel"}
ORDER = list(NAMES)
S = json.load(open("serp/all.json")); KID = "6762843003"
B = Font(bold=True); H = PatternFill("solid", fgColor="E8F0E3"); G = PatternFill("solid", fgColor="D9EAD3"); Y = PatternFill("solid", fgColor="FFF2CC"); RD = PatternFill("solid", fgColor="F4CCCC")
full = lambda c: bool(c) and not c.startswith("partly")
ln = lambda s, lim: f"{len(s)}/{lim}"
US_V1 = {"name":"Kinwii: Goal Planner & Journal","subtitle":"Reflection & Personal AI Coach","keywords":"life,reflect,okr,reset,2027,growth,tracker,self,check,daily,log,kaizen,diary,setting,accountability"}
US_V2 = json.load(open("us_v2_choice.json"))["chosen"]
def top4(st, k):
    s = S.get(f"{st}|{k}")
    if not s: return ""
    return " · ".join(f"{a['name'][:28]} ({a['ratingCount']})" for a in s[:4])
def weak(st, k):
    s = S.get(f"{st}|{k}") or []
    return (sum(1 for a in s[:4] if (a['ratingCount'] or 0) < 100 and a['appStoreId'] != KID),
            sum(1 for a in s[:10] if (a['ratingCount'] or 0) < 100 and a['appStoreId'] != KID))
def classify(rel, intent, w4, w10, kin=None):
    if intent is None: return "", 0
    t4 = rel >= 4 and (intent == "good" or (intent == "mixed" and w4 >= 2)) and (w4 >= 1 or (kin and kin <= 4))
    t10 = (not t4) and rel >= 4 and intent in ("good", "mixed") and w10 >= 2
    ch = 1 if w4 >= 2 else .7 if w4 == 1 else .3 if t10 else 0
    return ("top 4" if t4 else "top 10" if t10 else ""), ch * {"good": 1, "mixed": .5}.get(intent, 0)
wb = Workbook()
# ---------- US ----------
ws = wb.active; ws.title = "Keywords"
cur = {"name":"Kinwii: Goal Planner & Journal","subtitle":"Weekly Focus, Reflect & Grow","keywords":"reflection,mindset,accountability,daily,tracker,setting,self,improvement,discipline,startup,diary"}  # 2.2.0 as submitted
def usv(f):
    v, h4, h10 = us_value(f); return round(v), len(h4), len(h10)
cv, c4, c10 = usv(cur); v1v, v14, v110 = usv(US_V1); v2v, v24, v210 = usv(US_V2)
for r in [["", "Name", "Subtitle", "Keywords", "Top-4 targets", "Top-10 targets", "Value"],
          ["Before (2.2.0 as submitted)", cur["name"], cur["subtitle"], cur["keywords"], c4, c10, cv],
          ["V1 (21 Dec, no top-10 check)", US_V1["name"], US_V1["subtitle"], US_V1["keywords"], v14, v110, v1v],
          ["V2 (approved, set on 2.2.0)", US_V2["name"], US_V2["subtitle"], US_V2["keywords"], v24, v210, v2v],
          ["Lengths V2", ln(US_V2["name"], 30), ln(US_V2["subtitle"], 30), ln(US_V2["keywords"], 100)],
          ["How to read: intent comes from the real US top 10 (good = planners/journals a Kinwii user compares; wrong = searchers want something else). Open top-4 slots = apps in the top 4 with under 100 ratings. Target 'top 4' = relevant, right intent and at least one open slot. Value = popularity × intent (good 1, mixed 0.5) × chance (2+ open slots 1, one slot 0.7, top-10 only 0.3)."],
          []]: ws.append(r)
hdr = ["keyword","popularity","difficulty","Kinwii rank","relevance","intent","open top-4 slots","top 4 today (ratings)","target","value","covered now","covered by V2"]
ws.append(hdr); HR = ws.max_row
from us_eval import d as US, R as USR
rows = []
for k, v in US.items():
    r = USROWS.get(k)
    rows.append([k, v["popularity"], v["difficulty"], v["currentRanking"], USR.get(k) or "", r["intent"] if r else "", r["weak4"] if r else "", top4("us", k) if r else "", r["target"] if r else "", r["value"] if r else 0, covered(k, cur), covered(k, US_V2)])
rows.sort(key=lambda r: (-(r[9] or 0), -r[1]))
for r in rows: ws.append(r)
ws.freeze_panes = ws.cell(HR + 1, 2)
for c in ws[HR]: c.font = B; c.fill = H
for c in ws[1]: c.font = B
def paint(sheet, start, ti, ii):
    for r in sheet.iter_rows(min_row=start):
        if r[ti].value == "top 4": r[ti].fill = G
        elif r[ti].value == "top 10": r[ti].fill = Y
        if r[ii].value == "wrong": r[ii].fill = RD
paint(ws, HR + 1, 8, 5)
for col, w in zip("ABCDEFGHIJKL", [26,10,10,9,9,8,9,70,8,7,18,18]): ws.column_dimensions[col].width = w
# ---------- locales ----------
props = {os.path.basename(p)[:-5]: json.load(open(p, encoding="utf-8")) for p in glob.glob("prop2/*.json")}
packs = {os.path.basename(p)[:-5]: json.load(open(p, encoding="utf-8")) for p in glob.glob("pack2/*.json")}
def merged(fl): return {k: " ".join(f.get(k, "") for f in fl) for k in ("name", "subtitle", "keywords")}
def store_fields(loc, which):
    st = STORE[loc]; out = []
    for l2 in packs:
        if STORE.get(l2) != st: continue
        P = (props.get(l2) or {}).get("proposal")
        out.append(listing(l2) if which == "now" or not P else P)
    return merged(out)
summary = []; sheets = []; tot = {"n4": 0, "p4": 0, "nv": 0, "pv": 0}
for loc in ORDER:
    pk = packs.get(loc)
    if not pk: continue
    pr = props.get(loc, {}); P = pr.get("proposal"); J = pr.get("judgments", {}); st = pk["store"]
    now = listing(loc); fn = store_fields(loc, "now"); fp = store_fields(loc, "prop")
    t = []
    for r in pk["rows"]:
        k = r["keyword"]; rc = pr.get("relevance_changes", {}).get(k); rel = int(rc[0]) if rc else r["relevance"]
        j = J.get(k, {}); intent = j.get("intent")
        w4, w10 = weak(st, k) if f"{st}|{k}" in S else ("", "")
        tg, val = classify(rel, intent, w4 or 0, w10 or 0, r.get("kinwii_pos")) if intent else ("", 0)
        val = round(r["pop"] * val, 1)
        t.append([k, r["gloss"], r["pop"], r["diff"], r["rank"], rel, intent or "", w4, top4(st, k), tg, val, covered(k, fn), covered(k, fp), j.get("note", "")])
    t.sort(key=lambda x: (-x[10], -x[2]))
    n4 = sum(1 for x in t if x[9] == "top 4" and full(x[11])); p4 = sum(1 for x in t if x[9] == "top 4" and full(x[12]))
    nv = round(sum(x[10] for x in t if x[9] and full(x[11]))); pv = round(sum(x[10] for x in t if x[9] and full(x[12])))
    wrong = sum(1 for x in t if x[6] == "wrong")
    if not loc.endswith("-IN") or loc == "hi":
        tot["n4"] += n4; tot["p4"] += p4; tot["nv"] += nv; tot["pv"] += pv
    changes = [] if not P else [f for f in ("name", "subtitle", "keywords") if P[f] != now[f]]
    summary.append([f"{loc} {NAMES.get(loc, loc)}", st, n4, p4, f"{nv} → {pv}", wrong, (P or now)["name"], (P or now)["subtitle"], ", ".join(changes) if P else "none", pr.get("rationale", "")])
    sheets.append((loc, st, now, P, pr, t, n4, p4, nv, pv))
# ---------- Notes ----------
wn = wb.create_sheet("Notes")
for r in [["Item", "Detail"],
 ["Why V2", "V1 picked targets from Astro difficulty alone. Checking the real US results showed many 'easy' phrases bring the wrong searchers (reflect = a bank and a notes app; growth tracker = child height; check in app = event check-in; personal coach = fitness trainers), and that difficulty doesn't show whether a top-4 spot is open. V2 judges every relevant phrase (relevance 4+, popularity 10+) on its real top 10: 587 searches across 39 stores, 21 Dec 2026."],
 ["intent", "good: most of the top 10 are apps a Kinwii user would choose between (goal planners, journals, diaries, reflection, self-improvement planners). mixed: about half. wrong: searchers want something else (a brand, a bank, fitness, child growth, games, team software, focus timers)."],
 ["open top-4 slots", "Apps in the top 4 with under 100 ratings. Those apps sit there because the phrase is in their name, not because of downloads, so a new app with the phrase in its name can take the slot. Kinwii has 2 ratings."],
 ["target", "top 4: relevance 4+, intent good (or mixed with 2+ open slots), at least 1 open slot. top 10: same, no open top-4 slot but 2+ weak apps in the top 10."],
 ["value", "popularity × intent (good 1, mixed 0.5, wrong 0) × chance (2+ open slots 1, one slot 0.7, top-10 only 0.3). The 'value' totals compare listings: the sum over covered targets. In the US the total also weights fields (name 1, subtitle 0.85, keywords 0.6; keyword-only coverage counts less where only one slot is open)."],
 ["Field placement", "The apps holding weak top-4 slots almost all carry the exact phrase in their NAME. So the most valuable phrases go in the name, then the subtitle; the keyword field helps mostly where 2+ slots are open."],
 ["US result", f"Value now {cv} (V1 {v1v}) → V2 {v2v}; top-4 targets covered {c4} → {v24}. V2 drops wrong-intent words (reflect, kaizen, check, personal coach), puts weekly in the subtitle (weekly planner, weekly goals) and adds journal prompts (37 pop, 3 open slots), diary planner, 2027/yearly planner, weekly goals, life goals, self growth."],
 ["Beyond keywords", "Metadata gets Kinwii into the candidate set; within it Apple still orders by downloads, ratings and conversion. 'goal planner' is in the live name and Kinwii is #47 while a 0-rating app is #4. More ratings (the in-app review prompt) are the other half of reaching the top 4."],
 ["Not covered", "Bangladesh (Astro has no store). Indian regional languages: no measurable volume; keep as is."],
 ["Status", "Research only. Nothing is changed in App Store Connect."]]: wn.append(r)
wn.column_dimensions["A"].width = 20; wn.column_dimensions["B"].width = 140
for r in wn.iter_rows(min_row=1):
    r[0].font = B; r[1].alignment = Alignment(wrap_text=True, vertical="top")
# ---------- All languages ----------
wa = wb.create_sheet("All languages")
wa.append([f"Kinwii ASO V2 (21 Dec 2026), checked against each store's real top 10. US: value {cv} → {v2v}, top-4 targets {c4} → {v24}. Other stores: top-4 targets {tot['n4']} → {tot['p4']}, value {tot['nv']} → {tot['pv']}. Nothing here is live."])
wa.append([])
wa.append(["Language", "Store", "Top-4 targets now", "Top-4 with proposal", "Value now → proposal", "Wrong-intent phrases found", "Proposed name", "Proposed subtitle", "Changes", "Why"])
for r in summary: wa.append(r)
for c in wa[3]: c.font = B; c.fill = H
wa.freeze_panes = "B4"
for col, w in zip("ABCDEFGHIJ", [22, 7, 10, 10, 12, 10, 34, 34, 20, 80]): wa.column_dimensions[col].width = w
for loc, st, now, P, pr, t, n4, p4, nv, pv in sheets:
    w = wb.create_sheet(f"{loc} {NAMES.get(loc, loc)}"[:31]); Pp = P or now
    w.append([f"{loc} · {NAMES.get(loc, loc)} (store {st})", "2.2.0 as submitted", "Approved, set on 2.2.0", "Length now", "Length proposed"])
    w.append(["Name", now["name"], Pp["name"], ln(now["name"], 30), ln(Pp["name"], 30)])
    w.append(["Subtitle", now["subtitle"], Pp["subtitle"], ln(now["subtitle"], 30), ln(Pp["subtitle"], 30)])
    w.append(["Keywords", now["keywords"], Pp["keywords"], ln(now["keywords"], 100), ln(Pp["keywords"], 100)])
    w.append(["Meaning in English", "", f"{pr.get('name_en', '')} / {pr.get('subtitle_en', '')}" if P else "(no change)"])
    w.append(["Why", pr.get("rationale", "")])
    w.append(["Top-4 targets covered", n4, p4, "Value", f"{nv} → {pv}"])
    w.append([])
    w.append(["Keyword", "Meaning", "Popularity", "Difficulty", "Kinwii rank", "Relevance", "Intent", "Open top-4 slots", "Top 4 today (ratings)", "Target", "Value", "Covered now", "Covered by proposal", "Who the top results serve"])
    for x in t: w.append(x)
    w.freeze_panes = "B10"
    for c in w[9]: c.font = B; c.fill = H
    for i in range(1, 8): w.cell(i, 1).font = B
    paint(w, 10, 9, 6)
    for col, wd in zip("ABCDEFGHIJKLMN", [24, 24, 9, 9, 9, 9, 8, 9, 60, 8, 7, 16, 16, 40]): w.column_dimensions[col].width = wd
    w["B6"].alignment = Alignment(wrap_text=True)
out = sys.argv[1] if len(sys.argv) > 1 else "Kinwii_ASO_V2.xlsx"
wb.save(out); print("saved", out, len(wb.sheetnames), "tabs; US", cv, v1v, v2v, c4, v14, v24, "other", tot)
for r in summary: print(r[0], "|", r[2], "→", r[3], "|", r[4], "| wrong", r[5])
