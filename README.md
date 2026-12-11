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

**The idea:** one long-running Game Elephant knows the game and coordinates the work. It delegates small changes to one worker and starts a Feature Elephant for substantial tasks. A fresh Goldfish child reviews substantial plans, and focused workers help implement them when useful. Plane pages preserve shared game decisions; local Markdown keeps the technical architecture and agent workflow.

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
## `🐘` Agent Workflow [🔼](#top)

### `💬┃Elephants & Goldfish`

1. Start a long-lived **Game Elephant** chat and describe the game or task.
2. For substantial work, the Game Elephant starts a **Feature Elephant** child to plan and coordinate the task.
3. A fresh **Goldfish** child reviews the plan; the Feature Elephant addresses findings and assigns focused workers when useful.
4. Review the result, record game decisions in Plane and technical decisions in `docs/`, and run the checks. For a simple change, the Game Elephant delegates directly to one worker for implementation and focused verification. An active Feature Elephant can handle a small follow-up in its own scope without restarting the full cycle.

The workflow uses BB child chats and needs no Elephant Goldfish plugin. A fresh chat does not isolate shared project files or create a security sandbox. See [Agent Workflow](docs/AGENT_WORKFLOW.md) for child-chat setup, workspace safety, and worktree guidance.

<a id="bb-setup"></a>
## `🫧` BB Setup [🔼](#top)

1. Add this repository as a local project in BB and open a new chat with a suitable provider. BB reads project instructions from `.bb/AGENTS.md`.
2. Ask the chat to act as Game Elephant and describe your game or the task. For substantial work, it can create visible child chats through BB; it should report if delegation is unavailable.
3. Follow the plan, reviewer findings and implementation in the child chats. The coordinator checks the results and reports back.

BB project skills are in `.bb/skills/`. Edit `.bb/MODELS.md` to adjust the model preferences for each role; select the main chat's model in BB. No additional workflow plugin is required.

<a id="checks"></a>
## `✅` Checks [🔼](#top)

```sh
lune run check
```

This runs StyLua, Selene on `src`, Luau type analysis on `src/shared` and `src/client`, and the Lune tests. Empty or missing source directories and tests are reported as skipped.

### `🧪┃Unit Tests`

Add Lune test scripts with the `.luau` extension directly inside `tests/`; `lune run check` runs each one, and a failing script fails the check. The current runner does not discover tests in subfolders. Use tests for meaningful game rules, their boundaries and regression cases when practical, rather than adding tests for every trivial change. The template starts with no game code or unit tests.

Lune tests are useful for logic that can run outside Roblox, but do not exercise the Roblox engine, UI, Script Sync, RemoteEvents, or multiplayer. Test those behaviors in Studio and report anything that could not be checked. Only `src/shared` and `src/client` are included in command-line type analysis; for other folder names, adjust `lune/check.luau`. Use Studio’s Script Analysis for server code. Automated architecture enforcement is not included yet.

<a id="structure"></a>
## `💽` Structure [🔼](#top)

```text
src/               Starting point for project code and synced scripts
assets/images/     Generated images intended for the project
localization/      Local localization CSV tables (CSV files ignored by Git)
tests/             Lune tests, once added
lune/              Setup and check scripts
builds/            Local place snapshots (contents ignored by Git)
docs/              Plane page index, local technical architecture and agent workflow
.bb/               BB instructions and project skills
```

This template starts locally. If I choose to publish it later, I can create a GitHub repository, push the files, and enable **Template repository** to make **Use this template** available.

<a id="license"></a>
## `📜` License [🔼](#top)

This project is available under the [MIT License](LICENSE).
