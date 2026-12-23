--!strict
-- Loads and validates places.json. Each entry describes one Roblox place:
-- its local directory, Studio Script Sync mappings and shared folders.

local fs = require("@lune/fs")
local serde = require("@lune/serde")

export type SyncMapping = {
	source: string,
	target: string,
}

export type Place = {
	name: string,
	directory: string,
	sync: { SyncMapping },
	shared: { string },
}

export type Manifest = {
	places: { Place },
}

local function validatePath(value: unknown, context: string): string
	if type(value) ~= "string" or value == "" then
		error(context .. " must be a non-empty string")
	end
	local parts = value:split("/")
	for _, part in parts do
		if part == "" or part == "." or part == ".." or part:find("\\", 1, true) then
			error(("%s %q must be a relative forward-slash path"):format(context, value))
		end
	end
	return value
end

local function isPrefix(prefix: string, value: string): boolean
	return value == prefix or value:sub(1, #prefix + 1) == prefix .. "/"
end

local function longestSyncSource(sync: { SyncMapping }, unit: string): SyncMapping?
	local best: SyncMapping? = nil
	for _, mapping in sync do
		if isPrefix(mapping.source, unit) and (best == nil or #mapping.source > #best.source) then
			best = mapping
		end
	end
	return best
end

local function load(): Manifest
	local raw = serde.decode("json", fs.readFile("places.json"))
	if type(raw) ~= "table" then
		error("places.json must map place names to settings")
	end

	local result: { Place } = {}
	for name, config in raw do
		validatePath(name, "Place name")
		local firstPart = name:split("/")[1]
		if firstPart == "shared" then
			error(("Place name %q cannot use the reserved shared directory"):format(name))
		end
		if type(config) ~= "table" then
			error(("Place %q must be an object"):format(name))
		end

		local directory = "src/" .. name
		if not fs.isDir(directory) then
			error(("Place %q directory %s does not exist"):format(name, directory))
		end

		local syncConfig = config.sync
		if type(syncConfig) ~= "table" then
			error(("Place %q must define a sync table"):format(name))
		end

		local sync: { SyncMapping } = {}
		local seenTargets: { [string]: string } = {}
		for source, target in syncConfig do
			validatePath(source, ("Place %q sync source"):format(name))
			validatePath(target, ("Place %q sync target"):format(name))
			if seenTargets[target] then
				error(
					("Place %q has duplicate Script Sync destination %s for %s and %s"):format(
						name,
						target,
						seenTargets[target],
						source
					)
				)
			end
			seenTargets[target] = source
			table.insert(sync, { source = source, target = target })
		end
		table.sort(sync, function(a, b)
			return a.source < b.source
		end)
		for index, mapping in sync do
			for earlier = 1, index - 1 do
				local other = sync[earlier]
				if isPrefix(other.source, mapping.source) then
					error(
						("Place %q has overlapping Script Sync directories: %s and %s"):format(
							name,
							other.source,
							mapping.source
						)
					)
				end
			end
		end

		local sharedConfig = config.shared
		if sharedConfig == nil then
			sharedConfig = {}
		end
		if type(sharedConfig) ~= "table" then
			error(("Place %q shared must be a list"):format(name))
		end

		local shared: { string } = {}
		local seenUnits: { [string]: boolean } = {}
		for _, unit in sharedConfig do
			validatePath(unit, ("Place %q shared unit"):format(name))
			if seenUnits[unit] then
				error(("Place %q lists shared unit %q more than once"):format(name, unit))
			end
			seenUnits[unit] = true
			local mapping = longestSyncSource(sync, unit)
			if mapping == nil then
				error(
					("Place %q shared unit %q is outside its Script Sync folders"):format(
						name,
						unit
					)
				)
			end
			if mapping.source == unit then
				error(
					("Place %q shared unit %q must be a folder inside %s, not the synced folder itself"):format(
						name,
						unit,
						mapping.source
					)
				)
			end
			table.insert(shared, unit)
		end
		table.sort(shared)
		for index, unit in shared do
			for earlier = 1, index - 1 do
				local other = shared[earlier]
				if isPrefix(other, unit) or isPrefix(unit, other) then
					error(
						("Place %q has overlapping shared units: %s and %s"):format(
							name,
							other,
							unit
						)
					)
				end
			end
		end

		table.insert(result, {
			name = name,
			directory = directory,
			sync = sync,
			shared = shared,
		})
	end

	if #result == 0 then
		error("places.json must define at least one place")
	end
	table.sort(result, function(a, b)
		return a.name < b.name
	end)
	return { places = result }
end

local function linkSource(unit: string): string
	return "src/shared/" .. unit
end

local function linkDestination(place: Place, unit: string): string
	return place.directory .. "/" .. unit
end

local function sharedStudioPath(place: Place, unit: string): string
	local mapping = longestSyncSource(place.sync, unit)
	if mapping == nil then
		error(
			("Place %q shared unit %q is outside its Script Sync folders"):format(place.name, unit)
		)
	end
	local suffix = unit:sub(#mapping.source + 2)
	return if suffix == "" then mapping.target else mapping.target .. "/" .. suffix
end

return {
	load = load,
	linkSource = linkSource,
	linkDestination = linkDestination,
	sharedStudioPath = sharedStudioPath,
}
