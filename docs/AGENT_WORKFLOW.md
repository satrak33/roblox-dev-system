# Agent workflow

## Sessions and durable memory

Keep one long-lived primary chat in Codex or BB as Game Elephant. Start it with: “Act as Game Elephant. Read docs/GAME_DESIGN.md, docs/ARCHITECTURE.md, docs/ROADMAP.md and relevant decisions; help me define the game and prepare feature briefs.” It is a primary chat instructed to take this role, not a persistent background agent or a custom subagent.

For each approved feature, start a separate primary chat in the same repository: “Act as Feature Elephant for docs/features/<file>. Plan and coordinate this feature; report decisions and test evidence.” Resume or replace chats as needed; Git-tracked Markdown is the source of truth, not chat history. Game Elephant receives a short report, not all worker logs.

## Choose a mode

- Direct: a small, clear change, normal tests and review.
- EGM Lite: small feature/refactor; use the official egm-lite only where installed and available, following its state machine, triggers and gates.
- Full EGM: complex feature; invoke the installed EGM brainstorm/draft/review workflow, following its own instructions and approvals. In BB, the community Elephant Goldfish plugin provides a separate spec and review workflow; follow its own gates rather than assuming it includes official egm-lite. The local skills are complements, not replacements.

An EGM Goldfish is a fresh-context reviewer. Verify actual host support and follow the installed plugin's isolation preflight. Fresh chat context does not isolate AGENTS.md, the filesystem or memory; report the limits. The local worker is an implementation role, not an official EGM reviewer. Custom agent definitions apply to subagents, not automatic activation of primary chats.

In BB, `.bb/AGENTS.md` supplies provider-neutral project instructions and `.bb/skills` exposes project skills. Keep them aligned with their `.agents/skills` counterparts; the check command verifies this. Plugin reviews use fresh BB workers with the selected environment's tool permissions, after explicit installation-wide consent, or a separately configured tool-less endpoint. The plugin's spec changes are proposed and require explicit confirmation. See the [BB plugin](https://github.com/Jehu/bb-elephant-goldfish) for its actual workflow. `.codex/agents` definitions apply only when supported by the selected Codex provider; do not claim other providers loaded them.

## Branches and worktrees

Start with a clean, committed base and a feature branch. Example in a terminal; choose paths permitted by your host and replace placeholders:

```sh
git switch -c feature/example
git worktree add -b agent/example-a ../example-a feature/example
git worktree add -b agent/example-b ../example-b feature/example
```

Define interfaces and exclusive file ownership first. Give workers only their assigned worktree, branch, brief and required references. Workers report their diff and tests. A worktree shares the Git object database; it does not provide a security sandbox, and each branch has separate uncommitted changes. Arrange commits only when authorized, inspect them, then integrate serially into the feature branch, resolving conflicts and rerunning checks. Never remove a worktree containing uncommitted work. Merge to main or publish only with authorization. In Codex desktop, use its worktree controls if available and respect its location rules.

## Studio

Studio is optional for the base checks. For engine verification, connect the project folders using Studio Script Sync as described in README, and optionally enable the official Studio MCP integration. Assign a single integration owner per Studio session. Test client/server behavior, validation, respawn, lifecycle and Output logs; save evidence. Neither MCP nor multiplayer behavior is validated by the command-line checks. Review sync conflicts before switching branches or applying changes; do not sync multiple worktrees to the same Studio folder concurrently.

References: [Codex subagents](https://developers.openai.com/codex/multi-agent/), [Codex skills](https://developers.openai.com/codex/skills/), [EGM Codex integration](https://github.com/google/elephant-goldfish-model/blob/main/docs/codex.md), [Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp).
