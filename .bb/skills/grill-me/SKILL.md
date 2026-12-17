---
name: grill-me
description: Interview the user relentlessly about a plan or design until reaching shared understanding, resolving each branch of the decision tree. Use when user wants to stress-test a plan, get grilled on their design, or mentions "grill me".
---

Interview me relentlessly about every aspect of this plan until we reach a shared understanding. Walk down each branch of the design tree, resolving dependencies between decisions one-by-one. For each question, provide your recommended answer.

Ask the questions one at a time using the user-question interface provided to the current agent by BB. Questions and the user's answers are part of Grill Me. Do not substitute an ordinary chat message for the BB question interface.

If the BB question interface is unavailable, report the obstacle without presenting a chat message as a BB question. Pause work that depends on the missing answers; continue independent authorized work when possible. The `bb thread interactions answer` command answers an existing question; it does not create one.

If a question can be answered by exploring the codebase, explore the codebase instead.

When discussing game or system design, clarify ambiguous terms and test the agreed rules against concrete edge cases. Check relevant code and existing decisions for contradictions; raise material conflicts with the user. Create a glossary only when it is useful.

Record agreed game decisions in the relevant Plane pages indexed by `docs/PLANE_PAGES.md`, and technical decisions in `docs/decisions/` when useful. Follow the access and concurrent-edit safeguards in `.bb/AGENTS.md`; do not record unresolved proposals as decisions.
