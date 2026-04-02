local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local Config = require(ReplicatedStorage:WaitForChild("TebakYukSystem"):WaitForChild("Config_Module"))
local GameRemotes = ReplicatedStorage:WaitForChild("GameRemotes")

local StartRound = GameRemotes:WaitForChild("StartRound")
local AskQuestion = GameRemotes:WaitForChild("AskQuestion")
local SendAnswer = GameRemotes:WaitForChild("SendAnswer")
local EndRound = GameRemotes:WaitForChild("EndRound")
local UpdateUI = GameRemotes:WaitForChild("UpdateUI")

local UI_Manager = {}

function UI_Manager:_CreateMissingUI()
	local screenGui = PlayerGui:FindFirstChild("ScreenGui")
	if not screenGui then
		screenGui = Instance.new("ScreenGui")
		screenGui.Name = "ScreenGui"
		screenGui.ResetOnSpawn = false
		screenGui.Parent = PlayerGui
	end

	local uiManagerFolder = screenGui:FindFirstChild("UIManager")
	if not uiManagerFolder then
		uiManagerFolder = Instance.new("Folder")
		uiManagerFolder.Name = "UIManager"
		uiManagerFolder.Parent = screenGui
	end

	-- Build PanelA (Penebak)
	if not uiManagerFolder:FindFirstChild("PanelA") then
		local panelA = Instance.new("Frame")
		panelA.Name = "PanelA"
		panelA.Size = UDim2.new(0, 400, 0, 300)
		panelA.Position = UDim2.new(0.5, -200, 0.5, -150)
		panelA.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		panelA.Visible = false
		panelA.Parent = uiManagerFolder

		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.Text = "Panel Penebak"
		title.Size = UDim2.new(1, 0, 0, 40)
		title.TextScaled = true
		title.TextColor3 = Color3.fromRGB(255, 255, 255)
		title.BackgroundTransparency = 1
		title.Parent = panelA

		local letterCount = Instance.new("TextLabel")
		letterCount.Name = "LetterCountLabel"
		letterCount.Text = "Jumlah Huruf: ?"
		letterCount.Size = UDim2.new(1, 0, 0, 30)
		letterCount.Position = UDim2.new(0, 0, 0, 50)
		letterCount.TextColor3 = Color3.fromRGB(200, 200, 200)
		letterCount.BackgroundTransparency = 1
		letterCount.Parent = panelA

		local textBox = Instance.new("TextBox")
		textBox.Name = "TextBox"
		textBox.Size = UDim2.new(0.8, 0, 0, 50)
		textBox.Position = UDim2.new(0.1, 0, 0.5, -25)
		textBox.PlaceholderText = "Ketik pertanyaan atau tebakan..."
		textBox.Text = ""
		textBox.TextScaled = true
		textBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		textBox.TextColor3 = Color3.fromRGB(0, 0, 0)
		textBox.Parent = panelA

		local sendBtn = Instance.new("TextButton")
		sendBtn.Name = "SendButton"
		sendBtn.Size = UDim2.new(0.4, 0, 0, 40)
		sendBtn.Position = UDim2.new(0.3, 0, 0.8, 0)
		sendBtn.Text = "Kirim"
		sendBtn.TextScaled = true
		sendBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
		sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		sendBtn.Parent = panelA
	end

	-- Build PanelB (Instruktur)
	if not uiManagerFolder:FindFirstChild("PanelB") then
		local panelB = Instance.new("Frame")
		panelB.Name = "PanelB"
		panelB.Size = UDim2.new(0, 400, 0, 300)
		panelB.Position = UDim2.new(0.5, -200, 0.5, -150)
		panelB.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		panelB.Visible = false
		panelB.Parent = uiManagerFolder

		local targetFrame = Instance.new("Frame")
		targetFrame.Name = "TargetFrame"
		targetFrame.Size = UDim2.new(1, 0, 0, 60)
		targetFrame.BackgroundTransparency = 1
		targetFrame.Parent = panelB

		local targetLabel = Instance.new("TextLabel")
		targetLabel.Name = "TargetWordLabel"
		targetLabel.Text = "TARGET"
		targetLabel.Size = UDim2.new(1, 0, 1, 0)
		targetLabel.TextScaled = true
		targetLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
		targetLabel.BackgroundTransparency = 1
		targetLabel.Parent = targetFrame

		local letterCountB = Instance.new("TextLabel")
		letterCountB.Name = "JumlahHuruf"
		letterCountB.Text = "Jumlah Huruf: ?"
		letterCountB.Size = UDim2.new(1, 0, 0, 30)
		letterCountB.Position = UDim2.new(0, 0, 0, 70)
		letterCountB.TextColor3 = Color3.fromRGB(200, 200, 200)
		letterCountB.BackgroundTransparency = 1
		letterCountB.Parent = panelB

		local btnSize = UDim2.new(0.3, 0, 0, 50)
		local yPos = UDim2.new(0.6, 0)

		local yesBtn = Instance.new("TextButton")
		yesBtn.Name = "YesButton"
		yesBtn.Size = btnSize
		yesBtn.Position = UDim2.new(0.025, 0, yPos.Y.Scale, 0)
		yesBtn.Text = "Ya"
		yesBtn.TextScaled = true
		yesBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
		yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		yesBtn.Parent = panelB

		local noBtn = Instance.new("TextButton")
		noBtn.Name = "NoButton"
		noBtn.Size = btnSize
		noBtn.Position = UDim2.new(0.35, 0, yPos.Y.Scale, 0)
		noBtn.Text = "Tidak"
		noBtn.TextScaled = true
		noBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
		noBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		noBtn.Parent = panelB

		local maybeBtn = Instance.new("TextButton")
		maybeBtn.Name = "MaybeButton"
		maybeBtn.Size = btnSize
		maybeBtn.Position = UDim2.new(0.675, 0, yPos.Y.Scale, 0)
		maybeBtn.Text = "Bisa Jadi"
		maybeBtn.TextScaled = true
		maybeBtn.BackgroundColor3 = Color3.fromRGB(200, 200, 0)
		maybeBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		maybeBtn.Parent = panelB
	end

	return screenGui:FindFirstChild("UIManager")
