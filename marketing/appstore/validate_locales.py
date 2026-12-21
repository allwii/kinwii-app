"""Check marketing/appstore/locales/*.json against App Store Connect limits.

    python3 marketing/appstore/validate_locales.py            # every locale
    python3 marketing/appstore/validate_locales.py de-DE ja   # some

Exits non-zero on any error. Warnings (keyword words repeated from the
name or subtitle, missing URLs) are printed but don't fail.
"""

import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).parent
LOCALES_DIR = HERE / "locales"

# Every App Store Connect metadata locale except en-US (which is metadata.json).
# Source: developer.apple.com/documentation/appstoreconnectapi/
#         managing-metadata-in-your-app-by-using-locale-shortcodes (50 locales).
LOCALES = [
    "ar-SA", "bn-BD", "ca", "zh-Hans", "zh-Hant", "hr", "cs", "da", "nl-NL",
    "en-AU", "en-CA", "en-GB", "fi", "fr-FR", "fr-CA", "de-DE", "el", "gu-IN",
    "he", "hi", "hu", "id", "it", "ja", "kn-IN", "ko", "ms", "ml-IN", "mr-IN",
    "no", "or-IN", "pl", "pt-BR", "pt-PT", "pa-IN", "ro", "ru", "sk", "sl-SI",
    "es-MX", "es-ES", "sv", "ta-IN", "te-IN", "th", "tr", "uk", "ur-PK", "vi",
]

# field -> (max length, unit)
LIMITS = {
    "name": (30, "chars"),
    "subtitle": (30, "chars"),
    "promotionalText": (170, "chars"),
    "keywords": (100, "bytes"),
    "description": (4000, "chars"),
    "whatsNew": (4000, "chars"),
    "subscriptionGroupName": (30, "chars"),  # group display name (customAppName unused)
    "subscriptionName": (30, "chars"),
    "subscriptionDescription": (55, "chars"),
}
REQUIRED = ["locale", *LIMITS]


def length(value: str, unit: str) -> int:
    # Apple counts characters as Unicode scalars after NFC.
    value = unicodedata.normalize("NFC", value)
    return len(value.encode("utf-8")) if unit == "bytes" else len(value)


def words(text: str) -> set[str]:
    return {w.lower() for w in re.findall(r"\w+", text) if len(w) > 1}


def check(locale: str) -> tuple[list[str], list[str]]:
    errors, warnings = [], []
    path = LOCALES_DIR / f"{locale}.json"
    if not path.exists():
        return [f"missing file {path.name}"], []
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        return [f"invalid JSON: {e}"], []

    for field in REQUIRED:
        if not isinstance(data.get(field), str) or not data[field].strip():
            errors.append(f"{field}: missing or empty")
    if errors:
        return errors, warnings
    if data["locale"] != locale:
        errors.append(f"locale field is {data['locale']!r}, file is {locale}")

    for field, (limit, unit) in LIMITS.items():
        n = length(data[field], unit)
        if n > limit:
            errors.append(f"{field}: {n} {unit} > {limit}")
        if data[field] != data[field].strip():
            errors.append(f"{field}: leading/trailing whitespace")

    if not data["name"].startswith("Kinwii"):
        errors.append("name must start with 'Kinwii'")
    if len(data["name"]) < 2:
        errors.append("name too short")

    kw = data["keywords"]
    if ", " in kw or kw.startswith(",") or kw.endswith(",") or ",," in kw:
        errors.append("keywords: no spaces after commas, no empty terms")
    terms = [t for t in kw.split(",")]
    lowered = [t.lower() for t in terms]
    dupes = {t for t in lowered if lowered.count(t) > 1}
    if dupes:
        errors.append(f"keywords: repeated terms {sorted(dupes)}")
    if "kinwii" in kw.lower():
        warnings.append("keywords: contains the app name (wasted bytes)")
    if re.search(r"[<>]", kw):
        errors.append("keywords: contains < or >")
    overlap = words(kw) & words(data["name"] + " " + data["subtitle"])
    if overlap:
        warnings.append(f"keywords repeat words from name/subtitle: {sorted(overlap)}")

    for url in ("https://kinwii.com/terms", "https://kinwii.com/privacy"):
        if url not in data["description"]:
            errors.append(f"description: missing {url}")
    if "Kinwii Pro" not in data["description"]:
        warnings.append("description: 'Kinwii Pro' not mentioned")
    return errors, warnings


def main(argv: list[str]) -> int:
    targets = argv or LOCALES
    extra = sorted(p.stem for p in LOCALES_DIR.glob("*.json") if p.stem not in LOCALES)
    failed = 0
    for loc in targets:
        errors, warnings = check(loc)
        status = "FAIL" if errors else "ok  "
        print(f"{status} {loc}")
        for e in errors:
            print(f"     error: {e}")
        for w in warnings:
            print(f"     warn:  {w}")
        failed += bool(errors)
    if extra and not argv:
        print(f"unexpected locale files: {extra}")
        failed += 1
    print(f"\n{len(targets) - failed}/{len(targets)} locales pass")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
