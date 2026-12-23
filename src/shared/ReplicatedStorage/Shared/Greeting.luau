--!strict
local Formatting = require(script.Parent.Formatting)

local Greeting = {}

function Greeting.forPlace(placeName: string): string
	return "Hello from " .. Formatting.badge(placeName)
end

return Greeting
