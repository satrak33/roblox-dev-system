# Simple BB agent workflow

Describe the desired behavior in a project chat. For all but truly trivial edits, use [grill-me](../.bb/skills/grill-me/SKILL.md): inspect relevant code or Studio behavior and resolve open choices one at a time. Questions and answers are part of Grill Me; ask through BB's question interface as required by the skill. If the user has already settled a choice, do not ask again.

## Reviewed-plan workflow (default)

Use this workflow for every non-trivial task: features, behavior changes, multi-file edits, architecture, security or economy work, and anything with ambiguous requirements. Small, low-risk edits can skip the reviewer and tester threads and go straight to a short plan, implementation and verification.

1. **Main agent studies the request and writes a plan.** Resolve open choices with [grill-me](../.bb/skills/grill-me/SKILL.md), read the relevant code and decisions, and write a concise plan covering the goal, scope, affected files, approach, contracts/seams and verification. For any non-trivial Roblox task, proactively consult the [LihFolk Vault skill](../.bb/skills/lihfolk-vault/SKILL.md) before finalizing the plan: run a targeted lookup, read the TL;DR and relevant sections of the matching notes, use its checklists and common mistakes, and list the note titles used (for example `LihFolk notes: ...`) in the plan. Skip the lookup only for routine local edits or when the vault is unavailable; say so in the report. On conflict, priority is current Roblox Creator Docs and Studio behavior, then project docs, decisions and Plane, then LihFolk Vault.
2. **One plan review.** Spawn a fresh BB child thread using the Plan reviewer role from [`.bb/MODELS.md`](../.bb/MODELS.md). Give it the original user request, the proposed plan, the relevant files or constraints and the LihFolk notes used (if any). It is read-only and returns **at most five critical gaps**, ranked by impact. Each gap must explain why it breaks a requirement, behavior, contract, safety or verification, plus the concrete fix. Do not nitpick style, naming, optional improvements or speculative concerns. If there are no critical gaps, it says so. There is one review pass, not an open-ended debate.
3. **Revise and present the plan to the user.** The main agent decides on each gap (accept or reject with a reason), updates the plan, and shows the user the revised plan together with a compact review summary: each gap and how it was resolved. Do not start implementation until the user approves the plan.
4. **Write contracts.** After user approval, the main agent writes the public seams and internal contracts for the implementation: signatures with Luau types, behavior, errors, edge cases, who calls each function, allowed files and what can be tested in Lune. For high-stakes functionality (player data, purchases, paid random items, remotes and security), carry the relevant LihFolk Vault invariants and edge cases from the matching notes' `Common mistakes` and `Checklist` sections into the contract. Store the contract where the tester thread can read it (for example `$BB_THREAD_STORAGE/<task>-contract.md`).
5. **Implement and test in parallel.** The main agent implements the approved contract itself in the agreed source files. When the task has behavior that Lune tests can cover, spawn a Tester BB child thread using the Tester role from [`.bb/MODELS.md`](../.bb/MODELS.md) in the same worktree (a fresh worktree from the current base, or the current checkout when appropriate).
   - **Tester** writes tests from the approved contract, not from the main agent's implementation. It owns `tests/` only, must not edit `src/`, and must not weaken assertions to make a failing test pass. If the contract is contradictory or unclear, it reports that instead of guessing.
   - The tester does not commit, push or publish. Give it a focused brief and the limits below.
   - Spawn additional testers only when the plan has independent subtasks with non-overlapping test files (at most three in parallel).
