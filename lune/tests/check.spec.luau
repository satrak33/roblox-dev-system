--!strict
-- From the repository root after setup: lune run lune/tests/check.spec.luau
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

local temp = process.env.TMPDIR or process.env.TEMP or "/tmp"
local fixture = ("%s/roblox-check-%d-%09d"):format(temp, os.time(), math.random(0, 999999999))

local function write(path: string, contents: string)
	local directory = assert(path:match("^(.*)/"))
	fs.writeDir(fixture .. "/" .. directory)
	fs.writeFile(fixture .. "/" .. path, contents)
end

local function check(expectedSuccess: boolean, expectedOutput: string): string
	local result = process.exec("lune", { "run", "check" }, { cwd = fixture })
	local output = result.stdout .. result.stderr
	assert(
		result.ok == expectedSuccess,
		("Unexpected check result (expected %q):\n%s"):format(expectedOutput, output)
	)
	assert(
		output:find(expectedOutput, 1, true),
		("Missing %q in:\n%s"):format(expectedOutput, output)
	)
	for _, filename in fs.readDir(fixture) do
		assert(
			not filename:match("^%.check%-.*%.sourcemap%.json$"),
			"Check left a generated sourcemap"
		)
	end
	return output
end

local function verify()
	for _, filename in
		{
			".luaurc",
			".styluaignore",
			"globalTypes.d.luau",
			"rokit.toml",
			"selene.toml",
			"stylua.toml",
			"lune/check.luau",
			"lune/sourcemap.luau",
		}
	do
		fs.copy(filename, fixture .. "/" .. filename)
	end
	if fs.isFile("roblox.yml") then
		fs.copy("roblox.yml", fixture .. "/roblox.yml")
	end
	fs.writeDir(fixture .. "/Packages")
	fs.writeFile(
		fixture .. "/script-sync.json",
		serde.encode("json", {
			["src/shared"] = "ReplicatedStorage",
			["src/client"] = "StarterPlayer/StarterPlayerScripts",
			["src/server"] = "ServerScriptService",
		})
	)
	local emptyOutput = check(true, "skipping Selene and Luau type analysis")
	assert(emptyOutput:find("No Lune tests found", 1, true))

	local function clientCode(rulesPath: string): string
		return ([[local rules = require(game:GetService("ReplicatedStorage").%s)
local event = game:GetService("ReplicatedStorage"):WaitForChild("PlaceOnlyEvent")
assert(event:IsA("RemoteEvent"))
event:FireServer(rules.score)
]]):format(rulesPath)
	end

	local client = "src/client/Bootstrap.client.luau"
	write(client, clientCode("Rules"))
	write("src/shared/Rules/init.luau", "return { score = require(script.Bonus) }\n")
	write("src/shared/Rules/Bonus.luau", "return 5\n")
	local dependencyCode = 'local unused:number = "wrong"\nreturn 5\n'
	write("src/shared/Packages/Dependency.luau", dependencyCode)
	write("src/server/ServerPackages/Dependency.luau", dependencyCode)
	write("tests/A.spec.luau", 'print("root spec ran")\n')
	write("tests/unit/B.spec.luau", 'print("nested spec ran")\n')
	write("tests/legacy.luau", 'error("legacy script executed")\n')
	write("tests/helpers/Helper.luau", 'error("helper executed")\n')
	local testOutput = check(true, "Warning: skipping tests/legacy.luau")
	local rootSpec = assert(testOutput:find("root spec ran", 1, true))
	local nestedSpec = assert(testOutput:find("nested spec ran", 1, true))
	assert(rootSpec < nestedSpec, "Specs must run in path order")

	local nestedSpecPath = "tests/unit/B.spec.luau"
	write(nestedSpecPath, 'error("nested failure reached")\n')
	check(false, "nested failure reached")
	fs.removeFile(fixture .. "/" .. nestedSpecPath)

	local inferredPath = "src/server/Inferred.luau"
	local inferredCode = 'local value = workspace:FindFirstChild("Part")\nreturn value.Position\n'
	write(inferredPath, inferredCode)
	check(true, "Available checks passed")
	fs.removeFile(fixture .. "/" .. inferredPath)

	local modeCode = 'local value\nvalue = 1\nreturn "hello " + value\n'
	write(inferredPath, modeCode)
	check(true, "Available checks passed")
	write(inferredPath, "--!strict\n" .. modeCode)
	check(false, "TypeError")
	fs.removeFile(fixture .. "/" .. inferredPath)

	local invalidType = 'local function score(): number\n\treturn "wrong"\nend\n\nreturn score\n'
	for _, path in { "src/server/TypeProbe.luau", "src/custom/deep/TypeProbe.lua" } do
		write(path, invalidType)
		local output = check(false, "TypeError")
		assert(output:gsub("\\", "/"):find(path, 1, true), "Missing type error for " .. path)
		fs.removeFile(fixture .. "/" .. path)
	end

	local duplicate = "src/shared/Rules/init.local.luau"
	write(duplicate, "-- Conflicts with init.luau.\n")
	check(false, "Multiple init scripts in src/shared/Rules")
	fs.removeFile(fixture .. "/" .. duplicate)

	fs.writeFile(
		fixture .. "/script-sync.json",
		serde.encode("json", {
			["src/shared"] = "ReplicatedStorage/Lib",
			["src/client"] = "StarterPlayer/StarterPlayerScripts",
		})
	)
	check(false, "Unknown require")
	write(client, clientCode("Lib.Rules"))
	check(true, "Available checks passed")

	fs.writeFile(fixture .. "/script-sync.json", "{}\n")
	fs.removeFile(fixture .. "/" .. client)
	fs.removeFile(fixture .. "/src/shared/Rules/init.luau")
	fs.removeFile(fixture .. "/src/shared/Rules/Bonus.luau")
	write("src/custom/Standalone.lua", "return 5\n")
	check(true, "Available checks passed")
end

assert(not fs.isDir(fixture) and not fs.isFile(fixture), "Fixture path already exists: " .. fixture)
fs.writeDir(fixture .. "/lune")
local ok, message = pcall(verify)
fs.removeDir(fixture)
assert(ok, message)
print("Checker regressions passed.")
