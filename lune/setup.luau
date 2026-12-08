-- Install project dependencies and pinned Roblox type definitions.
local process = require("@lune/process")
local net = require("@lune/net")
local fs = require("@lune/fs")

local result = process.exec("wally", { "install" }, { stdio = "inherit" })
if not result.ok then
	error("wally install failed with exit code " .. tostring(result.code))
end
local url =
	"https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.68.1/scripts/globalTypes.d.luau"
local response = net.request({ url = url })
if not response.ok then
	error("Failed to download Roblox definitions: HTTP " .. tostring(response.statusCode))
end
fs.writeFile("globalTypes.d.luau", response.body)
print("Setup complete. Run lune run check.")