6. **Verify.** The main agent reads the diff, runs `lune run check` and the new tests, and compares both sides against the contract. Fix code failures itself and send test failures to the tester thread that is wrong. After two failed fix rounds on the same problem, take it over or ask the user. Never weaken a test to make it pass.
7. **Attacker red-team review (attack surface only).** After checks and tests pass, if the change touches the attack surface — remotes/network or validation, server authority, player data/ProfileStore/DataStore, economy, purchases/receipts/odds, physics/movement/combat, client-server trust, or replicated secrets/admin config — spawn a fresh BB child thread using the Attacker role from [`.bb/MODELS.md`](../.bb/MODELS.md) in the same worktree. Give it the original request, the approved contract, changed files/diff, test and check results, and the LihFolk notes used. It follows [the Attacker skill](../.bb/skills/attacker/SKILL.md), is read-only (no repository edits, commits, pushes, saves or publishes), and returns ranked exploitable findings to the main agent. It may run Studio checks only under the playtest lock, only through in-memory `execute_luau` checks against the project's own handlers, and never against live data. Pure UI, docs, localization and trivial edits skip this step.
8. **Resolve findings and recheck.** Confirmed **Critical/High** findings on the current task's attack surface block commit: the main agent fixes the code itself, reruns `lune run check` and the tests, and asks the same Attacker thread to recheck the fixes (at most two rounds). If a blocking finding remains after two rounds, take it over or ask the user. Medium/Low findings and accepted risks are recorded in the report; pre-existing/out-of-scope findings are reported separately and do not block the task. Never weaken a test to make the review pass.
9. **Integrate and commit.** After checks and tests pass and no blocking Attacker finding remains (or the user explicitly accepts the risk), integrate the changes, run checks again if needed, and commit the task's changes locally. Merge or push only with the user's authorization.
10. **Report.** State what changed, which checks passed, failed, were skipped or unavailable, what remains untested, the review gaps and how they were resolved, and the Attacker findings with their resolution (or that the task skipped Attacker review). List the LihFolk Vault notes used (if any) and note when the vault was unavailable or the lookup returned nothing.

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

LihFolk notes used:
<titles or "none">

Return at most 5 critical gaps, ranked by impact. A gap qualifies only if the plan would fail a requirement, behavior, contract, safety rule or verification. For each gap give: what is missing or wrong, why it matters, and the concrete correction. Do not mention style, naming, optional improvements or speculative concerns. If there are no critical gaps, say "No critical gaps".
```

### Tester brief

```text
You write tests for this task. Follow this brief; do not create other threads.

Contract (fixed): <approved seams and internal contract>
Module path: <path tests require>
Follow the style of: <existing specs and tests/helpers/>
You may change: <tests/name.spec.luau>. It owns tests/ only; do not edit src/.
Write tests from the contract, not from the implementation. Cover expected behavior, boundaries, invalid input and each error in the contract. If the contract is unclear or contradicts itself, report it instead of guessing. Do not commit, push or publish.
Run stylua on the spec and run it with `lune run <spec>` if the module exists. It may fail while the implementation is unfinished; report that and do not change the test to match unfinished code.
Reply with cases covered, the run result, unclear points and what Lune cannot test.
```

### Attacker brief

```text
You are the Attacker, an independent red-team security reviewer for this task. Follow .bb/skills/attacker/SKILL.md. Read-only: do not edit repository files, commit, push, save or publish the place. Report exploitable vulnerabilities to the main agent; do not write exploit scripts or name exploit tools.

Original request:
<request>

Approved contract:
<path or inline contract>

Changed files/diff:
<paths and diff>

Tests and checks already run:
<commands and results>

LihFolk notes used:
<titles or "none">

Attack surface in scope:
<remotes/data/economy/physics/client-server trust/etc.>

Find what a real Roblox exploiter could abuse in the current change, rank findings by severity, give concrete fixes, and list pre-existing/out-of-scope issues separately. Use Studio only under the playtest lock and only through in-memory execute_luau checks against the project's own handlers, never live data. Reply with checks performed, ranked findings (severity, confidence, file/line, boundary, scenario, impact, fix, verification), top fixes, pre-existing findings, and anything unverified.
```

## Studio playtest lock

Only one agent may use Studio or playtest the game at a time, because Script Sync connects one worktree to the Studio folders. This applies to the main agent's Studio checks, the Attacker's in-memory Studio checks and any worker using Studio. Testers do not use Studio.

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
