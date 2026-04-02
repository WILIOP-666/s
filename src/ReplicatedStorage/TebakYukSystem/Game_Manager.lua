local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local TebakYukSystem = ReplicatedStorage:WaitForChild("TebakYukSystem")
local Config = require(TebakYukSystem:WaitForChild("Config_Module"))

-- Akan dibuat nanti
local Station_Controller = require(TebakYukSystem:WaitForChild("Station_Controller"))

local Game_Manager = {}
Game_Manager.Stations = {}

function Game_Manager:Initialize()
	print("[Tebak Yuk] Menginisialisasi Game_Manager...")

	if not self:_ValidateConfig() then
		warn("[Tebak Yuk] Config tidak valid, inisialisasi dihentikan.")
		return
	end

	self:_CreateRemoteEvents()
	self:_DetectStations()

	-- Listener untuk disconnect global
	Players.PlayerRemoving:Connect(function(player)
		self:OnPlayerRemoving(player)
	end)

	print("[Tebak Yuk] Sistem berhasil diinisialisasi.")
end

function Game_Manager:_ValidateConfig()
	if not Config.Word_Database then return false end

	for category, words in pairs(Config.Word_Database) do
		if type(words) ~= "table" or #words < 20 then
			warn("[Tebak Yuk] Kategori", category, "tidak valid atau kata kurang dari 20.")
			return false
		end
	end

	return true
end

function Game_Manager:_CreateRemoteEvents()
	local folder = ReplicatedStorage:FindFirstChild("GameRemotes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "GameRemotes"
		folder.Parent = ReplicatedStorage
	end

	local events = {"StartRound", "AskQuestion", "SendAnswer", "EndRound", "UpdateUI", "UpdateClue"}
	for _, eventName in ipairs(events) do
		if not folder:FindFirstChild(eventName) then
			local remoteEvent = Instance.new("RemoteEvent")
			remoteEvent.Name = eventName
			remoteEvent.Parent = folder
		end
	end
end

function Game_Manager:GetRemoteEvent(eventName)
	local folder = ReplicatedStorage:FindFirstChild("GameRemotes")
	if folder then
		return folder:FindFirstChild(eventName)
	end
	return nil
end

function Game_Manager:_DetectStations()
	local allStations = Workspace:FindFirstChild("AllStations")
	if not allStations then
		warn("[Tebak Yuk] Folder Workspace/AllStations tidak ditemukan. Harap pastikan folder dan Model Station sudah diletakkan sesuai struktur.")
		return
	end

	for _, stationModel in ipairs(allStations:GetChildren()) do
		if stationModel:IsA("Model") then
			local controller = Station_Controller.new(stationModel, self)
			table.insert(self.Stations, controller)
			controller:Start()
		end
	end
end

function Game_Manager:OnPlayerRemoving(player)
	for _, controller in ipairs(self.Stations) do
		if controller.Session_State and controller.Session_State.IsActive then
			if controller.Session_State.Penebak == player or controller.Session_State.Instruktur == player then
				controller:OnPlayerDisconnect(player)
			end
		end
	end
end

return Game_Manager
