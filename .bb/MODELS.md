# BB model preferences

Edit this file to change the model and reasoning level used when the project creates child chats. These are project instructions, not a hard BB quota or an enforced model restriction.

| Role | Provider | Model | Reasoning |
| --- | --- | --- | --- |
| Game Elephant | Codex | `gpt-6-luna` | `xhigh` |
| Feature Elephant | Codex | `gpt-6-luna` | `xhigh` |
| Goldfish reviewer | Codex | `gpt-6.1-terra` | `xhigh` |
| Worker | Codex | `gpt-6-luna` | `xhigh` |

For a particularly complex task, use `max` or `ultra` when helpful and supported by the selected model and provider. Do not use a stronger model or the `fast` service tier unless the user explicitly changes this preference. Avoid unnecessary children, repeated reviews and oversized context to conserve usage. Reasoning level and number of calls affect usage; these settings do not guarantee a specific cost.

Use one Terra Goldfish to review the plan for substantial tasks; small straightforward changes can be handled directly. For high-risk changes such as purchases, persistence or sensitive multiplayer mechanics, request an additional fresh Terra Goldfish review of the implementation and test evidence. Three parallel Luna reviewers are not the default.

BB chooses the main chat's model through the app; instructions cannot change a turn that is already running. The user can select the Game Elephant's model and reasoning in BB. When creating each child, the parent reads this table and explicitly passes its provider, model and reasoning to `bb thread spawn`; don't rely on project or parent defaults. Verify the selected profile is available on the target environment with BB's provider tools. If it is unavailable or cannot be selected, report that and ask the user or work directly as appropriate; do not silently switch to a stronger model. Explicit user choices for an individual task take precedence.
