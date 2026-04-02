local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Config = require(script.Parent:WaitForChild("Config_Module"))

local Station_Controller = {}
Station_Controller.__index = Station_Controller

function Station_Controller.new(stationModel, gameManager)
	local self = setmetatable({}, Station_Controller)

	self.Model = stationModel
	self.GameManager = gameManager

	-- Component cache
	self.SeatA = self.Model:FindFirstChild("SeatA")
	self.SeatB = self.Model:FindFirstChild("SeatB")

	-- UI Boards (menggunakan cache untuk textlabel)
	self.StatusLabel = self:_GetTextLabelFromBoard("StatusBoard")
	self.PenebakLabel = self:_GetTextLabelFromBoard("Penebak")
	self.PenjawabLabel = self:_GetTextLabelFromBoard("Penjawab")
	self.KategoriLabel = self:_GetTextLabelFromBoard("Kategori")

	-- Sounds
	self.Sounds = {}
	-- Gunakan parameter true untuk mencari rekursif (misalnya jika diletakkan di dalam part untuk 3D Audio)
	self.Sounds.Yes = self.Model:FindFirstChild("SoundYes", true)
	self.Sounds.No = self.Model:FindFirstChild("SoundNo", true)
	self.Sounds.Maybe = self.Model:FindFirstChild("SoundMaybe", true)
	self.Sounds.Win = self.Model:FindFirstChild("SoundWin", true)
	self.Sounds.Lose = self.Model:FindFirstChild("SoundLose", true)

	-- Adjust volume
	for _, sound in pairs(self.Sounds) do
		if sound and sound:IsA("Sound") then
			sound.Volume = Config.SoundVolume
		end
	end

	-- Particles
	self.ParticleEmitter = self.Model:FindFirstChild("ParticleEmitter", true)
	if self.ParticleEmitter and self.ParticleEmitter:IsA("ParticleEmitter") then
		self.ParticleEmitter.Enabled = false
	end

	-- State
	self:_InitSessionState()

	-- Event Connections Global
	self.Connections = {}

	return self
end

function Station_Controller:_InitSessionState()
	self.Session_State = {
		IsActive = false,
		Penebak = nil,
		Instruktur = nil,
		TargetWord = "",
		Category = "",
		LetterCount = 0,
		RemainingTime = 0,
		TimerThread = nil,
		RoundConnections = {},
		RateLimitData = {},
		IsCleaningUp = false
	}
end

function Station_Controller:_GetTextLabelFromBoard(boardName)
	local board = self.Model:FindFirstChild(boardName)
	if board then
		local gui = board:FindFirstChildWhichIsA("SurfaceGui")
		if gui then
			return gui:FindFirstChildWhichIsA("TextLabel")
		end
	end
	return nil
end

function Station_Controller:Start()
	if not self.SeatA or not self.SeatB then
		warn("[Station] Tidak dapat memulai, SeatA atau SeatB hilang di", self.Model.Name)
		return
	end

	self:_UpdateStatusBoard(Config.UIText.WaitingForPlayers)

	-- Dengarkan perubahan kursi
	table.insert(self.Connections, self.SeatA:GetPropertyChangedSignal("Occupant"):Connect(function()
		self:_CheckSeats()
	end))

	table.insert(self.Connections, self.SeatB:GetPropertyChangedSignal("Occupant"):Connect(function()
		self:_CheckSeats()
	end))

	-- Pasang Remote Events
	local askEvent = self.GameManager:GetRemoteEvent("AskQuestion")
	if askEvent then
		table.insert(self.Connections, askEvent.OnServerEvent:Connect(function(player, text)
			self:_OnQuestionReceived(player, text)
		end))
	end

	local answerEvent = self.GameManager:GetRemoteEvent("SendAnswer")
	if answerEvent then
		table.insert(self.Connections, answerEvent.OnServerEvent:Connect(function(player, answerType)
			self:_OnAnswerReceived(player, answerType)
		end))
	end
end

function Station_Controller:_GetPlayerFromSeat(seat)
	if seat and seat.Occupant then
		local character = seat.Occupant.Parent
		if character then
			return Players:GetPlayerFromCharacter(character)
		end
	end
	return nil