end

function UI_Manager:Initialize()
	local uiManagerFolder = self:_CreateMissingUI()

	self.PanelA = uiManagerFolder:WaitForChild("PanelA")
	self.PanelB = uiManagerFolder:WaitForChild("PanelB")

	-- Sembunyikan semua pada awalnya
	self:_HideAllPanels()

	-- Setup Panel A (Penebak)
	self.TextBoxA = self.PanelA:FindFirstChild("TextBox", true)
	self.SendBtnA = self.PanelA:FindFirstChild("SendButton", true)
	self.LetterCountLabelA = self.PanelA:FindFirstChild("LetterCountLabel", true)

	if self.SendBtnA and self.TextBoxA then
		self.SendBtnA.MouseButton1Click:Connect(function()
			self:_OnSendQuestionClicked()
		end)
	end

	-- Setup Panel B (Instruktur)
	self.TargetWordLabelB = self.PanelB:FindFirstChild("TargetWordLabel", true)
	self.LetterCountLabelB = self.PanelB:FindFirstChild("JumlahHuruf", true)

	self.YesBtn = self.PanelB:FindFirstChild("YesButton", true)
	self.NoBtn = self.PanelB:FindFirstChild("NoButton", true)
	self.MaybeBtn = self.PanelB:FindFirstChild("MaybeButton", true)

	local function bindAnswer(btn, answer)
		if btn then
			btn.MouseButton1Click:Connect(function()
				self:_OnAnswerButtonClicked(answer)
			end)
		end
	end

	bindAnswer(self.YesBtn, "Ya")
	bindAnswer(self.NoBtn, "Tidak")
	bindAnswer(self.MaybeBtn, "Bisa Jadi")

	-- Remote Events
	StartRound.OnClientEvent:Connect(function(data)
		self:_OnStartRound(data.Role, data.Category, data.LetterCount, data.TargetWord)
	end)

	EndRound.OnClientEvent:Connect(function(data)
		self:_OnEndRound(data.Result, data.TargetWord, data.Reason)
	end)

	UpdateUI.OnClientEvent:Connect(function(data)
		self:_OnUpdateUI(data.UpdateType, data.Data)
	end)
