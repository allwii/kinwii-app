"""Upload the translated App Store listing and subscription names.

For every marketing/appstore/locales/<locale>.json this creates or updates:
  - the version's appStoreVersionLocalization (description, keywords,
    promotionalText, whatsNew)
  - the editable appInfo's appInfoLocalization (name, subtitle, privacy URL)
  - the "Kinwii Pro" subscriptionGroupLocalization (name)
  - each subscription's subscriptionLocalization (name, description)
All requests go through the Superwall CLI's App Store Connect proxy, like
upload.py. Run validate_locales.py first.

    python3 marketing/appstore/upload_locales.py <appStoreVersion id> --dry-run
    python3 marketing/appstore/upload_locales.py <appStoreVersion id>
    python3 marketing/appstore/upload_locales.py <id> --only de-DE,ja --skip-subscriptions

--dry-run makes GET calls only and prints every POST/PATCH it would send.
--schema-check (with --dry-run) also passes each body to `superwall asc
post|patch --dry-run`, which checks it against Apple's schema and sends nothing.
"""

import argparse
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).parent
LOCALES_DIR = HERE / "locales"
SW_APP = "61247"  # the Superwall app whose ASC key signs requests
APP_ID = "6762843003"
SUBSCRIPTION_GROUP = "22045358"
SUBSCRIPTIONS = {"kinwii_pro_monthly": "6762877454", "kinwii_pro_yearly": "6762878372"}

# Version and app-info states whose metadata can still be edited.
EDITABLE = {"PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED",
            "INVALID_BINARY", "WAITING_FOR_REVIEW"}

VERSION_FIELDS = ["description", "keywords", "promotionalText", "whatsNew"]
INFO_FIELDS = ["name", "subtitle"]


def run(args: list[str]) -> dict:
    r = subprocess.run(args, capture_output=True, text=True)
    out = json.loads(r.stdout) if r.stdout.strip() else {}
    if (isinstance(out, dict) and "error" in out) or r.returncode:
        raise SystemExit(f"{' '.join(args[:4])} failed: {r.stdout[:800]} {r.stderr[:800]}")
    return out


def get(path: str) -> dict:
    return run(["superwall", "asc", "get", path, "--app", SW_APP, "--json"])


def get_all(path: str) -> list[dict]:
    sep = "&" if "?" in path else "?"
    return get(f"{path}{sep}limit=200").get("data", [])


class Writer:
    def __init__(self, dry_run: bool, schema_check: bool):
        self.dry_run, self.schema_check = dry_run, schema_check
        self.counts: dict[str, int] = {}

    def send(self, verb: str, path: str, fields: dict[str, str], label: str) -> None:
        key = f"{verb.upper()} {path.split('/')[2]}"
        self.counts[key] = self.counts.get(key, 0) + 1
        args = ["superwall", "asc", verb, path, "--app", SW_APP, "--json"]
        for k, v in fields.items():
            args += ["-d", f"{k}={v}"]
        if self.dry_run:
            shown = {k: (v if len(v) <= 40 else v[:37].replace("\n", " ") + "...") for k, v in fields.items()}
            print(f"  would {verb.upper()} {path}  [{label}] {json.dumps(shown, ensure_ascii=False)}")
            if self.schema_check:
                run(args + ["--dry-run"])
            return
        run(args)
        print(f"  {verb.upper()} {path}  [{label}] done")


def load_locales(only: set[str] | None) -> dict[str, dict]:
    files = sorted(LOCALES_DIR.glob("*.json"))
    data = {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in files}
    if only:
        missing = only - data.keys()
        if missing:
            raise SystemExit(f"no locale file for {sorted(missing)}")
        data = {k: v for k, v in data.items() if k in only}
    data.pop("en-US", None)  # en-US is metadata.json and is managed by hand
    return data


