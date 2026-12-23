local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function signal()
	local listeners = {}
	return {
		Connect = function(_, callback)
			table.insert(listeners, callback)
		end,
		fire = function(_, ...)
			for _, callback in listeners do
				callback(...)
			end
		end,
	}
end

local added, removing = signal(), signal()
local players = { PlayerAdded = added, PlayerRemoving = removing }
function players:GetPlayers()
	return {}
end
local mockCalls, liveCalls = 0, 0
local nextProfile
local mock = {}
function mock:StartSessionAsync()
	mockCalls += 1
	return nextProfile
end
local live = { Mock = mock }
function live:StartSessionAsync()
	liveCalls += 1
end
local storeModule = {
	New = function()
		return live
	end,
}
local config = { storeName = "Test", useLiveDataInStudio = false, template = {} }
local shared = {
	ProfileConfig = "config",
	Parent = { ServerPackages = { ProfileStore = "store" } },
}
local environment = {
	script = { Parent = shared },
	game = {
		GetService = function(_, name)
			return if name == "Players"
				then players
				else {
					IsStudio = function()
						return true
					end,
				}
		end,
	},
	require = function(name)
		return if name == "store" then storeModule else config
	end,
	task = {
		spawn = function(fn, ...)
			fn(...)
		end,
	},
}
local manager = luau.load(
	fs.readFile("src/shared/ServerScriptService/Shared/PlayerProfiles.luau"),
	{ environment = environment }
)()
local player = {
	UserId = 123,
	Parent = players,
	Kick = function(self)
		self.kicked = true
	end,
}
local ended = signal()
local profile = { Data = {}, OnSessionEnd = ended, active = true }
function profile:IsActive()
	return self.active
end
function profile:AddUserId(id)
	self.userId = id
end
function profile:Reconcile()
	self.reconciled = true
end
function profile:EndSession()
	self.active = false
	ended:fire()
end
nextProfile = profile
added:fire(player)
assert(mockCalls == 1 and liveCalls == 0, "Studio must use mock storage")
assert(manager.get(player) == profile.Data and profile.userId == 123 and profile.reconciled)
added:fire(player)
assert(mockCalls == 1, "Duplicate join must not load twice")
player.Parent = nil
removing:fire(player)
assert(not profile.active and manager.get(player) == nil and not player.kicked)

local failed = {
	UserId = 456,
	Parent = players,
	Kick = function(self)
		self.kicked = true
	end,
}
nextProfile = nil
added:fire(failed)
assert(failed.kicked and manager.get(failed) == nil, "Failed loads must disconnect")

local lost = {
	UserId = 789,
	Parent = players,
	Kick = function(self)
		self.kicked = true
	end,
}
profile.active = true
nextProfile = profile
added:fire(lost)
ended:fire()
assert(lost.kicked and manager.get(lost) == nil, "Lost sessions must disconnect")
print("Player profile lifecycle checks passed")
