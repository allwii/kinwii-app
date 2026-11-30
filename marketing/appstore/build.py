"""App Store screenshots for Kinwii.

Composes each raw simulator capture (raw/*.png, 1320x2868 from an iPhone
6.9" simulator) into a store screenshot: headline, device frame, and an
optional zoomed detail. Renders with headless Chrome.

    python3 marketing/appstore/build.py          # all sizes into out/
"""

import html
import os
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).parent
RAW = HERE / "raw"
OUT = HERE / "out"
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

# Store sizes: design size is 1320x2868 (6.9"); 6.5" is the same page zoomed.
SIZES = {"6.9": (1320, 2868), "6.5": (1284, 2778)}

# Each slide: headline (accent words in *stars*), subline, raw screen, and an
# optional zoom card: the raw-screen crop (x, y, w, h) and where it floats.
SLIDES = [
    dict(
        id="01-today",
        head="Turn big goals into *today's focus*",
        sub="Weekly priorities, daily focus and an evening reflection, in one calm loop.",
        screen="today.png",
        chips=["No account", "Private", "On your iPhone"],
    ),
    dict(
        id="02-week",
        head="Plan a week that *moves your goal*",
        sub="Two or three priorities, not a forty-item list.",
        screen="week.png",
    ),
    dict(
        id="03-reflect",
        head="Reflect in *5 minutes*",
        sub="Each evening: what you learned, what went wrong, and what you'll do differently.",
        screen="reflect2.png",
    ),
    dict(
        id="04-journal",
        head="A journal you'll *actually reread*",
        sub="Every lesson sorted and searchable. No more walls of text.",
        screen="journal.png",
    ),
    dict(
        id="05-review",
        head="See what *keeps slipping*",
        sub="Your weekly review spots the tasks you keep pushing, so you can fix them.",
        screen="review.png",
        zoom=dict(crop=(30, 1470, 1260, 380), top=1700),
    ),
    dict(
        id="06-goal",
        head="Never lose sight of *your why*",
        sub="Each goal keeps its reason, its progress and every lesson you've learned.",
        screen="goal.png",
    ),
    dict(id="07-private", privacy=True),
]

CSS = """
:root {
  --forest-900: #0E2B20; --forest-800: #133A2B; --forest-700: #1E5C45;
  --kiwi: #78C850; --lime: #C8F07A; --cream: #F8F9F6;
}
* { box-sizing: border-box; margin: 0; padding: 0; }
html, body { width: 1320px; height: 2868px; overflow: hidden; }
body {
  font-family: "Inter", -apple-system, sans-serif;
  background:
    radial-gradient(1100px 900px at 80% 8%, rgba(120,200,80,.30), transparent 60%),
    radial-gradient(900px 900px at 0% 75%, rgba(120,200,80,.16), transparent 60%),
    linear-gradient(170deg, var(--forest-700) 0%, var(--forest-800) 45%, var(--forest-900) 100%);
  color: #fff; position: relative;
}
.grain { position: absolute; inset: 0; opacity: .06; background-image:
  radial-gradient(rgba(255,255,255,.9) 1px, transparent 1px); background-size: 22px 22px; }
.text { position: absolute; top: 190px; left: 100px; right: 100px; text-align: center; }
h1 { font-size: 112px; line-height: 1.04; font-weight: 800; letter-spacing: -0.035em; }
h1 em { font-style: normal; color: var(--lime); }
.sub { margin: 38px auto 0; max-width: 1000px; font-size: 46px; line-height: 1.38;
  font-weight: 450; color: rgba(255,255,255,.78); letter-spacing: -0.01em; }
.chips { display: flex; gap: 18px; justify-content: center; margin-top: 44px; }
.chip { display: flex; align-items: center; gap: 12px; padding: 16px 28px; border-radius: 999px;
  background: rgba(255,255,255,.10); border: 1.5px solid rgba(255,255,255,.18);
  font-size: 34px; font-weight: 600; color: #fff; }
.chip svg { width: 30px; height: 30px; }

/* iPhone frame: 1320x2868 screen scaled to 960 wide. */
.phone { position: absolute; left: 50%; transform: translateX(-50%); width: 1024px;
  padding: 32px; border-radius: 172px; background: #0B0F0D;
  box-shadow: 0 0 0 5px #2C3631, 0 0 0 8px #0B0F0D, 0 80px 160px rgba(0,0,0,.55); }
.phone .screen { position: relative; width: 960px; height: 2086px; border-radius: 142px; overflow: hidden;
  background: var(--cream); }
.phone .screen img { width: 100%; display: block; }
.island { position: absolute; top: 30px; left: 50%; transform: translateX(-50%); width: 272px;
  height: 80px; border-radius: 40px; background: #000; }

.zoom { position: absolute; left: 70px; right: 70px; border-radius: 48px; overflow: hidden;
  background: var(--cream); box-shadow: 0 60px 120px rgba(0,0,0,.5), 0 0 0 6px var(--lime);
  transform: rotate(-1.5deg); }
.zoom img { position: absolute; display: block; }

/* Privacy slide */
.privacy { position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center;
  justify-content: center; padding: 0 100px 80px; text-align: center; }
.icon { width: 340px; height: 340px; border-radius: 76px; box-shadow: 0 50px 120px rgba(0,0,0,.45); }
.privacy h1 { margin-top: 120px; font-size: 128px; }
.privacy .sub { margin-top: 34px; }
.rows { margin-top: 110px; width: 100%; display: flex; flex-direction: column; gap: 34px; }
.row { display: flex; align-items: center; gap: 44px; padding: 54px 56px; border-radius: 48px;
  background: rgba(255,255,255,.08); border: 1.5px solid rgba(255,255,255,.14); text-align: left; }
.row .ic { flex: none; width: 116px; height: 116px; border-radius: 34px; display: grid; place-items: center;
  background: rgba(200,240,122,.16); color: var(--lime); }
.row .ic svg { width: 60px; height: 60px; }
.row b { display: block; font-size: 50px; font-weight: 700; letter-spacing: -0.02em; }
.row span { display: block; margin-top: 8px; font-size: 38px; line-height: 1.35; color: rgba(255,255,255,.72); }
"""

