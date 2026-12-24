local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Greeting = require(ReplicatedStorage.Shared.Greeting)

print(Greeting.forPlace("main client"))
