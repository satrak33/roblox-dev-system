--!strict
-- Run project checks from the repository root.
local process = require("@lune/process")
local fs = require("@lune/fs")
local sourcemap = require("./sourcemap")

local function run(program: string, args: { string })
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
local function hasLuauFiles(path: string): boolean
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

local function collectTests(directory: string, specs: { string })
	for _, name in fs.readDir(directory) do
		local path = directory .. "/" .. name
		if fs.isDir(path) then
			collectTests(path, specs)
		elseif fs.isFile(path) and name:match("%.luau$") then
			if name:match("%.spec%.luau$") then
				table.insert(specs, path)
			elseif directory == "tests" then
				print(
					("Warning: skipping %s. Rename tests to *.spec.luau or put helpers in tests/helpers/."):format(
						path
					)
				)
			end
		end
	end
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
	local typeArgs = {
		"analyze",
		"--platform=roblox",
		"--definitions:@roblox=globalTypes.d.luau",
		"--ignore",
		"**/Packages/**",
		"--ignore",
		"**/ServerPackages/**",
	}
	local map = sourcemap.generate()
	if map then
		local mapPath = (".check-%d-%09d.sourcemap.json"):format(
			os.time(),
			math.random(0, 999999999)
		)
		fs.writeFile(mapPath, map)
		table.insert(typeArgs, "--sourcemap")
		table.insert(typeArgs, mapPath)
		table.insert(typeArgs, "src")
		local ok, message = pcall(run, "luau-lsp", typeArgs)
		fs.removeFile(mapPath)
		if not ok then
			error(message, 0)
		end
	else
		table.insert(typeArgs, "src")
		run("luau-lsp", typeArgs)
	end
else
	print("\nNo source scripts yet; skipping Selene and Luau type analysis.")
end

local tests = {}
if fs.isDir("tests") then
	collectTests("tests", tests)
end
table.sort(tests)
for _, test in tests do
	run("lune", { "run", test })
end
if #tests == 0 then
	print("\nNo Lune tests found; skipping tests.")
end
print("\nAvailable checks passed. Test gameplay in Roblox Studio.")
