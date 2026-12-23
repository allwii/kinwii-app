import csv, json, glob, os, re, sys
from astro_lib import Astro
from stores import STORE
LOC = "/Users/ktian/repo/kinwii-app/marketing/appstore"
def listing(loc):
    p = f"{LOC}/metadata.json" if loc == "en-US" else f"{LOC}/locales/{loc}.json"
    m = json.load(open(p, encoding="utf-8")); return {k: m.get(k, "") for k in ("name", "subtitle", "keywords")}
STOP={"and","&","for","with","the","a","an","of","to","in","my","your","app"}
def words(s): return [w for w in re.split(r"[\s,&·・:\-–/|、，]+", s.lower()) if w and w not in STOP]
def stem(w): return w[:-1] if len(w) > 3 and w.endswith("s") else w
def covered(phrase, fields):
    """Which fields together contain every word of the phrase (plurals count once)."""
    ws = [stem(w) for w in words(phrase)]
    idx = {f: {stem(w) for w in words(v)} for f, v in fields.items()}
    if not ws: return ""
    hit = [f for f in ("name", "subtitle", "keywords") if any(w in idx[f] for w in ws)]
    allin = all(any(w in idx[f] for f in idx) for w in ws)
    return ("+".join(hit) if allin else ("partly: " + "+".join(hit) if hit else ""))
def score(pop, diff, rel): return round(pop * (100 - diff) / 100 * rel / 5, 1) if rel else 0
def goal(pop, diff, rel):
    if not rel or rel < 4 or pop < 20: return ""
    return "top 3" if diff <= 25 else ("top 10" if diff <= 45 else "")
def fetch(store):
    raw = Astro().call("get_app_keywords", {"appId": "6762843003", "store": store, "platform": "iphone"})
    return {k["keyword"]: k for k in json.loads(raw)["keywords"]}

def optimize(phrases, name, subtitle, limit=100, banned=()):
    """phrases: list of (phrase, value). Greedy: add the phrase whose missing words give most value per keyword-field character."""
    have={stem(w) for w in words(name+" "+subtitle)}; kw=[]
    def cost(p):
        miss=[w for w in words(p) if stem(w) not in have and w not in kw]
        return miss, sum(len(w)+1 for w in miss)
    left=[(p,v) for p,v in phrases if not any(b in words(p) for b in banned)]
    while True:
        used=sum(len(w)+1 for w in kw)-1 if kw else 0
        best=None
        for p,v in left:
            miss,c=cost(p)
            if not miss: continue
            if used+c+(0 if kw else -1) > limit: continue
            # value of everything this unlocks
            gain=sum(v2 for p2,v2 in left if all(stem(w) in have or w in kw or w in miss for w in words(p2)) and cost(p2)[0])
            r=gain/c
            if not best or r>best[0]: best=(r,miss)
        if not best: break
        kw+=best[1]
    return ",".join(kw)

import unicodedata
def _nospace_script(s):
    return any(('\u3040' <= ch <= '\u30ff') or ('\u4e00' <= ch <= '\u9fff') or ('\u0e00' <= ch <= '\u0e7f') for ch in s)
_covered_latin = covered
def covered(phrase, fields):
    if not _nospace_script(phrase): return _covered_latin(phrase, fields)
    p = phrase.lower().replace(" ", "")
    hay = {f: fields[f].lower().replace(" ", "") for f in ("name", "subtitle", "keywords")}
    # segment p into pieces (>=2 chars, or a whole Latin word) found in some field; record which fields were used
    from functools import lru_cache
    @lru_cache(None)
    def seg(i):
        if i == len(p): return frozenset()
        best = None
        for j in range(len(p), i + 1, -1) if len(p) - i >= 2 else [len(p)]:
            piece = p[i:j]
            hits = [f for f in hay if piece in hay[f]]
            if hits:
                rest = seg(j)
                if rest is not None:
                    cand = rest | {hits[0]}
                    if best is None or len(cand) < len(best): best = cand
        return best
    r = seg(0)
    if r is None: return ""
    return "+".join(f for f in ("name", "subtitle", "keywords") if f in r)
