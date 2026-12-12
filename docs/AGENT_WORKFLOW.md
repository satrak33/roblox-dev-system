# Simple BB agent workflow

Start a BB chat as the Feature Elephant for the feature you want to work on. Describe the behavior you want to see in the game.

## Roles

- **Feature Elephant** works directly with the user. It clarifies the feature, prepares the plan for approval, implements the approved plan and shows what changed and what was tested.
- **Goldfish** reviews the plan in a fresh BB child chat. It reports gaps in the proposed behavior, risks and missing checks.
- **Worker** is optional. Use one for a quick, bounded investigation or an independent task that benefits from parallel work. The Feature Elephant owns the combined result.

## From idea to implementation

1. Start with [grill-me](../.bb/skills/grill-me/SKILL.md). Inspect the relevant code or Studio behavior, then clarify one open decision at a time. If the user has already settled the relevant decisions, go straight to drafting the plan.
2. Write a short plan covering the intended behavior, what will change and how to verify it. Get Goldfish's review and address the findings. Bring any new design choice back to the user.
3. Show the reviewed plan in the Feature Elephant chat and ask for explicit approval. Planning and read-only investigation can continue while approval is pending. Start edits in the repository or Studio and assign implementation to Workers only after the user approves the plan.
4. Implement the plan and report the result and checks in the same chat. Keep small follow-ups already covered by the approved plan there. If scope, behavior, or risks materially change, review the updated plan and get approval again before implementing those changes.

The bundled skill comes from [Matt Pocock's standalone version](https://github.com/mattpocock/skills/blob/694fa30311e02c2639942308513555e61ee84a6f/skills/productivity/grill-me/SKILL.md) and includes its [MIT license](../.bb/skills/grill-me/LICENSE).

Consult `docs/PLANE_PAGES.md` when a task depends on a game design decision, roadmap or feature brief. Record agreed game decisions in the relevant Plane page and technical decisions in `docs/`. Reread a Plane page before updating it and preserve collaborators' edits. Report missing access, failed updates or potential conflicts that affect the task.

## Using child chats in BB

From the Feature Elephant chat, use `bb thread spawn` for Goldfish and any Workers. Pass the current project, `--parent-self`, the intended environment, the selected provider and model from `.bb/MODELS.md`, and a focused prompt. Keep children visible by default. See `bb guide threads` and `bb guide thread-inspection` for the installed CLI.

In PowerShell, confirm the project and environment with `bb status --json`, then adapt this Goldfish example.

```powershell
bb thread spawn --project $env:BB_PROJECT_ID --parent-self --environment $env:BB_ENVIRONMENT_ID --provider codex --model gpt-6.1-terra --reasoning-level xhigh --title "Goldfish" --prompt-file $reviewPromptPath --json
```

Set `$reviewPromptPath` to a file containing the task, plan, relevant files and instructions to review without editing. For a Worker, give a concrete question or deliverable, owned files for edits and acceptance criteria. Verify the selected environment, wait with `bb thread wait`, then read `bb thread output` and check the result. If Goldfish is unavailable for a feature, report the missing review and use a fallback only with the user's approval. If an optional Worker is unavailable, the Feature Elephant can do that work directly.

## Workspaces and integration

Use the Feature Elephant's environment when Goldfish needs to see the current plan or uncommitted files. A fresh chat shares the permissions granted by its host. Give workers exclusive files in a shared workspace and serialize overlapping edits.

For larger independent tasks, use separate worktrees when useful. Start them from the intended commit and provide any required uncommitted context explicitly. Inspect each branch and integrate sequentially. Preserve uncommitted work. The Feature Elephant creates the task commit. A Worker may commit in its own worktree if explicitly assigned that responsibility. Merge or push only with the user's authorization.

## Tests

Plan meaningful checks for gameplay logic and add regression tests for bug fixes when practical. Name Lune test scripts `*.spec.luau` anywhere under `tests/`. Run `lune run check` for substantial changes and use Studio for engine or multiplayer behavior. When a focused check covers a small change, rerun it only after a code change, failure or specific unresolved risk. Report passed, failed, skipped and unavailable checks to the user.

## Studio

For engine verification, connect folders through Studio Script Sync and optionally use Studio MCP. Assign a single integration owner per Studio session; do not sync multiple worktrees to the same Studio folder concurrently. Check the relevant client/server behavior and Studio Output, and report anything not tested. Command-line checks do not validate Studio or multiplayer behavior.
