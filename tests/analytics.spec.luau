local fs = require("@lune/fs")
local luau = require("@lune/luau")
local analytics = luau.load(fs.readFile("src/ServerScriptService/Analytics.luau"))()
local adapter = luau.load(fs.readFile("src/ServerScriptService/RoClicksAdapter.luau"), {
	environment = {
		script = { Parent = { Analytics = "analytics" } },
		require = function()
			return analytics
		end,
	},
})()

local calls = 0
local sdk = {
	Track = function(_, name)
		assert(name == "test_event")
		calls += 1
	end,
}
analytics.track(nil, "test_event")
assert(calls == 0, "Analytics must be dormant before attachment")
adapter.attach(sdk)
analytics.track(nil, "test_event")
assert(calls == 1, "Attached events must reach RoClicks")
adapter.detach()
analytics.track(nil, "test_event")
assert(calls == 1, "Detached events must not be sent")
print("Analytics adapter checks passed")