end

function Station_Controller:_CheckSeats()
	if self.Session_State.IsActive or self.Session_State.IsCleaningUp then
		-- Cek jika ada yang lompat atau putus (Edge Case / Vunlabirility handling)
		if self.Session_State.IsActive then
			local penebak = self:_GetPlayerFromSeat(self.SeatA)
			local instruktur = self:_GetPlayerFromSeat(self.SeatB)

			if penebak ~= self.Session_State.Penebak or instruktur ~= self.Session_State.Instruktur then
				-- Seseorang meninggalkan kursi di tengah permainan aktif (bisa karena lompat/mati)
				self:_OnLoseCondition("Pemain keluar")
			end
		end
		return
	end

	local playerA = self:_GetPlayerFromSeat(self.SeatA)
	local playerB = self:_GetPlayerFromSeat(self.SeatB)

	if playerA and playerB and playerA ~= playerB then
		self:_StartCountdown()
	else
		self:_UpdateStatusBoard(Config.UIText.WaitingForPlayers)
	end
end

function Station_Controller:_StartCountdown()
	if self.Session_State.IsCleaningUp or self.Session_State.IsActive then return end

	self.Session_State.IsCleaningUp = true -- Lock sementara
	self.Session_State.Penebak = self:_GetPlayerFromSeat(self.SeatA)
	self.Session_State.Instruktur = self:_GetPlayerFromSeat(self.SeatB)

	for i = Config.WaitTimeBeforeStart, 1, -1 do
		-- Pastikan masih duduk
		local pa = self:_GetPlayerFromSeat(self.SeatA)
		local pb = self:_GetPlayerFromSeat(self.SeatB)
		if pa ~= self.Session_State.Penebak or pb ~= self.Session_State.Instruktur then
			self.Session_State.IsCleaningUp = false
			self:_UpdateStatusBoard(Config.UIText.WaitingForPlayers)
			-- Berikan pengecekan ulang jika pemain baru menduduki selama framenya batal
			task.defer(function() self:_CheckSeats() end)
			return
		end

		self:_UpdateStatusBoard(string.format(Config.UIText.StartingIn, i))
		task.wait(1)
	end

	self:_StartRound()
end

