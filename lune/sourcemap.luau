--!strict
local fs = require("@lune/fs")
local serde = require("@lune/serde")

type Node = {
	name: string,
	className: string,
	children: { Node }?,
	filePaths: { string }?,
}

local scriptClasses: { [string]: string } = {
	client = "Script",
	server = "Script",
	legacy = "Script",
	plugin = "Script",
	["local"] = "LocalScript",
}

local function scriptNameAndClass(filename: string): (string?, string?)
	local basename = filename:match("^(.+)%.luau?$")
	if not basename then
		return nil, nil
	end
	local name, suffix = basename:match("^(.+)%.([^.]+)$")
	local className = if suffix then scriptClasses[suffix] else nil
	return if className then name else basename, className or "ModuleScript"
end

local function addChildren(node: Node, directory: string)
	local children = node.children or {}
	local usedNames: { [string]: boolean } = {}
	for _, child in children do
		usedNames[child.name] = true
	end

	local entries = fs.readDir(directory)
	table.sort(entries)
	for _, entry in entries do
		local path = directory .. "/" .. entry
		local child: Node?
		if fs.isDir(path) then
			child = { name = entry, className = "Folder" }
			addChildren(child, path)
		elseif fs.isFile(path) then
			local name, className = scriptNameAndClass(entry)
			if name and className then
				if name == "init" and node.className == "Folder" then
					node.className = className
					node.filePaths = { path }
				elseif name == "init" and node.filePaths then
					error(("Multiple init scripts in %s"):format(directory))
				else
					child = { name = name, className = className, filePaths = { path } }
				end
			end
		end

		if child then
			if usedNames[child.name] then
				error(("Duplicate Script Sync instance %q in %s"):format(child.name, directory))
			end
			usedNames[child.name] = true
			table.insert(children, child)
		end
	end
	if #children > 0 then
		node.children = children
	end
end

local function splitPath(path: string): { string }
	local parts = path:split("/")
	for _, part in parts do
		if part == "" or part == "." or part == ".." or part:find("\\", 1, true) then
			error(
				("Invalid path %q in script-sync.json. Use names separated by forward slashes."):format(
					path
				)
			)
		end
	end
	return parts
end

local function generate(): string?
	local config = serde.decode("json", fs.readFile("script-sync.json"))
	assert(type(config) == "table", "script-sync.json must map source directories to Studio paths")

	local root: Node = { name = "Game", className = "DataModel" }
	local studioNodes: { [string]: Node } = {}
	local mappedSources: { [string]: Node } = {}
	local mappedTargets: { [string]: string } = {}
	local sources: { string } = {}
	for source, target in config do
		assert(
			type(source) == "string" and type(target) == "string",
			"script-sync.json must map source directories to Studio paths"
		)
		assert(splitPath(source)[1] == "src", "Script Sync source must be inside src: " .. source)
		splitPath(target)
		if fs.isDir(source) then
			table.insert(sources, source)
		elseif fs.isFile(source) then
			error("Script Sync source must be a directory: " .. source)
		end
	end
	table.sort(sources)

	for _, source in sources do
		local pathParts = splitPath(source)
		local ancestor = pathParts[1]
		for index = 2, #pathParts do
			if mappedSources[ancestor] then
				error(("Overlapping Script Sync directories: %s and %s"):format(ancestor, source))
			end
			ancestor ..= "/" .. pathParts[index]
		end

		local target: string = config[source]
		if mappedTargets[target] then
			error(
				("Duplicate Script Sync destination %s for %s and %s"):format(
					target,
					mappedTargets[target],
					source
				)
			)
		end
		mappedTargets[target] = source
		local parent = root
		local studioPath = ""
		for _, name in splitPath(target) do
			studioPath = if studioPath == "" then name else studioPath .. "/" .. name
			local node = studioNodes[studioPath]
			if not node then
				local className = if parent == root
						or studioPath == "StarterPlayer/StarterPlayerScripts"
						or studioPath == "StarterPlayer/StarterCharacterScripts"
					then name
					else "Folder"
				node = { name = name, className = className }
				local children = parent.children or {}
				table.insert(children, node)
				parent.children = children
				studioNodes[studioPath] = node
			end
			parent = node
		end
		mappedSources[source] = parent
	end

	for _, source in sources do
		addChildren(mappedSources[source], source)
	end
	return if root.children then serde.encode("json", root) else nil
end

return { generate = generate }
