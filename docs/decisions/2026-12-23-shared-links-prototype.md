# 2026-12-23 Shared code links between places (prototype)

## Status

Prototype implemented on branch `prototype/shared-links` with dummy places. Roblox Studio Script Sync behaviour through Windows junctions is not verified yet. The template's real server code was not migrated in this branch.

## Context

A universe may have several Roblox places (a main place and additional map places). Each place is a separate DataModel with its own `.rbxl` file and its own Studio Script Sync mappings, but places need a single canonical copy of shared modules without hand-copying them or committing symlinks that break on Windows.

## Decision

- Terminology: each unit is a **place**. The root manifest is `places.json`; it replaces the single-place `script-sync.json`.
- Layout: `src/shared/` mirrors Studio service paths; other folders under `src/` are place directories (`src/main`, `src/maps/arena`).
- Manifest entries have `sync` (place-relative folder to Studio path) and `shared` (explicit shared-unit folders). Shared Studio paths are derived from the matching `sync` entry; links mirror the shared path inside the place folder.
- `lune run links` creates real directory links from the manifest, idempotently: Windows directory junctions via `cmd mklink /J`, POSIX directory symlinks via `ln -s`. A real directory/file at a destination is an error and is never replaced. Stale generated links are removed only when they are still links.
- Links are never committed. `links` rewrites a managed block in `.gitignore` listing every link destination; Git on Windows traverses junctions as directories, so this block is required. `links --check` verifies link targets, the `.gitignore` block, Git ignore status and a matching managed exclude block in `selene.toml` (Selene otherwise lints linked copies once per place).
- Generated Wally packages live in `src/shared/` as shared units: ByteNet in `shared/ReplicatedStorage/Packages/ByteNet`, ProfileStore in `shared/ServerScriptService/ServerPackages/ProfileStore.luau`.
- `lune run check` runs `links --check`; formats and lints canonical trees; runs Luau analysis once on canonical shared code and once per place with a per-place sourcemap whose shared nodes point to canonical `src/shared` files; then runs Lune tests.
- This branch keeps only dummy places and dummy shared modules. Existing template code and tests are removed here; migrating the real template is a later task.

## Alternatives considered

- Committing symlinks: unreliable on Windows with `core.symlinks=false`; Git checks them out as text files.
- Copying shared files into each place: copies drift and Studio edits land in copies, breaking the single source of truth.
- Mapping shared folders directly as extra Script Sync roots per place: fewer local artifacts, but more Studio configuration per service and uncertain nested-root behaviour.
- Implicit "all shared folders to all places" or copying Wally packages into every place: less explicit or duplicated; rejected in exchange for explicit manifest entries and shared package units.

## Consequences and verification

- Adding a place or shared unit requires a manifest edit and `lune run links`; links are local generated state.
- Tools must resolve requires to canonical files; sourcemap generation and Selene exclusions are part of the mechanism.
- Verified locally on Windows with Lune 0.10.4: `lune run setup` installed packages, generated five links and blocks; `lune run check` passed on dummy code and `tests/shared_links.spec.luau`; intentional shared type error, place type error, unknown require and Selene warning were detected once at canonical paths; stale-link removal, real-directory conflict refusal and wrong-target relink were exercised; `git check-ignore` and `git status` did not track linked contents.
- Not verified: Studio Script Sync reading/editing/deleting through junctions, gameplay, POSIX symlink creation/removal beyond code inspection, and migrating the template's real server/profile/analytics code. The prototype branch also removed the old template tests.
