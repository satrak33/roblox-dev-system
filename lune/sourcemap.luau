--!strict
-- Generates Rojo-style sourcemaps for the shared tree and for each place.
-- Shared nodes point at canonical files under src/shared, while project nodes
-- point at files inside the place directory.

local fs = require("@lune/fs")
local serde = require("@lune/serde")
local places = require("./places")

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

local function addChildren(node: Node, directory: string, skipPaths: { [string]: boolean }?)
	local children = node.children or {}
	local usedNames: { [string]: boolean } = {}
	for _, child in children do
		usedNames[child.name] = true
	end

	local entries = fs.readDir(directory)
	table.sort(entries)
	for _, entry in entries do
		local path = directory .. "/" .. entry
		if skipPaths and skipPaths[path] then
			continue
		end
		local child: Node?
		if fs.isDir(path) then
			child = { name = entry, className = "Folder" }
			addChildren(child, path, skipPaths)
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

local function ensureNode(root: Node, nodes: { [string]: Node }, studioPath: string): Node
	local parent = root
	local pathSoFar = ""
	for _, name in studioPath:split("/") do
		pathSoFar = if pathSoFar == "" then name else pathSoFar .. "/" .. name
		local node = nodes[pathSoFar]
		if not node then
			local isService = parent == root
				or pathSoFar == "StarterPlayer/StarterPlayerScripts"
				or pathSoFar == "StarterPlayer/StarterCharacterScripts"
			node = { name = name, className = if isService then name else "Folder" }
			local children = parent.children or {}
			table.insert(children, node)
			parent.children = children
			nodes[pathSoFar] = node
		end
		parent = node
	end
	return parent
end

local function skipPathsForPlace(place: places.Place): { [string]: boolean }
	local skip: { [string]: boolean } = {}
	for _, unit in place.shared do
		skip[places.linkDestination(place, unit)] = true
	end
	return skip
end

local function generatePlace(place: places.Place): string?
	local root: Node = { name = "Game", className = "DataModel" }
	local nodes: { [string]: Node } = {}
	local skip = skipPathsForPlace(place)

	for _, mapping in place.sync do
		local sourceDirectory = place.directory .. "/" .. mapping.source
		if fs.isDir(sourceDirectory) then
			local node = ensureNode(root, nodes, mapping.target)
			addChildren(node, sourceDirectory, skip)
		end
	end

	for _, unit in place.shared do
		local sharedDirectory = places.linkSource(unit)
		if not fs.isDir(sharedDirectory) then
			error(
				("Shared unit directory %s does not exist for place %q. Run lune run setup first."):format(
					sharedDirectory,
					place.name
				)
			)
		end
		local studioPath = places.sharedStudioPath(place, unit)
		local existing = nodes[studioPath]
		if existing and (existing.children ~= nil or existing.filePaths ~= nil) then
			error(
				("Studio path %s in place %q conflicts between place files and shared unit %s"):format(
					studioPath,
					place.name,
					unit
				)
			)
		end
		local node = ensureNode(root, nodes, studioPath)
		addChildren(node, sharedDirectory)
	end

	return if root.children then serde.encode("json", root) else nil
end

local function generateShared(): string?
	local root: Node = { name = "Game", className = "DataModel" }
	local nodes: { [string]: Node } = {}
	if fs.isDir("src/shared") then
		local services = fs.readDir("src/shared")
		table.sort(services)
		for _, service in services do
			local path = "src/shared/" .. service
			if fs.isDir(path) then
				local node = ensureNode(root, nodes, service)
				addChildren(node, path)
			end
		end
	end
	return if root.children then serde.encode("json", root) else nil
end

return {
	generatePlace = generatePlace,
	generateShared = generateShared,
	skipPathsForPlace = skipPathsForPlace,
}
