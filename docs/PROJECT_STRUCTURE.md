# Project structure

The default Studio Script Sync mappings are listed in `script-sync.json`:

- `src/ReplicatedStorage` → `ReplicatedStorage`; generated `Packages/ByteNet` is available to both sides.
- `src/ServerScriptService` → `ServerScriptService`; profile lifecycle, analytics interface, RoClicks adapter and generated server-only ProfileStore live here.
- `src/ReplicatedFirst` and `src/ServerStorage` map to the services of the same name.

Add entries for other Studio folders, such as `StarterPlayer/StarterPlayerScripts`, when your place uses them.

Run `lune run setup` before syncing. Generated package scripts are ignored by Git; `wally.toml` and `wally.lock` record the dependencies. Models and other non-script place data are not covered by Script Sync.
