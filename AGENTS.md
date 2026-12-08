# Project agent instructions

EGM artifact directory: docs/egm

Read docs/ARCHITECTURE.md and relevant feature documents before changing a feature. Preserve game decisions in docs/GAME_DESIGN.md and docs/decisions/. The Game Elephant and Feature Elephant are separate primary chats: see docs/AGENT_WORKFLOW.md.

Use server authority; validate every remote input and rate limit sensitive actions. Never trust client state. Keep shared code free of server-only dependencies. Use strict Luau for new code. Do not treat Lune tests as Roblox engine or multiplayer tests. Run lune run check from the repository root and report failures and untested behavior. Do not commit or merge without authorization. Never publish without the owner's explicit consent.

When dispatching an independent reviewer, use a fresh conversation context and supply only the target and necessary evidence; verify host capabilities and actual results. A fresh conversation does not isolate project instructions, files or memory. If isolation cannot be established, report the limitation; do not claim an independent review. Respect the installed EGM plugin's instructions when using it.
