--!strict
-- Analytics interface. The handler and remote config source are provided by
-- RoClicksAdapter after the SDK has been configured. Everything is protected:
-- a failing SDK or listener is logged once per kind and never reaches game code.
local Analytics = {}

local handler: ((any, string, any, any) -> ())? = nil
local configGet: ((string, any, any?) -> any)? = nil
local configConnection: any = nil
local listeners: { [number]: (any, any) -> () } = {}
local nextListener = 0
local warned: { [string]: boolean } = {}

local function warnOnce(kind: string, message: string)
	if warned[kind] then
		return
	end
	warned[kind] = true
	warn("[Analytics] " .. message)
end

function Analytics.setHandler(callback: ((any, string, any, any) -> ())?)
	assert(callback == nil or type(callback) == "function", "Expected a function or nil")
	handler = callback
end

function Analytics.track(player: any, name: string, value: any, position: any)
	if handler then
		local ok, err = pcall(handler :: any, player, name, value, position)
		if not ok then
			warnOnce("handler", "Analytics handler failed: " .. tostring(err))
		end
	end
end

function Analytics.getConfig(path: string, default: any, player: any?): any
	if not configGet then
		return default
	end
	local ok, value = pcall(configGet, path, default, player)
	if not ok then
		warnOnce("config", "Analytics config read failed: " .. tostring(value))
		return default
	end
	if value == nil then
		return default
	end
	return value
end

function Analytics.onConfigChanged(callback: (any, any) -> ()): () -> ()
	assert(type(callback) == "function", "Expected a function")
	nextListener += 1
	local id = nextListener
	listeners[id] = callback
	return function()
		listeners[id] = nil
	end
end

local function disconnectConfig()
	if configConnection ~= nil then
		local connection = configConnection
		configConnection = nil
		pcall(function()
			if type(connection) == "function" then
				connection()
			elseif type(connection) == "table" and type(connection.Disconnect) == "function" then
				connection:Disconnect()
			end
		end)
	end
end

-- get(path, default, player?) reads a value; changed(callback) subscribes to
-- config updates and returns a disconnect function or connection object.
function Analytics.setConfigSource(
	get: ((string, any, any?) -> any)?,
	changed: (((any, any) -> ()) -> any)?
): ()
	disconnectConfig()
	configGet = if type(get) == "function" then get else nil
	if type(changed) ~= "function" then
		return
	end
	local ok, connection = pcall(changed, function(values: any, version: any)
		local snapshot = table.clone(listeners)
		for _, callback in snapshot do
			local callbackOk, err = pcall(callback :: any, values, version)
			if not callbackOk then
				warnOnce("configChanged", "Analytics config listener failed: " .. tostring(err))
			end
		end
	end)
	if not ok then
		warnOnce("configSignal", "Analytics config subscription failed: " .. tostring(connection))
		return
	end
	configConnection = connection
end

return Analytics