ICON = {
    "lock": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="11" width="16" height="10" rx="2.5"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>',
    "user": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/><path d="M3 3l18 18"/></svg>',
    "phone": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="6" y="2" width="12" height="20" rx="3"/><path d="M11 18h2"/></svg>',
    "face": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/><path d="M9 9v1M15 9v1M12 9v4h-1M9.5 16a3.5 3.5 0 0 0 5 0"/></svg>',
    "spark": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z"/><path d="M19 17l.7 2 2 .7-2 .7-.7 2-.7-2-2-.7 2-.7z"/></svg>',
    "export": '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3v12M7 8l5-5 5 5"/><path d="M5 14v5a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-5"/></svg>',
}

CHIP_ICON = {"No account": "user", "Private": "lock", "On your iPhone": "phone"}


def headline(text: str) -> str:
    parts = html.escape(text).split("*")
    return "".join(f"<em>{p}</em>" if i % 2 else p for i, p in enumerate(parts))


def page(body: str, zoom: float) -> str:
    return f"""<!doctype html><html><head><meta charset="utf-8">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400..800&display=block" rel="stylesheet">
<style>{CSS} html {{ zoom: {zoom}; }}</style></head>
<body><div class="grain"></div>{body}</body></html>"""


def slide_body(s: dict) -> str:
    if s.get("privacy"):
        rows = [
            ("user", "No account, no sign-up", "Open it and start. Nothing to log in to."),
            ("phone", "Stays on your iPhone", "Your plans and journal never leave your phone."),
            ("face", "Face ID lock", "Keep your reflections for your eyes only."),
            ("spark", "AI that runs on-device", "Private summaries on supported iPhones."),
        ]
        rows_html = "".join(
            f'<div class="row"><div class="ic">{ICON[i]}</div><div><b>{t}</b><span>{d}</span></div></div>'
            for i, t, d in rows
        )
        # KINWII_ICON: the icon file to show (default: the brand icon), so the
        # slide can match the icon in the build being submitted.
        icon = Path(os.environ.get("KINWII_ICON", HERE.parent / "brand" / "icon-default.png")).resolve().as_uri()
        return f"""<div class="privacy"><img class="icon" src="{icon}">
<h1>Private <em>by design</em></h1>
<p class="sub">Your goals, plans and journal are yours alone.</p>
<div class="rows">{rows_html}</div></div>"""

    screen = (RAW / s["screen"]).as_uri()
    chips = ""
    if s.get("chips"):
        chips = '<div class="chips">' + "".join(
            f'<div class="chip">{ICON[CHIP_ICON[c]]}{c}</div>' for c in s["chips"]
        ) + "</div>"
    phone_top = 790 if s.get("chips") else 700
    zoom = ""
    if s.get("zoom"):
        x, y, w, h = s["zoom"]["crop"]
        scale = (1320 - 140) / w
        zoom = (
            f'<div class="zoom" style="top:{s["zoom"]["top"]}px;height:{h * scale:.0f}px">'
            f'<img src="{screen}" style="width:{1320 * scale:.0f}px;left:{-x * scale:.0f}px;top:{-y * scale:.0f}px"></div>'
        )
    return f"""<div class="text"><h1>{headline(s["head"])}</h1><p class="sub">{html.escape(s["sub"])}</p>{chips}</div>
<div class="phone" style="top:{phone_top}px"><div class="screen"><img src="{screen}"><div class="island"></div></div></div>
{zoom}"""


def render(only: set[str] | None = None) -> None:
    for size, (w, h) in SIZES.items():
        out = OUT / size
        out.mkdir(parents=True, exist_ok=True)
        for s in SLIDES:
            if only and s["id"] not in only:
                continue
            src = out / f"{s['id']}.html"
            src.write_text(page(slide_body(s), w / 1320))
            png = out / f"{s['id']}.png"
            subprocess.run(
                [CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                 f"--window-size={w},{h}", "--virtual-time-budget=6000",
                 "--default-background-color=00000000", f"--screenshot={png}", src.as_uri()],
                check=True, capture_output=True,
            )
            src.unlink()
            print(png.relative_to(HERE))


if __name__ == "__main__":
    render(set(sys.argv[1:]) or None)
