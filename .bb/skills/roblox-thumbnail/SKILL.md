---
name: roblox-thumbnail
description: Research, sketch, review and finish Roblox game artwork. Prioritize 16:9 thumbnails and support 1:1 game icons. Use for game covers, обложки игр, превью, тамбнейлы and иконки игр. Excludes in-game UI icons and videos.
---

# Roblox game thumbnails and icons

Work in the user's language. For a new cover, research the game and its peers, show three separate visual drafts, then wait for the user's selection before making finals. For a research or critique request, stop at findings and recommendations. Continue an existing selection or revision from its last agreed stage.

## Choose the format

- **General cover request or both formats.** Lead with three 16:9 sketches. Describe the matching 1:1 composition under each. Tell the user that selection yields the chosen wide finals first, then one square game icon based on the first selected idea unless they specify another. Keep the initial round to three images.
- **Explicit thumbnail or 16:9 only.** Deliver just the wide workflow.
- **Game icon or 1:1 only.** Research square examples, show three separate square sketches and finish the selected square designs. Skip the wide workflow. Route in-game buttons and HUD icons to [roblox-icon](../roblox-icon/SKILL.md).

## Find the real moment

1. Identify the game, intended release and placement. Inspect supplied screenshots, existing art in `assets/images/`, relevant project code and the current game brief via `docs/PLANE_PAGES.md` where configured. Use a Studio view only when the place matches the project. Report missing sources. Treat planned features as unconfirmed for a live cover.
2. Before proposing new artwork, find this game's existing covers and icons: check `assets/images/thumbnails/`, `assets/images/game-icons/`, other relevant files under `assets/images/`, and images supplied in the conversation. If the game's published listing is identifiable and accessible, inspect its current images too. Open the relevant images visually; filenames alone are not enough. Distinguish published artwork, local finals and drafts when their status is known; do not infer approval or publication from a filename. Note their recurring characters, colors, composition and gameplay hooks, as well as ideas already used. Carry recognizable identity into the new concepts while making their action or hook meaningfully distinct, unless the user asks for a close revision. Briefly tell the user what existing art informed the choices and report if it could not be found or viewed.
3. Complete the sentence “I can ___, and the interesting part is ___.” Find a visible detail unique to this game that proves it. If the template is empty and the brief is missing, ask what the player does or request a representative screenshot before inventing a scene.
4. For **each new brief**, look up current comparable games by mechanic and player motivation. Aim to inspect at least three games in the requested formats. Look for wide images in Roblox game carousels and square game icons in listings. When preparing both, compare how each game carries its identity across formats. Skip autoplay videos and unrelated YouTube art. Open the actual images, using a browser if search results only show titles. Keep private project details out of public searches.
5. Record each game link, what catches the eye, how the shot communicates play, and one technique worth adapting or avoiding. Separate visible facts from guesses about performance. If access is limited, say what you saw, try another public source or ask for screenshots. Label any proposals based only on project materials and the [research notes](references/research.md) as provisional.

## Present three choices

Use the [examples and composition checks](references/research.md) to turn the strongest observations into **A, B and C**. Change the action, emotional payoff or player motivation. A palette swap alone tests the same idea. For a single mechanic, try the player's view, the instant of uncertainty, and the visible result.

Use ChatGPT Image Generation for **three separate color sketches** in the lead format, one call per design. Each should read as a single scene. Keep letters and explanations in the message outside the artwork. Never combine the choices on one sheet. Use project imagery for identity and proportions. Translate references into principles without reproducing another game's art.

For each image, specify what the camera sees, the subject's pose and gaze, the cause of the action, the background shapes, lighting and any exact text. Example for a game where a partner powers a bridge:

> Wide 16:9 rough color study. Low side view over the gap. On the left, a blocky avatar leans onto a yellow switch. A matching yellow bridge unfolds toward a second avatar waiting on the right. Separate the leading edge from the blue canyon with a bright rim. Keep the switch and the gap above the bottom edge. Use the project's chunky forms. No lettering or HUD.

Inspect each result. Show each sketch beside its short title, a sentence explaining the hook, and a linked example explaining the borrowed technique. Recommend one with a reason tied to the game and small-screen readability. Ask which to finish or revise, allowing multiple selections. **Stop here until the user chooses.** A recommendation alone never selects a draft.

If image generation is unavailable, report the limitation and provide labeled shot descriptions and prompts for the missing images. State what remains undrawn. Do not call text a visual draft.

## Finish the selection

- For a revision request, update only the affected sketches and keep their labels. Render each selected design separately using its sketch and the game's own assets. Preserve the approved composition within each format. For example, “A и C в финал, иконку по C” delivers wide A, wide C, then square C.
- **16:9 first when included.** Recheck [Roblox thumbnail guidance](https://create.roblox.com/docs/production/publishing/thumbnails). Use full-bleed PNG or JPEG, ideally 1920×1080. For Home keep files under 3 MB and at most 1920×1080. Keep crucial details clear of the bottom overlay. Reframe or regenerate if needed, without stretching.
- **1:1 game icon when included.** Compose a separate square image around one recognizable silhouette. Keep the game's palette and distinctive shapes. Avoid cropping the wide scene or squeezing it into a square. Follow [Roblox icon guidance](https://create.roblox.com/docs/production/publishing/experience-icons), target 512×512 or larger and check recognition at 150×150.
- Save wide finals in `assets/images/thumbnails/` and square finals in `assets/images/game-icons/` with descriptive versioned names such as `canyon-bridge-a-v1.jpg`. Keep sketches distinct from finals. Verify actual dimensions, file size and format, then inspect both the full image and a small preview. Check gestures, geometry, spelling, game accuracy and broad-audience suitability. Report missing checks or export issues honestly.
- Return the images, paths, measured specs and any unresolved problems. For multiple Home variants, explain how to compare them using the [testing notes](references/research.md#home-testing). Selection authorizes local artwork only. Publishing requires explicit consent.
