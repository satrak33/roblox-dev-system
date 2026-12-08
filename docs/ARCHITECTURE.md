# Architecture

Rojo maps src/shared to ReplicatedStorage/Shared, src/server to ServerScriptService/Server, and src/client to StarterPlayerScripts/Client. Wally Packages are shared in ReplicatedStorage. Server-only dependencies must be mapped separately.

Score is a pure demonstration rule: a collectible adds 1–5 points to a non-negative integer score. It is shared between Studio and Lune tests; it does not implement collectibles, persistence or networking. Server-authoritative actions and remote validation are required when networking is added. Studio assets not managed by Rojo require an explicit source-of-truth decision.
