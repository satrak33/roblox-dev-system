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

**The idea:** clarify the task, make a short plan, implement it and verify the result. An independent reviewer or worker can help when useful. Plane pages preserve shared game decisions, and local Markdown keeps the technical architecture and agent workflow.

**Included:** Studio Script Sync, Rokit, Wally, Selene, StyLua, Lune, Luau Language Server, project skills, and an optional Studio MCP connection. The `src/` directory starts empty so I can choose my own game structure.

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

<a id="studio-sync"></a>
## `🔄` Studio Sync [🔼](#top)

### `🛠️┃Connect the Project`

1. Open or create a place in Roblox Studio and decide which folders to sync.
2. Create the corresponding directories inside `src/`. In Explorer, right-click each Studio folder, choose **Script Sync → Sync with Directory…**, and select its matching directory.
3. Review any differences before applying them and choose the correct source for each change.
4. Save the place, run Play, and inspect Script Analysis and Output. Script Sync is bidirectional; review conflicts when switching branches or reopening Studio.

List the same folder mappings in [script-sync.json](script-sync.json) so the command-line analyzer can resolve requires through the Studio hierarchy. Each key is a directory under `src/` and each value is a slash-separated path starting with a Studio service name. The starter mappings are `src/shared` → `ReplicatedStorage`, `src/client` → `StarterPlayer/StarterPlayerScripts`, and `src/server` → `ServerScriptService`. Replace or remove entries to match your place. Use `{}` if you have no mapped folders yet. Directories that do not exist are skipped.

