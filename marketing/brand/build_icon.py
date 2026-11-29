"""Kinwii's app icon: a journal page with today's focus ticked off, tilted a
little, and a kiwi-green pencil writing on the task still to do. Same family as ScanMojo's and
Receit's icons (glass page, tilt, bright glass accent on a brand gradient).

    python3 marketing/brand/build_icon.py

Writes two things:

1. AppIcon.icon, the Icon Composer file iOS 26 uses for Liquid Glass. The
   layers are flat shapes with no shading. The background is the icon's fill,
   not an image, so iOS can draw the glass, dark, clear and tinted looks.
   Groups, top to bottom: pencil (glass body, with a flat band, wood and
   lead), page details (flat), page (glass).
2. Flat 1024 PNGs for older iOS and Android (icon-<look>.svg/.png), with the
   soft shadow and glow drawn in, as Liquid Glass isn't there to add them.

Then copies both into the app: AppIcon.icon to mobile/ios/Runner/ and the
PNGs to mobile/assets/icon/. Run `dart run flutter_launcher_icons` in
mobile/ afterwards to remake the iOS and Android icon sets from the PNGs.
"""
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).parent
MOBILE = HERE.parent.parent / "mobile"

# Page: size, corner radius, tilt and centre on the 1024 canvas.
PW, PH, PR, TILT, PCX, PCY, PS = 300, 380, 52, -6, 454, 508, 1.18
# Pencil: centre and rotation (tip points down and left, onto the open task).
NCX, NCY, NROT = 692, 496, 45

LOOKS = {
    "default": dict(bg=("#A3E070", "#62B53A", "#3A7F1E"), glow=0.30, body="#E2FF9C", band="#A9DB5E", wood="#F7E6C4",
                    paper=("#FFFFFF", "#EEF6E7"), ink="#1E2A17", faint="#CFE0C1", tick="#4E9E2A",
                    shadow=0.30, shade="#173D08"),
    "dark": dict(bg=("#2A4419", "#1A2E0F", "#0C1607"), glow=0.08, body="#A9E66F", band="#6FAE3C", wood="#E9D6B0",
                 paper=("#EEF4E8", "#D6E3CB"), ink="#1E2A17", faint="#BCCDAF", tick="#4E9E2A",
                 shadow=0.5, shade="#000000"),
    # Grey on black: iOS colours it with the person's tint.
    "tinted": dict(bg=("#000000", "#000000", "#000000"), glow=0.0, body="#D9D9D9", band="#9A9A9A", wood="#EDEDED",
                   paper=("#FFFFFF", "#F2F2F2"), ink="#3A3A3A", faint="#C4C4C4", tick="#6E6E6E",
                   shadow=0.0, shade="#000000"),
}


def page_path():
    w, h, r = PW, PH, PR
    return (f"M0,{r} Q0,0 {r},0 H{w - r} Q{w},0 {w},{r} V{h - r} Q{w},{h} {w - r},{h} "
            f"H{r} Q0,{h} 0,{h - r} Z")


