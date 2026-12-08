-- Runs the same checks locally and in CI; execute from repository root.
local process = require("@lune/process")
local fs = require("@lune/fs")

local function run(program, args)
	print("\n> " .. program .. " " .. table.concat(args, " "))
	local result = process.exec(program, args, { stdio = "inherit" })
	if not result.ok then
		error(program .. " failed with exit code " .. tostring(result.code))
	end
end

if not fs.isFile("globalTypes.d.luau") then
	error("Missing globalTypes.d.luau: run lune run setup first")
end
if not fs.isDir("Packages") then
	error("Missing Packages: run lune run setup first")
end
fs.writeDir("build")
run("stylua", { "--check", "src", "tests", "lune" })
run("selene", { "src" })
run(
	"rojo",
	{ "sourcemap", "default.project.json", "-o", "sourcemap.json", "--include-non-scripts" }
)
run("luau-lsp", {
	"analyze",
	"--platform=roblox",
	"--definitions:@roblox=globalTypes.d.luau",
	"--sourcemap=sourcemap.json",
	"--ignore=Packages/**",
	"src",
})
local tests = fs.readDir("tests")
table.sort(tests)
local count = 0
for _, test in tests do
	if string.match(test, "%.luau$") and fs.isFile("tests/" .. test) then
		count += 1
		run("lune", { "run", "tests/" .. test })
	end
end
assert(count > 0, "No Lune tests found in tests/")
run("rojo", { "build", "default.project.json", "-o", "build/game.rbxlx" })
print("\nAll checks passed. Test gameplay and networking separately in Roblox Studio.")
