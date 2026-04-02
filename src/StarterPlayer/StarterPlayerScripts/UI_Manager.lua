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
local UpdateClue = GameRemotes:WaitForChild("UpdateClue")

local UI_Manager = {}

function UI_Manager:Initialize()
	local screenGui = PlayerGui:WaitForChild("ScreenGui", 10)
	if not screenGui then
		warn("[Tebak Yuk UI] ScreenGui tidak ditemukan! Pastikan StarterGui disetup sesuai Explorer.md")
		return
	end

	local uiManagerFolder = screenGui:WaitForChild("UIManager", 10)
	if not uiManagerFolder then
		warn("[Tebak Yuk UI] UIManager folder tidak ditemukan di dalam ScreenGui!")
		return
	end

	self.PanelA = uiManagerFolder:WaitForChild("PanelA", 5)
	self.PanelB = uiManagerFolder:WaitForChild("PanelB", 5)

	if not self.PanelA or not self.PanelB then return end

	-- Sembunyikan semua pada awalnya
	self:_HideAllPanels()

	-- Setup Panel A (Penebak)
	self.TextBoxA = self.PanelA:FindFirstChild("TextBox", true)
	self.SendBtnA = self.PanelA:FindFirstChild("SendButton", true)
	self.LetterCountLabelA = self.PanelA:FindFirstChild("LetterCountLabel", true)
	self.ClueLabelA = self.PanelA:FindFirstChild("ClueLabel", true)

	if self.SendBtnA and self.TextBoxA then
		self.SendBtnA.MouseButton1Click:Connect(function()
			self:_OnSendQuestionClicked()
		end)
	end

	-- Setup Panel B (Instruktur)
	self.TargetWordLabelB = self.PanelB:FindFirstChild("TargetWordLabel", true)
	self.LetterCountLabelB = self.PanelB:FindFirstChild("JumlahHuruf", true)
	self.ClueButtonTextB = nil
	local clueBtn = self.PanelB:FindFirstChild("ClueButton", true)
	if clueBtn then self.ClueButtonTextB = clueBtn:FindFirstChild("Text") end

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

	UpdateClue.OnClientEvent:Connect(function(clueText)
		self:_OnReceiveClue(clueText)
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

	-- Reset Clue texts
	if self.ClueLabelA then self.ClueLabelA.Text = "Petunjuk akan muncul di sini" end
	if self.ClueButtonTextB then self.ClueButtonTextB.Text = "Menunggu Petunjuk" end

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

function UI_Manager:_OnReceiveClue(clueText)
	if self.ClueLabelA then
		self.ClueLabelA.Text = "Petunjuk: " .. clueText
	end
	if self.ClueButtonTextB then
		self.ClueButtonTextB.Text = "Petunjuk terbuka: " .. clueText
	end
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
