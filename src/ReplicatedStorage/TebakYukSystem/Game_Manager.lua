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

	local events = {"StartRound", "AskQuestion", "SendAnswer", "EndRound", "UpdateUI"}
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
		warn("[Tebak Yuk] Folder Workspace/AllStations tidak ditemukan. Membuat folder dan stasiun default...")
		allStations = Instance.new("Folder")
		allStations.Name = "AllStations"
		allStations.Parent = Workspace

		-- Buat satu stasiun secara dinamis karena kode berjalan dari nol
		self:_GenerateDefaultStation(allStations)
	else
		-- Jika folder sudah ada tapi kosong, buat stasiun default
		if #allStations:GetChildren() == 0 then
			self:_GenerateDefaultStation(allStations)
		end
	end

	for _, stationModel in ipairs(allStations:GetChildren()) do
		if stationModel:IsA("Model") then
			local controller = Station_Controller.new(stationModel, self)
			table.insert(self.Stations, controller)
			controller:Start()
		end
	end
end

function Game_Manager:_GenerateDefaultStation(parentFolder)
	local station = Instance.new("Model")
	station.Name = "YesNoStation"

	local rootPart = Instance.new("Part")
	rootPart.Name = "Union"
	rootPart.Size = Vector3.new(10, 1, 10)
	rootPart.Position = Vector3.new(0, 0.5, 0)
	rootPart.Anchored = true
	rootPart.BrickColor = BrickColor.new("Medium stone grey")
	rootPart.Parent = station
	station.PrimaryPart = rootPart

	local seatA = Instance.new("Seat")
	seatA.Name = "SeatA"
	seatA.Size = Vector3.new(2, 1, 2)
	seatA.Position = Vector3.new(-3, 1, 0)
	seatA.Anchored = true
	seatA.BrickColor = BrickColor.new("Bright blue")
	seatA.Parent = station

	local seatB = Instance.new("Seat")
	seatB.Name = "SeatB"
	seatB.Size = Vector3.new(2, 1, 2)
	seatB.Position = Vector3.new(3, 1, 0)
	seatB.Anchored = true
	seatB.BrickColor = BrickColor.new("Bright red")
	seatB.Parent = station

	-- Helper membuat board
	local function createBoard(name, pos, defaultText)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = Vector3.new(4, 2, 0.5)
		part.Position = pos
		part.Anchored = true

		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.Parent = part

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.TextScaled = true
		label.Text = defaultText
		label.BackgroundTransparency = 1
		label.Parent = gui

		part.Parent = station
		return part
	end

	createBoard("StatusBoard", Vector3.new(0, 5, 0), "Menunggu Pemain")
	createBoard("Penebak", Vector3.new(-3, 4, 0), "Penebak")
	createBoard("Penjawab", Vector3.new(3, 4, 0), "Instruktur")
	createBoard("Kategori", Vector3.new(0, 7, 0), "Kategori")

	local assets = Instance.new("Folder")
	assets.Name = "MiniGameAssets"
	assets.Parent = station

	local function createSound(name, id)
		local s = Instance.new("Sound")
		s.Name = name
		-- Menggunakan ID sound roblox random yang aman untuk contoh (atau 0)
		s.SoundId = "rbxassetid://" .. id
		s.Parent = rootPart -- Pasang ke rootPart agar menjadi 3D Positional Audio, bukan folder!
	end

	createSound("SoundYes", "12221967")
	createSound("SoundNo", "12222132")
	createSound("SoundMaybe", "12222086")
	createSound("SoundWin", "12222030")
	createSound("SoundLose", "12222215")

	local particleRoot = Instance.new("Part")
	particleRoot.Name = "ParticleEmitterPart"
	particleRoot.Size = Vector3.new(1,1,1)
	particleRoot.Position = Vector3.new(0, 6, 0)
	particleRoot.Transparency = 1
	particleRoot.Anchored = true
	particleRoot.Parent = station

	local particle = Instance.new("ParticleEmitter")
	particle.Name = "ParticleEmitter"
	particle.Enabled = false
	particle.Parent = particleRoot

	station.Parent = parentFolder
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
