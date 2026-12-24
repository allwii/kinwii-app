#!/usr/bin/env python3
"""Puts Kinwii on Google Play through the Play Developer API, in one edit: every language's listing
(listings/<Play language>.json), the icon, feature graphic and phone screenshots (graphics/, out/phone/,
on the default en-US listing; other languages show those), the app bundle, and a production release
with each language's release notes.

    python3 marketing/play/upload.py                 # rehearsal: Play checks everything, the edit is thrown away
    python3 marketing/play/upload.py --commit        # kept; the production release stays a draft
    python3 marketing/play/upload.py --commit --submit   # kept, and the release goes to production (sent for review)
    python3 marketing/play/upload.py --release-only --commit --submit   # only the new bundle and its release notes
    python3 marketing/play/upload.py --listings-only --commit   # text and graphics only

The key is the Allvii service account's JSON in ~/.config/scanmojo (never in the repo); it has access to
Kinwii too. Needs google-auth and requests. Build the bundle first:
    cd mobile && flutter build appbundle --release --dart-define-from-file=dart_defines.json
"""
import glob, json, os, re, sys, time

import google.auth.transport.requests
import requests
from google.oauth2 import service_account

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
PACKAGE = "com.allvii.kinwii"
API = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}"
UPLOAD = f"https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/{PACKAGE}"
BUNDLE = os.path.join(ROOT, "mobile/build/app/outputs/bundle/release/app-release.aab")
DEFAULT = "en-US"


def key_file():
    found = [f for f in glob.glob(os.path.expanduser("~/.config/scanmojo/*.json"))
             if json.load(open(f)).get("type") == "service_account" and not os.path.basename(f).startswith("firebase-")]
    if len(found) != 1:
        sys.exit("Expected one service account key in ~/.config/scanmojo, found %d" % len(found))
    return found[0]


def session():
    creds = service_account.Credentials.from_service_account_file(
        key_file(), scopes=["https://www.googleapis.com/auth/androidpublisher"])
    creds.refresh(google.auth.transport.requests.Request())
    s = requests.Session()
    s.headers["Authorization"] = "Bearer " + creds.token
    return s


def call(s, method, url, **kw):
    for attempt in range(5):
        r = s.request(method, url, timeout=kw.pop("timeout", 120) if attempt == 0 else 300, **kw)
        if r.status_code < 500 or attempt == 4:
            break
        time.sleep(2 ** attempt * 3)
    if not r.ok:
        raise RuntimeError(f"{method} {url.split(PACKAGE)[-1]}: {r.status_code} {r.text[:400]}")
    return r.json() if r.text else {}


def upload_file(s, url, path, content_type, timeout=120):
    with open(path, "rb") as f:
        data = f.read()
    return call(s, "POST", url, data=data, headers={"Content-Type": content_type}, timeout=timeout)


def version_code():
    pubspec = open(os.path.join(ROOT, "mobile/pubspec.yaml")).read()
    name, code = re.search(r"^version:\s*([\d.]+)\+(\d+)", pubspec, re.M).groups()
    return name, int(code)


def main():
    commit = "--commit" in sys.argv
    submit = "--submit" in sys.argv
    listings_only = "--listings-only" in sys.argv
    release_only = "--release-only" in sys.argv
    s = session()
    edit = call(s, "POST", f"{API}/edits")["id"]
    E = f"{API}/edits/{edit}"
    try:
        listings = {os.path.basename(f)[:-5]: json.load(open(f)) for f in sorted(glob.glob(f"{HERE}/listings/*.json"))}
        skipped = []
        for lang, d in ([] if release_only else listings.items()):
            body = {"language": lang, "title": d["title"], "shortDescription": d["short"], "fullDescription": d["full"]}
            try:
                call(s, "PUT", f"{E}/listings/{lang}", json=body)
            except RuntimeError as e:
                skipped.append((lang, str(e)[:160]))
        if not release_only:
            print(f"listings: {len(listings) - len(skipped)} set" + "".join(f"\n  skipped {l}: {m}" for l, m in skipped))
            set_graphics(s, edit, E, listings, skipped)
        if not listings_only:
            release(s, edit, E, listings, skipped, submit)

        if commit:
            call(s, "POST", f"{E}:commit")
            print("committed")
        else:
            call(s, "POST", f"{E}:validate")
            call(s, "DELETE", E)
            print("validated, edit thrown away (rehearsal)")
    except Exception:
        s.delete(E)
        raise


def set_graphics(s, edit, E, listings, skipped):
    shots = sorted(glob.glob(f"{HERE}/out/phone/*.png"))
    if not shots:  # never clear the store's screenshots with nothing to put back
        raise SystemExit("no screenshots in out/phone: run build.py first")
    # Graphics on the default listing; other languages fall back to them.
    for kind, path in (("icon", f"{HERE}/graphics/icon-512.png"),
                       ("featureGraphic", f"{HERE}/graphics/feature-1024x500.png")):
        call(s, "DELETE", f"{E}/listings/{DEFAULT}/{kind}")
        upload_file(s, f"{UPLOAD}/edits/{edit}/listings/{DEFAULT}/{kind}", path, "image/png")
    unsupported = {l for l, _ in skipped}
    for lang in listings:  # clear old per-language screenshots, then the default set
        if lang != DEFAULT and lang not in unsupported:
            call(s, "DELETE", f"{E}/listings/{lang}/phoneScreenshots")
    call(s, "DELETE", f"{E}/listings/{DEFAULT}/phoneScreenshots")
    for p in shots:
        upload_file(s, f"{UPLOAD}/edits/{edit}/listings/{DEFAULT}/phoneScreenshots", p, "image/png")
    print(f"graphics: icon, feature graphic, {len(shots)} phone screenshots")


def release(s, edit, E, listings, skipped, submit):
    name, code = version_code()
    b = upload_file(s, f"{UPLOAD}/edits/{edit}/bundles?uploadType=media", BUNDLE,
                    "application/octet-stream", timeout=900)
    assert b["versionCode"] == code, (b, code)
    print(f"bundle: {name} ({code})")
    notes = [{"language": l, "text": d["release_notes"]} for l, d in listings.items()
             if l not in {x for x, _ in skipped}]
    release = {"name": f"{name} ({code})", "versionCodes": [str(code)],
               "status": "completed" if submit else "draft", "releaseNotes": notes}
    call(s, "PUT", f"{E}/tracks/production", json={"track": "production", "releases": [release]})
    print(f"production release: {release['name']}, {release['status']}")


if __name__ == "__main__":
    main()
