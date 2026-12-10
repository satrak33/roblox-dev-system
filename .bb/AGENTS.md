# BB project instructions

Read docs/AGENT_WORKFLOW.md and .bb/MODELS.md before working. Project skills are maintained in .bb/skills. When spawning BB children, apply the role's model preferences explicitly.

Use the lightweight BB workflow in docs/AGENT_WORKFLOW.md: the long-lived Game Elephant delegates substantial tasks to a Feature Elephant child chat, which has a fresh Goldfish child review the plan before implementation and may assign clear, non-overlapping parts to worker children. A child follows its assigned role rather than starting the workflow over. Use direct execution for small changes. These are roles in BB chats, not claims of the official EGM plugin or security isolation. Verify child results; if delegation is unavailable, explain and continue with an honest fallback.

Read docs/ARCHITECTURE.md and relevant feature documents before changing a feature. Preserve game decisions in docs/GAME_DESIGN.md and docs/decisions/.

Before editing, check Git status and preserve unrelated changes. After each completed task that changes repository files, the coordinating agent reviews the diff and creates a local commit with a clear message containing only that task's changes. Delegated reviewers and workers do not commit unless explicitly assigned ownership of a separate worktree and told to do so. Do not include unrelated or pre-existing changes; if they overlap, stage only the relevant changes. If there is nothing to commit or a commit cannot be made, explain why. Report the commit to the user. If a relevant change appears to have been unintentionally reverted, compare the affected files with Git history, tell the user, and do not restore it automatically without understanding why it changed.

Follow the project's actual structure and the user's current Studio Script Sync mappings. Edit synced scripts through their project files. When asked to change scene objects or UI, make the requested persistent changes in Studio's edit mode when Studio tools are available; do not substitute changes visible only during play. Save and restore the edit-mode camera's position, focus, and type when temporarily changing it for a capture. Report when Studio access or testing is unavailable.

When the project has enough structure to benefit from it, create or update docs/PROJECT_STRUCTURE.md with significant directories and their Studio mappings. Document agreed UI conventions in docs/GUI.md when useful, and update these documents when relevant decisions change. Do not create speculative game folders or invent design decisions.

Save generated image assets intended for the project under assets/images/; use descriptive names and add subfolders when useful. Keep project code under src/ and follow the actual Studio Script Sync mappings. Store local localization CSV tables under localization/; CSV files there are ignored by Git.

When the user requests a build or before serious changes to a place, follow the local place snapshot workflow in the README. Save the correct local place first, then copy it into builds/ with a new name; never claim that a cloud save, an unsaved place, or a copy of an older file contains the latest Studio changes. Ask for the local path or the necessary manual save when unavailable.

When a feature needs functionality that existing dependencies or a well-established library can provide, consider reusing it instead of building and maintaining a custom solution. Check that the library fits the requirements, Roblox runtime and project architecture, and assess its maintenance, documentation, license and relevant risks. Prefer existing dependencies when suitable; add a new one only when its benefits justify its cost. Verify how it will be installed in Studio, and test the integration. For simple or specialized needs, a small project-owned implementation may be preferable.

Use server authority; validate every remote input and rate limit sensitive actions. Never trust client state. Keep shared code free of server-only dependencies. Use strict Luau for new code. Do not treat Lune tests as Roblox engine or multiplayer tests. Run lune run check from the repository root and report failures and untested behavior. Do not merge without authorization. Never push or publish without the owner's explicit consent.

When dispatching a reviewer, use a new BB chat, supply the plan and necessary evidence, and verify it actually returned a review. A fresh conversation does not isolate project instructions, files or permissions; describe it as a fresh-context review, not a security sandbox or official EGM review.
