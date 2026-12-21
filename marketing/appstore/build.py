"""App Store screenshots for Kinwii.

Composes each raw simulator capture (raw/*.png, 1320x2868 from an iPhone
6.9" simulator) into a store screenshot: a short bold headline on a bright
pastel background, a large phone that runs off the bottom edge, and one key
piece of the screen lifted out of the phone and enlarged (a "pop"), so the
point of each slide reads at thumbnail size. Renders with headless Chrome.

    python3 marketing/appstore/build.py             # all slides, all sizes
    python3 marketing/appstore/build.py 01-today    # just one slide

Raw captures: run integration_test/store_shots_test.dart with KINWII_DEMO,
KINWII_PRO and KINWII_DEMO_DATE=2026-12-03 (see that file).

One raw screen is a mock rather than a capture: raw/freewrite.png, the
reflection's free write step after "Pull out learnings, mistakes &
improvements" (the on-device AI sort). It is the real reflect2.png capture
with its list area redrawn in HTML to match reflection_screen.dart's
_FreeWrite widget and the app theme (Inter, AppColors), using the demo
seed's free write text. build.py re-renders it on every run (see MOCKS).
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
ICON = Path(os.environ.get("KINWII_ICON", HERE.parent / "brand" / "icon-default.png")).resolve()

# Store sizes: design size is 1320x2868 (6.9"); 6.5" is the same page zoomed.
SIZES = {"6.9": (1320, 2868), "6.5": (1284, 2778)}

# Phone geometry on the 1320-wide canvas. The screen is the raw capture
# scaled to SCREEN_W; the phone is taller than the canvas and is cut off.
PHONE_TOP = 700
SCREEN_W = 1056
BEZEL = 30
SCALE = SCREEN_W / 1320

# Each slide: headline ("|" = line break), subline, background (top, bottom),
# the raw screen, and optional pops: a crop (x, y, w, h) of the raw screen
# shown enlarged over the phone, or a notification banner.
SLIDES = [
    dict(
        id="01-today",
        head="Big goals.|Clear days.",
        sub="Three focus tasks a day, tied to your goal.",
        bg=("#D9F2C4", "#F3FBEA"),
        screen="today.png",
        pop=dict(crop=(40, 880, 960, 300)),
    ),
    dict(
        id="02-sort",
        head="Write messy.|Get clarity.",
        sub="AI on your iPhone pulls out the lessons. Nothing is sent anywhere.",
        bg=("#FFDCE5", "#FFF1F4"),
        screen="freewrite.png",
        pop=dict(crop=(40, 1430, 1240, 1040)),
    ),
    dict(
        id="03-week",
        head="Busy isn't|progress.",
        sub="Plan 2 or 3 priorities, not 40 tasks.",
        bg=("#D4E9FF", "#EEF6FF"),
        screen="week.png",
        pop=dict(crop=(40, 1600, 1240, 350)),
    ),
    dict(
        id="04-reflect",
        head="Reflect in|5 minutes.",
        sub="Learn from today. Do better tomorrow.",
        bg=("#FFE3C7", "#FFF4EA"),
        screen="reflect2.png",
        notify=("Time to reflect", "What did you learn today? What will you do differently?"),
    ),
    dict(
        id="05-journal",
        head="Lessons that|stick.",
        sub="Every lesson sorted and searchable.",
        bg=("#E6DEFF", "#F5F1FF"),
        screen="journal.png",
        pop=dict(crop=(40, 1660, 1240, 330)),
    ),
    dict(
        id="06-review",
        head="See what keeps|slipping.",
        sub="Your weekly review spots the pattern.",
        bg=("#FFF0B8", "#FFF9E3"),
        screen="review.png",
        pop=dict(crop=(30, 1490, 1260, 350)),
    ),
    dict(
        id="07-goal",
        head="Never lose|your why.",
        sub="Your reason, progress and lessons in one place.",
        bg=("#CDEFE6", "#EDF9F5"),
        screen="goal.png",
        pop=dict(crop=(40, 1100, 1240, 350)),
    ),
    dict(id="08-private", privacy=True, bg=("#D9F2C4", "#F3FBEA")),
]

CSS = """
:root { --ink: #14201A; --green: #2E6B1D; }
* { box-sizing: border-box; margin: 0; padding: 0; }
html, body { width: 1320px; height: 2868px; overflow: hidden; }
body { font-family: "Inter", -apple-system, sans-serif; color: var(--ink); position: relative; }
.blob { position: absolute; border-radius: 50%; background: rgba(255,255,255,.55); filter: blur(10px); }
.text { position: absolute; top: 175px; left: 60px; right: 60px; text-align: center; }
h1 { font-size: 140px; line-height: 1.02; font-weight: 800; letter-spacing: -0.045em; }
.sub { margin: 40px auto 0; max-width: 1080px; font-size: 50px; line-height: 1.3; font-weight: 600;
  color: var(--green); letter-spacing: -0.015em; text-wrap: balance; }

.phone { position: absolute; left: 50%; transform: translateX(-50%); padding: 30px;
  border-radius: 170px; background: #0D110F;
  box-shadow: 0 0 0 4px #39433E, 0 0 0 7px #0D110F, 0 70px 140px rgba(20,32,26,.28); }
.screen { position: relative; overflow: hidden; border-radius: 142px; background: #F5F7F3; }
.screen img { width: 100%; display: block; }
.island { position: absolute; top: 28px; left: 50%; transform: translateX(-50%); width: 300px;
  height: 88px; border-radius: 44px; background: #000; }

.pop { position: absolute; left: 50%; overflow: hidden; border-radius: 46px; background: #fff;
  box-shadow: 0 50px 110px rgba(20,32,26,.30), 0 8px 24px rgba(20,32,26,.12); }
.pop img { position: absolute; display: block; }

.notify { position: absolute; left: 50%; width: 1200px; display: flex; gap: 34px; align-items: center;
  padding: 40px 44px; border-radius: 64px; background: rgba(255,255,255,.96);
  box-shadow: 0 50px 110px rgba(20,32,26,.28), 0 8px 24px rgba(20,32,26,.10); }
.notify img { width: 124px; height: 124px; border-radius: 28px; flex: none; }
.notify .meta { display: flex; justify-content: space-between; font-size: 34px; font-weight: 600;
  color: #6A736D; letter-spacing: .02em; }
.notify b { display: block; margin-top: 6px; font-size: 46px; font-weight: 700; letter-spacing: -0.015em; }
.notify span { display: block; margin-top: 4px; font-size: 40px; line-height: 1.3; color: #3E4742; }

/* Privacy slide */
.privacy { position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center;
  justify-content: center; padding: 0 80px 40px; text-align: center; }
.privacy .icon { width: 360px; height: 360px; border-radius: 82px;
  box-shadow: 0 50px 110px rgba(20,32,26,.28); }
.privacy h1 { margin-top: 110px; }
.rows { margin-top: 100px; width: 100%; display: flex; flex-direction: column; gap: 30px; }
.row { display: flex; align-items: center; gap: 44px; padding: 50px 54px; border-radius: 52px;
  background: #fff; text-align: left; box-shadow: 0 24px 60px rgba(20,32,26,.10); }
.row .ic { flex: none; width: 116px; height: 116px; border-radius: 34px; display: grid; place-items: center;
  background: #E3F5D3; color: var(--green); }
.row .ic svg { width: 60px; height: 60px; }
.row b { display: block; font-size: 50px; font-weight: 700; letter-spacing: -0.02em; }
.row span { display: block; margin-top: 8px; font-size: 38px; line-height: 1.35; color: #4A534D; }
"""

SVG = {
    "user": '<path d="M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8z"/><path d="M4 21a8 8 0 0 1 16 0"/><path d="M3 3l18 18"/>',
    "phone": '<rect x="6" y="2" width="12" height="20" rx="3"/><path d="M11 18h2"/>',
    "face": '<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/><path d="M9 9v1M15 9v1M12 9v4h-1M9.5 16a3.5 3.5 0 0 0 5 0"/>',
    "spark": '<path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z"/><path d="M19 17l.7 2 2 .7-2 .7-.7 2-.7-2-2-.7 2-.7z"/>',
}


def svg(name: str) -> str:
    return ('<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" '
            f'stroke-linecap="round" stroke-linejoin="round">{SVG[name]}</svg>')


def headline(text: str) -> str:
    return "<br>".join(html.escape(p) for p in text.split("|"))


def page(s: dict, body: str, zoom: float) -> str:
    top, bottom = s["bg"]
    return f"""<!doctype html><html><head><meta charset="utf-8">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400..800&display=block" rel="stylesheet">
<style>{CSS} html {{ zoom: {zoom}; }} body {{ background: linear-gradient(180deg, {top} 0%, {bottom} 70%); }}</style></head>
<body><div class="blob" style="width:900px;height:900px;left:-380px;top:1150px"></div>
<div class="blob" style="width:700px;height:700px;right:-300px;top:420px"></div>{body}</body></html>"""


def pop_html(screen: str, crop: tuple, rotate: float = -1.5) -> str:
    """The crop, enlarged to 1220 wide and centred on where it sits in the phone."""
    x, y, w, h = crop
    width = 1220
    k = width / w
    in_phone = PHONE_TOP + BEZEL + (y + h / 2) * SCALE  # centre of the crop on the canvas
    top = in_phone - h * k / 2
    return (f'<div class="pop" style="top:{top:.0f}px;width:{width}px;height:{h * k:.0f}px;'
            f'transform:translateX(-50%) rotate({rotate}deg)">'
            f'<img src="{screen}" style="width:{1320 * k:.0f}px;left:{-x * k:.0f}px;top:{-y * k:.0f}px"></div>')


def slide_body(s: dict) -> str:
    if s.get("privacy"):
        rows = [
            ("user", "No account, no sign-up", "Open it and start. Nothing to log in to."),
            ("phone", "Stays on your iPhone", "Your plans and journal never leave your phone."),
            ("face", "Face ID lock", "Keep your reflections for your eyes only."),
            ("spark", "AI that runs on-device", "Private summaries on supported iPhones."),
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
           f'<img src="{screen}"><div class="island"></div></div></div>')
    if s.get("pop"):
        out += pop_html(screen, s["pop"]["crop"])
    if s.get("notify"):
        title, body = s["notify"]
        out += (f'<div class="notify" style="top:{PHONE_TOP + 150}px;transform:translateX(-50%) rotate(-1.5deg)">'
                f'<img src="{ICON.as_uri()}"><div style="flex:1"><div class="meta"><span>KINWII</span>'
                f'<span>now</span></div><b>{html.escape(title)}</b><span>{html.escape(body)}</span></div></div>')
    return out


# --- Mock screens --------------------------------------------------------
# Drawn at the phone's 440x956 point size and captured at 3x, like the raw
# simulator captures. Sizes and colours follow mobile/lib/core/theme and the
# widgets named below.

FREE_WRITE = ("Good call with a bakery owner today. She said she'd pay if it saved her the "
              "Sunday admin. I realized I've been pitching the wrong thing. I wasted an hour "
              "polishing the logo. Next time I will ship the ugly version first.")

# What the sort returns for FREE_WRITE: one short first-person line per kind,
# in the person's own words (AiService.sortFreeWrite).
SORTED = [
    ("learning", "I've been pitching the wrong thing. She'd pay to get her Sunday admin back."),
    ("mistake", "I wasted an hour polishing the logo."),
    ("improvement", "Next time, ship the ugly version first."),
]

# EntryKindUi in core/widgets/common.dart: label, Material icon, colour, tint.
KINDS = {
    "learning": ("Learning", "lightbulb_outline", "#2E6B1D", "#F0FBE8"),
    "mistake": ("Mistake", "error_outline", "#9A4508", "#FEF3E2"),
    "improvement": ("Improvement", "trending_up", "#1D4ED8", "#EAF1FE"),
}

MOCK_CSS = """
* { box-sizing: border-box; margin: 0; padding: 0; }
html, body { width: 440px; height: 956px; overflow: hidden; }
body { position: relative; font-family: "Inter", sans-serif; color: #18201B; font-size: 14px;
  line-height: 1.5; -webkit-font-smoothing: antialiased; }
.mi { font-family: "Material Icons"; font-weight: normal; font-style: normal; line-height: 1;
  display: inline-block; white-space: nowrap; font-feature-settings: "liga"; }
.base { position: absolute; inset: 0; width: 440px; }
.toggle { position: absolute; left: 340px; top: 70px; width: 100px; height: 40px; background: #F5F7F3; }
.toggle span { position: absolute; right: 13px; top: 10px; font-size: 14px; font-weight: 500;
  color: #285E19; line-height: 20px; }
.list { position: absolute; left: 0; right: 0; top: 151px; height: 699px; overflow: hidden;
  background: #F5F7F3; }
.inner { padding: 12px 20px 20px; }
.h { font-size: 17px; font-weight: 600; line-height: 1.3; }
.s { margin-top: 4px; color: #4A534D; }
.field { margin-top: 12px; min-height: 308px; padding: 14px 16px; background: #fff;
  border: 1px solid #DCE1D8; border-radius: 12px; font-size: 17px; line-height: 1.65; }
.card { margin-top: 12px; padding: 16px; background: #fff; border-radius: 16px;
  box-shadow: 0 2px 8px rgba(0,0,0,.04); }
.card .t { font-weight: 600; }
.card .d { font-size: 13px; color: #4A534D; }
.item { display: flex; align-items: flex-start; padding: 4px 0; }
.cb { flex: none; width: 48px; height: 40px; display: grid; place-items: center; margin: -4px 0 0 -14px; }
.cb i { width: 18px; height: 18px; border-radius: 2px; background: #357A22; color: #fff;
  display: grid; place-items: center; }
.cb i .mi { font-size: 16px; }
.chip { display: inline-flex; align-items: center; gap: 4px; padding: 6px 10px; border-radius: 99px;
  font-size: 12px; font-weight: 600; line-height: 14px; }
.chip .mi { font-size: 14px; }
.item p { margin-top: 4px; }
.btns { margin-top: 8px; display: flex; align-items: center; justify-content: space-between; }
.discard { padding: 10px 12px; font-weight: 500; color: #285E19; margin-left: -12px; }
.save { padding: 14px 24px; border-radius: 12px; background: #357A22; color: #fff; font-size: 16px;
  font-weight: 600; line-height: 20px; }
"""


def freewrite_screen() -> str:
    """Reflect → Write, free write mode, after the sort (reflection_screen.dart, _FreeWrite)."""
    items = "".join(
        f'<div class="item"><div class="cb"><i><span class="mi">check</span></i></div><div>'
        f'<span class="chip" style="color:{KINDS[k][2]};background:{KINDS[k][3]}">'
        f'<span class="mi">{KINDS[k][1]}</span>{KINDS[k][0]}</span><p>{html.escape(t)}</p></div></div>'
        for k, t in SORTED)
    return f"""<img class="base" src="{(RAW / 'reflect2.png').as_uri()}">
<div class="toggle"><span>Prompts</span></div>
<div class="list"><div class="inner" style="transform:translateY(-{FREE_WRITE_SCROLL}px)">
<div class="h">Write freely about your day.</div>
<div class="s">What happened, what you learned, what went wrong, what you'd change.</div>
<div class="field">{html.escape(FREE_WRITE)}</div>
<div class="card"><div class="t">Suggested on your device</div>
<div class="d">Tap a label to change it. Untick anything that's off.</div>
<div style="height:8px"></div>{items}
<div class="btns"><span class="discard">Discard</span><span class="save">Save 3</span></div></div>
</div></div>"""


FREE_WRITE_SCROLL = 80  # how far the list is scrolled, in points
MOCKS = {"freewrite.png": freewrite_screen}


def render_mocks() -> None:
    for name, body in MOCKS.items():
        src = RAW / f"_{name}.html"
        src.write_text(f"""<!doctype html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@400..800&display=block" rel="stylesheet">
<link href="https://fonts.googleapis.com/icon?family=Material+Icons&display=block" rel="stylesheet">
<style>{MOCK_CSS}</style></head><body>{body()}</body></html>""")
        subprocess.run(
            [CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=3",
             "--window-size=440,956", "--virtual-time-budget=6000",
             f"--screenshot={RAW / name}", src.as_uri()],
            check=True, capture_output=True,
        )
        src.unlink()
        print((RAW / name).relative_to(HERE))


def render(only: set[str] | None = None) -> None:
    render_mocks()
    for size, (w, h) in SIZES.items():
        out = OUT / size
        out.mkdir(parents=True, exist_ok=True)
        if not only:  # drop slides that were renamed or removed, so upload.py sends only these
            ids = {s["id"] for s in SLIDES}
            for old in out.glob("*.png"):
                if old.stem not in ids:
                    old.unlink()
        for s in SLIDES:
            if only and s["id"] not in only:
                continue
            src = out / f"{s['id']}.html"
            src.write_text(page(s, slide_body(s), w / 1320))
            png = out / f"{s['id']}.png"
            subprocess.run(
                [CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=1",
                 f"--window-size={w},{h}", "--virtual-time-budget=6000",
                 f"--screenshot={png}", src.as_uri()],
                check=True, capture_output=True,
            )
            src.unlink()
            print(png.relative_to(HERE))


if __name__ == "__main__":
    render(set(sys.argv[1:]) or None)
