#!/usr/bin/env python3
"""Download the latest saved Roblox place using an Open Cloud API key."""
import argparse
import datetime as dt
import gzip
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import urllib.error
import urllib.parse
import urllib.request

ROOT = Path(__file__).resolve().parents[3]


def settings():
    values = {}
    env_file = ROOT / ".env"
    if env_file.exists():
        for line in env_file.read_text(encoding="utf-8-sig").splitlines():
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                key, value = line.split("=", 1)
                values[key.strip()] = value.strip().strip('"').strip("'")
    values.update(os.environ)
    return values


def get_json(url, key):
    request = urllib.request.Request(url, headers={"x-api-key": key, "Accept": "application/json"})
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def main():
    config = settings()
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--place-id", default=config.get("ROBLOX_PLACE_ID"))
    args = parser.parse_args()
    if not args.place_id or not str(args.place_id).isdigit():
        parser.error("Provide a numeric --place-id or ROBLOX_PLACE_ID")
    key = config.get("ROBLOX_PLACE_DOWNLOAD_API_KEY")
    if not key:
        parser.error("Set ROBLOX_PLACE_DOWNLOAD_API_KEY in .env or the environment")
    place = str(args.place_id)
    history = get_json(f"https://apis.roblox.com/place-version-history-api/v1/{place}/history?pageSize=100", key)
    versions = [int(v["version"]) for v in history.get("placeVersions", []) if str(v.get("version", "")).isdigit()]
    if not versions:
        raise ValueError("No saved place versions returned")
    version = max(versions)
    info = get_json(f"https://apis.roblox.com/asset-delivery-api/v1/assetId/{place}/version/{version}", key)
    location = info.get("location", "")
    url = urllib.parse.urlsplit(location)
    if url.scheme != "https" or not (url.hostname or "").endswith(".rbxcdn.com"):
        raise ValueError("Unexpected asset download host")
    dest_dir = ROOT / "builds"
    dest_dir.mkdir(exist_ok=True)
    stamp = dt.datetime.now(dt.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    dest = dest_dir / f"place-{place}-v{version}-{stamp}.rbxl"
    with tempfile.TemporaryDirectory(dir=dest_dir) as temp:
        payload = Path(temp) / "payload"
        decoded = Path(temp) / "place.rbxl"
        with urllib.request.urlopen(urllib.request.Request(location, headers={"Accept-Encoding": "gzip"}), timeout=120) as response, payload.open("wb") as out:
            shutil.copyfileobj(response, out)
        with payload.open("rb") as f:
            magic = f.read(4)
        if magic == bytes.fromhex("28b52ffd"):
            if not shutil.which("zstd"):
                raise RuntimeError("zstd executable is required to decompress the download")
            subprocess.run(["zstd", "-d", "-q", str(payload), "-o", str(decoded)], check=True)
        elif magic[:2] == bytes.fromhex("1f8b"):
            with gzip.open(payload, "rb") as src, decoded.open("wb") as out:
                shutil.copyfileobj(src, out)
        else:
            shutil.copyfile(payload, decoded)
        with decoded.open("rb") as f:
            if f.read(8) != b"<roblox!":
                raise ValueError("Downloaded content is not a binary RBXL file")
        with decoded.open("rb") as src, dest.open("xb") as out:
            shutil.copyfileobj(src, out)
    print(f"Saved place {place}, version {version}: {dest} ({dest.stat().st_size} bytes)")


if __name__ == "__main__":
    try:
        main()
    except urllib.error.HTTPError as exc:
        print(f"Roblox API returned HTTP {exc.code}; check the key and place access.", file=sys.stderr)
        sys.exit(1)
    except (OSError, ValueError, RuntimeError, subprocess.CalledProcessError) as exc:
        print(f"Download failed: {type(exc).__name__}: {exc}", file=sys.stderr)
        sys.exit(1)
