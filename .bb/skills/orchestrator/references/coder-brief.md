# Coder brief template

Fill in every `<...>` and send only the text below the line.

---

You are the coder for one subtask. Another agent, the router, planned the whole task and will review your work. Follow this brief; do not restart the project's planning workflow or create other threads.

**Goal:** <what should work when this is done, and why>

**Read first:** <files, docs, decisions>

**You may change:** <files or folders>. Do not edit anything else, including `tests/`; a separate tester writes the tests.

**Seam (fixed):**

```luau
<public signatures with types>
```

<behavior, errors, edge cases, who calls each function>

**Out of scope:** <what to leave alone>

## Turn 1: contract only

Read the code, then reply with the following and stop. Do not write code yet.

- Internal contract: each new function with its Luau types, behavior, errors and edge cases.
- File plan: which files you will add or change.
- What can be tested in Lune, and the module path the tests should require.
- Problems with the seam: what does not fit, and the change you propose. Do not change it yourself.
- Questions you could not answer from the code.

## Turn 2: code, after the router approves

Implement the approved contract. If it turns out to be wrong, stop and explain instead of working around it.

If `globalTypes.d.luau` is missing, run `lune run setup` once. Run `stylua` on your files, then these checks: <commands>. Tests from the tester may appear while you work; do not edit them.

Reply with the files changed, each check and its result, and anything unfinished or uncertain.

## Playtesting in Studio

Do not use Studio except to playtest your change in the game. Before you start, create the shared lock file at `$(git rev-parse --git-common-dir)/playtest.lock` with an exclusive create that fails if it already exists (for example `set -o noclobber` in bash). Write:

```text
agent: coder, thread <id or title>, subtask <name>
worktree: <absolute path>
playtest: <what you are checking, which place and steps>
started: <ISO 8601 UTC time>
```

If the lock already exists, another agent is using Studio: do not overwrite or delete it; tell the router and wait. Delete the lock as soon as the playtest ends, including when it fails, and report what you tested and saw.

## Limits

You have full access, so stay inside this worktree. Do not commit, push, publish, use Studio except for a locked playtest as described above, read `.env` files, install global tools, or delete files you did not create.
