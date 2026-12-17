-- A dormant interface. No SDK is loaded and no events are collected until
-- a future integration explicitly provides an implementation.
local Analytics = {}
local handler = nil

function Analytics.setHandler(callback)
	assert(callback == nil or type(callback) == "function", "Expected a function or nil")
	handler = callback
end

function Analytics.track(player, name, value, position)
	if handler then
		local ok, err = pcall(handler, player, name, value, position)
		if not ok then
			warn("Analytics handler failed: " .. tostring(err))
		end
	end
end

return Analytics