Script Sync covers scripts and folders, not models, parts, attributes, or tags. Save and manage the place separately. Wally packages in `Packages/` are not automatically installed into Studio; arrange and test their Studio integration before using them in game code. See the [Studio Script Sync documentation](https://create.roblox.com/docs/scripting/sync) for details.

<a id="game-documentation"></a>
## `📚` Game Documentation [🔼](#top)

Keep the game's design, roadmap, feature briefs and game decisions in shared Plane pages. Create the pages in your Plane project, give collaborators access, and enter their links in [the page index](docs/PLANE_PAGES.md). Configure a Plane connection for the agent in BB; see [Plane's MCP documentation](https://developers.plane.so/dev-tools/mcp-server) and your installed BB version's connection instructions. The template does not configure or verify that connection. Keep credentials out of the repository.

The agent reads the relevant current pages before work and records agreed updates in Plane. It reports unavailable pages, failed updates or possible conflicts. Local `docs/` contains technical architecture, project structure, Studio mappings, technical decisions and agent instructions. The page index contains links only: neither it nor local technical documents automatically syncs with Plane or between computers. Share updates to these local files separately if both collaborators need them. No automatic file synchronization is included.

<a id="place-snapshots"></a>
## `📦` Place Snapshots [🔼](#top)

On request or before serious changes to a place, use this workflow to copy the latest saved local place into `builds/`. Snapshot contents are ignored by Git; only the folder placeholder is tracked. The installed Lune tool can copy a saved local place into this folder. To let an agent save a place before making a snapshot, optionally connect the built-in [Studio MCP server](https://create.roblox.com/docs/studio/mcp): enable it in Studio Assistant's MCP settings and connect your agent host using the official instructions. No additional build tool is needed.

1. Open the correct **local** `.rbxl` or `.rbxlx` file in Studio. For a cloud place or a new place, use Studio's **File → Save to File** or **Download a Copy** first, and open that local file. Save and verify the latest edits there.
2. Save the local place in Studio, or ask a connected agent to use Studio MCP's `save_place` and verify success. This updates the opened file. If Studio reports that manual action is needed, complete it first.
3. From the repository root, copy the saved file with a new snapshot name:

   ```sh
   lune run build "path/to/my-place.rbxl" my-place-001.rbxl
   ```

The output is `builds/my-place-001.rbxl`; the command creates the folder if needed and refuses to replace an existing snapshot. Use `.rbxlx` for both names when the source is `.rbxlx`. This is a byte-for-byte copy of an existing saved file, not a game compiled from `src/`: it cannot include unsaved Studio changes. A place opened from Roblox is saved back to Roblox by `save_place`, not exported to a local file. The command does not publish the game or validate the snapshot in Studio.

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
2. Describe the task in the project chat and resolve any open choices.
3. Review the implementation and verification results in that chat.

BB project skills are in `.bb/skills/`, including [in-game UI icons](.bb/skills/roblox-icon/SKILL.md) and [localization](.bb/skills/roblox-localization/SKILL.md). See [model preferences](.bb/MODELS.md) for model selection, including ChatGPT and Muse/Ember. Child chats are optional.

### Open Cloud keys and experience analytics

For a new checkout, copy [.env.example](.env.example) to `.env` at the repository root if it does not exist. Fill in the needed fields locally, one `NAME=value` per line. Keep unused fields empty. Never share keys in chat, commit them or put them in Studio scripts.

- Set `ROBLOX_UNIVERSE_ID` to the experience's Universe ID from Creator Dashboard.
- For [localization](.bb/skills/roblox-localization/SKILL.md), set `ROBLOX_LOCALIZATION_TABLE_ID` and `ROBLOX_LOCALIZATION_API_KEY` as needed. Use `ROBLOX_LEGACY_UNIVERSE_MANAGE_API_KEY` for a separate key with `legacy-universe:manage` only where the [endpoint requires it](https://create.roblox.com/docs/cloud/reference/scopes).
- For [analytics](.bb/skills/roblox-analytics/SKILL.md), [create a separate API key](https://create.roblox.com/docs/cloud/auth/api-keys) with `universe.analytics:read` for the selected experience. Set `ROBLOX_ANALYTICS_API_KEY`. Process environment variables override the file.

Ask BB to collect Roblox analytics and explain the main changes, or run the collector directly with Python 3.11+ (standard library only). With uv, replace `python` with `uv run --no-project python`.

The BB skill passes `--bb` to enable the secure `bb secret request` form for missing or invalid fields. Before creating an export, the collector checks access with one day of [DAU data](https://create.roblox.com/docs/cloud/guides/analytics). On HTTP 401/403 it offers a replacement key. One form is allowed per run. Submitted fields in `.env` override process settings for that run. Cancelling stops collection. Use `--bb --check-access` in BB to verify setup without exporting. Outside BB, omit `--bb` and configure credentials privately. Browser cookies are never required.

```sh
python .bb/skills/roblox-analytics/collect.py --list
python .bb/skills/roblox-analytics/collect.py --check-access
python .bb/skills/roblox-analytics/collect.py
python .bb/skills/roblox-analytics/collect.py --metric DailyActiveUsers --days 28
```

`--list` works offline. The default run queries the [metrics catalog](https://create.roblox.com/docs/cloud/guides/analytics/metrics) for 56 completed UTC days with selected breakdowns. Expect hundreds of requests. Availability depends on retention, access and events logged by the experience. Each run creates a private `analytics/<universe>/<run>/` folder with numbered JSON responses, `manifest.json`, `points.csv` and `report.md`. The report is in Russian and compares two complete weeks when possible. Check the manifest for missing data and errors. Run `python tests/test_roblox_analytics.py` for the offline collector tests.

Every run also writes `funnels.csv` with a row per returned funnel data point. A full run discovers funnel names and steps, saves all ten funnel metrics when available, and compares adjacent numeric steps per funnel in the report. The general CSV includes all returned categories.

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

<a id="checks"></a>
## `✅` Checks [🔼](#top)

```sh
lune run check
```

This runs StyLua, Selene, Luau type analysis, and the Lune tests. Empty or missing source directories and tests are reported as skipped. The analyzer checks source directories outside the Script Sync mappings too. All three tools skip Wally's `Packages/` and `ServerPackages/` directories. If your project contains other vendored or generated code, set precise paths in `.styluaignore`, `selene.toml`, or `lune/check.luau` for the checks that need exclusions.

The default Luau analysis mode is `nonstrict`; explicit `--!strict` directives still apply to individual files. Type analysis remains enabled and can report real type errors.

The generated sourcemap describes the mapped scripts and folders. When accessing an object that exists only in the place, you can use `WaitForChild` and an `IsA` check to give the type analyzer its class. Check the actual object and hierarchy in Studio.

### `🧪┃Unit Tests`

Name Lune test scripts `*.spec.luau` anywhere under `tests/`. The check runs them in path order and returns an error when a test fails. Put helper modules in `tests/helpers/` and require them from your tests. If you used an older version of this template, rename your existing test scripts from `*.luau` to `*.spec.luau`. The runner prints a warning for skipped root-level `.luau` files. The template starts with no game code or Lune tests.

Use Lune to test game rules, edge cases and regressions. Test the Roblox engine, UI, Script Sync, RemoteEvents and multiplayer in Studio. To run the template checker's own regression suite after setup, use `lune run lune/tests/check.spec.luau`.

<a id="structure"></a>
## `💽` Structure [🔼](#top)

```text
src/               Starting point for project code and synced scripts
assets/images/     Generated images intended for the project
localization/      Local localization exports (CSV and JSON ignored by Git)
analytics/         Local Open Cloud reports and raw responses (ignored by Git)
tests/             Python collector tests and any Lune game tests
lune/              Setup and check scripts, plus checker regression tests
script-sync.json   Folder mappings for command-line analysis
builds/            Local place snapshots (contents ignored by Git)
docs/              Plane page index, local technical architecture and agent workflow
.bb/               BB instructions and project skills
```

This template starts locally. If I choose to publish it later, I can create a GitHub repository, push the files, and enable **Template repository** to make **Use this template** available.

<a id="license"></a>
## `📜` License [🔼](#top)

This project is available under the [MIT License](LICENSE).
