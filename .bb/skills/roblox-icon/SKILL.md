---
name: roblox-icon
description: Generate or edit icons for a Roblox game's interface.
---

# Roblox icons

Create or edit the requested icon using the image or icon generator agent/tool chosen by the user during first-run initialization (see `.bb/MODELS.md` and `docs/INITIALIZATION.md`). If none is configured or available, ask the user before generating; do not assume a provider, agent or model. Follow the user's reference and the game's existing visual style, proportions, and color palette when provided.

When generating multiple icons, prefer generating them together as an atlas where practical, with consistent sizing and enough separation to extract individual icons if needed.

Unless the user asks for a background or a design that requires one, request an icon with a transparent background. Explicitly tell the image generator that all intended empty spaces and holes inside the icon must also be transparent, with no white or colored fills or fake checkerboard background. Preserve intentional white or light-colored parts of the artwork. Use a transparent-background setting when the tool offers one.

Save project assets under `assets/images/` with a descriptive name. Use an alpha-supporting format such as PNG for transparent icons. If the image tool cannot produce or save the requested asset, explain the limitation; do not claim that transparency is guaranteed merely because the prompt requested it.
