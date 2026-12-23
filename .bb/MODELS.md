# BB model preferences

Available model families are ChatGPT, Muse/Ember, Claude and DeepSeek (through OpenCode Go). For a child chat, prefer the parent chat's model by default. If the user requests a different model, use that model instead.

The [orchestrator skill](skills/orchestrator/SKILL.md) sets its own models, and starting it counts as the user's request for them:

| Role | Provider | Model | Reasoning |
| --- | --- | --- | --- |
| Router | `claude-code` | Opus 5.6 | the user's choice |
| Coder | `acp-opencode` | `opencode-go/deepseek-v4.1-flash` | `high` |
| Tester | `acp-opencode` | `opencode-go/deepseek-v4.1-flash` | `high` |

For Image Generation, always use ChatGPT.

When spawning a child, pass its provider, model and supported reasoning level to `bb thread spawn`. Check available models and levels for the selected environment with `bb provider models`. If the requested selection is unavailable, report it and use a fallback only with the user's approval. Avoid unnecessary child chats and repeated reviews.
