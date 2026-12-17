#!/usr/bin/env python3
"""Download the latest saved place through the running Roblox Studio MCP."""
import argparse
import datetime as dt
import gzip
import json
import os
from pathlib import Path
import queue
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import urllib.error
import urllib.parse
import urllib.request

ROOT = Path(__file__).resolve().parents[3]


class StudioMCP:
    def __enter__(self):
        if sys.platform == "win32":
            launcher = Path(os.environ["LOCALAPPDATA"]) / "Roblox" / "mcp.bat"
            command = ["cmd.exe", "/d", "/c", str(launcher)]
        elif sys.platform == "darwin":
            launcher = Path("/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP")
            command = [str(launcher)]
        else:
            raise RuntimeError("Roblox Studio MCP is supported on Windows and macOS")
        if not launcher.is_file():
            raise RuntimeError(f"Roblox Studio MCP launcher not found: {launcher}")
        self.process = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                        stderr=subprocess.DEVNULL, text=True, encoding="utf-8")
        self.lines = queue.Queue()
        threading.Thread(target=self._read, daemon=True).start()
        self.next_id = 0
        try:
            self.request("initialize", {"protocolVersion": "2025-03-26", "capabilities": {},
                                        "clientInfo": {"name": "place-download", "version": "1.0"}})
            self.send({"jsonrpc": "2.0", "method": "notifications/initialized"})
        except Exception:
            self.__exit__(None, None, None)
            raise
        return self

    def _read(self):
        for line in self.process.stdout:
            self.lines.put(line)
        self.lines.put(None)

    def send(self, message):
        self.process.stdin.write(json.dumps(message) + "\n")
        self.process.stdin.flush()

    def request(self, method, params):
        self.next_id += 1
        request_id = self.next_id
        self.send({"jsonrpc": "2.0", "id": request_id, "method": method, "params": params})
        while True:
            try:
                line = self.lines.get(timeout=45)
            except queue.Empty:
                raise RuntimeError("Roblox Studio MCP did not respond within 45 seconds") from None
            if line is None:
                raise RuntimeError("Roblox Studio MCP stopped unexpectedly")
            message = json.loads(line)
            if message.get("id") != request_id:
                continue
            if "error" in message:
                raise RuntimeError(f"MCP {method} failed: {message['error'].get('message', 'unknown error')}")
            return message["result"]

    def tool(self, name, arguments):
        result = self.request("tools/call", {"name": name, "arguments": arguments})
        content = "\n".join(item["text"] for item in result.get("content", []) if item.get("type") == "text")
        if result.get("isError"):
            raise RuntimeError(f"MCP {name} failed: {content}")
        return content

    def cloud(self, studio_id, endpoint, scope):
        for attempt in range(2):
            content = self.tool("open_cloud_invoke", {"studio_id": studio_id, "method": "GET",
                                                     "endpoint": endpoint, "scopes": [scope]})
            header, separator, body = content.partition("\n\n")
            match = re.search(r" -> (\d{3})\b", header)
            if not match or not separator:
                raise RuntimeError("Unexpected Open Cloud response from Studio MCP")
            status = int(match.group(1))
            if status == 401 and attempt == 0:
                continue
            if status != 200:
                raise RuntimeError(f"Open Cloud returned HTTP {status} for {scope}; check Studio MCP permissions")
            return json.loads(body)

    def __exit__(self, *_):
        self.process.stdin.close()
        try:
            self.process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            self.process.terminate()
            self.process.wait(timeout=5)
        self.process.stdout.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--place-id", help="Select this place if several Studio instances are open")
    args = parser.parse_args()
    if args.place_id and not args.place_id.isdigit():
        parser.error("--place-id must be numeric")
    with StudioMCP() as mcp:
        studios = json.loads(mcp.tool("list_roblox_studios", {})).get("studios", [])
        studios = [s for s in studios if s.get("persistedToCloud") and s.get("placeId")
                   and (not args.place_id or str(s["placeId"]) == args.place_id)]
        if len(studios) != 1:
            raise RuntimeError("Open one cloud-saved place in Studio, or select it with --place-id")
        studio = studios[0]
        place = str(studio["placeId"])
        history = mcp.cloud(studio["id"], f"/place-version-history-api/v1/{place}/history?pageSize=100",
                            "universe.place:read")
        versions = [int(v["version"]) for v in history.get("placeVersions", [])
                    if str(v.get("version", "")).isdigit()]
        if not versions:
            raise ValueError("No saved place versions returned")
        version = max(versions)
        info = mcp.cloud(studio["id"], f"/asset-delivery-api/v1/assetId/{place}/version/{version}",
                         "legacy-asset:manage")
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
        with payload.open("rb") as source:
            magic = source.read(4)
        if magic == bytes.fromhex("28b52ffd"):
            if not shutil.which("zstd"):
                raise RuntimeError("zstd executable is required to decompress the download")
            subprocess.run(["zstd", "-d", "-q", str(payload), "-o", str(decoded)], check=True)
        elif magic[:2] == bytes.fromhex("1f8b"):
            with gzip.open(payload, "rb") as source, decoded.open("wb") as out:
                shutil.copyfileobj(source, out)
        else:
            shutil.copyfile(payload, decoded)
        with decoded.open("rb") as source:
            if source.read(8) != b"<roblox!":
                raise ValueError("Downloaded content is not a binary RBXL file")
        # Link atomically, without overwriting an existing snapshot or leaving a partial file.
        os.link(decoded, dest)
    print(f"Saved place {place}, version {version}: {dest} ({dest.stat().st_size} bytes)")


if __name__ == "__main__":
    try:
        main()
    except urllib.error.HTTPError as exc:
        print(f"Download failed: Roblox CDN returned HTTP {exc.code}.", file=sys.stderr)
        sys.exit(1)
    except (OSError, ValueError, RuntimeError, subprocess.CalledProcessError) as exc:
        print(f"Download failed: {type(exc).__name__}: {exc}", file=sys.stderr)
        sys.exit(1)
