local fs = require("@lune/fs")
local luau = require("@lune/luau")
local analytics = luau.load(fs.readFile("src/shared/ServerScriptService/Shared/Analytics.luau"))()
local adapter =
	luau.load(fs.readFile("src/shared/ServerScriptService/Shared/RoClicksAdapter.luau"), {
		environment = {
			script = { Parent = { Analytics = "analytics" } },
			require = function()
				return analytics
			end,
		},
	})()

local calls = 0
local configListener = nil
local configConnected, configDisconnected = false, false
local sdk = {
	Track = function(_, name)
		assert(name == "test_event")
		calls += 1
	end,
	Config = {
		Get = function(path, default, player)
			if path == "telemetry.enabled" and player == "player" then
				return false
			end
			return default
		end,
		Changed = {
			Connect = function(_, callback)
				configConnected = true
				configListener = callback
				return {
					Disconnect = function()
						configDisconnected = true
					end,
				}
			end,
		},
	},
}
assert(analytics.getConfig("telemetry.enabled", true) == true, "config defaults without a source")
analytics.track(nil, "test_event")
assert(calls == 0, "Analytics must be dormant before attachment")
local changedValues, changedVersions = nil, nil
local stopListening = analytics.onConfigChanged(function(values, version)
	changedValues = values
	changedVersions = version
end)
adapter.attach(sdk)
assert(configConnected, "attaching must subscribe to SDK config changes")
assert(
	analytics.getConfig("telemetry.enabled", true, "player") == false,
	"getConfig must read from the attached SDK"
)
assert(
	analytics.getConfig("missing", "default", "player") == "default",
	"getConfig must fall back to the default"
)
analytics.track(nil, "test_event")
assert(calls == 1, "Attached events must reach RoClicks")
configListener({ enabled = false }, 2)
assert(
	changedValues.enabled == false and changedVersions == 2,
	"config listeners must receive updates"
)
stopListening()
configListener({ enabled = true }, 3)
assert(changedValues.enabled == false, "unsubscribed config listener must not run")
adapter.detach()
assert(configDisconnected, "detach must disconnect the SDK config signal")
assert(
	analytics.getConfig("telemetry.enabled", true, "player") == true,
	"detach clears config source"
)
analytics.track(nil, "test_event")
assert(calls == 1, "Detached events must not be sent")
print("Analytics adapter checks passed")
