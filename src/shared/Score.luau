--!strict

-- A small pure rule for a collectible worth one to five points.
local Score = {}

function Score.collect(current: number, value: number): number
	assert(current >= 0 and current % 1 == 0, "score must be a non-negative integer")
	assert(value >= 1 and value <= 5 and value % 1 == 0, "value must be an integer from 1 to 5")
	return current + value
end

return Score