def page_details(c):
    """Title, two ticked focus tasks and one still to do."""
    bar = lambda x, y, w, h, colour: (
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{h / 2}" fill="{colour}"/>')
    tick = lambda x, y: (
        f'<path d="M{x},{y + 14} L{x + 13},{y + 27} L{x + 38},{y}" fill="none" stroke="{c["tick"]}" '
        f'stroke-width="17" stroke-linecap="round" stroke-linejoin="round"/>')
    return (bar(48, 60, 124, 32, c["ink"])
            + tick(50, 138) + bar(112, 141, 140, 22, c["faint"])
            + tick(50, 200) + bar(112, 203, 108, 22, c["faint"])
            + f'<circle cx="68" cy="275" r="15" fill="none" stroke="{c["faint"]}" stroke-width="10"/>'
            + bar(112, 264, 92, 22, c["faint"]))


# The pencil, drawn upright with its tip at the bottom: a rounded end, a band,
# then the sharpened wood and the lead.
PENCIL = "M-38,-150 A38,38 0 0 1 38,-150 V92 L0,186 L-38,92 Z"


def pencil_details(c):
    return (f'<rect x="-38" y="-138" width="76" height="30" fill="{c["band"]}"/>'
            f'<path d="M-38,92 L38,92 L0,186 Z" fill="{c["wood"]}" stroke="{c["wood"]}" '
            f'stroke-width="2" stroke-linejoin="round"/>'
            f'<path d="M-14,151.5 L14,151.5 L0,186 Z" fill="{c["ink"]}"/>')


PAGE_T = (f"translate({PCX - PW * PS / 2:.1f},{PCY - PH * PS / 2:.1f}) scale({PS}) "
          f"rotate({TILT} {PW / 2} {PH / 2})")
PENCIL_T = f"translate({NCX},{NCY}) rotate({NROT})"


def layer(body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" '
            f'viewBox="0 0 1024 1024">{body}</svg>\n')


def flat_svg(look):
    c = LOOKS[look]
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
<defs>
<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{c["bg"][0]}"/><stop offset=".55" stop-color="{c["bg"][1]}"/><stop offset="1" stop-color="{c["bg"][2]}"/></linearGradient>
<radialGradient id="glow" cx=".22" cy=".12" r=".75"><stop offset="0" stop-color="#fff" stop-opacity="{c["glow"]}"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
<linearGradient id="paper" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{c["paper"][0]}"/><stop offset="1" stop-color="{c["paper"][1]}"/></linearGradient>
<filter id="soft" x="-30%" y="-30%" width="160%" height="170%"><feDropShadow dx="0" dy="14" stdDeviation="18" flood-color="{c["shade"]}" flood-opacity="{c["shadow"]}"/></filter>
</defs>
<rect width="1024" height="1024" fill="url(#bg)"/><rect width="1024" height="1024" fill="url(#glow)"/>
<g transform="{PAGE_T}" filter="url(#soft)"><path d="{page_path()}" fill="url(#paper)"/>{page_details(c)}</g>
<g transform="{PENCIL_T}" filter="url(#soft)"><path d="{PENCIL}" fill="{c["body"]}"/>{pencil_details(c)}</g>
</svg>'''


def p3(hex_colour):
    """sRGB hex to the display-p3 string Icon Composer writes."""
    def lin(v):
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4

    def enc(v):
        v = min(max(v, 0), 1)
        return v * 12.92 if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055

    r, g, b = (lin(int(hex_colour[i:i + 2], 16) / 255) for i in (1, 3, 5))
    m = ((0.8225, 0.1774, 0.0), (0.0332, 0.9669, 0.0), (0.0171, 0.0724, 0.9108))
    out = [enc(row[0] * r + row[1] * g + row[2] * b) for row in m]
    return "display-p3:" + ",".join(f"{v:.5f}" for v in out) + ",1.00000"


def write_icon_composer():
    d = LOOKS["default"]
    icon = HERE / "AppIcon.icon"
    assets = icon / "Assets"
    assets.mkdir(parents=True, exist_ok=True)
    for old in assets.glob("*.svg"):
        old.unlink()
    (assets / "page.svg").write_text(layer(f'<g transform="{PAGE_T}"><path d="{page_path()}" fill="#FFFFFF"/></g>'))
    (assets / "details.svg").write_text(layer(f'<g transform="{PAGE_T}">{page_details(d)}</g>'))
    (assets / "pencil.svg").write_text(layer(f'<g transform="{PENCIL_T}"><path d="{PENCIL}" fill="{d["body"]}"/></g>'))
    (assets / "pencil-details.svg").write_text(layer(f'<g transform="{PENCIL_T}">{pencil_details(d)}</g>'))
    spec = {
        "fill": {
            "linear-gradient": [p3("#8FD65E"), p3("#3A7F1E")],
            "orientation": {"start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": 1}},
        },
        "fill-specializations": [
            {"appearance": "dark", "value": {"linear-gradient": [p3("#2A4419"), p3("#0C1607")],
                                             "orientation": {"start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": 1}}}},
        ],
        "groups": [
            {
                "layers": [
                    {"image-name": "pencil-details.svg", "name": "pencil details", "glass": False},
                    {"image-name": "pencil.svg", "name": "pencil", "glass": True,
                     "fill-specializations": [{"appearance": "dark", "value": {"solid": p3("#A9E66F")}}]},
                ],
                "shadow": {"kind": "neutral", "opacity": 0.45},
                "translucency": {"enabled": True, "value": 0.3},
            },
            {
                "layers": [{"image-name": "details.svg", "name": "details", "glass": False}],
                "shadow": {"kind": "none", "opacity": 0},
                "translucency": {"enabled": False, "value": 0},
            },
            {
                "layers": [{"image-name": "page.svg", "name": "page", "glass": True,
                            "fill-specializations": [{"appearance": "dark", "value": {"solid": p3("#EEF4E8")}}]}],
                "shadow": {"kind": "layer-color", "opacity": 0.5},
                "translucency": {"enabled": True, "value": 0.15},
            },
        ],
        "supported-platforms": {"squares": "shared"},
    }
    (icon / "icon.json").write_text(json.dumps(spec, indent=2) + "\n")


def render(source, target):
    """Quick Look draws the SVG as WebKit would; the PNG is opaque RGB, as
    the App Store wants."""
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["qlmanage", "-t", "-s", "1024", "-o", tmp, str(source)], check=True, capture_output=True)
        subprocess.run(["sips", "-s", "format", "png", str(Path(tmp) / f"{source.name}.png"),
                        "--out", str(target)], check=True, capture_output=True)
    from PIL import Image
    Image.open(target).convert("RGB").save(target)


def main():
    for look in LOOKS:
        source = HERE / f"icon-{look}.svg"
        source.write_text(flat_svg(look))
        render(source, HERE / f"icon-{look}.png")
    write_icon_composer()
    target = MOBILE / "ios/Runner/AppIcon.icon"
    shutil.rmtree(target, ignore_errors=True)
    shutil.copytree(HERE / "AppIcon.icon", target)
    for look, name in (("default", "app_icon"), ("dark", "app_icon_dark"), ("tinted", "app_icon_tinted")):
        shutil.copy(HERE / f"icon-{look}.png", MOBILE / f"assets/icon/{name}.png")


if __name__ == "__main__":
    main()
