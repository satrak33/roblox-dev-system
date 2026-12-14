# BB project instructions

For Roblox research where practical examples, failure modes or implementation tradeoffs would help, use the [LihFolk Vault skill](skills/lihfolk-vault/SKILL.md). Use its asset pack workflow when the user asks for LihFolk assets or to install the full package. Use Creator Docs for current platform facts and follow the project's decisions and Studio mappings.

Read docs/AGENT_WORKFLOW.md and .bb/MODELS.md before working. Project skills are maintained in .bb/skills. When spawning BB children, apply the role's model preferences explicitly.

For every task except a truly trivial edit, read .bb/skills/grill-me/SKILL.md and use it to resolve open design choices; do not re-ask questions already answered. Write a short plan, implement the authorized work, and always verify the result with checks appropriate to the change. Use a separate reviewer or worker when useful for a complex task, not as a mandatory step; verify their results. A child follows its assignment without restarting the workflow. See docs/AGENT_WORKFLOW.md.

Read docs/ARCHITECTURE.md and relevant local technical decisions before changing a feature. For game design, mechanics, roadmap, feature briefs and game decisions, use docs/PLANE_PAGES.md to find the current Plane pages and read the relevant pages before work. Plane is the source of truth for these shared game documents. Record agreed game decisions there; keep technical architecture decisions locally in docs/decisions/.

When Plane access or a required page is unavailable, tell the user what could not be read or updated; do not invent its contents or silently substitute a local copy. Before an authorized Plane update, reread the current page and preserve others' edits. If concurrent changes or an uncertain update could overwrite work, stop and report the conflict instead of claiming success. Keep the page index current when links change.

Before editing, check Git status and preserve unrelated changes. After each completed task that changes repository files, the coordinating agent reviews the diff and creates a local commit with a clear message containing only that task's changes. Delegated reviewers and workers do not commit unless explicitly assigned ownership of a separate worktree and told to do so. Do not include unrelated or pre-existing changes; if they overlap, stage only the relevant changes. If there is nothing to commit or a commit cannot be made, explain why. Report the commit to the user. If a relevant change appears to have been unintentionally reverted, compare the affected files with Git history, tell the user, and do not restore it automatically without understanding why it changed.

Follow the project's actual structure and the user's current Studio Script Sync mappings. Edit synced scripts through their project files. When asked to change scene objects or UI, make the requested persistent changes in Studio's edit mode when Studio tools are available; do not substitute changes visible only during play. Save and restore the edit-mode camera's position, focus, and type when temporarily changing it for a capture. Report when Studio access or testing is unavailable.

When the project has enough structure to benefit from it, create or update docs/PROJECT_STRUCTURE.md with significant directories and their Studio mappings. Document agreed UI conventions in docs/GUI.md when useful, and update these documents when relevant decisions change. Do not create speculative game folders or invent design decisions.

Save generated image assets under `assets/images/` with descriptive names. Use `.bb/skills/roblox-icon/SKILL.md` for in-game interface icons.

Keep project code under `src/` and follow the actual Studio Script Sync mappings. Store local CSV and JSON localization exports under `localization/`, where Git ignores both formats.

For Roblox experience statistics and insights use [.bb/skills/roblox-analytics](skills/roblox-analytics/SKILL.md). Keep Open Cloud keys in the root `.env` or process environment. Never print secrets or put them in chat, synced files, reports or Git. Keep analytics exports under `analytics/`.

When the user requests a build or before serious changes to a place, follow the local place snapshot workflow in the README. Save the correct local place first, then copy it into builds/ with a new name; never claim that a cloud save, an unsaved place, or a copy of an older file contains the latest Studio changes. Ask for the local path or the necessary manual save when unavailable.

When a feature needs functionality that existing dependencies or a well-established library can provide, consider reusing it instead of building and maintaining a custom solution. Check that the library fits the requirements, Roblox runtime and project architecture, and assess its maintenance, documentation, license and relevant risks. Prefer existing dependencies when suitable; add a new one only when its benefits justify its cost. Verify how it will be installed in Studio, and test the integration. For simple or specialized needs, a small project-owned implementation may be preferable.

For significant gameplay logic, add meaningful unit tests for expected behavior and important boundaries or invalid inputs when feasible. When fixing a bug, add a regression test that reproduces it when practical. Do not require tests for trivial changes or write tests merely to increase their number. Name Lune test scripts `*.spec.luau` anywhere under `tests/`. If a useful test cannot run in Lune, use an appropriate Studio check or explain what remains untested.

Use server authority; validate every remote input and rate limit sensitive actions. Never trust client state. Keep shared code free of server-only dependencies. Luau defaults to nonstrict; use explicit types or a file's --!strict directive when useful. Do not treat Lune tests as Roblox engine or multiplayer tests. Choose checks proportional to the change: for a small, low-risk change, use one focused check when it covers the relevant behavior; for substantial changes, run lune run check from the repository root and add Studio checks when needed. Do not repeat successful checks without a new change, failure or unresolved concern. Report passed, failed, skipped and unavailable checks and untested behavior. Do not merge without authorization. Never push or publish without the owner's explicit consent.

Handle `pcall` failures explicitly. Recover if the failure is expected and there is a defined fallback, log unexpected failures with context, or return the error to the caller that handles it. In cleanup, prefer checking the relevant state before invoking the operation.

When the user asks for a subagent or reviewer in BB, use a new BB thread (`bb thread spawn`) and apply `.bb/MODELS.md`. Give reviewers the plan and necessary evidence, and verify that they returned a review. A fresh BB thread shares project instructions, files, and permissions.
