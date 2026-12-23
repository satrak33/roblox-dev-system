local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Greeting = require(ReplicatedStorage.Shared.Greeting)
local ArenaRules = require(ReplicatedStorage.ArenaRules)

print(Greeting.forPlace(ArenaRules.mapName))
