# BB model preferences

Edit this file to change the model and reasoning level used when the project creates child chats. These are project instructions, not a hard BB quota or an enforced model restriction.

| Role | Provider | Model | Reasoning |
| --- | --- | --- | --- |
| Feature Elephant | Codex | `gpt-6.1-terra` | `xhigh` |
| Goldfish reviewer | Codex | `gpt-6.1-terra` | `xhigh` |
| Worker | Codex | `gpt-6.1-terra` | `high` |

Use `xhigh` for a worker when its assigned task requires deeper reasoning, such as complex gameplay logic, security-sensitive networking or difficult debugging. For a particularly complex task, use `max` or `ultra` when helpful and supported by the selected model and provider. Do not use a stronger model or the `fast` service tier unless the user explicitly changes this preference. Avoid unnecessary children, repeated reviews and oversized context to conserve usage. Reasoning level and number of calls affect usage; these settings do not guarantee a specific cost.

## Additional model choices

| Model | BB provider ID | Model ID |
| --- | --- | --- |
| Muse Ember 1.0 | `acp-opencode` | `opencode/muse-ember-1.0` |
| Muse Ember 1.1 Free | `acp-opencode` | `opencode/muse-ember-1.1-free` |

Select the Feature Elephant's model in BB when opening its chat. For a Goldfish or Worker, pass the chosen provider and model to `bb thread spawn`. Use the role's reasoning preference if the chosen model supports it. Otherwise use the provider's default or the user's explicit choice. Check the catalog with `bb provider models <provider-id> --environment <environment-id>` before creating a child chat. Report an unavailable selection and follow any fallback the user has approved.
