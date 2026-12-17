---
name: place-download
description: Download the latest saved Roblox place version through Studio MCP into builds when requested.
---

Run `uv run --no-project python .bb/skills/place-download/download.py` from the repository root with the cloud-saved place open in Roblox Studio. If several places are open, add `--place-id PLACE_ID`. The script starts the local Studio MCP server and uses Studio's granted `universe.place:read` and `legacy-asset:manage` permissions; no separate API key is needed. The command reports the saved version and file path. It fetches a saved cloud version; unsaved Studio changes are excluded. Do not publish or save to Roblox as part of a download. On missing permissions or API errors, report the error and stop. The script needs Python 3.11+ and, for zstd-compressed responses, the `zstd` executable.
