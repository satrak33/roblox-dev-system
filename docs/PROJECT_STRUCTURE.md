# Project structure

The default Studio Script Sync mappings are listed in `script-sync.json`:

- `src/ReplicatedStorage` → `ReplicatedStorage`; generated `Packages/ByteNet` is available to both sides.
- `src/StarterPlayer/StarterPlayerScripts` → `StarterPlayer/StarterPlayerScripts`.
- `src/ServerScriptService` → `ServerScriptService`; profile lifecycle, analytics interface, RoClicks adapter and generated server-only ProfileStore live here.
- `src/ReplicatedFirst`, `src/ServerStorage`, `src/StarterGui` and `src/StarterPack` map to the services of the same name.
- `src/StarterPlayer/StarterCharacterScripts` maps to `StarterPlayer/StarterCharacterScripts`.

Run `lune run setup` before syncing. Generated package scripts are ignored by Git; `wally.toml` and `wally.lock` record the dependencies. Models and other non-script place data are not covered by Script Sync.
