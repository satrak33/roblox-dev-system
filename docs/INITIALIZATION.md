# First-run project initialization

This template leaves project-specific choices blank on purpose. Model and agent roles, credentials, documentation links and MCP permissions depend on the person and machine. Before the first task in a new project created from this template, check whether these answers are still placeholders. If they are, the coordinating agent runs this short interview before doing project work.

## How to run the interview

- Ask one question at a time through BB's question interface (use the [grill-me skill](../.bb/skills/grill-me/SKILL.md)); do not dump a long questionnaire unless the user asks for one.
- Check the environment first (`bb provider list`, `bb provider models`, available MCP tools) and ask only what cannot be discovered or needs the user's decision.
- Record answers in the files below. Never put secrets in chat, synced scripts, docs or Git.
- Leave unanswered items blank with the reason, and report what is missing before starting work that depends on them.
- When the answers are recorded, replace placeholder text in project-owned files; do not invent a model, key or permission.

## 1. Agents, models and generators (`.bb/MODELS.md`)

Ask which provider, model and reasoning level to use for:

- the default child chat model;
- the orchestrator roles: Router, Coder and Tester;
- general image generation;
- in-game icon generation (`roblox-icon` skill).

For each answer, verify the provider, model and supported reasoning level exist in the current environment (`bb provider list`, `bb provider models <provider>`). Record the answers in [`.bb/MODELS.md`](../.bb/MODELS.md). If a provider or model is unavailable, report it and ask for a fallback; never reuse a choice from another project.

## 2. MCP servers and permissions

Inspect which MCP servers and tools are actually available to the agent in BB (for example through the MCP gateway or the current tool list). Ask which optional integrations the project should use, then verify real access rather than assuming it:

- **Roblox Studio MCP:** whether a Studio instance is connected and which permissions are available. For [place snapshots](README.md#place-snapshots), confirm the Studio MCP Assistant has `universe.place:read` and `legacy-asset:manage`.
- **Plane:** whether the project/workspace and its pages are reachable, and whether the agent can read and (when authorized) update them.
- **Other MCP servers or key-backed services:** check each one the project expects and report any missing connection, tool or permission.

Report which useful tools and permissions are missing or unverified.

## 3. Localization and Open Cloud keys (`.env`)

Ask whether localization or other Open Cloud access is needed now. If yes:

- Explain the variables in [`.env.example`](../.env.example): `ROBLOX_UNIVERSE_ID`, `ROBLOX_LOCALIZATION_TABLE_ID`, `ROBLOX_LOCALIZATION_API_KEY` and the optional `ROBLOX_LEGACY_UNIVERSE_MANAGE_API_KEY`.
- Have the user fill `.env` locally (or use BB's secrets flow). Do not ask for secret values in chat and do not print them.
- Check that `.env` exists and the needed variable names are non-empty without displaying values; verify permissions only through a safe authorized read when the task requires it.
- If localization is not needed, leave the fields empty and record that it is not configured.

## 4. Game documentation (Plane)

Ask for the Plane project/workspace and links (or IDs) for the Game design, Roadmap, Game decisions and Feature briefs pages. Enter them in [`docs/PLANE_PAGES.md`](PLANE_PAGES.md) and verify read access. If a page or connection is unavailable, report it; do not invent page contents or substitute a local copy.

## 5. Project structure and optional tools

- Confirm the game/experience name, the `wally.toml` package name and the places/Script Sync mappings in [`places.json`](../places.json). Replace the dummy `main`/`maps/arena` example places only when the user asks.
- Ask whether optional tools such as LihFolk Vault, the design canvas or RoClicks analytics are wanted; follow their docs if so.
- Run or confirm `rokit install`, `lune run setup` and `lune run check`.

## Completion checklist

- [ ] `.bb/MODELS.md` roles and image/icon generator choices filled, or explicitly left unset
- [ ] MCP servers and useful permissions checked and reported
- [ ] Localization/Open Cloud key status confirmed without exposing secrets
- [ ] `docs/PLANE_PAGES.md` links filled or reported unavailable
- [ ] Project name, package name and place mappings confirmed
- [ ] `rokit install`, `lune run setup` and `lune run check` confirmed or their limitations reported
