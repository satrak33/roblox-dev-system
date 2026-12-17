-- This adapter does not load or start the SDK. Connect it only after a
-- separately reviewed server-side SDK has been configured securely.
local Analytics = require(script.Parent.Analytics)
local RoClicksAdapter = {}

function RoClicksAdapter.attach(sdk)
	assert(type(sdk) == "table" and type(sdk.Track) == "function", "Expected a RoClicks SDK")
	Analytics.setHandler(function(player, name, value, position)
		sdk.Track(player, name, value, position)
	end)
end

function RoClicksAdapter.detach()
	Analytics.setHandler(nil)
end

return RoClicksAdapter
