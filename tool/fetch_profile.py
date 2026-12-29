# -*- coding: utf-8 -*-
"""Fetches the active App Store provisioning profile for PackWise via the
App Store Connect API and installs it for xcodebuild manual signing.

Environment variables:
    ASC_KEY_ID / ASC_ISSUER_ID / ASC_PRIVATE_KEY
    BUNDLE_ID (default: com.hikuzawa.packwise)
"""
import base64
import json
import os
import sys
import time
import urllib.error
import urllib.request

import jwt

KEY_ID = os.environ["ASC_KEY_ID"]
ISSUER_ID = os.environ["ASC_ISSUER_ID"]
PRIVATE_KEY = os.environ["ASC_PRIVATE_KEY"]
BUNDLE_ID = os.environ.get("BUNDLE_ID", "com.hikuzawa.packwise")


def token() -> str:
    now = int(time.time())
    return jwt.encode(
        {
            "iss": ISSUER_ID,
            "iat": now,
            "exp": now + 1200,
            "aud": "appstoreconnect-v1",
        },
        PRIVATE_KEY,
        algorithm="ES256",
        headers={"kid": KEY_ID, "typ": "JWT"},
    )


def get(path: str) -> dict:
    last_err = None
    for attempt in range(1, 5):
        req = urllib.request.Request(
            f"https://api.appstoreconnect.apple.com{path}",
            headers={"Authorization": f"Bearer {token()}"},
        )
        try:
            with urllib.request.urlopen(req, timeout=30) as res:
                return json.loads(res.read())
        except urllib.error.HTTPError as e:
            sys.exit(
                f"App Store Connect API returned {e.code}: "
                f"{e.read().decode('utf-8', 'replace')[:300]}"
            )
        except Exception as e:
            last_err = e
            print(f"Network retry {attempt}/4 for {path}: {e}", flush=True)
            time.sleep(attempt * 3)
    sys.exit(f"Failed to contact App Store Connect API after retries: {last_err}")


def install_profile(
    profiles: list[dict],
    bundle_map: dict[str, str],
    bundle_id: str,
    name_hint: str,
) -> tuple[str, str]:
    candidates = []
    for p in profiles:
        attrs = p.get("attributes", {})
        if attrs.get("profileType") != "IOS_APP_STORE":
            continue
        if attrs.get("profileState") != "ACTIVE":
            continue
        rel = p.get("relationships", {}).get("bundleId", {}).get("data") or {}
        if bundle_map.get(rel.get("id")) == bundle_id:
            candidates.append(p)

    target = next(
        (p for p in candidates if p["attributes"]["name"] == name_hint),
        candidates[0] if candidates else None,
    )
    if target is None:
        sys.exit(
            f"{bundle_id} 向けの ACTIVE な IOS_APP_STORE プロファイルが見つかりません。"
        )

    attrs = target["attributes"]
    content = base64.b64decode(attrs["profileContent"])
    uuid = attrs["uuid"]
    name = attrs["name"]

    folder = os.path.expanduser("~/Library/MobileDevice/Provisioning Profiles")
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, f"{uuid}.mobileprovision")
    with open(path, "wb") as f:
        f.write(content)

    print(f"Installed [{bundle_id}]: {name} ({uuid}) -> {path}")
    return name, uuid


def main() -> None:
    payload = get("/v1/profiles?limit=200&include=bundleId")
    profiles = payload.get("data", [])
    bundle_map = {
        item["id"]: item["attributes"]["identifier"]
        for item in payload.get("included", [])
        if item.get("type") == "bundleIds"
    }

    main_name, main_uuid = install_profile(
        profiles, bundle_map, BUNDLE_ID, "PackWise App Store"
    )

    github_env = os.environ.get("GITHUB_ENV")
    if github_env:
        with open(github_env, "a", encoding="utf-8") as f:
            f.write(f"PROFILE_NAME={main_name}\n")
            f.write(f"PROFILE_UUID={main_uuid}\n")


if __name__ == "__main__":
    main()
