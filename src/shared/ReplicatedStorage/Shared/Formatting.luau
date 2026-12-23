--!strict
local Formatting = {}

function Formatting.badge(placeName: string): string
	return "[" .. placeName .. "]"
end

return Formatting
