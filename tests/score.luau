--!strict

local Score = require("../src/shared/Score")

assert(Score.collect(0, 1) == 1)
assert(Score.collect(10, 5) == 15)
for _, invalid in { 0, 6, -1, 1.5 } do
	assert(not pcall(Score.collect, 0, invalid), "invalid collectible value should fail")
end
assert(not pcall(Score.collect, -1, 1), "negative score should fail")
print("Score tests passed")
