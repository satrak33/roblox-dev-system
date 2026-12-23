# Simple BB agent workflow

## First-run initialization

Before the first task in a new project created from this template, check [`docs/INITIALIZATION.md`](INITIALIZATION.md) and [`.bb/MODELS.md`](../.bb/MODELS.md). If setup answers, credentials or integration choices are still placeholders, run the first-run interview described there first: ask the user which agents/models to use for each role and for image/icon generation, whether localization and Open Cloud keys are needed, and verify available MCP access and permissions.

Describe the desired behavior in a project chat. For all but truly trivial edits, use [grill-me](../.bb/skills/grill-me/SKILL.md): inspect relevant code or Studio behavior and resolve open choices one at a time. Questions and answers are part of Grill Me; ask through BB's question interface as required by the skill. If the user has already settled a choice, do not ask again.

Write a short plan covering the change and its verification. Implement the work the user has authorized, then always check the result and report what changed, checks run and limitations. Match the checks to the task: one focused check can be enough for a minor change; significant gameplay changes need meaningful tests when feasible and appropriate Studio checks. Automated tests are not mandatory for every small edit.

A separate reviewer or worker can help with a complex task or independent investigation but is not a required stage. Independent test authoring is the exception: for significant gameplay logic, server-authoritative or economy code, and bug fixes with a reproducible regression, delegate tests to a separate fresh-context BB child chat. Give it the spec and the public API/contracts rather than the implementer's reasoning; it owns `tests/` only and must not weaken assertions to make a failing test pass. The coordinating agent runs `lune run check` and adjudicates each failure as a code bug, test bug, or spec ambiguity. See [.bb/AGENTS.md](../.bb/AGENTS.md) for the full rule. Give any child a focused task and needed context, verify its result, and select its model as described in [.bb/MODELS.md](../.bb/MODELS.md). A fresh chat shares project files and host permissions; it is not a security sandbox. See `bb guide threads` and `bb guide thread-inspection` for child-chat setup.

The bundled grill-me skill comes from [Matt Pocock's standalone version](https://github.com/mattpocock/skills/blob/694fa30311e02c2639942308513555e61ee84a6f/skills/productivity/grill-me/SKILL.md) and includes its [MIT license](../.bb/skills/grill-me/LICENSE).

Consult `docs/PLANE_PAGES.md` when a task depends on a game design decision, roadmap or feature brief. Record agreed game decisions in the relevant Plane page and technical decisions in `docs/`. Reread a Plane page before updating it and preserve collaborators' edits. Report missing access, failed updates or potential conflicts that affect the task.

For Roblox tasks that benefit from practical examples or troubleshooting, follow the [LihFolk Vault skill](../.bb/skills/lihfolk-vault/SKILL.md) during research. [Optional local setup](../README.md#lihfolk-vault) is shared by the agents working in this checkout.

## Large tasks: orchestrator (trial)

When the user asks for it, use the [orchestrator skill](../.bb/skills/orchestrator/SKILL.md): the router thread splits the task and fixes the contracts between subtasks, worker threads write the code and tests with full access in separate worktrees, and the router reviews and integrates the result. Role providers, models and reasoning levels come from [.bb/MODELS.md](../.bb/MODELS.md); they are chosen during [first-run initialization](INITIALIZATION.md), so ask the user instead of assuming a model.

## Workspaces and integration

Give workers exclusive files in a shared workspace and serialize overlapping edits. For larger independent tasks, use separate worktrees when useful; provide any needed uncommitted context, inspect results and integrate sequentially. Preserve unrelated work. The coordinating agent commits the task's changes. Merge or push only with the user's authorization.

## Checks and Studio

Name Lune test scripts `*.spec.luau` anywhere under `tests/`. Run `lune run check` for substantial changes and use Studio for engine or multiplayer behavior. Do not repeat a successful check without a new change, failure or specific unresolved concern. Report passed, failed, skipped and unavailable checks.

For engine verification, connect folders through Studio Script Sync and optionally use Studio MCP. Assign a single integration owner per Studio session; do not sync multiple worktrees to the same Studio folder concurrently. Check relevant client/server behavior and Studio Output, and report anything not tested. Command-line checks do not validate Studio or multiplayer behavior.
