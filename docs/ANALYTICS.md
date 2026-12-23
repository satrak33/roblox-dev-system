# Self-hosted analytics

The template has a dormant server-side `Analytics` interface in `src/shared/ServerScriptService/Shared/Analytics.luau`. No handler is registered, no SDK is started and no events are collected. `Analytics.track` forwards events to a future handler when one is explicitly registered; handler errors are logged once per kind and do not break gameplay. No game event collectors or A/B tests are included.

The interface also exposes `getConfig(path, default, player?)`, `onConfigChanged(callback)` and `setConfigSource(get, changed)` for reading remote configuration without requiring the SDK directly. `RoClicksAdapter.attach(sdk)` in the same folder wires `sdk.Config.Get` and `sdk.Config.Changed` when present, and `detach()` clears both the handler and config source. Config reads and listeners are protected and fall back to defaults. These are Roblox-side interfaces only; they do not modify the RoClicks backend.

## RoClicks Analytics

[RoClicks Analytics](https://github.com/zriptic/roclicks-analytics) is the selected future backend. For installation, follow the upstream instructions: run its Node application and PostgreSQL on a server you control, configure its admin credentials and public URL, run the database migrations, and put the service behind HTTPS. Live Roblox servers must be able to reach that URL. Keep credentials outside Git and back up the database.

The SDK reviewed at upstream commit `7dbd57ed6bf80b633b09c86dfe23e0ff772828ef` automatically collects player sessions, heartbeats and, unless disabled, game-pass purchases when `Setup` runs. It expects its write key as a plain string and does not accept a Roblox `HttpService:GetSecret` secret. Do not put that key in a script or place file. Before enabling it, review a current SDK version and arrange secure secret handling and the desired collection settings; adapt or replace the SDK if needed. No SDK is included or initialized by this template.

After those issues are resolved, initialize the SDK securely and explicitly attach it with `RoClicksAdapter.attach(sdk)`; `detach()` disables forwarding. The adapter does not initialize the SDK or disable its automatic collectors. Verify delivery, bounded retries, failure handling, security and privacy. Check the upstream license and changes before integrating. A future read-only MCP adapter can query the self-hosted data with restricted credentials; it is not included here.

## Future A/B tests

RoClicks documents experiments using remote configuration and stable player assignment. Once the service and a secure SDK are configured, create an experiment in its dashboard, select a safe default in the game and read the configuration for each player as described upstream. Add explicit outcome events and validate assignment and results before using an experiment for gameplay decisions. No experiments or outcome collectors are active in the template.
