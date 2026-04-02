local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TebakYukSystem = ReplicatedStorage:WaitForChild("TebakYukSystem")
local GameManager = require(TebakYukSystem:WaitForChild("Game_Manager"))

GameManager:Initialize()
