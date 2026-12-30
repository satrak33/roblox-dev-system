---
name: setup
description: Set up a project's agent preferences and integrations. Use when the user runs /setup or asks to configure models, MCP access, localization keys or project documentation for this template.
---

# Project setup

Run this during initial project setup (or when the user wants to change these choices). Inspect the current environment first, ask only for decisions that need the user, and fill the blank entries without inventing values.

## 1. Inspect first

- Read `.bb/MODELS.md`, `.env.example`, `docs/PLANE_PAGES.md`, `places.json` and `wally.toml`; check whether `.env` exists without printing its values, and read `.bb/local/lihfolk-vault/settings.json` if present.
- List available providers and models with `bb provider list` and `bb provider models <provider>`. Check which MCP servers and tools are connected (for example through the MCP gateway or the current tool list).

## 2. Ask questions one at a time

Use BB's question interface; do not dump a long form unless the user asks for one. Confirm answers against the catalog where possible; if the chosen provider or model is unavailable, say so and ask for another.

### Models and agents — fill `.bb/MODELS.md`

Ask for each blank slot:

- default child chat model (provider, model and reasoning level if relevant);
- plan reviewer role (provider, model and reasoning level);
- tester role (provider, model and reasoning level);
- attacker role (provider, model and reasoning level);
- translation worker role (provider, model and reasoning level);
- image generation agent/tool;
- in-game icon generator agent/tool.

For image and icon generation, ask which tool or agent the user wants and verify it is available; record the answer in `.bb/MODELS.md`.

### Localization and Open Cloud keys — `.env`

Ask whether localization or other Open Cloud operations are needed.

- If yes: list the variable names from `.env.example` that apply and ask the user to write the values into `.env` locally (or use BB's secrets flow). Never ask for secrets in chat and never print them. Check that the file exists and the needed entries are non-empty without printing values.
- If no: leave `.env` absent or empty and keep secrets out of the repository.

### MCP servers and permissions

Ask which optional integrations the project uses and check actual access rather than assuming it.

- **Roblox Studio MCP:** whether a Studio instance is connected and which permissions are available. For place downloads or snapshots, verify `universe.place:read` and `legacy-asset:manage`.
- **Plane:** whether the project or workspace and its pages are reachable. Ask for links or IDs for Game design, Roadmap, Game decisions and Feature briefs and fill `docs/PLANE_PAGES.md` when provided. Verify read access and report missing pages or connections; do not invent page contents.
- **Other MCP servers or key-backed services:** check each integration the project expects and report missing tools or permissions.

### LihFolk Vault

Ask where the main LihFolk Vault V2 files live: a local folder, a Git repository URL, a ZIP URL, or skip. Verify the source contains `INDEX_SLIM.md` (accept either the notes folder itself or a parent containing `LihFolk Vault V2/INDEX_SLIM.md`).

- Local path: write it to `repositoryPath` in `.bb/local/lihfolk-vault/settings.json` (create the Git-ignored directory if needed). If the user has `LihFolk Asset Pack` with `INDEX.md`, write its directory to `assetPackPath` too.
- Git URL: ask before cloning the pinned v2.5.0 release into `.bb/local/lihfolk-vault/repo`; never clone without confirmation.
- ZIP URL or local ZIP: write `zipUrl` or `zipPath` in the same settings file.
- Not wanted or unavailable: leave the settings blank and report it; do not block other work.

Check whether `py -3` (Windows), `python3`/`python` or `rg` is available for vault search, run a sample lookup to verify it works, and report whether the vault is configured.

### Project identity and optional tools

- Confirm the game or experience name, the `wally.toml` package name and the `places.json` places and Script Sync mappings. Replace the `main` and `maps/arena` examples only if the user wants.
- Ask whether other optional tools such as the design canvas or RoClicks analytics are wanted.

## 3. Record and verify

- Edit `.bb/MODELS.md` and `docs/PLANE_PAGES.md` with the answers received. Leave unanswered slots blank and report what was not filled to the user in chat.
- Write `.bb/local/lihfolk-vault/settings.json` when a vault path or link was provided, validate `INDEX_SLIM.md`, and confirm a sample lookup or `rg` fallback works.
- Confirm `rokit install`, `lune run setup` and `lune run check` status if not already verified.
- Report what was filled, what was left blank or unavailable, and any missing MCP access. Keep secrets out of the report.
