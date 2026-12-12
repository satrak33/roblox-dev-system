# BB model preferences

Available model families are ChatGPT and Muse/Ember. For a child chat, prefer the parent chat's model by default. If the user requests a different model, use that model instead.

For Image Generation, always use ChatGPT.

When spawning a child, pass its provider, model and supported reasoning level to `bb thread spawn`. Check available models and levels for the selected environment with `bb provider models`. If the requested selection is unavailable, report it and use a fallback only with the user's approval. Avoid unnecessary child chats and repeated reviews.
