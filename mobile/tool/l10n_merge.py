"""Merge lib/l10n/parts/*.json (English strings per feature area) into
lib/l10n/app_en.arb, then run `flutter gen-l10n`.

Each part is an ARB-style JSON object: "key": "text" plus optional
"@key": {"description": ..., "placeholders": {...}}. Keys must be unique
across parts. Safe to run any time, by anyone.
"""
import json, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
L10N = ROOT / "lib" / "l10n"

base = {
    "@@locale": "en",
    "appTitle": "Kinwii",
    "@appTitle": {"description": "App name. Never translate."},
}
seen = {k: "base" for k in base}
for part in sorted((L10N / "parts").glob("*.json")):
    data = json.loads(part.read_text())
    for k, v in data.items():
        if k in seen and not k.startswith("@@"):
            sys.exit(f"duplicate key {k} in {part.name} (also in {seen[k]})")
        seen[k] = part.name
        base[k] = v
(L10N / "app_en.arb").write_text(json.dumps(base, ensure_ascii=False, indent=2) + "\n")
r = subprocess.run(["flutter", "gen-l10n"], cwd=ROOT, capture_output=True, text=True)
print((r.stdout + r.stderr).strip()[-2000:] or "ok")
sys.exit(r.returncode)
