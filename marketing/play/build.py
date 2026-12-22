"""Google Play screenshots and feature graphic for Kinwii.

The App Store slides (marketing/appstore/build.py), redrawn for Android: captures from an Android
emulator (raw/*.png, 1080x2424, demo status bar at 9:41), a phone with a punch-hole camera instead of
the Dynamic Island, a 1320x2640 canvas (Play allows at most 2:1), and only claims that hold on Android:
no on-device AI slide, and the lock is a fingerprint, face or screen lock.

    python3 marketing/play/build.py               # screenshots + feature graphic
    python3 marketing/play/build.py 01-today      # just one slide

Raw captures: boot an Android emulator (the "Kinwii" AVD), turn on SystemUI demo mode (clock 09:41,
full battery), and run integration_test/store_shots_test.dart on it with KINWII_DEMO=true,
KINWII_PRO=true, KINWII_DEMO_DATE=2026-12-03, saving `adb exec-out screencap -p` at each "SHOT <name>".
"""

import html
import importlib.util
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).parent
RAW = HERE / "raw"
OUT = HERE / "out"
GRAPHICS = HERE / "graphics"

_spec = importlib.util.spec_from_file_location("appstore_build", HERE.parent / "appstore" / "build.py")
ios = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ios)
CHROME, ICON, svg, headline = ios.CHROME, ios.ICON, ios.svg, ios.headline

W, H = 1320, 2640          # Play: longest side at most twice the shortest
RAW_W = 1080               # emulator capture width
PHONE_TOP = 640
SCREEN_W = 1056
BEZEL = 26
SCALE = SCREEN_W / RAW_W

SVG = dict(ios.SVG)
SVG["lock"] = '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>'
SVG["save"] = '<path d="M12 3v12"/><path d="M7 10l5 5 5-5"/><path d="M5 21h14"/>'
ios.SVG.update(SVG)

# Same slides as the App Store, minus the on-device AI one (Android has no on-device model).
SLIDES = [
    dict(id="01-today", head="Big goals.|Clear days.", sub="Three focus tasks a day, tied to your goal.",
         bg=("#D9F2C4", "#F3FBEA"), screen="today.png", pop=dict(crop=None)),
    dict(id="02-week", head="Busy isn't|progress.", sub="Plan 2 or 3 priorities, not 40 tasks.",
         bg=("#D4E9FF", "#EEF6FF"), screen="week.png", pop=dict(crop=None)),
    dict(id="03-reflect", head="Reflect in|5 minutes.", sub="Learn from today. Do better tomorrow.",
         bg=("#FFE3C7", "#FFF4EA"), screen="reflect2.png",
         notify=("Time to reflect", "What did you learn today? What will you do differently?")),
    dict(id="04-journal", head="Lessons that|stick.", sub="Every lesson sorted and searchable.",
         bg=("#E6DEFF", "#F5F1FF"), screen="journal.png", pop=dict(crop=None)),
    dict(id="05-review", head="See what keeps|slipping.", sub="Your weekly review spots the pattern.",
         bg=("#FFF0B8", "#FFF9E3"), screen="review.png", pop=dict(crop=None)),
    dict(id="06-goal", head="Never lose|your why.", sub="Your reason, progress and lessons in one place.",
         bg=("#CDEFE6", "#EDF9F5"), screen="goal.png", pop=dict(crop=None)),
    dict(id="07-private", privacy=True, bg=("#D9F2C4", "#F3FBEA")),
]

# Pop crops (x, y, w, h) in raw pixels, set from the captures.
CROPS = {
    "01-today": (30, 760, 1020, 260),     # the first focus task, tied to its priority, carried 2x
    "02-week": (30, 1330, 1020, 345),     # the week's days
    "04-journal": (30, 1450, 1020, 420),  # a day's sorted lessons
    "05-review": (30, 1495, 1020, 380),   # priorities: done or not yet
    "06-goal": (30, 585, 1020, 225),      # why it matters
}

CSS = ios.CSS.replace("height: 2868px", f"height: {H}px") + """
.phone { border-radius: 128px; padding: 26px; }
.screen { border-radius: 104px; }
.island { top: 34px; width: 44px; height: 44px; border-radius: 50%; }
.notify { border-radius: 40px; }
.sb { position: absolute; top: 0; left: 0; right: 0; height: 104px; display: flex; align-items: center;
  justify-content: space-between; padding: 6px 92px 0 84px; font: 500 38px Roboto, Inter, sans-serif; color: #1B1F1C; }
.sb .ic { display: flex; gap: 14px; align-items: center; }
.sb svg { height: 34px; }
.privacy h1 { margin-top: 90px; }
.rows { margin-top: 80px; }
"""


STATUS_BAR = ('<div class="sb"><span>9:41</span><span class="ic">'
              '<svg viewBox="0 0 24 24"><path d="M2 21h20V3z" fill="#1B1F1C"/></svg>'
              '<svg viewBox="0 0 24 24"><path d="M12 21L1 8.5C4 6 7.8 4.5 12 4.5S20 6 23 8.5z" fill="#1B1F1C"/></svg>'
              '<svg viewBox="0 0 14 24"><rect x="1" y="3" width="12" height="20" rx="2" fill="#1B1F1C"/>'
              '<rect x="4" y="0.5" width="6" height="3" rx="1" fill="#1B1F1C"/></svg></span></div>')


