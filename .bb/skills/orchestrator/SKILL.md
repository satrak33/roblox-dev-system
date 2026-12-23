---
name: orchestrator
description: Run a large coding task with a router/planner role and worker threads as coders and test writers. Use when the user runs /orchestrator, asks for the orchestrator workflow, or asks to split a large task across child threads.
---

# Router plans, workers build

Trial workflow. The user starting it authorizes creating the coder and tester threads described here, with full access. It does not authorize merging into the user's branch, pushing or publishing.

The user starts it with `/orchestrator <task>` in the router thread and only has to describe the task. If the task is missing, ask for it. If this thread is not running the router role configured in `.bb/MODELS.md`, say so before planning.

Role providers, models and reasoning levels come from `.bb/MODELS.md`. If any role is still a placeholder or unavailable, stop and ask the user (or run first-run initialization from `docs/INITIALIZATION.md`) before planning or spawning threads.

| Role | Runs on | Owns |
| --- | --- | --- |
| Router | this thread; see `.bb/MODELS.md` | Design, task split, seams, approvals, review, commits, Studio under the playtest lock |
| Coder | coder role from `.bb/MODELS.md` | Internal contracts and code of one subtask |
| Tester | tester role from `.bb/MODELS.md` | Unit tests of one subtask, written from the contract |

A **seam** is what other subtasks or existing code call: public functions with types, remotes, saved data. An **internal contract** covers functions used only inside the subtask.

Skip this workflow when the task is small or its parts keep touching the same files; do that work directly.

If you received a coder or tester brief, you are a worker: follow the brief and ignore the router steps below.

## 1. Plan

1. Settle open design choices with [grill-me](../grill-me/SKILL.md) and read the relevant code.
2. Check `git status`. Worktrees start from a commit, so uncommitted work is missing from them. If the task depends on it, ask the user before committing it.
3. Split the task into at most three parallel subtasks with separate files. Order those that depend on each other.
4. Write each seam: signatures with Luau types, behavior, errors, edge cases, and who calls it. For an isolated subtask with no callers, leave the whole contract to the coder.
5. Show the user the split and the seams, and start once they agree.

## 2. Start the coders

Write one brief per subtask from [the coder brief](references/coder-brief.md) and save it in `$BB_THREAD_STORAGE`. Then, once per subtask, substitute the coder provider, model and reasoning level recorded in `.bb/MODELS.md`:

```bash
bb thread spawn --project "$BB_PROJECT_ID" --parent-self \
  --title "Code: <subtask>" \
  --provider "<coder provider from .bb/MODELS.md>" \
  --model "<coder model from .bb/MODELS.md>" \
  --reasoning-level "<coder reasoning from .bb/MODELS.md>" \
  --permission-mode full \
  --new-environment worktree --base-branch refs/heads/<current branch> \
  --prompt-file "$BB_THREAD_STORAGE/<subtask>-coder.md" --json
```

Keep the returned thread and environment IDs. End your turn while they work: bb wakes you when a child finishes or gets stuck.

## 3. Approve the contract

The coder's first turn returns a contract and no code. Check that it keeps the seam, covers the edge cases and can be tested without Roblox where that is reasonable.

If the coder proposes a seam change, decide it yourself and tell every coder it affects. Ask the user when it changes the behavior they agreed to.

Save the approved seam and internal contract as `$BB_THREAD_STORAGE/<subtask>-contract.md`. From here on it changes only through you.

## 4. Code and tests in parallel

Send the coder the approval with the full approved contract:

```bash
bb thread tell <coder thread> --message-file "$BB_THREAD_STORAGE/<subtask>-approval.md"
```

If the subtask has logic that Lune can test, fill in [the tester brief](references/tester-brief.md) and start a tester in the coder's environment using the tester provider, model and reasoning level recorded in `.bb/MODELS.md`:

```bash
bb thread spawn --project "$BB_PROJECT_ID" --parent-self \
  --title "Tests: <subtask>" \
  --provider "<tester provider from .bb/MODELS.md>" \
  --model "<tester model from .bb/MODELS.md>" \
  --reasoning-level "<tester reasoning from .bb/MODELS.md>" \
  --permission-mode full \
  --environment <coder environment> \
  --prompt-file "$BB_THREAD_STORAGE/<subtask>-tester.md" --json
```

UI, scene and engine behavior get a Studio check from the router instead of a tester.

## Studio playtest lock

Only one agent may use Studio or playtest the game at a time, because Script Sync connects one worktree to the Studio folders. This applies to coders playtesting their own change and to the router's Studio checks; testers still do not use Studio.

The lock file is shared by every worktree at `$(git rev-parse --git-common-dir)/playtest.lock`. Before using Studio, create it with an exclusive create that fails if the file already exists, for example `set -o noclobber` in bash. Write:

```text
agent: <role>, thread <id or title>, subtask <name>
worktree: <absolute path>
playtest: <what is being checked, which place and steps>
started: <ISO 8601 UTC time>
```

If the lock exists, do not overwrite or delete it. A coder reports it to the router and waits; the router decides the order and may remove a stale lock only after checking that the owning thread is no longer running. Remove the lock as soon as the playtest ends, including when it fails.

## 5. Check and integrate

For each subtask, after both threads finish:

1. Read the diff in the worktree, including files outside the allowed list. A worker's "done" is not evidence.
2. Run the new tests. For a failure, compare both sides with the contract and send it to the thread that is wrong. Never weaken a test to make it pass.
3. After two failed fix rounds on the same problem, take it over yourself or ask the user.
4. Commit the subtask in its worktree. Workers do not commit.

Then combine the subtasks one at a time on an integration branch in a worktree, and run `lune run check` there. Ask the user before merging into their branch. Do Studio checks yourself, with one worktree or checkout synced at a time, following the playtest lock above.

Report what changed, passed and failed checks, what was not tested, and how the workflow went: rework rounds per subtask, contract mistakes, and what you had to fix yourself. The user is judging the trial by this.

## Full access

`--permission-mode full` removes both approval prompts and the sandbox. A worktree separates files but does not protect the machine. Keep the limits in both briefs, and leave secrets out of briefs.

If a configured role's model or full mode is unavailable, tell the user and ask before using another.
