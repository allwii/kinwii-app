"""Kinwii's app icon: a bold white K on kiwi green. Its stem is a notepad
with three ticks (today's focus, done), its upper arm a pencil whose tip
rests on the pad, and its leg ends at a crescent moon (the evening
reflection): plan, do, reflect. In the style of Apple's own icons: a single glyph made of
tools on a bright gradient.

    python3 marketing/brand/build_icon.py [--no-install]

Writes two things:

1. AppIcon.icon, the Icon Composer file iOS 26 uses for Liquid Glass. Each
   stroke is its own flat white layer, so the system stacks them as glass;
   the ticks are a flat green layer on the pad.
   The background is the icon's fill, not an image, so iOS can draw the
   default, dark, clear and tinted looks. Groups, top to bottom: pencil,
   leg, moon, notepad (ticks over the glass pad).
2. Flat 1024 PNGs for older iOS and Android (icon-<look>.svg/.png), with the
   soft shadow and glow drawn in, as Liquid Glass isn't there to add them.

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

W = 104            # stroke width
SCALE = 1.1        # the whole K, about the centre
OFFSET = (-26, -24)  # nudge so the K and moon together sit centred
GAP = 20           # the cuts that mark the pencil's tip and band
TOP, BOTTOM = 262, 762
STEM_X = 360       # centre of the stem's right-hand stroke width
PAD_W, PAD_R = 156, 40   # the notepad grows left from the stem's right edge
TIP = (STEM_X + W / 2 + 10, 566)   # pencil tip, just touching the stem
END = (690, 300)                   # centre of the pencil's rounded end (45 degrees)
LEG_FROM = 0.6                     # where on the pencil the leg starts (0 tip, 1 end)
LEG_TO = (716, BOTTOM - W / 2)
MOON = (88, 26)    # crescent radius, and how far past LEG_TO (down the leg) it sits

LOOKS = {
    "default": dict(bg=("#9BE36A", "#5DBB34", "#2F8A22"), glow=0.28, glyph=("#FFFFFF", "#F1FAEA"), tick="#3E9A24",
                    shadow=0.28, shade="#123A06"),
    # iOS 26 dark: the glyph takes the colour, the background goes near black.
    "dark": dict(bg=("#1F3214", "#14230C", "#0A1306"), glow=0.06, glyph=("#B7F08A", "#78C850"), tick="#1E3A10",
                 shadow=0.5, shade="#000000"),
    # White on black: iOS colours it with the person's tint.
    "tinted": dict(bg=("#000000", "#000000", "#000000"), glow=0.0, glyph=("#FFFFFF", "#E6E6E6"), tick="#6E6E6E",
                   shadow=0.0, shade="#000000"),
}


def stem(paint):
    """The notepad: a rounded rectangle, its right edge where the K's stem
    stroke would be."""
    r = STEM_X + W / 2
    return (f'<rect x="{r - PAD_W}" y="{TOP}" width="{PAD_W}" height="{BOTTOM - TOP}" '
            f'rx="{PAD_R}" fill="{paint}"/>')


def ticks(colour):
    x = STEM_X + W / 2 - PAD_W + 40
    return "".join(
        f'<path d="M{x},{y + 4} L{x + 22},{y + 26} L{x + 62},{y - 18}" fill="none" stroke="{colour}" '
        f'stroke-width="20" stroke-linecap="round" stroke-linejoin="round"/>'
        for y in (TOP + 120, TOP + 250, TOP + 380))


def _leg_line():
    """Start of the leg (under the pencil), the moon's centre, and the unit
    vector down the leg."""
    (tx, ty), (ex, ey) = TIP, END
    sx, sy = tx + (ex - tx) * LEG_FROM, ty + (ey - ty) * LEG_FROM
    dx, dy = LEG_TO[0] - 6 - sx, LEG_TO[1] - 10 - sy
    n = math.hypot(dx, dy)
    ux, uy = dx / n, dy / n
    r, past = MOON
    return (sx, sy), (LEG_TO[0] + ux * past, LEG_TO[1] + uy * past), (ux, uy)


def leg(paint):
    """The leg stops a cut short of the moon."""
    (sx, sy), (mx, my), (ux, uy) = _leg_line()
    back = MOON[0] + GAP + W / 2
    return (f'<path d="M{sx:.1f},{sy:.1f} L{mx - ux * back:.1f},{my - uy * back:.1f}" fill="none" '
            f'stroke="{paint}" stroke-width="{W}" stroke-linecap="round"/>')


def moon(paint):
    """A crescent opening to the upper right: the moon's disc minus a smaller
    disc set up and to the right, drawn as one path (no masks, so Icon
    Composer can use it)."""
    _, (cx, cy), _ = _leg_line()
    r1, r2, (ox, oy) = MOON[0], MOON[0] * 0.8, (40, -34)
    dx, dy = ox, oy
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
        sweep = 1 if through else 0
        swept = span if through else 2 * math.pi - span
        return (1 if swept > math.pi else 0), sweep

    far = (cx - r1 * ex, cy - r1 * ey)                       # the moon's lower-left edge
    inner = (cx + dx - r2 * ex, cy + dy - r2 * ey)           # the bite's edge nearest the centre
    l1, s1 = flags((cx, cy), p1, p2, far)
    l2, s2 = flags((cx + dx, cy + dy), p2, p1, inner)
    path = (f"M{p1[0]:.1f},{p1[1]:.1f} A{r1},{r1} 0 {l1} {s1} {p2[0]:.1f},{p2[1]:.1f} "
            f"A{r2:.1f},{r2:.1f} 0 {l2} {s2} {p1[0]:.1f},{p1[1]:.1f} Z")
    return f'<path d="{path}" fill="{paint}"/>'


def pencil(paint):
    """Drawn along +x from the tip, then rotated into place: the sharpened
    cone, a cut, the body, a cut, the rounded end."""
    (tx, ty), (ex, ey) = TIP, END
    length = math.hypot(ex - tx, ey - ty) + W / 2
    angle = math.degrees(math.atan2(ey - ty, ex - tx))
    h, cone = W / 2, 118
    band = length - 96
    shapes = (
        f'<path d="M10,-6 Q0,0 10,6 L{cone},{h} L{cone},{-h} Z"/>',
        f'<rect x="{cone + GAP}" y="{-h}" width="{band - cone - 2 * GAP}" height="{W}"/>',
        f'<path d="M{band},{-h} H{length - h} A{h},{h} 0 0 1 {length - h},{h} H{band} Z"/>',
    )
    return (f'<g transform="translate({tx},{ty}) rotate({angle:.2f})" fill="{paint}">'
            f'{"".join(shapes)}</g>')


GLYPH_T = f"translate({512 + OFFSET[0]},{512 + OFFSET[1]}) scale({SCALE}) translate(-512,-512)"


def layer(body):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" '
            f'viewBox="0 0 1024 1024"><g transform="{GLYPH_T}">{body}</g></svg>\n')


def flat_svg(look):
    c = LOOKS[look]
    g = "url(#glyph)"
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
<defs>
<linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{c["bg"][0]}"/><stop offset=".55" stop-color="{c["bg"][1]}"/><stop offset="1" stop-color="{c["bg"][2]}"/></linearGradient>
<radialGradient id="glow" cx=".22" cy=".12" r=".75"><stop offset="0" stop-color="#fff" stop-opacity="{c["glow"]}"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>
<linearGradient id="glyph" x1="0" y1="0" x2="0" y2="1024" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="{c["glyph"][0]}"/><stop offset="1" stop-color="{c["glyph"][1]}"/></linearGradient>
<filter id="soft" filterUnits="userSpaceOnUse" x="0" y="0" width="1024" height="1024"><feDropShadow dx="0" dy="12" stdDeviation="16" flood-color="{c["shade"]}" flood-opacity="{c["shadow"]}"/></filter>
</defs>
<rect width="1024" height="1024" fill="url(#bg)"/><rect width="1024" height="1024" fill="url(#glow)"/>
<g filter="url(#soft)"><g transform="{GLYPH_T}">{stem(g)}{ticks(c["tick"])}</g></g>
<g filter="url(#soft)"><g transform="{GLYPH_T}">{leg(g)}</g></g>
<g filter="url(#soft)"><g transform="{GLYPH_T}">{moon(g)}</g></g>
<g filter="url(#soft)"><g transform="{GLYPH_T}">{pencil(g)}</g></g>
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
    icon = HERE / "AppIcon.icon"
    assets = icon / "Assets"
    shutil.rmtree(assets, ignore_errors=True)
    assets.mkdir(parents=True)
    for name, draw in (("pad", stem), ("leg", leg), ("moon", moon), ("pencil", pencil)):
        (assets / f"{name}.svg").write_text(layer(draw("#FFFFFF")))
    (assets / "ticks.svg").write_text(layer(ticks(LOOKS["default"]["tick"])))
    vertical = {"start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": 1}}
    group = lambda name: {
        "layers": [{"image-name": f"{name}.svg", "name": name, "glass": True,
                    "fill-specializations": [{"appearance": "dark", "value": {"solid": p3("#A6E878")}}]}],
        "shadow": {"kind": "neutral", "opacity": 0.4},
        "translucency": {"enabled": True, "value": 0.2},
    }
    notepad = group("pad")
    notepad["layers"].insert(0, {
        "image-name": "ticks.svg", "name": "ticks", "glass": False,
        "fill-specializations": [{"appearance": "dark", "value": {"solid": p3(LOOKS["dark"]["tick"])}}]})
    spec = {
        "fill": {"linear-gradient": [p3("#8FDC5E"), p3("#2F8A22")], "orientation": vertical},
        "fill-specializations": [
            {"appearance": "dark", "value": {"linear-gradient": [p3("#1F3214"), p3("#0A1306")],
                                             "orientation": vertical}},
        ],
        "groups": [group("pencil"), group("leg"), group("moon"), notepad],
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
