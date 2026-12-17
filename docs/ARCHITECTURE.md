# Architecture

Studio Script Sync maps shared, client and server directories as described in README. Setup copies the pinned ByteNet and ProfileStore scripts from Wally into Git-ignored sync directories; verify this mapping in Studio. Other Wally packages are not automatically imported.

Server-authoritative actions and remote validation are required when networking is added. Studio Script Sync covers scripts and folders only; models and other place data need separate storage and versioning.

ProfileStore sessions and profile data stay on the server. Studio uses mock storage by default, and store names are configurable per environment. The analytics interface is dormant; RoClicks is the intended future backend, with setup and SDK limitations documented in ANALYTICS.md.
