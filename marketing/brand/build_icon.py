"""Kinwii's app icon: a plump crescent moon holding today's three ticks, and a
pencil resting in its curve. Plan, do, reflect, in soft cartoon shapes on a
quiet night green.

    python3 marketing/brand/build_icon.py [--no-install]

Writes two things:

1. AppIcon.icon, the Icon Composer file iOS 26 uses for Liquid Glass. The
   moon, the ticks and the pencil (tip and body) are flat layers that iOS
   renders as glass, in groups (top to bottom): pencil, ticks, moon. The
   background is the icon's fill, not an image, so iOS can draw the default,
   dark, clear and tinted looks.
2. Flat 1024 PNGs for older iOS and Android (icon-<look>.svg/.png), with the
   glass approximated (gradients, a soft sheen and shadow).

Then (unless --no-install) copies both into the app: AppIcon.icon to
mobile/ios/Runner/ and the PNGs to mobile/assets/icon/. Run
`dart run flutter_launcher_icons` in mobile/ afterwards to remake the iOS and
Android icon sets from the PNGs.
"""
import json
import math
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).parent
MOBILE = HERE.parent.parent / "mobile"

MOON_C, R1, BITE, R2 = (452, 548), 286, (136, -104), 266   # moon disc, and the disc bitten out of it
ROUND = 30                                                 # rounds the crescent's horns
TICKS = [(266, 452), (270, 550), (290, 646)]
TICK_SIZE, TICK_W = 66, 27
OFFSET = (63, -56)    # moves the whole glyph; set so it sits centred
PEN_TIP, PEN_ANG, PEN_LEN, PEN_W = (447, 585), -45, 400, 108
CONE, GAP = 128, 14

LOOKS = {
    "default": dict(bg=("#3F7A5A", "#2A5E45", "#173B2C"), glow=0.35, moon=("#FFF6CF", "#F6E7A8"),
                    tick=("#7CCB52", "#4FA332"), body=("#A6E46F", "#72C447"), wood=("#FFE7C2", "#F5D3A0"),
                    sheen=0.5, shadow=0.3, shade="#06180F"),
    # iOS 26 dark: a deeper night behind the same glyph.
    "dark": dict(bg=("#1C3527", "#12271C", "#08140E"), glow=0.12, moon=("#F3E7B4", "#E2D08A"),
                 tick=("#5FAE3C", "#3E8A26"), body=("#94D862", "#62B23C"), wood=("#F2DAB2", "#E4C490"),
                 sheen=0.3, shadow=0.5, shade="#000000"),
    # Greys on black: iOS colours it with the person's tint.
    "tinted": dict(bg=("#000000", "#000000", "#000000"), glow=0.0, moon=("#FFFFFF", "#E8E8E8"),
                   tick=("#6A6A6A", "#5A5A5A"), body=("#D0D0D0", "#BEBEBE"), wood=("#F2F2F2", "#E2E2E2"),
                   sheen=0.0, shadow=0.0, shade="#000000"),
}
# Icon Composer layer colours: (default, dark).
FILLS = {"moon": ("#FBEFBE", "#EBDB9C"), "ticks": ("#62B83E", "#4E9E30"),
         "pencil-body": ("#8FD65C", "#7BC64E"), "pencil-tip": ("#FADDB0", "#EBCFA0")}


def crescent():
    """The moon's disc minus the bite, as one path (no masks, so Icon
    Composer can use it)."""
    (cx, cy), r1, (dx, dy), r2 = MOON_C, R1, BITE, R2
    d = math.hypot(dx, dy)
    ex, ey = dx / d, dy / d
    a = (r1 * r1 - r2 * r2 + d * d) / (2 * d)
    h = math.sqrt(r1 * r1 - a * a)
    p1 = (cx + a * ex - h * ey, cy + a * ey + h * ex)
    p2 = (cx + a * ex + h * ey, cy + a * ey - h * ex)

    def flags(centre, start, end, via):
        ang = lambda q: math.atan2(q[1] - centre[1], q[0] - centre[0])
        span = (ang(end) - ang(start)) % (2 * math.pi)
        through = (ang(via) - ang(start)) % (2 * math.pi) < span
        swept = span if through else 2 * math.pi - span
        return (1 if swept > math.pi else 0), (1 if through else 0)

    l1, s1 = flags((cx, cy), p1, p2, (cx - r1 * ex, cy - r1 * ey))
    l2, s2 = flags((cx + dx, cy + dy), p2, p1, (cx + dx - r2 * ex, cy + dy - r2 * ey))
    return (f"M{p1[0]:.1f},{p1[1]:.1f} A{r1},{r1} 0 {l1} {s1} {p2[0]:.1f},{p2[1]:.1f} "
            f"A{r2},{r2} 0 {l2} {s2} {p1[0]:.1f},{p1[1]:.1f} Z")


def moon(paint):
    # Stroked in its own colour with round joins, which rounds the horns.
    return (f'<path d="{crescent()}" fill="{paint}" stroke="{paint}" stroke-width="{ROUND}" '
            f'stroke-linejoin="round"/>')


