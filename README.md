<p align="center" id="top">
  🎮 &nbsp; 🐘 &nbsp; 🐟
</p>

<h1 align="center">Roblox Development System</h1>

<p align="center">
  My personal foundation for building Roblox games with thoughtful design,<br>
  focused AI agents, and a workflow that keeps the project in sync.
</p>

<p align="center">
  <strong>Roblox Studio</strong> · <strong>Luau</strong> · <strong>BB</strong>
</p>

## `🧭` Table of Contents

- [🎮┃Project](#project)
- [🧰┃Requirements](#requirements)
- [🔮┃Installation](#installation)
- [🔄┃Studio Sync](#studio-sync)
- [📚┃Game Documentation](#game-documentation)
- [📦┃Place Snapshots](#place-snapshots)
- [🐘┃Agent Workflow](#agent-workflow)
- [🫧┃BB Setup](#bb-setup)
- [✅┃Checks](#checks)
- [💽┃Structure](#structure)
- [📜┃License](#license)

<a id="project"></a>
## `🎮` Project [🔼](#top)

This is my personal starting point for Roblox development: a reusable repository template that brings game design, implementation, review, and project memory together. It is designed for use with BB, Roblox Studio, and shared game documentation in Plane.

> **Shared-links layout:** the template shares code between Roblox places with canonical files in `src/shared/`, per-place folders under `src/` (the repository starts with the `main` and `maps/arena` examples) and `places.json`, which drives local junctions/symlinks and per-place sourcemaps (`lune run setup` / `lune run links`). The template's ProfileStore player profiles, analytics interface, RoClicks adapter, profile config and server bootstrap live under `src/shared/ServerScriptService/Shared/`; setup copies React Lua packages for Script Sync. See [SHARED_LINKS_PROTOTYPE.md](docs/SHARED_LINKS_PROTOTYPE.md) for the workflow notes.

**The idea:** clarify the task, make a short plan, implement it and verify the result. An independent reviewer or worker can help when useful. Plane pages preserve shared game decisions, and local Markdown keeps the technical architecture and agent workflow.

**Included:** Studio Script Sync, Rokit, Wally, Selene, StyLua, Lune, Luau Language Server, ByteNet, React Lua dependencies, server-side ProfileStore integration, a dormant analytics interface, project skills, and an optional Studio MCP connection.

<a id="requirements"></a>
## `🧰` Requirements [🔼](#top)

- [Git](https://git-scm.com/) for version control and worktrees.
- [Roblox Studio](https://create.roblox.com/) for editing and testing the game.
- [Rokit](https://github.com/rojo-rbx/rokit#installation) for installing the pinned development tools.
- Internet access for setup and for Selene to retrieve the Roblox API description.
- BB for the agent workflow. [Studio MCP](https://create.roblox.com/docs/studio/mcp) is optional.
- A shared [Plane](https://plane.so/) project for game documentation, plus a Plane connection available to the agent.

<a id="installation"></a>
## `🔮` Installation [🔼](#top)

### `📦┃Project Setup`

Open a terminal in the repository root and run:

```sh
rokit install
lune run setup
lune run check
```

`rokit install` installs the tools pinned in `rokit.toml`. Setup installs Wally packages and downloads the Roblox type definitions for the pinned Luau Language Server version. If a command is not found, restart the terminal and check Rokit’s PATH.

Change the package name in `wally.toml` for your game. Keep `wally.lock` in Git; `Packages/` and the downloaded type definitions are generated locally. Run setup again after changing dependencies. The template tracks placeholder files to preserve the starting directories; setup also recreates `src/` if needed.

### First-run Initialization

The template leaves project-specific choices blank: model/agent roles, image and icon generators, credentials and access permissions. After setup, open the repository in BB before the first project task. The agent checks [docs/INITIALIZATION.md](docs/INITIALIZATION.md) and runs a short interview through BB's question interface for:

- providers, models and reasoning levels for each agent role and for image/icon generation, recorded in `.bb/MODELS.md`;
- which MCP servers and permissions are actually available (Studio MCP, Plane and any optional services);
- whether localization or Open Cloud keys are needed, configured locally in `.env` without sharing secrets in chat;
- Plane documentation links for `docs/PLANE_PAGES.md`;
- the project name, package name and place/Script Sync mappings.

Until these are answered, the agent asks instead of guessing a model, key or permission.

<a id="studio-sync"></a>
## `🔄` Studio Sync [🔼](#top)

### `🛠️┃Connect a Place`

1. Run `lune run setup` (or at least `lune run links`) before opening Studio. Generated links point from each place folder into `src/shared/`.
2. Open a place in Roblox Studio and mirror that place's `sync` entries from `places.json`. For example, `main` maps `src/main/ReplicatedStorage` to `ReplicatedStorage`, `src/main/ServerScriptService` to `ServerScriptService`, and `src/main/StarterPlayer/StarterPlayerScripts` to `StarterPlayer/StarterPlayerScripts`.
3. Shared folders inside a mapped service are junctions/symlinks to canonical files in `src/shared/`; Studio Script Sync sees ordinary folders there.
4. Save the place, run Play, and inspect Script Analysis and Output. Script Sync is bidirectional; review conflicts when switching branches or reopening Studio.

`places.json` defines the places, their Script Sync mappings and explicit shared units; each place entry has `sync` (place folder → Studio path) and `shared` (shared units to link). Links are local and Git-ignored; do not commit them. `lune run links --check` verifies links and the managed `.gitignore`/`selene.toml` blocks. See [docs/PROJECT_STRUCTURE.md](docs/PROJECT_STRUCTURE.md) and the [shared-links notes](docs/SHARED_LINKS_PROTOTYPE.md).

Script Sync covers scripts and folders, not models, parts, attributes, or tags. Save and manage the place separately. Setup copies ByteNet into `src/shared/ReplicatedStorage/Packages/ByteNet`, ProfileStore into `src/shared/ServerScriptService/ServerPackages/ProfileStore.luau`, and React Lua/ReactRoblox with their `jsdotlua_*` dependency closure into `src/shared/ReplicatedStorage/Packages/` for Script Sync. These generated, Git-ignored files must not be edited directly. The other Wally packages are not copied automatically. See the [Studio Script Sync documentation](https://create.roblox.com/docs/scripting/sync) for details.

**Template server code:** PlayerProfiles, Analytics, ProfileConfig, the RoClicks adapter and Bootstrap live in the canonical shared unit `src/shared/ServerScriptService/Shared/` and are linked into `src/main/ServerScriptService/Shared/`. **Studio sync through junctions is not yet verified** — see the prototype notes for the remaining Studio check.

Script Sync classifies synced files by suffix: `.local.luau`/`.local.lua` become `LocalScript`; `.client.luau`, `.server.luau`, `.legacy.luau` and `.plugin.luau` become `Script`; files without a recognized suffix become `ModuleScript` (the command-line analyzer follows the same table in `lune/sourcemap.luau`). A `.client.luau` file under `ReplicatedStorage` therefore syncs as a server `Script` and will not run on clients; put client entry points under `StarterPlayerScripts` with `.local.luau`.

### Player profiles and analytics

In the `main` place the server starts ProfileStore sessions on join and ends them on leave. Profiles are server-only and start without game fields; add defaults to `src/shared/ServerScriptService/Shared/ProfileConfig.luau`. Unavailable or lost sessions disconnect the player instead of loading empty data. Studio uses ProfileStore's temporary mock by default. To test a real DataStore in Studio, enable `useLiveDataInStudio` deliberately and use a separate test experience or store. Configure a distinct `storeName` for each published environment; changing it selects a different store and does not migrate existing data. Consumers can require `ServerScriptService.Shared.PlayerProfiles` (the main place's `Bootstrap.server.luau` does this) and call `get(player)`, `wait(player, timeout)`, `save(player)`, `onLoaded(callback)` and `onReleasing(callback)`. `get` returns nil until the profile is loaded or after its session is released.

The dormant analytics interface exposes `track`, `getConfig`, `onConfigChanged` and `setConfigSource`. `RoClicksAdapter.attach(sdk)` forwards markers through `Analytics.track` and, when the SDK exposes `Config.Get`/`Config.Changed`, bridges remote config reads and updates; `detach()` clears both. These are Roblox-side interfaces only and do not modify the RoClicks backend. See [analytics setup and limitations](docs/ANALYTICS.md).

React Lua and ReactRoblox are pinned as the chosen GUI framework in `wally.toml`. `lune run setup` copies them and their `_Index` dependency closure into `src/shared/ReplicatedStorage/Packages/`; they are available to game scripts as `ReplicatedStorage.Packages.React`/`ReactRoblox` once setup has run. Verify the generated tree in Studio before relying on it.

<a id="game-documentation"></a>
## `📚` Game Documentation [🔼](#top)

Keep the game's design, roadmap, feature briefs and game decisions in shared Plane pages. Create the pages in your Plane project, give collaborators access, and enter their links in [the page index](docs/PLANE_PAGES.md). Configure a Plane connection for the agent in BB; see [Plane's MCP documentation](https://developers.plane.so/dev-tools/mcp-server) and your installed BB version's connection instructions. The template does not configure or verify that connection. Keep credentials out of the repository. During [first-run initialization](docs/INITIALIZATION.md), the agent asks for these links and checks read access.

The agent reads the relevant current pages before work and records agreed updates in Plane. It reports unavailable pages, failed updates or possible conflicts. Local `docs/` contains technical architecture, project structure, Studio mappings, technical decisions and agent instructions. The page index contains links only: neither it nor local technical documents automatically syncs with Plane or between computers. Share updates to these local files separately if both collaborators need them. No automatic file synchronization is included.

<a id="place-snapshots"></a>
## `📦` Place Snapshots [🔼](#top)

Download the latest saved cloud version into `builds/` using the [place-download skill](.bb/skills/place-download/SKILL.md). Open the place in Roblox Studio and grant its MCP Assistant the `universe.place:read` and `legacy-asset:manage` permissions. The script connects to Studio MCP without a separate API key. It needs Python 3.11+ and the `zstd` executable for Zstandard responses.

```sh
uv run --no-project python .bb/skills/place-download/download.py
```

If several places are open in Studio, add `--place-id PLACE_ID`. The script looks up the latest saved version through MCP, downloads it and creates a new `.rbxl` in `builds/`. It does not include unsaved Studio edits or publish the place. Snapshot contents are ignored by Git.

<a id="agent-workflow"></a>
## `🧭` Agent Workflow [🔼](#top)

### `💬┃From Idea to Checked Change`

1. Describe the task. Except for trivial edits, the agent uses [grill-me](.bb/skills/grill-me/SKILL.md) to clarify open choices, without repeating settled answers.
2. The agent writes a short plan and implements the authorized work.
3. The agent verifies the result with checks appropriate to the change and reports the outcome and limitations. A separate reviewer or worker can help when useful.

See [Agent Workflow](docs/AGENT_WORKFLOW.md) for child-chat setup, workspace safety, and worktree guidance.

<a id="bb-setup"></a>
## `🫧` BB Setup [🔼](#top)

1. Add this repository as a local project in BB and open a new chat with a suitable provider. BB reads project instructions from `.bb/AGENTS.md`.
2. On a fresh project, let the agent run [first-run initialization](docs/INITIALIZATION.md) before the first task. It asks for the role models and image/icon generators, checks MCP access and permissions, and records the answers in `.bb/MODELS.md` and the project docs.
3. Describe the task in the project chat and resolve any open choices.
4. Review the implementation and verification results in that chat.

BB project skills are in `.bb/skills/`, including [in-game UI icons](.bb/skills/roblox-icon/SKILL.md), [localization](.bb/skills/roblox-localization/SKILL.md) and the [orchestrator](.bb/skills/orchestrator/SKILL.md). [Model and generator preferences](.bb/MODELS.md) are chosen during first-run initialization; the template itself does not prescribe models or agents. Child chats are optional.

### Open Cloud keys

For a new checkout, copy [.env.example](.env.example) to `.env` at the repository root if it does not exist. Fill in the needed fields locally, one `NAME=value` per line. Keep unused fields empty. Never share keys in chat, commit them or put them in Studio scripts. First-run initialization asks which keys (if any) are needed.

- Set `ROBLOX_UNIVERSE_ID` to the experience's Universe ID from Creator Dashboard.
- For [localization](.bb/skills/roblox-localization/SKILL.md), set `ROBLOX_LOCALIZATION_TABLE_ID` and `ROBLOX_LOCALIZATION_API_KEY` as needed. Use `ROBLOX_LEGACY_UNIVERSE_MANAGE_API_KEY` for a separate key with `legacy-universe:manage` only where the [endpoint requires it](https://create.roblox.com/docs/cloud/reference/scopes).
### LihFolk Vault

The [LihFolk Vault skill](.bb/skills/lihfolk-vault/SKILL.md) gives BB agents searchable Roblox examples and troubleshooting notes. It is optional and separate from game setup. The checkout, ZIP, extracted files and local settings can all live under the Git-ignored `.bb/local/lihfolk-vault/` directory.

To install the tested release from the project root, run:

```sh
git clone --depth 1 --branch v2.5.0 https://github.com/lihfolk-cy/v2-vault.git .bb/local/lihfolk-vault/repo
```

You can also put a downloaded archive at `.bb/local/lihfolk-vault/vault.zip`. To point the agent at an existing checkout, a ZIP elsewhere or a download link, create `.bb/local/lihfolk-vault/settings.json` and fill in the fields you need. Relative paths start at the project root.

```json
{
  "repositoryPath": "",
  "zipPath": "",
  "zipUrl": "",
  "assetPackPath": "",
  "assetPackZipPath": ""
}
```

The agent prefers a valid local copy, then tries the ZIP. If it needs the vault and no usable source is available, it asks where to get it. Python 3 enables ranked search. The Markdown index works with `rg` alone. See the [upstream license](https://github.com/lihfolk-cy/v2-vault/blob/v2.5.0/LICENSE.md) for the notes, tools and asset pack.

**Full asset pack.** Ask BB to install the full LihFolk package when you need the models, materials, skies, animations or VFX. BB can download the [1.31 GB release ZIP](https://github.com/lihfolk-cy/v2-vault/releases/tag/v2.5.0), verify it, then extract it locally. If you already have it, put `LIH.FOLK.VAULT.V2.FULL.zip` under `.bb/local/lihfolk-vault/`, or set `assetPackZipPath` in `settings.json`. Set `assetPackPath` to reuse an already extracted pack. Both fields are optional. The agent waits for the transfer and validates the extracted catalogues before using the assets.

**Using the vault in a task.** Describe the result you want and ask the agent to consult LihFolk Vault. The agent searches the notes using English Roblox terms, reads the relevant examples and checks current platform details against Creator Docs. The notes are useful on their own; the full asset pack is only needed when a task calls for its assets.

- **3D models:** for example, ask: “Use LihFolk Vault to find a suitable building model and help integrate it into the place.” The agent can search the notes for modeling and import guidance and, when using a vault asset, search the pack's `Models/Kits/CATALOG.csv` for candidates. Before integration, check the asset's license and suitability, including scale, collisions and performance, and adapt it to the existing place.
- **GUI:** for example, ask: “Use LihFolk Vault examples to build a responsive inventory GUI.” The agent can search the notes for terms such as `ScreenGui`, `UIListLayout` and responsive layout, then adapt the relevant examples to the project's UI conventions, screen sizes and localization. The notes do not require the full asset pack.

For either task, the agent follows the [vault skill](.bb/skills/lihfolk-vault/SKILL.md) to locate and search the local copy. If the necessary notes or assets are unavailable, it reports what is missing rather than inventing examples or assets.

<a id="checks"></a>
## `✅` Checks [🔼](#top)

```sh
lune run check
```

This runs StyLua, Selene, Luau type analysis, and the Lune tests. Empty or missing source directories and tests are reported as skipped. The analyzer checks source directories outside the Script Sync mappings too. All three tools skip Wally's `Packages/` and `ServerPackages/` directories. If your project contains other vendored or generated code, set precise paths in `.styluaignore`, `selene.toml`, or `lune/check.luau` for the checks that need exclusions.

The default Luau analysis mode is `nonstrict`; explicit `--!strict` directives still apply to individual files. Type analysis remains enabled and can report real type errors.

The generated sourcemap describes the mapped scripts and folders. When accessing an object that exists only in the place, you can use `WaitForChild` and an `IsA` check to give the type analyzer its class. Check the actual object and hierarchy in Studio.

### `🧪┃Unit Tests`

Name Lune test scripts `*.spec.luau` anywhere under `tests/`. The check runs them in path order and returns an error when a test fails. Put helper modules in `tests/helpers/` and require them from your tests. If you used an older version of this template, rename your existing test scripts from `*.luau` to `*.spec.luau`. The runner prints a warning for skipped root-level `.luau` files. The template includes tests for shared links, the analytics adapter (including remote config bridging) and the player profile lifecycle.

Use Lune to test game rules, edge cases and regressions. Test the Roblox engine, UI, Script Sync, RemoteEvents and multiplayer in Studio.

<a id="structure"></a>
## `💽` Structure [🔼](#top)

```text
places.json        Places, Script Sync mappings and shared units
src/shared/        Canonical shared code by Studio service path
src/main/          Dummy main place
src/maps/arena/    Dummy map place
assets/images/     Generated images intended for the project
localization/      Local localization exports (CSV and JSON ignored by Git)
analytics/         Local Open Cloud reports and raw responses (ignored by Git)
tests/             Lune game tests
lune/              Setup, links, check scripts and sourcemap generator
builds/            Local place snapshots (contents ignored by Git)
docs/              Plane page index, local technical architecture and agent workflow
.bb/               BB instructions and project skills
```

This template starts locally. If I choose to publish it later, I can create a GitHub repository, push the files, and enable **Template repository** to make **Use this template** available.

<a id="license"></a>
## `📜` License [🔼](#top)

This project is available under the [MIT License](LICENSE).
