# BB model preferences

<!--
  This template intentionally leaves every model and agent choice blank.
  Fill this file during the project's first-run initialization (see
  docs/INITIALIZATION.md). Ask the user for each choice, verify the provider,
  model and supported reasoning level in the actual environment with
  `bb provider list` and `bb provider models <provider>`, and record only
  answers you received. Never guess a model ID or copy choices from another
  project.
-->

Default child chat model: <ask the user during initialization>

## Role models

| Role | Provider | Model | Reasoning |
| --- | --- | --- | --- |
| Router | <ask> | <ask> | <ask> |
| Coder | <ask> | <ask> | <ask> |
| Tester | <ask> | <ask> | <ask> |

## Image and icon generation

- Image generation agent/tool: <ask the user during initialization>
- In-game icon generator agent/tool: <ask the user during initialization>

## Rules

- If a role, agent or tool is still a placeholder or unavailable, stop and ask the user before using it.
- When spawning a child, pass the provider, model and supported reasoning level recorded here to `bb thread spawn`.
- Check available providers, models and reasoning levels with `bb provider list` and `bb provider models <provider>`.
- If the requested selection is unavailable, report it and use a fallback only with the user's approval.
- Avoid unnecessary child chats and repeated reviews.
