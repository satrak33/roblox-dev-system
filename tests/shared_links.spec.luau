--!strict
local serde = require("@lune/serde")
local places = require("../lune/places")
local sourcemap = require("../lune/sourcemap")

local manifest = places.load()
local byName: { [string]: places.Place } = {}
for _, place in manifest.places do
	byName[place.name] = place
end

local main = assert(byName.main, "main place must be configured")
local arena = assert(byName["maps/arena"], "maps/arena place must be configured")
assert(#main.shared == 4, "main must include four shared units")
assert(#arena.shared == 2, "maps/arena must include two shared units")
assert(
	places.sharedStudioPath(main, "ReplicatedStorage/Shared") == "ReplicatedStorage/Shared",
	"shared Studio path must follow the place's Script Sync target"
)
assert(
	places.linkDestination(arena, "ReplicatedStorage/Shared")
		== "src/maps/arena/ReplicatedStorage/Shared",
	"shared link must go into the place directory"
)
assert(
	places.linkSource("ReplicatedStorage/Shared") == "src/shared/ReplicatedStorage/Shared",
	"shared link source must be the canonical shared directory"
)

local function mapText(place: places.Place): string
	local result = sourcemap.generatePlace(place)
	assert(result, "sourcemap must not be empty for " .. place.name)
	return result
end

local function decode(text: string): any
	return serde.decode("json", text)
end

local function child(node: any, name: string): any
	for _, candidate in node.children or {} do
		if candidate.name == name then
			return candidate
		end
	end
	error(("Missing child %s under %s"):format(name, tostring(node.name)))
end

local mainRoot = decode(mapText(main))
local mainStorage = child(mainRoot, "ReplicatedStorage")
local shared = child(mainStorage, "Shared")
assert(
	child(shared, "Formatting").filePaths[1]
		== "src/shared/ReplicatedStorage/Shared/Formatting.luau",
	"shared modules must point at canonical shared files"
)
assert(
	child(shared, "Greeting").filePaths[1] == "src/shared/ReplicatedStorage/Shared/Greeting.luau",
	"shared modules must point at canonical shared files"
)
assert(child(mainStorage, "Packages"), "main must expose shared Packages")
local mainServer = child(mainRoot, "ServerScriptService")
assert(
	child(mainServer, "Main").filePaths[1] == "src/main/ServerScriptService/Main.server.luau",
	"place modules must point at their own files"
)
assert(
	child(mainServer, "Bootstrap").filePaths[1]
		== "src/main/ServerScriptService/Bootstrap.server.luau",
	"main must expose its server bootstrap script"
)
local mainShared = child(mainServer, "Shared")
assert(
	child(mainShared, "PlayerProfiles").filePaths[1]
		== "src/shared/ServerScriptService/Shared/PlayerProfiles.luau",
	"server shared modules must point at canonical shared files"
)

local arenaRoot = decode(mapText(arena))
local arenaStorage = child(arenaRoot, "ReplicatedStorage")
assert(
	child(arenaStorage, "ArenaRules").filePaths[1]
		== "src/maps/arena/ReplicatedStorage/ArenaRules.luau",
	"place-only modules must stay in the place tree"
)
assert(child(arenaStorage, "Shared"), "arena must expose the shared folder")
local hasArenaServer = false
for _, node in arenaRoot.children or {} do
	if node.name == "ServerScriptService" then
		hasArenaServer = true
	end
end
assert(not hasArenaServer, "arena must not include main's server tree")

print("Shared link prototype checks passed")
