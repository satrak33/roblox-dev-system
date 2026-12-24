# Project structure (shared-links prototype)

`places.json` is the source of truth for places and shared units. It replaces the single-place `script-sync.json`.

- `src/shared/` - canonical shared code laid out by Studio service path, e.g. `ReplicatedStorage/Shared`, `ReplicatedStorage/Packages`, `ServerScriptService/Shared`, `ServerScriptService/ServerPackages`. Generated Wally packages are copied here by `setup`, not tracked by Git. `ServerScriptService/Shared` holds the template server modules: `Analytics`, `RoClicksAdapter`, `PlayerProfiles` and `ProfileConfig`.
- `src/main/` - dummy main place with its own synced source folders (`ReplicatedStorage`, `ServerScriptService`, `StarterPlayerScripts` mapped to Studio's `StarterPlayer/StarterPlayerScripts`) and `Bootstrap.server.luau`.
- `src/maps/arena/` - dummy map place with its own source folders (`ReplicatedStorage`, `StarterPlayerScripts` mapped to Studio's `StarterPlayer/StarterPlayerScripts`).
- Generated directory junctions (Windows) or symlinks (POSIX) inside place folders point into `src/shared/`. They are created by `lune run links` and ignored by Git; do not edit them as independent files.

Each `places.json` entry has:

- `sync`: place-relative directory → Studio path, mirroring Studio Script Sync mappings.
- `shared`: explicit list of `src/shared` folders linked into that place at the matching relative path.

The dummy places demonstrate:

- `main` gets `ReplicatedStorage/Shared`, generated `ReplicatedStorage/Packages`, `ServerScriptService/Shared` and generated `ServerScriptService/ServerPackages`.
- `maps/arena` gets `ReplicatedStorage/Shared` and `ReplicatedStorage/Packages`, but not server packages.

`lune run check` analyzes the canonical `src/shared` tree and each place separately, with shared nodes in each place sourcemap pointing at the canonical files. `selene.toml` and `.gitignore` contain managed blocks written by `lune run links`. See [SHARED_LINKS_PROTOTYPE.md](SHARED_LINKS_PROTOTYPE.md) and [the decision record](decisions/2026-12-23-shared-links-prototype.md).
