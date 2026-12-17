-- Install project dependencies and pinned Roblox type definitions.
local process = require("@lune/process")
local net = require("@lune/net")
local fs = require("@lune/fs")

-- Git does not preserve empty directories in a fresh clone.
if not fs.isDir("src") then
	fs.writeDir("src")
end

local result = process.exec("wally", { "install" }, { stdio = "inherit" })
if not result.ok then
	error("wally install failed with exit code " .. tostring(result.code))
end

-- Script Sync does not interpret Wally/Rojo package manifests. Copy only
-- the selected package scripts into generated, Git-ignored sync folders.
local function copyScripts(source: string, destination: string)
	if not fs.isDir(destination) then
		fs.writeDir(destination)
	end
	for _, name in fs.readDir(source) do
		local from = source .. "/" .. name
		local to = destination .. "/" .. name
		if fs.isDir(from) then
			copyScripts(from, to)
		elseif name:match("%.luau?$") then
			fs.writeFile(to, fs.readFile(from))
		end
	end
end
for _, directory in
	{
		"src/ReplicatedStorage",
		"src/ReplicatedStorage/Packages",
		"src/ServerScriptService",
		"src/ServerScriptService/ServerPackages",
	}
do
	if not fs.isDir(directory) then
		fs.writeDir(directory)
	end
end
copyScripts(
	"Packages/_Index/ffrostflame_bytenet@0.4.6/bytenet/src",
	"src/ReplicatedStorage/Packages/ByteNet"
)
fs.writeFile(
	"src/ServerScriptService/ServerPackages/ProfileStore.luau",
	fs.readFile(
		"ServerPackages/_Index/lm-loleris_profilestore@1.0.3/profilestore/ProfileStore.luau"
	)
)
local url =
	"https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.68.1/scripts/globalTypes.d.luau"
local response = net.request({ url = url })
if not response.ok then
	error("Failed to download Roblox definitions: HTTP " .. tostring(response.statusCode))
end
fs.writeFile("globalTypes.d.luau", response.body)
print("Setup complete. Run lune run check.")
