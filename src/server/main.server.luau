--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Score = require(ReplicatedStorage.Shared.Score)

print("Server ready; demo collectible score:", Score.collect(0, 1))
