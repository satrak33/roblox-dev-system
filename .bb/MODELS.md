# BB model preferences

Edit this file to change the model and reasoning level used when the project creates child chats. These are project instructions, not a hard BB quota or an enforced model restriction.

| Role | GPT-6.1 Terra reasoning | Muse Ember 1.1 Free reasoning |
| --- | --- | --- |
| Feature Elephant | `xhigh` | `max` |
| Goldfish reviewer | `xhigh` | `max` |
| Worker | `high` | `xhigh` |

Terra is the default for all three roles. Select the Free model when running a role with Muse Ember.

| Model | BB provider ID | BB model ID |
| --- | --- | --- |
| GPT-6.1 Terra | `codex` | `gpt-6.1-terra` |
| Muse Ember 1.1 Free | `acp-opencode` | `opencode/muse-ember-1.1-free` |

For a Worker that needs deeper reasoning, use `xhigh` on Terra or `max` on Muse Ember. For particularly complex tasks on Terra, use `max` or `ultra` when helpful. Do not use a stronger model or the `fast` service tier unless the user explicitly changes this preference. Avoid unnecessary children, repeated reviews and oversized context to conserve usage. Reasoning level and number of calls affect usage.

Select the Feature Elephant's model and reasoning in BB when opening its chat. For a Goldfish or Worker, pass the provider, model and reasoning to `bb thread spawn` with `--provider`, `--model` and `--reasoning-level`. Check supported levels with `bb provider models <provider-id> --environment <environment-id> --selected-model <model-id>`. Report an unavailable selection and follow any fallback the user has approved.
