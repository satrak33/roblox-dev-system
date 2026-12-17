# Project structure

The default Studio Script Sync mappings are listed in `script-sync.json`:

- `src/shared` → `ReplicatedStorage`; generated `Packages/ByteNet` is available to both sides.
- `src/client` → `StarterPlayer/StarterPlayerScripts`.
- `src/server` → `ServerScriptService`; profile lifecycle, analytics interface, RoClicks adapter and generated server-only ProfileStore live here.

Run `lune run setup` before syncing. Generated package scripts are ignored by Git; `wally.toml` and `wally.lock` record the dependencies. Models and other non-script place data are not covered by Script Sync.
