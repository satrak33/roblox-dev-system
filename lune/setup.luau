-- Install project dependencies and pinned Roblox type definitions.
local process = require("@lune/process")
local net = require("@lune/net")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

-- Git does not preserve empty directories in a fresh clone.
if not fs.isDir("src") then
	fs.writeDir("src")
end

local result = process.exec("wally", { "install" }, { stdio = "inherit" })
if not result.ok then
	error("wally install failed with exit code " .. tostring(result.code))
end

-- Script Sync does not interpret Wally/Rojo package manifests. Copy only
-- the selected package scripts into generated, Git-ignored shared folders.
local function copyScripts(source: string, destination: string)
	if not fs.isDir(destination) then
		fs.writeDir(destination)
	end
	for _, name in fs.readDir(source) do
		local from = source .. "/" .. name
		local to = destination .. "/" .. name
		if fs.isDir(from) then
			copyScripts(from, to)
		elseif name:match("%.luau?$") and not name:match("%.spec%.luau?$") then
			fs.writeFile(to, fs.readFile(from))
		end
	end
end

-- Wally packages keep their Rojo tree under a project path (usually `src`);
-- Script Sync expects the scripts directly inside the package folder.
local function copyWallyPackage(sourcePackage: string, destinationPackage: string)
	if not fs.isDir(destinationPackage) then
		fs.writeDir(destinationPackage)
	end
	for _, entry in fs.readDir(sourcePackage) do
		local path = sourcePackage .. "/" .. entry
		if fs.isDir(path) then
			local treePath = "src"
			local projectPath = path .. "/default.project.json"
			if fs.isFile(projectPath) then
				local project = serde.decode("json", fs.readFile(projectPath))
				if type(project.tree) == "table" and type(project.tree["$path"]) == "string" then
					treePath = project.tree["$path"]:gsub("^%./", "")
				end
			end
			copyScripts(path .. "/" .. treePath, destinationPackage .. "/" .. entry)
		elseif entry:match("%.luau?$") then
			fs.writeFile(destinationPackage .. "/" .. entry, fs.readFile(path))
		end
	end
end

local sharedDirectories = {
	"src/shared",
	"src/shared/ReplicatedStorage",
	"src/shared/ReplicatedStorage/Packages",
	"src/shared/ServerScriptService",
	"src/shared/ServerScriptService/ServerPackages",
}
for _, directory in sharedDirectories do
	if not fs.isDir(directory) then
		fs.writeDir(directory)
	end
end

copyScripts(
	"Packages/_Index/ffrostflame_bytenet@0.4.6/bytenet/src",
	"src/shared/ReplicatedStorage/Packages/ByteNet"
)
for _, name in fs.readDir("Packages/_Index") do
	if name:match("^jsdotlua_") then
		copyWallyPackage(
			"Packages/_Index/" .. name,
			"src/shared/ReplicatedStorage/Packages/_Index/" .. name
		)
	end
end
fs.writeFile("src/shared/ReplicatedStorage/Packages/React.lua", fs.readFile("Packages/React.lua"))
fs.writeFile(
	"src/shared/ReplicatedStorage/Packages/ReactRoblox.lua",
	fs.readFile("Packages/ReactRoblox.lua")
)
fs.writeFile(
	"src/shared/ServerScriptService/ServerPackages/ProfileStore.luau",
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

local links = process.exec("lune", { "run", "links" }, { stdio = "inherit" })
if not links.ok then
	error("lune run links failed with exit code " .. tostring(links.code))
end
print("Setup complete. Run lune run check.")
