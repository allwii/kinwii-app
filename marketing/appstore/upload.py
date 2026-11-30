"""Upload out/ screenshots to an App Store version's en-US localization.

Replaces every screenshot in the iPhone 6.5" and 6.7"/6.9" sets with out/6.5
and out/6.9, through the Superwall CLI's App Store Connect proxy.

    python3 marketing/appstore/upload.py <appStoreVersionLocalization id>
"""

import hashlib
import json
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

HERE = Path(__file__).parent
SW_APP = "61247"  # the Superwall app whose ASC key signs requests
SETS = {"APP_IPHONE_65": HERE / "out" / "6.5", "APP_IPHONE_67": HERE / "out" / "6.9"}


def asc(verb: str, path: str, *data: str) -> dict:
    args = ["superwall", "asc", verb, path, "--app", SW_APP, "--json"]
    for d in data:
        args += ["-d", d]
    r = subprocess.run(args, capture_output=True, text=True)
    out = json.loads(r.stdout) if r.stdout.strip() else {}
    if "error" in out or r.returncode:
        raise SystemExit(f"{verb} {path} failed: {r.stdout[:600]} {r.stderr[:600]}")
    return out


def main(loc: str) -> None:
    sets = asc("get", f"/v1/appStoreVersionLocalizations/{loc}/appScreenshotSets?include=appScreenshots")
    by_type = {s["attributes"]["screenshotDisplayType"]: s for s in sets["data"]}

    for display, folder in SETS.items():
        s = by_type.get(display)
        if s is None:
            s = asc("post", "/v1/appScreenshotSets", f"screenshotDisplayType={display}",
                    f"appStoreVersionLocalization={loc}")["data"]
            print(f"created set {display}")
        for old in s.get("relationships", {}).get("appScreenshots", {}).get("data") or []:
            asc("delete", f"/v1/appScreenshots/{old['id']}")
        print(f"{display}: cleared")

        for png in sorted(folder.glob("*.png")):
            body = png.read_bytes()
            shot = asc("post", "/v1/appScreenshots", f"fileSize={len(body)}", f"fileName={png.name}",
                       f"appScreenshotSet={s['id']}")["data"]
            for op in shot["attributes"]["uploadOperations"]:
                chunk = body[op["offset"]: op["offset"] + op["length"]]
                req = urllib.request.Request(op["url"], data=chunk, method=op["method"])
                for h in op.get("requestHeaders", []):
                    req.add_header(h["name"], h["value"])
                urllib.request.urlopen(req).read()
            asc("patch", f"/v1/appScreenshots/{shot['id']}", "uploaded=true",
                f"sourceFileChecksum={hashlib.md5(body).hexdigest()}")
            print(f"  {png.name} uploaded")

    # Apple processes each image; report the final state.
    time.sleep(8)
    sets = asc("get", f"/v1/appStoreVersionLocalizations/{loc}/appScreenshotSets?include=appScreenshots")
    for i in sets.get("included", []):
        a = i["attributes"]
        print(a["fileName"], (a.get("assetDeliveryState") or {}).get("state"))


if __name__ == "__main__":
    main(sys.argv[1])