def changed(current: dict, wanted: dict) -> dict:
    return {k: v for k, v in wanted.items() if (current.get(k) or "") != v}


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("version_id", help="appStoreVersion id (must be editable unless --dry-run)")
    ap.add_argument("--dry-run", action="store_true", help="GET only; print what would be sent")
    ap.add_argument("--schema-check", action="store_true", help="with --dry-run: validate bodies via the CLI")
    ap.add_argument("--only", help="comma-separated locales to upload")
    ap.add_argument("--skip-subscriptions", action="store_true")
    ap.add_argument("--skip-listing", action="store_true")
    a = ap.parse_args()

    # Refuse to run for real if any locale fails validation.
    sys.path.insert(0, str(HERE))
    import validate_locales  # noqa: E402
    locales = load_locales(set(a.only.split(",")) if a.only else None)
    bad = [loc for loc in locales if validate_locales.check(loc)[0]]
    if bad:
        raise SystemExit(f"validate_locales.py fails for {bad}; fix those first")
    print(f"{len(locales)} locale files")

    w = Writer(a.dry_run, a.schema_check)

    if not a.skip_listing:
        version = get(f"/v1/appStoreVersions/{a.version_id}?include=app")["data"]
        attrs = version["attributes"]
        state = attrs.get("appVersionState") or attrs.get("appStoreState")
        app_id = version["relationships"]["app"]["data"]["id"]
        print(f"version {attrs['versionString']} ({state}), app {app_id}")
        if app_id != APP_ID:
            raise SystemExit(f"version belongs to app {app_id}, not Kinwii ({APP_ID})")
        if state not in EDITABLE and attrs.get("appStoreState") not in EDITABLE:
            msg = f"version {attrs['versionString']} is {state}: its metadata can't be edited"
            if not a.dry_run:
                raise SystemExit(msg + ". Create the next version first.")
            print(f"WARNING: {msg} (dry run continues)")

        # The editable appInfo is the one not live on the store.
        infos = get_all(f"/v1/apps/{APP_ID}/appInfos")
        live_states = {"READY_FOR_DISTRIBUTION", "READY_FOR_SALE", "REPLACED_WITH_NEW_INFO"}
        info_state = lambda i: i["attributes"].get("state") or i["attributes"].get("appStoreState")
        editable_infos = [i for i in infos if info_state(i) not in live_states]
        if editable_infos:
            info = editable_infos[0]
        elif a.dry_run:
            info = infos[0]
            print(f"WARNING: no editable appInfo (only {info_state(info)}); a new one appears once "
                  "the next version exists. Dry run uses the live one.")
        else:
            raise SystemExit("no editable appInfo: create the next App Store version first")
        print(f"appInfo {info['id']} ({info_state(info)})")

        # --- appStoreVersionLocalizations
        print("\nappStoreVersionLocalizations")
        existing = {x["attributes"]["locale"]: x for x in
                    get_all(f"/v1/appStoreVersions/{a.version_id}/appStoreVersionLocalizations")}
        for loc, d in locales.items():
            wanted = {k: d[k] for k in VERSION_FIELDS}
            cur = existing.get(loc)
            if cur is None:
                w.send("post", "/v1/appStoreVersionLocalizations",
                       {"locale": loc, **wanted, "appStoreVersion": a.version_id}, loc)
            elif diff := changed(cur["attributes"], wanted):
                w.send("patch", f"/v1/appStoreVersionLocalizations/{cur['id']}", diff, loc)
            else:
                print(f"  {loc}: up to date")

        # --- appInfoLocalizations
        print("\nappInfoLocalizations")
        existing = {x["attributes"]["locale"]: x for x in get_all(f"/v1/appInfos/{info['id']}/appInfoLocalizations")}
        en = existing.get("en-US", {}).get("attributes", {})
        shared = {k: en[k] for k in ("privacyPolicyUrl", "privacyChoicesUrl") if en.get(k)}
        for loc, d in locales.items():
            wanted = {k: d[k] for k in INFO_FIELDS}
            cur = existing.get(loc)
            if cur is None:
                w.send("post", "/v1/appInfoLocalizations",
                       {"locale": loc, **wanted, **shared, "appInfo": info["id"]}, loc)
            elif diff := changed(cur["attributes"], {**wanted, **shared}):
                w.send("patch", f"/v1/appInfoLocalizations/{cur['id']}", diff, loc)
            else:
                print(f"  {loc}: up to date")

    if not a.skip_subscriptions:
        print("\nsubscriptionGroupLocalizations")
        existing = {x["attributes"]["locale"]: x for x in
                    get_all(f"/v1/subscriptionGroups/{SUBSCRIPTION_GROUP}/subscriptionGroupLocalizations")}
        for loc, d in locales.items():
            wanted = {"name": d["subscriptionGroupName"]}
            cur = existing.get(loc)
            if cur is None:
                w.send("post", "/v1/subscriptionGroupLocalizations",
                       {"locale": loc, **wanted, "subscriptionGroup": SUBSCRIPTION_GROUP}, loc)
            elif diff := changed(cur["attributes"], wanted):
                w.send("patch", f"/v1/subscriptionGroupLocalizations/{cur['id']}", diff, loc)
            else:
                print(f"  {loc}: up to date")

        for product, sub_id in SUBSCRIPTIONS.items():
            print(f"\nsubscriptionLocalizations: {product}")
            existing = {x["attributes"]["locale"]: x for x in
                        get_all(f"/v1/subscriptions/{sub_id}/subscriptionLocalizations")}
            for loc, d in locales.items():
                wanted = {"name": d["subscriptionName"], "description": d["subscriptionDescription"]}
                cur = existing.get(loc)
                if cur is None:
                    w.send("post", "/v1/subscriptionLocalizations",
                           {"locale": loc, **wanted, "subscription": sub_id}, loc)
                elif diff := changed(cur["attributes"], wanted):
                    w.send("patch", f"/v1/subscriptionLocalizations/{cur['id']}", diff, loc)
                else:
                    print(f"  {loc}: up to date")

    print("\n" + ("would send" if a.dry_run else "sent") + ": " +
          (", ".join(f"{n} x {k}" for k, n in sorted(w.counts.items())) or "nothing"))


if __name__ == "__main__":
    main()
