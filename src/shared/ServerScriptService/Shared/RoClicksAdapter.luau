--!strict
-- This adapter does not load or start the SDK. Connect it only after a
-- separately reviewed server-side SDK has been configured securely.
local Analytics = require(script.Parent.Analytics)
local RoClicksAdapter = {}

local warned: { [string]: boolean } = {}

local function warnOnce(kind: string, message: string)
	if warned[kind] then
		return
	end
	warned[kind] = true
	warn("[RoClicksAdapter] " .. message)
end

function RoClicksAdapter.attach(sdk: any)
	assert(type(sdk) == "table" and type(sdk.Track) == "function", "Expected a RoClicks SDK")
	Analytics.setHandler(function(player: any, name: string, value: any, position: any)
		sdk.Track(player, name, value, position)
	end)

	local get: ((string, any, any?) -> any)? = nil
	local changed: (((any, any) -> ()) -> any)? = nil
	local ok, err = pcall((function()
		local config = sdk.Config
		if type(config) ~= "table" then
			return
		end
		if type(config.Get) == "function" then
			get = function(path: string, default: any, player: any?)
				return config.Get(path, default, player)
			end
		end
		local signal = config.Changed
		if type(signal) == "table" and type(signal.Connect) == "function" then
			changed = function(callback: (any, any) -> ())
				return signal:Connect(function(values: any, version: any)
					callback(values, version)
				end)
			end
		end
	end) :: any)
	if not ok then
		warnOnce("config", "could not read the SDK config interface: " .. tostring(err))
		get = nil
		changed = nil
	end
	Analytics.setConfigSource(get, changed)
end

function RoClicksAdapter.detach()
	Analytics.setHandler(nil)
	Analytics.setConfigSource(nil, nil)
end

return RoClicksAdapter