end

function UI_Manager:_HideAllPanels()
	self.PanelA.Visible = false
	self.PanelB.Visible = false
end

function UI_Manager:_OnStartRound(role, category, letterCount, targetWord)
	-- Batalkan penutupan UI ronde sebelumnya jika ada delay
	self.CurrentEndRoundDelayID = (self.CurrentEndRoundDelayID or 0) + 1
	self:_HideAllPanels()

	if role == "Penebak" then
		self.PanelA.Visible = true
		if self.LetterCountLabelA then
			self.LetterCountLabelA.Text = string.format(Config.UIText.LetterCount, letterCount)
		end
		if self.TextBoxA then
			self.TextBoxA.Text = ""
			self.TextBoxA.Interactable = true
		end
		if self.SendBtnA then self.SendBtnA.Interactable = true end

	elseif role == "Instruktur" then
		self.PanelB.Visible = true
		if self.LetterCountLabelB then
			self.LetterCountLabelB.Text = string.format(Config.UIText.LetterCount, letterCount)
		end
		if self.TargetWordLabelB then
			self.TargetWordLabelB.Text = targetWord or "???"
		end

		if self.YesBtn then self.YesBtn.Interactable = true end
		if self.NoBtn then self.NoBtn.Interactable = true end
		if self.MaybeBtn then self.MaybeBtn.Interactable = true end
	end
end

function UI_Manager:_ValidateInput(text)
	if not text or typeof(text) ~= "string" then return nil end
	-- Trim whitespace
	text = string.match(text, "^%s*(.-)%s*$")
	if text == "" then return nil end

	if #text > Config.MaxQuestionLength then
		text = string.sub(text, 1, Config.MaxQuestionLength)
	end
	return text
end

function UI_Manager:_OnSendQuestionClicked()
	if not self.TextBoxA then return end

	local validText = self:_ValidateInput(self.TextBoxA.Text)
	if validText then
		AskQuestion:FireServer(validText)
		self.TextBoxA.Text = ""

		-- Simple client-side cooldown (opsional, server juga mengecek ini)
		self.SendBtnA.Interactable = false
		task.delay(Config.MinTimeBetweenActions, function()
			if self.SendBtnA and self.PanelA.Visible then
				self.SendBtnA.Interactable = true
			end
		end)
	end
end

function UI_Manager:_OnAnswerButtonClicked(answerType)
	SendAnswer:FireServer(answerType)

	-- Simple client-side cooldown
	local btns = {self.YesBtn, self.NoBtn, self.MaybeBtn}
	for _, btn in ipairs(btns) do
		if btn then btn.Interactable = false end
	end

	task.delay(Config.MinTimeBetweenActions, function()
		if self.PanelB.Visible then
			for _, btn in ipairs(btns) do
				if btn then btn.Interactable = true end
			end
		end
	end)
end

function UI_Manager:_OnUpdateUI(updateType, data)
	-- Fungsi ini dapat dikembangkan nanti untuk menambahkan efek partikel klien
	-- atau logging text history ke layar pemain
end

function UI_Manager:_OnEndRound(result, targetWord, reason)
	-- Nonaktifkan tombol segera
	if self.SendBtnA then self.SendBtnA.Interactable = false end
	if self.TextBoxA then self.TextBoxA.Interactable = false end

	if self.YesBtn then self.YesBtn.Interactable = false end
	if self.NoBtn then self.NoBtn.Interactable = false end
	if self.MaybeBtn then self.MaybeBtn.Interactable = false end

	-- Gunakan increment round counter atau flag untuk membatalkan hide jika start ditekan
	self.CurrentEndRoundDelayID = (self.CurrentEndRoundDelayID or 0) + 1
	local delayID = self.CurrentEndRoundDelayID

	-- Hilangkan UI setelah delay
	task.delay(Config.ResultDisplayDuration, function()
		if self.CurrentEndRoundDelayID == delayID then
			self:_HideAllPanels()
		end
	end)
end

return UI_Manager
