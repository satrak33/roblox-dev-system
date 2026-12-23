# Architecture

Studio Script Sync maps shared, client and server directories as described in README. In the shared-links prototype (see `docs/decisions/2026-12-23-shared-links-prototype.md`), canonical shared code lives in `src/shared/`, each Roblox place has its own folder under `src/`, and `places.json` drives generated local links and per-place sourcemaps. Setup copies the pinned ByteNet and ProfileStore scripts into `src/shared/`; verify the mapping in Studio. Other Wally packages are not automatically imported.

Server-authoritative actions and remote validation are required when networking is added. Studio Script Sync covers scripts and folders only; models and other place data need separate storage and versioning.

ProfileStore sessions and profile data stay on the server. Studio uses mock storage by default, and store names are configurable per environment. The analytics interface is dormant; RoClicks is the intended future backend, with setup and SDK limitations documented in ANALYTICS.md.

React Lua and ReactRoblox are the chosen GUI framework and renderer. Their pinned Wally dependencies are installed locally, but are not yet imported into the Script Sync tree; that integration must preserve package dependencies and be verified in Studio before UI code relies on them. Profile data remains server-only.
