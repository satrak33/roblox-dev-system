<p align="center" id="top">
  🎮 &nbsp; 🐘 &nbsp; 🐟
</p>

<h1 align="center">Roblox Development System</h1>

<p align="center">
  My personal foundation for building Roblox games with thoughtful design,<br>
  focused AI agents, and a workflow that keeps the project in sync.
</p>

<p align="center">
  <strong>Roblox Studio</strong> · <strong>Luau</strong> · <strong>Codex</strong> · <strong>BB</strong>
</p>

## `🧭` Table of Contents

- [🎮┃Project](#project)
- [🧰┃Requirements](#requirements)
- [🔮┃Installation](#installation)
- [🔄┃Studio Sync](#studio-sync)
- [📦┃Place Snapshots](#place-snapshots)
- [🐘┃Agent Workflow](#agent-workflow)
- [🫧┃BB Setup](#bb-setup)
- [✅┃Checks](#checks)
- [💽┃Structure](#structure)
- [📜┃License](#license)

<a id="project"></a>
## `🎮` Project [🔼](#top)

This is my personal starting point for Roblox development: a reusable repository template that brings game design, implementation, review, and project memory together. It is designed to work both with Codex and through BB, while keeping the actual game code and decisions in the repository.

**The idea:** one long-running Game Elephant helps shape the game; a separate Feature Elephant coordinates each feature; fresh-context Goldfish reviewers challenge the work when the host supports them. Markdown documents preserve decisions between chats, and Git branches and worktrees help organize parallel work.

**Included:** Studio Script Sync, Rokit, Wally, Selene, StyLua, Lune, Luau Language Server, project skills, and an optional Studio MCP connection. The `src/` directory starts empty so I can choose my own game structure.

<a id="requirements"></a>
## `🧰` Requirements [🔼](#top)

- [Git](https://git-scm.com/) for version control and worktrees.
- [Roblox Studio](https://create.roblox.com/) for editing and testing the game.
- [Rokit](https://github.com/rojo-rbx/rokit#installation) for installing the pinned development tools.
- Internet access for setup and for Selene to retrieve the Roblox API description.
- Codex or BB for the agent workflow. The EGM plugins and [Studio MCP](https://create.roblox.com/docs/studio/mcp) are optional.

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

Script Sync covers scripts and folders, not models, parts, attributes, or tags. Save and manage the place separately. Wally packages in `Packages/` are not automatically installed into Studio; arrange and test their Studio integration before using them in game code. See the [Studio Script Sync documentation](https://create.roblox.com/docs/scripting/sync) for details.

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
## `🐘` Agent Workflow [🔼](#top)

### `💬┃Elephants & Goldfish`

1. Start a long-lived **Game Elephant** chat to develop the game concept and record decisions.
2. Start a separate **Feature Elephant** chat for each approved feature to plan and coordinate the work.
3. Use focused workers and fresh-context Goldfish reviews where the selected host supports them; check that independent reviews actually ran.
4. Record decisions and evidence in `docs/`, then integrate changes and run the checks.

Use separate branches and worktrees when parallel work needs them. A fresh chat does not isolate shared project files or automatically create a security sandbox. The complete workflow, example prompts, review modes, and worktree guidance are in [Agent Workflow](docs/AGENT_WORKFLOW.md).

### `✨┃Codex & EGM`

Project skills live in `.agents/skills/`, and Codex-specific subagent roles live in `.codex/agents/`. Open the repository as trusted if needed, then start a new session so Codex can discover the configuration.

For the official Elephant-Goldfish Model, install the [desktop plugin](https://chatgpt.com/plugins/plugins_6aeb90f47ec88191a3c107e01d3eb357), or follow the [Codex CLI instructions](https://github.com/google/elephant-goldfish-model/blob/main/docs/codex.md):

```sh
codex plugin marketplace add google/elephant-goldfish-model
codex plugin add egm@egm
```

Start a new session after installation and verify the plugin’s capabilities and isolation requirements before using it. The repository itself does not install EGM.

<a id="bb-setup"></a>
## `🫧` BB Setup [🔼](#top)

1. Add this repository as a local project in BB and open a new chat with a suitable provider, such as Codex. BB reads `.bb/AGENTS.md`; the main project rules are in the root `AGENTS.md`.
2. Install [Elephant Goldfish for BB](https://github.com/Jehu/bb-elephant-goldfish) from BB Community in plugin settings, or run:

   ```sh
   bb plugin install elephant-goldfish@bb-community
   ```

3. Open a new chat, register an existing Markdown spec in **Spec workspace**, select relevant context files, and start a review from the **Elephant Goldfish** tab.
4. Read the findings and proposed diff before confirming any changes. The plugin asks for separate consent before its first BB worker review; workers have the tool and file permissions of their BB environment. The optional tool-less API reviewer needs separate configuration.

The BB plugin is a community adaptation, separate from Google’s official Codex plugin. BB project skills are in `.bb/skills/`; keep them identical to `.agents/skills/` when editing them. Codex-specific roles are available only where the selected provider supports them.

<a id="checks"></a>
## `✅` Checks [🔼](#top)

```sh
lune run check
```

This runs StyLua, Selene on `src`, Luau type analysis on `src/shared` and `src/client`, the Lune tests, and a consistency check for the BB project skills. Empty or missing source directories and tests are reported as skipped.

Lune tests do not exercise the Roblox engine, Script Sync, RemoteEvents, or multiplayer. Only `src/shared` and `src/client` are included in command-line type analysis; for other folder names, adjust `lune/check.luau`. Use Studio’s Script Analysis for server code and test gameplay in Studio. Automated architecture enforcement is not included yet.

<a id="structure"></a>
## `💽` Structure [🔼](#top)

```text
src/               Starting point for project code and synced scripts
assets/images/     Generated images intended for the project
localization/      Local localization CSV tables (CSV files ignored by Git)
tests/             Lune tests, once added
lune/              Setup and check scripts
builds/            Local place snapshots (contents ignored by Git)
docs/              Game design, architecture, decisions, and feature briefs
.agents/skills/    Project skills for compatible agents
.bb/               BB instructions and matching project skills
.codex/agents/     Codex-specific subagent roles
```

This template starts locally. If I choose to publish it later, I can create a GitHub repository, push the files, and enable **Template repository** to make **Use this template** available.

<a id="license"></a>
## `📜` License [🔼](#top)

This project is available under the [MIT License](LICENSE).
