# Simple BB agent workflow

Describe the desired behavior in a project chat. For all but truly trivial edits, use [grill-me](../.bb/skills/grill-me/SKILL.md): inspect relevant code or Studio behavior and resolve open choices one at a time. Questions and answers are part of Grill Me; ask through BB's question interface as required by the skill. If the user has already settled a choice, do not ask again.

## Reviewed-plan workflow (default)

Use this workflow for every non-trivial task: features, behavior changes, multi-file edits, architecture, security or economy work, and anything with ambiguous requirements. Small, low-risk edits can skip the reviewer and worker threads and go straight to a short plan, implementation and verification.

1. **Main agent studies the request and writes a plan.** Resolve open choices with [grill-me](../.bb/skills/grill-me/SKILL.md), read the relevant code and decisions, and write a concise plan covering the goal, scope, affected files, approach, contracts/seams and verification.
2. **One plan review.** Spawn a fresh BB child thread using the Plan reviewer role from [`.bb/MODELS.md`](../.bb/MODELS.md). Give it the original user request, the proposed plan and the relevant files or constraints. It is read-only and returns **at most five critical gaps**, ranked by impact. Each gap must explain why it breaks a requirement, behavior, contract, safety or verification, plus the concrete fix. Do not nitpick style, naming, optional improvements or speculative concerns. If there are no critical gaps, it says so. There is one review pass, not an open-ended debate.
3. **Revise and present the plan to the user.** The main agent decides on each gap (accept or reject with a reason), updates the plan, and shows the user the revised plan together with a compact review summary: each gap and how it was resolved. Do not start implementation until the user approves the plan.
4. **Write contracts.** After user approval, the main agent writes the public seams and internal contracts for the implementation: signatures with Luau types, behavior, errors, edge cases, who calls each function, allowed files and what can be tested in Lune. Store them where the worker threads can read them (for example `$BB_THREAD_STORAGE/<task>-contract.md`).
5. **Tester and Coder in parallel.** Spawn two BB child threads using the Tester and Coder roles from [`.bb/MODELS.md`](../.bb/MODELS.md) in the same worktree (a fresh worktree from the current base, or the current checkout when appropriate).
   - **Tester** writes tests from the approved contract, not from the coder's implementation. It owns `tests/` only, must not edit `src/`, and must not weaken assertions to make a failing test pass. If the contract is contradictory or unclear, it reports that instead of guessing.
   - **Coder** implements the approved contract in the agreed source files only. It must not edit `tests/`. If it finds the contract wrong, it stops and reports instead of working around it.
   - Neither worker commits, pushes or publishes. Give each a focused brief and the limits below.
   - Split into multiple coder/tester pairs only when the plan has independent subtasks with non-overlapping files (at most three in parallel).
6. **Verify and integrate.** The main agent reads the diff (including files outside the allowed list), runs `lune run check` and the new tests, and compares both sides against the contract. Send each failure to the thread that is wrong. After two failed fix rounds on the same problem, take it over or ask the user. Never weaken a test to make it pass. Then integrate the changes, run checks again if needed, and commit the task's changes locally. Merge or push only with the user's authorization.
7. **Report.** State what changed, which checks passed, failed, were skipped or unavailable, what remains untested, the review gaps and how they were resolved.

## Briefs

### Reviewer brief

```text
You are reviewing a plan, not implementing it. Read-only: do not edit files.

Original request:
<request>

Proposed plan:
<plan>

Relevant files/constraints:
<paths and context>

Return at most 5 critical gaps, ranked by impact. A gap qualifies only if the plan would fail a requirement, behavior, contract, safety rule or verification. For each gap give: what is missing or wrong, why it matters, and the concrete correction. Do not mention style, naming, optional improvements or speculative concerns. If there are no critical gaps, say "No critical gaps".
```

### Coder brief

```text
You are the coder for this task. Follow this brief; do not create other threads or change the plan.

Goal: <what should work and why>
Read first: <files, docs, decisions>
Contract (fixed): <approved seams and internal contract>
You may change: <files or folders>. Do not edit tests/ or anything else. Do not commit, push or publish.
If the contract is wrong, stop and report it instead of working around it.
Run stylua on your files and the listed checks: <commands>.
Reply with files changed, each check and its result, and anything unfinished or uncertain.
```

### Tester brief

```text
You write tests for this task. Follow this brief; do not create other threads.

Contract (fixed): <approved seams and internal contract>
Module path: <path tests require>
Follow the style of: <existing specs and tests/helpers/>
You may change: <tests/name.spec.luau>. It owns tests/ only; do not edit src/.
Write tests from the contract, not from the coder's files. Cover expected behavior, boundaries, invalid input and each error in the contract. If the contract is unclear or contradicts itself, report it instead of guessing. Do not commit, push or publish.
Run stylua on the spec and run it with `lune run <spec>` if the module exists. It may fail while the coder is unfinished; report that and do not change the test to match unfinished code.
Reply with cases covered, the run result, unclear points and what Lune cannot test.
```

## Studio playtest lock

Only one agent may use Studio or playtest the game at a time, because Script Sync connects one worktree to the Studio folders. This applies to coders playtesting their own change, the main agent's Studio checks and any worker using Studio. Testers do not use Studio.

The lock file is shared by every worktree at `$(git rev-parse --git-common-dir)/playtest.lock`. Before using Studio, create it with an exclusive create that fails if the file already exists, for example `set -o noclobber` in bash. Write:

```text
agent: <role>, thread <id or title>, task <name>
worktree: <absolute path>
playtest: <what is being checked, which place and steps>
started: <ISO 8601 UTC time>
```

If the lock exists, do not overwrite or delete it. Report it to the main agent and wait. The main agent decides the order and may remove a stale lock only after checking that the owning thread is no longer running. Remove the lock as soon as the playtest ends, including when it fails.

## Workspaces and integration

Give workers exclusive files in a shared workspace and serialize overlapping edits. Use separate worktrees when useful; provide any needed uncommitted context, inspect results and integrate sequentially. Preserve unrelated work. The coordinating agent commits the task's changes. Merge or push only with the user's authorization.

## Checks and Studio

Name Lune test scripts `*.spec.luau` anywhere under `tests/`. Run `lune run check` for substantial changes and use Studio for engine or multiplayer behavior. Do not repeat a successful check without a new change, failure or specific unresolved concern. Report passed, failed, skipped and unavailable checks.

For engine verification, connect folders through Studio Script Sync and optionally use Studio MCP. Assign a single integration owner per Studio session; do not sync multiple worktrees to the same Studio folder concurrently. Check relevant client/server behavior and Studio Output, and report anything not tested. Command-line checks do not validate Studio or multiplayer behavior.
