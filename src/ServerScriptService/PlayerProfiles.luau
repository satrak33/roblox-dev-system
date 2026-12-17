local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ProfileStore = require(script.Parent.ServerPackages.ProfileStore)
local config = require(script.Parent.ProfileConfig)

local store = ProfileStore.New(config.storeName, config.template)
if RunService:IsStudio() and not config.useLiveDataInStudio then
	store = store.Mock
end

local profiles = {}
local loading = {}
local PlayerProfiles = {}

function PlayerProfiles.get(player)
	local profile = profiles[player]
	if profile and profile:IsActive() then
		return profile.Data
	end
	return nil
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
		profiles[player] = nil
		if player.Parent == Players then
			player:Kick("Your data session ended. Please reconnect.")
		end
	end)
	if player.Parent ~= Players then
		profile:EndSession()
		return
	end
	profiles[player] = profile
end

Players.PlayerAdded:Connect(loadPlayer)
Players.PlayerRemoving:Connect(function(player)
	local profile = profiles[player]
	if profile then
		profiles[player] = nil
		profile:EndSession()
	end
end)
for _, player in Players:GetPlayers() do
	task.spawn(loadPlayer, player)
end

return PlayerProfiles
