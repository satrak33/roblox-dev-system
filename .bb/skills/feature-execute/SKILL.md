---
name: feature-execute
description: Implement and verify a reviewed feature as the Feature Elephant.
---

Follow docs/AGENT_WORKFLOW.md. Start implementation after Goldfish review and the user's explicit approval of the plan. Use a Worker for a quick, specific investigation or an independent task that can run in parallel. Give each Worker a bounded scope and assign exclusive files for edits. Inspect the results and change diff, then verify the integrated behavior. Return to planning and obtain approval again if the scope, behavior, or risks materially change.
