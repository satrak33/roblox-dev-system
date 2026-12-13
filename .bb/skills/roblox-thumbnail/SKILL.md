---
name: roblox-thumbnail
description: Research, sketch, review and finish 16:9 Roblox game thumbnails for Home and game detail pages. Use for game covers, обложки игр, превью and тамбнейлы. Excludes square game icons, in-game UI icons and videos.
---

# Roblox game thumbnails

Work in the user's language. For a new cover, research the game and its peers, show three separate visual drafts, then wait for the user's selection before making finals. For a research or critique request, stop at findings and recommendations. Continue an existing selection or revision from its last agreed stage.

## Find the real moment

1. Identify the game, intended release and placement. Inspect supplied screenshots, existing art in `assets/images/`, relevant project code and the current game brief via `docs/PLANE_PAGES.md` where configured. Use a Studio view only when the place matches the project. Report missing sources. Treat planned features as unconfirmed for a live cover.
2. Complete the sentence “I can ___, and the interesting part is ___.” Find a visible detail unique to this game that proves it. If the template is empty and the brief is missing, ask what the player does or request a representative screenshot before inventing a scene.
3. For **each new brief**, look up current comparable games by mechanic and player motivation. Aim to inspect wide images from at least three games. Prefer public Roblox game carousels. Skip autoplay videos, square icons and unrelated YouTube art. Open the actual images, using a browser if search results only show titles. Keep private project details out of public searches.
4. Record each game link, what catches the eye, how the shot communicates play, and one technique worth adapting or avoiding. Separate visible facts from guesses about performance. If access is limited, say what you saw, try another public source or ask for screenshots. Label any proposals based only on project materials and the [research notes](references/research.md) as provisional.

## Present three choices

Use the [examples and composition checks](references/research.md) to turn the strongest observations into **A, B and C**. Change the action, emotional payoff or player motivation. A palette swap alone tests the same idea. For a single mechanic, try the player's view, the instant of uncertainty, and the visible result.

Use ChatGPT Image Generation for **three separate 16:9 color sketches**, one call per design. Each should read as a single scene. Keep letters and explanations in the message outside the artwork. Never combine the choices on one sheet. Use project imagery for identity and proportions. Translate references into principles without reproducing another game's art.

For each image, specify what the camera sees, the subject's pose and gaze, the cause of the action, the background shapes, lighting and any exact text. Example for a game where a partner powers a bridge:

> Wide 16:9 rough color study. Low side view over the gap. On the left, a blocky avatar leans onto a yellow switch. A matching yellow bridge unfolds toward a second avatar waiting on the right. Separate the leading edge from the blue canyon with a bright rim. Keep the switch and the gap above the bottom edge. Use the project's chunky forms. No lettering or HUD.

Inspect each result. Show each sketch beside its short title, a sentence explaining the hook, and a linked example explaining the borrowed technique. Recommend one with a reason tied to the game and small-screen readability. Ask which to finish or revise, allowing multiple selections. **Stop here until the user chooses.** A recommendation alone never selects a draft.

If image generation is unavailable, report the limitation and provide labeled shot descriptions and prompts for the missing images. State what remains undrawn. Do not call text a visual draft.

## Finish the selection

- For a revision request, update only the affected sketches and keep their labels. For an explicit selection such as “A и C в финал”, render just those two separately. Reference each chosen sketch and the game's own assets. Preserve camera, silhouette, focal relationship and approved copy while refining materials, lighting and edges.
- Recheck [Roblox thumbnail guidance](https://create.roblox.com/docs/production/publishing/thumbnails) for the target placement. Use full-bleed 16:9 PNG or JPEG, ideally 1920×1080. For Home keep files under 3 MB and at most 1920×1080. Keep crucial details clear of the bottom overlay. Reframe or regenerate if needed, without stretching.
- Save each final under `assets/images/thumbnails/` with a descriptive versioned name, for example `canyon-bridge-a-v1.jpg`. Keep sketches distinct from finals. Verify actual dimensions, file size and format, then inspect both the full image and a small preview. Check gestures, geometry, spelling, game accuracy and broad-audience suitability. Report missing checks or export issues honestly.
- Return the images, paths, measured specs and any unresolved problems. For multiple Home variants, explain how to compare them using the [testing notes](references/research.md#home-testing). Selection authorizes local artwork only. Publishing requires explicit consent.
