--!strict
-- Run project checks from the repository root.
local process = require("@lune/process")
local fs = require("@lune/fs")
local sourcemap = require("./sourcemap")
local places = require("./places")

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

run("lune", { "run", "links", "--check" })

local manifest = places.load()

local function hasLuauFiles(directory: string, skip: { [string]: boolean }?): boolean
	if not fs.isDir(directory) then
		return false
	end
	for _, name in fs.readDir(directory) do
		local path = directory .. "/" .. name
		if skip and skip[path] then
			continue
		end
		if fs.isDir(path) then
			if hasLuauFiles(path, skip) then
				return true
			end
		elseif
			fs.isFile(path) and (string.match(name, "%.luau$") or string.match(name, "%.lua$"))
		then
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

local sourceDirectories: { string } = { "src/shared" }
local hasSources = hasLuauFiles("src/shared")
for _, place in manifest.places do
	if fs.isDir(place.directory) then
		table.insert(sourceDirectories, place.directory)
		if not hasSources then
			hasSources = hasLuauFiles(place.directory, sourcemap.skipPathsForPlace(place))
		end
	end
end

local formatArgs = { "--check", "lune" }
for _, directory in sourceDirectories do
	if fs.isDir(directory) then
		table.insert(formatArgs, directory)
	end
end
if fs.isDir("tests") then
	table.insert(formatArgs, "tests")
end
run("stylua", formatArgs)

if hasSources then
	local seleneArgs = {}
	for _, directory in sourceDirectories do
		if fs.isDir(directory) then
			table.insert(seleneArgs, directory)
		end
	end
	run("selene", seleneArgs)

	local function analyze(mapText: string?, target: string)
		if mapText == nil or not fs.isDir(target) then
			return
		end
		local typeArgs = {
			"analyze",
			"--platform=roblox",
			"--definitions:@roblox=globalTypes.d.luau",
			"--ignore",
			"**/Packages/**",
			"--ignore",
			"**/ServerPackages/**",
		}
		local mapPath = (".check-%d-%09d.sourcemap.json"):format(
			os.time(),
			math.random(0, 999999999)
		)
		fs.writeFile(mapPath, mapText)
		table.insert(typeArgs, "--sourcemap")
		table.insert(typeArgs, mapPath)
		table.insert(typeArgs, target)
		local ok, message = pcall(run, "luau-lsp", typeArgs)
		fs.removeFile(mapPath)
		if not ok then
			error(message, 0)
		end
	end

	analyze(sourcemap.generateShared(), "src/shared")
	for _, place in manifest.places do
		if fs.isDir(place.directory) then
			analyze(sourcemap.generatePlace(place), place.directory)
		end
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