function Station_Controller:_StartRound()
	local categories = {}
	for cat, _ in pairs(Config.Word_Database) do
		table.insert(categories, cat)
	end

	local randomCategory = categories[math.random(1, #categories)]
	local wordObjects = Config.Word_Database[randomCategory]
	local randomWordObj = wordObjects[math.random(1, #wordObjects)]
	local randomWord = randomWordObj and randomWordObj.Word or Config.DefaultWord
	local wordClues = randomWordObj and randomWordObj.Clues or {}

	self.Session_State.IsActive = true
	self.Session_State.IsCleaningUp = false
	self.Session_State.Category = randomCategory
	self.Session_State.TargetWord = randomWord
	self.Session_State.LetterCount = #randomWord
	self.Session_State.RemainingTime = Config.RoundDuration
	self.Session_State.Clues = wordClues

	-- Update Boards
	if self.KategoriLabel then self.KategoriLabel.Text = string.format(Config.UIText.Category, randomCategory) end
	if self.PenebakLabel then self.PenebakLabel.Text = self.Session_State.Penebak.Name end
	if self.PenjawabLabel then self.PenjawabLabel.Text = self.Session_State.Instruktur.Name end

	-- Kunci kursi dengan property ini sebenarnya akan melempar pemain keluar (Occupant menjadi nil).
	-- Karena itu kita menghapusnya, dan bergantung pada deteksi _CheckSeats jika ada yg melompat.

	-- Beritahu Klien
	local startEvent = self.GameManager:GetRemoteEvent("StartRound")
	if startEvent then
		startEvent:FireClient(self.Session_State.Penebak, {
			Role = "Penebak",
			Category = randomCategory,
			LetterCount = self.Session_State.LetterCount
		})

		startEvent:FireClient(self.Session_State.Instruktur, {
			Role = "Instruktur",
			Category = randomCategory,
			LetterCount = self.Session_State.LetterCount,
			TargetWord = randomWord
		})
	end

	-- Mulai Timer
	self.Session_State.TimerThread = task.spawn(function()
		while self.Session_State.IsActive and self.Session_State.RemainingTime > 0 do
			local mins = math.floor(self.Session_State.RemainingTime / 60)
			local secs = self.Session_State.RemainingTime % 60
			local timeStr = string.format("%02d:%02d", mins, secs)

			self:_UpdateStatusBoard(string.format(Config.UIText.TimeRemaining, timeStr))

			-- Cek apakah saat ini waktunya untuk menampilkan petunjuk (clue)
			local currentClue = self.Session_State.Clues[self.Session_State.RemainingTime]
			if currentClue then
				self:_BroadcastClue(currentClue)
			end

			task.wait(1)
			self.Session_State.RemainingTime -= 1
		end

		if self.Session_State.IsActive and self.Session_State.RemainingTime <= 0 then
			self:_OnLoseCondition("Waktu Habis")
		end
	end)
end

function Station_Controller:_BroadcastClue(clueText)
	local clueEvent = self.GameManager:GetRemoteEvent("UpdateClue")
	if clueEvent then
		if self.Session_State.Penebak then
			clueEvent:FireClient(self.Session_State.Penebak, clueText)
		end
		if self.Session_State.Instruktur then
			clueEvent:FireClient(self.Session_State.Instruktur, clueText)
		end
	end
end

function Station_Controller:_RateLimitCheck(player, action)
	if not self.Session_State.RateLimitData[player] then
		self.Session_State.RateLimitData[player] = {}
	end

	local lastTime = self.Session_State.RateLimitData[player][action] or 0
	local currentTime = os.clock()

	if currentTime - lastTime < Config.MinTimeBetweenActions then
		return false
	end

	self.Session_State.RateLimitData[player][action] = currentTime
	return true
end

function Station_Controller:_ValidateRemoteCall(player, requiredRole)
	if not self.Session_State.IsActive then return false end

	if requiredRole == "Penebak" and player ~= self.Session_State.Penebak then return false end
	if requiredRole == "Instruktur" and player ~= self.Session_State.Instruktur then return false end

	-- Cek apakah karakter mereka masih hidup/valid (Edge case vulnerability)
	local char = player.Character
	if not char or not char:FindFirstChild("Humanoid") or char.Humanoid.Health <= 0 then
		self:_OnLoseCondition("Pemain keluar")
		return false
	end

	return true
end

function Station_Controller:_OnQuestionReceived(player, question)
	if not self:_ValidateRemoteCall(player, "Penebak") then return end
	if not self:_RateLimitCheck(player, "AskQuestion") then return end

	if type(question) ~= "string" or question == "" then return end

	-- Truncate string (Anti-Exploit limit panjang string)
	if #question > Config.MaxQuestionLength then
		question = string.sub(question, 1, Config.MaxQuestionLength)
	end

	-- Validasi jika ini tebakan
	if string.lower(question) == string.lower(self.Session_State.TargetWord) then
		self:_OnWinCondition()
		return
	end

	-- Kirim UpdateUI (pertanyaan)
	self:_UpdateStatusBoard('"' .. question .. '"')
	local updateEvent = self.GameManager:GetRemoteEvent("UpdateUI")
	if updateEvent then
		updateEvent:FireClient(self.Session_State.Instruktur, {
			UpdateType = "Question",
			Data = question
		})
	end
end

function Station_Controller:_OnAnswerReceived(player, answerType)
	if not self:_ValidateRemoteCall(player, "Instruktur") then return end
	if not self:_RateLimitCheck(player, "SendAnswer") then return end

	local validAnswers = {["Ya"] = true, ["Tidak"] = true, ["Bisa Jadi"] = true}
	if not validAnswers[answerType] then return end

	-- Mainkan Suara
	if answerType == "Ya" and self.Sounds.Yes then self.Sounds.Yes:Play()
	elseif answerType == "Tidak" and self.Sounds.No then self.Sounds.No:Play()
	elseif answerType == "Bisa Jadi" and self.Sounds.Maybe then self.Sounds.Maybe:Play() end

	-- Broadcast
	self:_UpdateStatusBoard(answerType)
	local updateEvent = self.GameManager:GetRemoteEvent("UpdateUI")
	if updateEvent then
		updateEvent:FireClient(self.Session_State.Penebak, {
			UpdateType = "Answer",
			Data = answerType
		})
	end
end

function Station_Controller:_OnWinCondition()
	if not self.Session_State.IsActive then return end
	self.Session_State.IsActive = false

	if self.Sounds.Win then self.Sounds.Win:Play() end
	if self.ParticleEmitter then
		self.ParticleEmitter.Enabled = true
		task.delay(Config.ParticleDuration, function()
			if self.ParticleEmitter then self.ParticleEmitter.Enabled = false end
		end)
	end

	self:_UpdateStatusBoard(string.format(Config.UIText.WinMessage, self.Session_State.TargetWord))

	local endEvent = self.GameManager:GetRemoteEvent("EndRound")
	if endEvent then
		if self.Session_State.Penebak then endEvent:FireClient(self.Session_State.Penebak, {Result = "Win", TargetWord = self.Session_State.TargetWord}) end
		if self.Session_State.Instruktur then endEvent:FireClient(self.Session_State.Instruktur, {Result = "Win", TargetWord = self.Session_State.TargetWord}) end
	end

	self:_EndRound()
end

function Station_Controller:_OnLoseCondition(reason)
	if not self.Session_State.IsActive then return end
	self.Session_State.IsActive = false

	if self.Sounds.Lose then self.Sounds.Lose:Play() end

	if reason == "Waktu Habis" then
		self:_UpdateStatusBoard(string.format(Config.UIText.LoseMessage, self.Session_State.TargetWord))
	else
		self:_UpdateStatusBoard(Config.UIText.PlayerLeft)
	end

	local endEvent = self.GameManager:GetRemoteEvent("EndRound")
	if endEvent then
		if self.Session_State.Penebak then pcall(function() endEvent:FireClient(self.Session_State.Penebak, {Result = "Lose", Reason = reason, TargetWord = self.Session_State.TargetWord}) end) end
		if self.Session_State.Instruktur then pcall(function() endEvent:FireClient(self.Session_State.Instruktur, {Result = "Lose", Reason = reason, TargetWord = self.Session_State.TargetWord}) end) end
	end

	-- Jika putus (disconnect), cleanup lebih cepat
	if reason == "Pemain keluar" then
		self:_Cleanup()
	else
		self:_EndRound()
	end
end

function Station_Controller:_EndRound()
	self.Session_State.IsCleaningUp = true
	task.delay(Config.ResultDisplayDuration, function()
		self:_Cleanup()
	end)
end

function Station_Controller:_Cleanup()
	for _, conn in ipairs(self.Session_State.RoundConnections) do
		if conn.Connected then conn:Disconnect() end
	end

	if self.Session_State.TimerThread then
		task.cancel(self.Session_State.TimerThread)
	end

	-- Unsit player
	-- Memaksa pemain lompat (jika masih duduk) agar tidak nge-bug di state
	if self.SeatA.Occupant then self.SeatA.Occupant.Jump = true end
	if self.SeatB.Occupant then self.SeatB.Occupant.Jump = true end

	if self.KategoriLabel then self.KategoriLabel.Text = "Kategori" end
	if self.PenebakLabel then self.PenebakLabel.Text = "Penebak" end
	if self.PenjawabLabel then self.PenjawabLabel.Text = "Instruktur" end

	self:_InitSessionState()
	self:_UpdateStatusBoard(Config.UIText.WaitingForPlayers)
end

function Station_Controller:_UpdateStatusBoard(text)
	if self.StatusLabel then
		self.StatusLabel.Text = text
	end
end

function Station_Controller:OnPlayerDisconnect(player)
	if self.Session_State.IsActive then
		self:_OnLoseCondition("Pemain keluar")
	end
end

return Station_Controller
