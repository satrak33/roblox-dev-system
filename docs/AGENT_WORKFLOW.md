# Simple BB agent workflow

This is a lightweight, project-owned workflow inspired by Elephant and Goldfish. It uses BB's child chats and does not require an Elephant Goldfish plugin. The role names do not mean that the official EGM isolation or review process was used.

## Roles

- **Game Elephant:** the long-lived main chat. Understands the game, discusses decisions with the user, maintains durable project memory and coordinates tasks. It delegates implementation to a worker for a small change or a Feature Elephant for substantial work, and reviews the result.
- **Feature Elephant:** a child chat for one task. Reads relevant context, makes a concise plan, gets a Goldfish review, resolves useful findings, and implements or coordinates workers. It reports the changes, checks and limitations to its parent.
- **Goldfish:** a new, focused child chat that reviews the plan with fresh conversation context. Give it the task, plan and essential files; ask for concrete gaps, risks and missing checks, or state that none were found. It does not edit files or implement the task. The Feature Elephant checks the actual response before proceeding.
- **Workers:** child chats assigned small, clear implementation tasks, including standalone small changes. Give each an explicit scope, file ownership, acceptance criteria and expected report. One worker is enough for a small change or when work cannot safely be divided.

For a small, straightforward request with clear existing behavior, the Game Elephant starts one worker to make the change and perform focused checks. Skip a separate Feature Elephant, written plan, Goldfish review, extra workers and unnecessary documentation. The Game Elephant inspects the result, commits the task's changes and reports the checks and limitations. If an active Feature Elephant already owns the relevant mechanic, it may handle a small follow-up directly without restarting the full cycle. Escalate to the substantial workflow if the change reveals significant uncertainty, broader effects or security-sensitive risks.

For these small changes, give the worker only the task, relevant files and necessary current decisions. Read only context needed to implement the change safely; still consult the relevant Plane page when it is needed to understand or update a game decision. Prefer one appropriate focused check; do not add tests just to increase coverage. After a successful check, do not rerun it or expand verification unless code changes, a failure or a specific unresolved risk justifies it. If a check fails, fix the issue and rerun the affected check when feasible; otherwise report the failure. The coordinator reviews the worker's evidence without duplicating its successful checks. Give a short report of the change, the check and any limitation.

For a substantial task: plan → fresh Goldfish review → address findings → implement → verify → report. Do not invent review results. Follow the user's approval requirements and do not ask for plan approval unless requested or genuinely necessary.

Keep shared game design, roadmap, feature briefs and game decisions in Plane; find their pages through `docs/PLANE_PAGES.md`. Read the relevant current pages before planning or implementation and record agreed changes there. Before an authorized update, reread the page and preserve collaborators' edits. If access is unavailable or a conflict is uncertain, report it rather than inventing content or claiming an update succeeded. Keep technical architecture, folder structure, Studio mappings and technical decisions locally in `docs/`. Don't create lengthy specifications for simple tasks.

## Using child chats in BB

Add the repository as a BB project and start a new main chat. Ask it to act as the Game Elephant and describe the game or task. It delegates through BB's CLI when available: consult `bb guide threads` and `bb guide thread-inspection` for the installed version. Within the parent chat, use `bb thread spawn` with the current project, `--parent-self`, an explicit environment, the role's provider, model and reasoning from `.bb/MODELS.md`, and a focused prompt. A child Feature Elephant can use the same mechanism to create its reviewer and workers. Keep children visible by default so they are easy to follow.

Example for a PowerShell-based BB chat, after confirming the variables and workspace with `bb status --json`:

```powershell
bb thread spawn --project $env:BB_PROJECT_ID --parent-self --environment $env:BB_ENVIRONMENT_ID --provider codex --model gpt-6.1-terra --reasoning-level xhigh --title "Feature Elephant" --prompt "Plan and coordinate the requested feature. Follow docs/AGENT_WORKFLOW.md; report the result to your parent." --json
```

Replace the example prompt with the actual task, relevant decisions, acceptance criteria and constraints. Pass relevant Plane page links and current context to children; verify their access when they need to read a page. For a reviewer, include the specific plan and give read-only instructions; for a worker, include its owned files. Use `--prompt-file` for longer prompts. Inspect the returned child and its environment, wait for completion with `bb thread wait`, then read `bb thread output` and verify the reported work. Handle failures or blocked children explicitly; do not treat dispatch as completion. See `bb guide thread-inspection` for current commands. If BB or its context variables are unavailable, report the blocker; the Game Elephant must not implement the change itself unless the user explicitly requests that fallback. Never pretend a review happened.

## Workspaces and integration

BB may create a new worktree by default. For a plan reviewer or coordinated non-overlapping edits, explicitly select the parent's current environment so the child can see the actual plan and uncommitted changes. Shared workspace is not isolation: agree on exclusive files before parallel edits, and serialize overlapping edits. A reviewer is instructed not to write, but retains its host-granted permissions.

For larger independent tasks, use separate worktrees only when useful. Ensure they start from the intended current commit; uncommitted files are not automatically shared. Assign exclusive ownership, inspect each branch and integrate sequentially. Never discard uncommitted work. Only the coordinating agent creates the final task commit; a worker may commit in its own worktree only when explicitly assigned to do so. Do not merge or push without the user's authorization.

## Tests

Plan meaningful checks for significant gameplay logic, including expected behavior and important boundary or invalid-input cases. Add regression tests for bug fixes when practical; avoid tests that only duplicate implementation or add no useful coverage. Put Lune test scripts directly in `tests/`. Run `lune run check` for substantial changes; for small, low-risk changes a focused check can be sufficient. Run Studio checks when needed for behavior that depends on the Roblox engine or multiplayer. Report passed, failed, skipped and unavailable checks, including when a useful test cannot run.

## Studio

For engine verification, connect folders through Studio Script Sync and optionally use Studio MCP. Assign a single integration owner per Studio session; do not sync multiple worktrees to the same Studio folder concurrently. Check the relevant client/server behavior and Studio Output, and report anything not tested. Command-line checks do not validate Studio or multiplayer behavior.