def page(s: dict, body: str) -> str:
    top, bottom = s["bg"]
    return f"""<!doctype html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400..800&display=block" rel="stylesheet">
<style>{CSS} body {{ background: linear-gradient(180deg, {top} 0%, {bottom} 70%); }}</style></head>
<body><div class="blob" style="width:900px;height:900px;left:-380px;top:1050px"></div>
<div class="blob" style="width:700px;height:700px;right:-300px;top:400px"></div>{body}</body></html>"""


def pop_html(screen: str, crop: tuple, rotate: float = -1.5) -> str:
    x, y, w, h = crop
    width = 1220
    k = width / w
    centre = PHONE_TOP + BEZEL + (y + h / 2) * SCALE
    top = centre - h * k / 2
    return (f'<div class="pop" style="top:{top:.0f}px;width:{width}px;height:{h * k:.0f}px;'
            f'transform:translateX(-50%) rotate({rotate}deg)">'
            f'<img src="{screen}" style="width:{RAW_W * k:.0f}px;left:{-x * k:.0f}px;top:{-y * k:.0f}px"></div>')


def slide_body(s: dict) -> str:
    if s.get("privacy"):
        rows = [
            ("user", "No account, no sign-up", "Open it and start. Nothing to log in to."),
            ("phone", "Stays on your phone", "Your plans and journal never leave your phone."),
            ("lock", "Fingerprint or face lock", "Keep your reflections for your eyes only."),
            ("save", "Your backup, your call", "Export a copy of everything any time."),
        ]
        rows_html = "".join(
            f'<div class="row"><div class="ic">{svg(i)}</div><div><b>{t}</b><span>{d}</span></div></div>'
            for i, t, d in rows)
        return f"""<div class="privacy"><img class="icon" src="{ICON.as_uri()}">
<h1>Private<br>by design.</h1>
<p class="sub">Your goals, plans and journal are yours alone.</p>
<div class="rows">{rows_html}</div></div>"""

    screen = (RAW / s["screen"]).as_uri()
    out = (f'<div class="text"><h1>{headline(s["head"])}</h1><p class="sub">{html.escape(s["sub"])}</p></div>'
           f'<div class="phone" style="top:{PHONE_TOP}px"><div class="screen" style="width:{SCREEN_W}px">'
           f'<img src="{screen}">{STATUS_BAR}<div class="island"></div></div></div>')
    crop = CROPS.get(s["id"])
    if crop:
        out += pop_html(screen, crop)
    if s.get("notify"):
        title, body = s["notify"]
        out += (f'<div class="notify" style="top:{PHONE_TOP + 150}px;transform:translateX(-50%) rotate(-1.5deg)">'
                f'<img src="{ICON.as_uri()}"><div style="flex:1"><div class="meta"><span>Kinwii</span>'
                f'<span>now</span></div><b>{html.escape(title)}</b><span>{html.escape(body)}</span></div></div>')
    return out


def shoot(src_html: str, png: Path, w: int, h: int) -> None:
    src = png.with_suffix(".html")
    src.write_text(src_html)
    subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                    f"--window-size={w},{h}", "--virtual-time-budget=6000", f"--screenshot={png}", src.as_uri()],
                   check=True, capture_output=True)
    src.unlink()
    print(png.relative_to(HERE))


def feature_graphic() -> None:
    """1024x500, no words but the name, so it fits every language."""
    shot = (RAW / "today.png").as_uri()
    body = f"""<!doctype html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400..800&display=block" rel="stylesheet">
<style>
* {{ margin: 0; padding: 0; box-sizing: border-box; }}
html, body {{ width: 1024px; height: 500px; overflow: hidden; }}
body {{ font-family: Inter, sans-serif; position: relative;
  background: radial-gradient(circle at 18% 20%, #4E8A68 0%, #2A5E45 45%, #173B2C 100%); }}
.brand {{ position: absolute; left: 84px; top: 50%; transform: translateY(-50%); display: flex;
  flex-direction: column; align-items: flex-start; gap: 34px; }}
.brand img {{ width: 172px; height: 172px; border-radius: 40px; box-shadow: 0 24px 60px rgba(0,0,0,.35); }}
.brand b {{ font-size: 104px; font-weight: 800; letter-spacing: -0.045em; color: #FFF6CF; line-height: 1; }}
.phone {{ position: absolute; right: 80px; top: 52px; width: 380px; padding: 12px; border-radius: 52px;
  background: #0D110F; transform: rotate(6deg);
  box-shadow: 0 0 0 3px #39433E, 0 40px 90px rgba(0,0,0,.45); }}
.phone div {{ height: 780px; border-radius: 42px; overflow: hidden; background: #F5F7F3; }}
.phone img {{ width: 100%; display: block; }}
.glow {{ position: absolute; width: 520px; height: 520px; right: 20px; top: -60px; border-radius: 50%;
  background: rgba(166,228,111,.18); filter: blur(40px); }}
</style></head><body><div class="glow"></div>
<div class="brand"><img src="{ICON.as_uri()}"><b>Kinwii</b></div>
<div class="phone"><div><img src="{shot}"></div></div></body></html>"""
    GRAPHICS.mkdir(exist_ok=True)
    shoot(body, GRAPHICS / "feature-1024x500.png", 1024, 500)


def render(only: set[str] | None = None) -> None:
    out = OUT / "phone"
    out.mkdir(parents=True, exist_ok=True)
    if not only:
        ids = {s["id"] for s in SLIDES}
        for old in out.glob("*.png"):
            if old.stem not in ids:
                old.unlink()
    for s in SLIDES:
        if only and s["id"] not in only:
            continue
        shoot(page(s, slide_body(s)), out / f"{s['id']}.png", W, H)
    if not only:
        feature_graphic()


if __name__ == "__main__":
    render(set(sys.argv[1:]) or None)
