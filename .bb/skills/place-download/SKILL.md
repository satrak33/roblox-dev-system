---
name: place-download
description: Download the latest saved Roblox place version through Open Cloud into builds when requested.
---

Run `uv run --no-project python .bb/skills/place-download/download.py --place-id PLACE_ID` from the repository root. Use the open Studio place ID or `ROBLOX_PLACE_ID`. Configure `ROBLOX_PLACE_DOWNLOAD_API_KEY` privately in the environment or root `.env`; it needs `universe.place:read` and `legacy-asset:manage` for the place. Do not print or request keys in chat. The command reports the saved version and file path. It fetches a saved cloud version; unsaved Studio changes are excluded. Do not publish or save to Roblox as part of a download. On missing credentials or API errors, report the error and stop. For zstd-compressed responses, install the `zstd` command separately.