def ticks(paint):
    s = TICK_SIZE
    return "".join(
        f'<path d="M{x - s * .5:.1f},{y:.1f} L{x - s * .12:.1f},{y + s * .36:.1f} L{x + s * .5:.1f},{y - s * .32:.1f}" '
        f'fill="none" stroke="{paint}" stroke-width="{TICK_W}" stroke-linecap="round" stroke-linejoin="round"/>'
        for x, y in TICKS)


def _pencil(body):
    return f'<g transform="translate({PEN_TIP[0]},{PEN_TIP[1]}) rotate({PEN_ANG})">{body}</g>'


def pencil_body(paint):
    h, L = PEN_W / 2, PEN_LEN
    return _pencil(f'<path d="M{CONE + GAP},{-h} H{L - h} A{h},{h} 0 0 1 {L - h},{h} H{CONE + GAP} Z" '
                   f'fill="{paint}"/>')


def pencil_tip(paint):
    h = PEN_W / 2
    return _pencil(f'<path d="M10,-4 L{CONE},{-h + 6} L{CONE},{h - 6} L10,4 Z" fill="{paint}" '
                   f'stroke="{paint}" stroke-width="20" stroke-linejoin="round"/>')


def flat_svg(look):
    c = LOOKS[look]
    g = lambda n: (f'<linearGradient id="{n}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{c[n][0]}"/>'
                   f'<stop offset="1" stop-color="{c[n][1]}"/></linearGradient>')
    sheen = f'<path d="{crescent()}" fill="url(#sheen)"/>' if c["sheen"] else ""
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
<defs>
<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{c["bg"][0]}"/><stop offset=".55" stop-color="{c["bg"][1]}"/><stop offset="1" stop-color="{c["bg"][2]}"/></linearGradient>
<radialGradient id="glow" cx=".3" cy=".2" r=".75"><stop offset="0" stop-color="#fff" stop-opacity="{c["glow"]}"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
{"".join(g(n) for n in ("moon", "tick", "body", "wood"))}
<linearGradient id="sheen" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity="{c["sheen"]}"/><stop offset=".5" stop-color="#fff" stop-opacity="0"/></linearGradient>
<filter id="sh" filterUnits="userSpaceOnUse" x="0" y="0" width="1024" height="1024"><feDropShadow dx="0" dy="16" stdDeviation="22" flood-color="{c["shade"]}" flood-opacity="{c["shadow"]}"/></filter>
</defs>
<rect width="1024" height="1024" fill="url(#bg)"/><rect width="1024" height="1024" fill="url(#glow)"/>
<g transform="translate({OFFSET[0]},{OFFSET[1]})">
<g filter="url(#sh)">{moon("url(#moon)")}</g>{sheen}
{ticks("url(#tick)")}
<g filter="url(#sh)">{pencil_body("url(#body)")}{pencil_tip("url(#wood)")}</g>
</g>
</svg>'''


def centred(body):
    return f'<g transform="translate({OFFSET[0]},{OFFSET[1]})">{body}</g>'


def layer(body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" '
            f'viewBox="0 0 1024 1024">{centred(body)}</svg>\n')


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
    icon = HERE / "AppIcon.icon"
    assets = icon / "Assets"
    shutil.rmtree(assets, ignore_errors=True)
    assets.mkdir(parents=True)
    draws = {"moon": moon, "ticks": ticks, "pencil-body": pencil_body, "pencil-tip": pencil_tip}
    for name, draw in draws.items():
        (assets / f"{name}.svg").write_text(layer(draw(FILLS[name][0])))
    lyr = lambda name: {"image-name": f"{name}.svg", "name": name, "glass": True,
                        "fill-specializations": [{"appearance": "dark", "value": {"solid": p3(FILLS[name][1])}}]}
    group = lambda names, translucency: {
        "layers": [lyr(n) for n in names],
        "shadow": {"kind": "neutral", "opacity": 0.5},
        "translucency": {"enabled": True, "value": translucency},
    }
    diagonal = {"start": {"x": 0.2, "y": 0}, "stop": {"x": 0.8, "y": 1}}
    spec = {
        "fill": {"linear-gradient": [p3("#3F7A5A"), p3("#173B2C")], "orientation": diagonal},
        "fill-specializations": [
            {"appearance": "dark", "value": {"linear-gradient": [p3("#1C3527"), p3("#08140E")],
                                             "orientation": diagonal}},
        ],
        "groups": [group(["pencil-tip", "pencil-body"], 0.15), group(["ticks"], 0.1), group(["moon"], 0.25)],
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


def main(install):
    for look in LOOKS:
        source = HERE / f"icon-{look}.svg"
        source.write_text(flat_svg(look))
        render(source, HERE / f"icon-{look}.png")
    write_icon_composer()
    if not install:
        return
    target = MOBILE / "ios/Runner/AppIcon.icon"
    shutil.rmtree(target, ignore_errors=True)
    shutil.copytree(HERE / "AppIcon.icon", target)
    for look, name in (("default", "app_icon"), ("dark", "app_icon_dark"), ("tinted", "app_icon_tinted")):
        shutil.copy(HERE / f"icon-{look}.png", MOBILE / f"assets/icon/{name}.png")


if __name__ == "__main__":
    main(install="--no-install" not in sys.argv)
