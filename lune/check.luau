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
local projectSkills = fs.readDir(".agents/skills")
table.sort(projectSkills)
for _, name in projectSkills do
	local original = ".agents/skills/" .. name .. "/SKILL.md"
	if fs.isFile(original) then
		local bbCopy = ".bb/skills/" .. name .. "/SKILL.md"
		assert(fs.isFile(bbCopy), "Missing BB project skill: " .. bbCopy)
		assert(fs.readFile(original) == fs.readFile(bbCopy), "BB skill differs from " .. original)
	end
end
for _, name in fs.readDir(".bb/skills") do
	local bbCopy = ".bb/skills/" .. name .. "/SKILL.md"
	if fs.isFile(bbCopy) then
		assert(
			fs.isFile(".agents/skills/" .. name .. "/SKILL.md"),
			"Unmatched BB project skill: " .. bbCopy
		)
	end
end
local function hasLuauFiles(path)
	if not fs.isDir(path) then
		return false
	end
	for _, name in fs.readDir(path) do
		local child = path .. "/" .. name
		if fs.isDir(child) and hasLuauFiles(child) then
			return true
		end
		if fs.isFile(child) and (string.match(name, "%.luau$") or string.match(name, "%.lua$")) then
			return true
		end
	end
	return false
end

local formatArgs = { "--check", "lune" }
for _, dir in { "src", "tests" } do
	if fs.isDir(dir) then
		table.insert(formatArgs, dir)
	end
end
run("stylua", formatArgs)
if hasLuauFiles("src") then
	run("selene", { "src" })
else
	print("\nNo source scripts yet; skipping Selene.")
end
local typeArgs = {
	"analyze",
	"--platform=roblox",
	"--definitions:@roblox=globalTypes.d.luau",
}
for _, dir in { "src/shared", "src/client" } do
	if hasLuauFiles(dir) then
		table.insert(typeArgs, dir)
	end
end
if #typeArgs > 3 then
	run("luau-lsp", typeArgs)
else
	print("\nNo scripts in src/shared or src/client; skipping Luau type analysis.")
end
local tests = if fs.isDir("tests") then fs.readDir("tests") else {}
table.sort(tests)
local count = 0
for _, test in tests do
	if string.match(test, "%.luau$") and fs.isFile("tests/" .. test) then
		count += 1
		run("lune", { "run", "tests/" .. test })
	end
end
if count == 0 then
	print("\nNo Lune tests found; skipping tests.")
end
print("\nAvailable checks passed. Check server types and test gameplay in Roblox Studio.")
