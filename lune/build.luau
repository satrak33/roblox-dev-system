-- Copy a saved local Roblox place into builds/ without replacing an existing snapshot.
local fs = require("@lune/fs")
local process = require("@lune/process")

local source, name = process.args[1], process.args[2]
assert(
	source and name and #process.args == 2,
	'Usage: lune run build "path/to/place.rbxl" snapshot.rbxl'
)
assert(fs.isFile(source), "Source place file not found: " .. source)

local sourceExtension = string.match(string.lower(source), "(%.[^./\\]+)$")
local outputExtension = string.match(string.lower(name), "(%.[^./\\]+)$")
assert(
	sourceExtension == ".rbxl" or sourceExtension == ".rbxlx",
	"Source must be an .rbxl or .rbxlx file"
)
assert(
	string.match(name, "^[%w][%w_.%-]*$") and not string.find(name, "..", 1, true),
	"Use a simple snapshot filename"
)
assert(outputExtension == sourceExtension, "Snapshot extension must match the source")

if not fs.isDir("builds") then
	fs.writeDir("builds")
end
local destination = "builds/" .. name
fs.copy(source, destination)
print("Saved local place snapshot: " .. destination)
