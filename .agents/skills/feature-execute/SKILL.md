---
name: feature-execute
description: Coordinate isolated implementation of an approved feature with workers.
---

Follow docs/AGENT_WORKFLOW.md. Establish a feature branch, interfaces and non-overlapping file ownership. Assign each worker a dedicated worktree and branch, if delegation is available and authorized. Inspect returned diffs and tests; integrate sequentially. If fresh context or worktree isolation is unavailable, report this and use an explicitly described fallback.
