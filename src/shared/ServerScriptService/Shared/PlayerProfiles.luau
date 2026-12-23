local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ProfileStore = require(script.Parent.Parent.ServerPackages.ProfileStore)
local config = require(script.Parent.ProfileConfig)

local usingMock = RunService:IsStudio() and not config.useLiveDataInStudio
local store = ProfileStore.New(config.storeName, config.template)
if usingMock then
	store = store.Mock
end

local profiles = {}
local loadedOrder = {}
local loading = {}
local loadedListeners = {}
local releasingListeners = {}
local released = {}
local PlayerProfiles = {}

local function publishProfile(player, profile)
	profiles[player] = profile
	if not table.find(loadedOrder, player) then
		table.insert(loadedOrder, player)
	end
end

local function unpublishProfile(player)
	profiles[player] = nil
	local index = table.find(loadedOrder, player)
	if index then
		table.remove(loadedOrder, index)
	end
end

function PlayerProfiles.get(player)
	local profile = profiles[player]
	if profile then
		return profile.Data
	end
	return nil
end

-- Immediately persists the player's profile (for receipt grants and other purchases that
-- must be recorded before acknowledging a Roblox transaction).
function PlayerProfiles.save(player)
	local profile = profiles[player]
	if not profile then
		return false
	end
	local ok, result = pcall(function()
		return profile:Save()
	end)
	if not ok then
		warn(
			("[PlayerProfiles] save failed for user %s: %s"):format(
				tostring(player.UserId),
				tostring(result)
			)
		)
		return false
	end
	return result ~= false
end

function PlayerProfiles.wait(player, timeout)
	local data = PlayerProfiles.get(player)
	if data then
		return data
	end
	if player.Parent ~= Players then
		return nil
	end
	local limit = if type(timeout) == "number" and timeout == timeout then timeout else 30
	if limit <= 0 then
		return nil
	end
	local started = os.clock()
	while true do
		local remaining = limit - (os.clock() - started)
		if remaining <= 0 then
			return nil
		end
		task.wait(math.min(0.1, remaining))
		data = PlayerProfiles.get(player)
		if data then
			return data
		end
		if player.Parent ~= Players then
			return nil
		end
	end
end

local function spawnLoadedListener(fn, player, profile)
	task.spawn(function()
		local ok, err = xpcall(fn, debug.traceback, player, profile.Data)
		if not ok then
			warn(
				("[PlayerProfiles] onLoaded listener failed for user %s: %s"):format(
					tostring(player.UserId),
					tostring(err)
				)
			)
		end
	end)
end

local function notifyLoaded(player, profile)
	for _, fn in table.clone(loadedListeners) do
		spawnLoadedListener(fn, player, profile)
	end
end

function PlayerProfiles.onLoaded(fn)
	assert(type(fn) == "function", "PlayerProfiles.onLoaded expects a function")
	table.insert(loadedListeners, fn)
	for _, player in table.clone(loadedOrder) do
		local profile = profiles[player]
		if profile and profile:IsActive() then
			spawnLoadedListener(fn, player, profile)
		end
	end
	return function()
		local index = table.find(loadedListeners, fn)
		if index then
			table.remove(loadedListeners, index)
		end
	end
end

local function releaseSession(player, profile)
	if profiles[player] ~= profile or released[player] == profile then
		return
	end
	released[player] = profile
	for _, fn in table.clone(releasingListeners) do
		local ok, err = xpcall(fn, debug.traceback, player, profile.Data)
		if not ok then
			warn(
				("[PlayerProfiles] onReleasing listener failed for user %s: %s"):format(
					tostring(player.UserId),
					tostring(err)
				)
			)
		end
	end
end

function PlayerProfiles.onReleasing(fn)
	assert(type(fn) == "function", "PlayerProfiles.onReleasing expects a function")
	table.insert(releasingListeners, fn)
	return function()
		local index = table.find(releasingListeners, fn)
		if index then
			table.remove(releasingListeners, index)
		end
	end
end

local function loadPlayer(player)
	if loading[player] or profiles[player] then
		return
	end
	loading[player] = true
	local ok, profile = pcall(function()
		return store:StartSessionAsync(tostring(player.UserId), {
			Cancel = function()
				return player.Parent ~= Players
			end,
		})
	end)
	loading[player] = nil
	if not ok then
		warn("Failed to load profile for user " .. player.UserId .. ": " .. tostring(profile))
		profile = nil
	end
	if not profile then
		if player.Parent == Players then
			player:Kick("Your data could not be loaded. Please try again.")
		end
		return
	end
	profile:AddUserId(player.UserId)
	profile:Reconcile()
	profile.OnSessionEnd:Connect(function()
		if profiles[player] == profile then
			releaseSession(player, profile)
		end
		unpublishProfile(player)
		if released[player] == profile then
			released[player] = nil
		end
		if player.Parent == Players then
			player:Kick("Your data session ended. Please reconnect.")
		end
	end)
	if profile.OnLastSave then
		profile.OnLastSave:Connect(function()
			if profiles[player] == profile then
				releaseSession(player, profile)
			end
		end)
	end
	if player.Parent ~= Players then
		profile:EndSession()
		return
	end
	if player.Parent ~= Players then
		profile:EndSession()
		return
	end
	publishProfile(player, profile)
	released[player] = nil
	notifyLoaded(player, profile)
end

Players.PlayerAdded:Connect(loadPlayer)
Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player]
	if profile then
		releaseSession(player, profile)
		unpublishProfile(player)
		profile:EndSession()
		if released[player] == profile then
			released[player] = nil
		end
	end
end)
for _, player in Players:GetPlayers() do
	task.spawn(loadPlayer, player)
end
if type(game.BindToClose) == "function" then
	game:BindToClose(function()
		for player, profile in profiles do
			if profile:IsActive() then
				releaseSession(player, profile)
			end
		end
	end)
end

return PlayerProfiles
