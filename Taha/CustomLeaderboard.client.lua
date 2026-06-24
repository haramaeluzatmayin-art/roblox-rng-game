-- ================================================================
-- CUSTOM LEADERBOARD — 2 SEKMELİ OYUNCU PANELİ
-- Tab tuşuyla açılır/kapanır
-- Sekme 1: Best Roll + Rolls
-- Sekme 2: Rebirths + Luck
-- ================================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Roblox'un varsayılan PlayerList'ini kapat
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end)

-- =========================================
-- YARDIMCI FONKSİYONLAR
-- =========================================
local suffixes = {
	"K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No",
	"Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod",
	"Vg", "Uvg", "Dvg", "Tvg", "Qavg", "Qivg", "Sxvg", "Spvg", "Ocvg", "Novg",
	"Tg", "Utg", "Dtg"
}

local function formatNumber(n)
	if type(n) ~= "number" then return "0" end
	local absN = math.abs(n)
	local sign = n < 0 and "-" or ""
	
	if absN < 1000 then
		return sign .. (absN % 1 == 0 and tostring(absN) or string.format("%.1f", absN))
	end
	
	local index = math.floor(math.log10(absN) / 3)
	if index > #suffixes then
		return sign .. string.format("%.2e", absN):gsub("e%+", "e")
	end
	local divisor = 10 ^ (index * 3)
	local formatted = string.format("%.2f", absN / divisor)
	-- Sondaki gereksiz sıfırları sil
	formatted = formatted:gsub("%.?0+$", "")
	return sign .. formatted .. suffixes[index]
end

-- =========================================
-- ANA UI OLUŞTURMA
-- =========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomLeaderboard"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 50
screenGui.IgnoreGuiInset = false
screenGui.Parent = playerGui

-- Ana Panel Frame (sağ üst)
local panelFrame = Instance.new("Frame")
panelFrame.Name = "LeaderboardPanel"
panelFrame.Size = UDim2.new(0, 280, 0, 350)
panelFrame.Position = UDim2.new(1, -10, 0, 10)
panelFrame.AnchorPoint = Vector2.new(1, 0)
panelFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
panelFrame.BackgroundTransparency = 0.15
panelFrame.BorderSizePixel = 0
panelFrame.Visible = false
panelFrame.ZIndex = 100
panelFrame.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 10)
panelCorner.Parent = panelFrame

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(60, 60, 70)
panelStroke.Thickness = 1.5
panelStroke.Transparency = 0.3
panelStroke.Parent = panelFrame

-- =========================================
-- SEKME BUTONLARI (Üstte)
-- =========================================
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, 0, 0, 32)
tabBar.Position = UDim2.new(0, 0, 0, 0)
tabBar.BackgroundTransparency = 1
tabBar.ZIndex = 101
tabBar.Parent = panelFrame

local currentTab = 1

local function createTabButton(name, text, posX)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(0.48, 0, 0, 28)
	btn.Position = UDim2.new(posX, 0, 0, 2)
	btn.AnchorPoint = Vector2.new(0, 0)
	btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
	btn.BorderSizePixel = 0
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(180, 180, 190)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.ZIndex = 102
	btn.AutoButtonColor = false
	btn.Parent = tabBar
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = btn
	
	return btn
end

local tab1Btn = createTabButton("Tab1Btn", "⚡ Rolls", 0.01)
local tab2Btn = createTabButton("Tab2Btn", "🍀 Rebirth", 0.51)

-- =========================================
-- SÜTUN BAŞLIKLARI
-- =========================================
local headerFrame = Instance.new("Frame")
headerFrame.Name = "HeaderFrame"
headerFrame.Size = UDim2.new(1, -12, 0, 22)
headerFrame.Position = UDim2.new(0, 6, 0, 36)
headerFrame.BackgroundTransparency = 1
headerFrame.ZIndex = 101
headerFrame.Parent = panelFrame

local headerCol1 = Instance.new("TextLabel")
headerCol1.Name = "HeaderCol1"
headerCol1.Size = UDim2.new(0.48, 0, 1, 0)
headerCol1.Position = UDim2.new(0.26, 0, 0, 0)
headerCol1.BackgroundTransparency = 1
headerCol1.Text = "Best Roll"
headerCol1.TextColor3 = Color3.fromRGB(140, 140, 160)
headerCol1.Font = Enum.Font.GothamMedium
headerCol1.TextSize = 12
headerCol1.TextXAlignment = Enum.TextXAlignment.Right
headerCol1.ZIndex = 102
headerCol1.Parent = headerFrame

local headerCol2 = Instance.new("TextLabel")
headerCol2.Name = "HeaderCol2"
headerCol2.Size = UDim2.new(0.24, 0, 1, 0)
headerCol2.Position = UDim2.new(0.76, 0, 0, 0)
headerCol2.BackgroundTransparency = 1
headerCol2.Text = "Rolls"
headerCol2.TextColor3 = Color3.fromRGB(140, 140, 160)
headerCol2.Font = Enum.Font.GothamMedium
headerCol2.TextSize = 12
headerCol2.TextXAlignment = Enum.TextXAlignment.Right
headerCol2.ZIndex = 102
headerCol2.Parent = headerFrame

-- Ayırıcı çizgi
local separator = Instance.new("Frame")
separator.Size = UDim2.new(1, -16, 0, 1)
separator.Position = UDim2.new(0.5, 0, 0, 59)
separator.AnchorPoint = Vector2.new(0.5, 0)
separator.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
separator.BackgroundTransparency = 0.5
separator.BorderSizePixel = 0
separator.ZIndex = 101
separator.Parent = panelFrame

-- =========================================
-- OYUNCU LİSTESİ (ScrollingFrame)
-- =========================================
local playerList = Instance.new("ScrollingFrame")
playerList.Name = "PlayerList"
playerList.Size = UDim2.new(1, -8, 1, -66)
playerList.Position = UDim2.new(0, 4, 0, 62)
playerList.BackgroundTransparency = 1
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 3
playerList.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
playerList.ZIndex = 101
playerList.CanvasSize = UDim2.new(0, 0, 0, 0)
playerList.Parent = panelFrame

local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 2)
listLayout.Parent = playerList

-- Canvas boyutunu otomatik ayarla
listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	playerList.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 4)
end)

-- =========================================
-- OYUNCU SATIRI OLUŞTURMA
-- =========================================
local function createPlayerRow(plr, layoutOrder)
	local row = Instance.new("Frame")
	row.Name = "Row_" .. plr.Name
	row.Size = UDim2.new(1, -4, 0, 32)
	row.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
	row.BackgroundTransparency = 0.3
	row.BorderSizePixel = 0
	row.LayoutOrder = layoutOrder
	row.ZIndex = 102
	row.Parent = playerList
	
	local rowCorner = Instance.new("UICorner")
	rowCorner.CornerRadius = UDim.new(0, 5)
	rowCorner.Parent = row
	
	-- Oyuncu adı
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "PlayerName"
	nameLabel.Size = UDim2.new(0.36, 0, 1, 0)
	nameLabel.Position = UDim2.new(0, 8, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = plr.DisplayName or plr.Name
	nameLabel.TextColor3 = Color3.fromRGB(230, 230, 240)
	nameLabel.Font = Enum.Font.GothamMedium
	nameLabel.TextSize = 13
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	nameLabel.ZIndex = 103
	nameLabel.Parent = row
	
	-- Sütun 1 değeri (Best Roll veya Rebirths)
	local val1Label = Instance.new("TextLabel")
	val1Label.Name = "Value1"
	val1Label.Size = UDim2.new(0.34, 0, 1, 0)
	val1Label.Position = UDim2.new(0.36, 0, 0, 0)
	val1Label.BackgroundTransparency = 1
	val1Label.Text = "0"
	val1Label.TextColor3 = Color3.fromRGB(200, 200, 220)
	val1Label.Font = Enum.Font.GothamMedium
	val1Label.TextSize = 13
	val1Label.TextXAlignment = Enum.TextXAlignment.Right
	val1Label.ZIndex = 103
	val1Label.Parent = row
	
	-- Sütun 2 değeri (Rolls veya Luck)
	local val2Label = Instance.new("TextLabel")
	val2Label.Name = "Value2"
	val2Label.Size = UDim2.new(0.24, 0, 1, 0)
	val2Label.Position = UDim2.new(0.74, 0, 0, 0)
	val2Label.BackgroundTransparency = 1
	val2Label.Text = "0"
	val2Label.TextColor3 = Color3.fromRGB(200, 200, 220)
	val2Label.Font = Enum.Font.GothamMedium
	val2Label.TextSize = 13
	val2Label.TextXAlignment = Enum.TextXAlignment.Right
	val2Label.ZIndex = 103
	val2Label.Parent = row
	
	return row
end

-- =========================================
-- VERİ GÜNCELLEME
-- =========================================
local function getLeaderstatsValue(plr, statName)
	local ls = plr:FindFirstChild("leaderstats")
	if ls then
		local stat = ls:FindFirstChild(statName)
		if stat then
			return stat.Value or 0
		end
	end
	return 0
end

local function updateLeaderboard()
	-- Mevcut satırları temizle
	for _, child in ipairs(playerList:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	
	local allPlayers = Players:GetPlayers()
	
	if currentTab == 1 then
		-- SEKME 1: Best Roll + Rolls
		headerCol1.Text = "Best Roll"
		headerCol2.Text = "Rolls"
		
		-- Best Roll'a göre sırala (büyükten küçüğe)
		table.sort(allPlayers, function(a, b)
			return getLeaderstatsValue(a, "Best Roll") > getLeaderstatsValue(b, "Best Roll")
		end)
		
		for i, plr in ipairs(allPlayers) do
			local row = createPlayerRow(plr, i)
			local bestRoll = getLeaderstatsValue(plr, "Best Roll")
			local rolls = getLeaderstatsValue(plr, "Rolls")
			
			row:FindFirstChild("Value1").Text = formatNumber(bestRoll)
			row:FindFirstChild("Value2").Text = formatNumber(rolls)
		end
		
	elseif currentTab == 2 then
		-- SEKME 2: Rebirths + Luck
		headerCol1.Text = "Rebirths"
		headerCol2.Text = "Luck"
		
		-- Rebirths'e göre sırala
		table.sort(allPlayers, function(a, b)
			local aReb = (a:GetAttribute("Rebirths") or 0)
			local bReb = (b:GetAttribute("Rebirths") or 0)
			return aReb > bReb
		end)
		
		for i, plr in ipairs(allPlayers) do
			local row = createPlayerRow(plr, i)
			local rebirths = plr:GetAttribute("Rebirths") or 0
			local luck = plr:GetAttribute("LuckMultiplier") or 1
			
			row:FindFirstChild("Value1").Text = formatNumber(rebirths)
			row:FindFirstChild("Value2").Text = formatNumber(luck) .. "x"
		end
	end
end

-- =========================================
-- SEKME DEĞİŞTİRME
-- =========================================
local function setActiveTab(tabNum)
	currentTab = tabNum
	
	-- Aktif sekmeyi vurgula
	if tabNum == 1 then
		tab1Btn.BackgroundColor3 = Color3.fromRGB(80, 80, 255)
		tab1Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		tab2Btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
		tab2Btn.TextColor3 = Color3.fromRGB(180, 180, 190)
	else
		tab1Btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
		tab1Btn.TextColor3 = Color3.fromRGB(180, 180, 190)
		tab2Btn.BackgroundColor3 = Color3.fromRGB(80, 80, 255)
		tab2Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
	
	updateLeaderboard()
end

tab1Btn.MouseButton1Click:Connect(function()
	setActiveTab(1)
end)

tab2Btn.MouseButton1Click:Connect(function()
	setActiveTab(2)
end)

-- Başlangıçta sekme 1 aktif
setActiveTab(1)

-- =========================================
-- TAB TUŞU İLE AÇ/KAPAT
-- =========================================
local panelOpen = false

local function togglePanel()
	panelOpen = not panelOpen
	
	if panelOpen then
		updateLeaderboard()
		panelFrame.Visible = true
		panelFrame.Size = UDim2.new(0, 0, 0, 0)
		TS:Create(panelFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 280, 0, 350)
		}):Play()
	else
		local closeTween = TS:Create(panelFrame, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0)
		})
		closeTween:Play()
		closeTween.Completed:Connect(function()
			panelFrame.Visible = false
		end)
	end
end

UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.Tab then
		togglePanel()
	end
end)

-- =========================================
-- OTOMATİK GÜNCELLEME (Oyuncu girdi/çıktı)
-- =========================================
Players.PlayerAdded:Connect(function(plr)
	if panelOpen then
		task.delay(1, updateLeaderboard) -- Attribute'ların yüklenmesini bekle
	end
end)

Players.PlayerRemoving:Connect(function()
	if panelOpen then
		task.delay(0.5, updateLeaderboard)
	end
end)

-- Leaderstats değişikliklerini dinle
local function watchLeaderstats(plr)
	local ls = plr:FindFirstChild("leaderstats")
	if ls then
		for _, stat in ipairs(ls:GetChildren()) do
			stat.Changed:Connect(function()
				if panelOpen then updateLeaderboard() end
			end)
		end
	end
	
	-- Attribute değişikliklerini de dinle
	plr:GetAttributeChangedSignal("Rebirths"):Connect(function()
		if panelOpen then updateLeaderboard() end
	end)
	plr:GetAttributeChangedSignal("LuckMultiplier"):Connect(function()
		if panelOpen then updateLeaderboard() end
	end)
end

-- Mevcut oyuncuları izle
for _, plr in ipairs(Players:GetPlayers()) do
	task.spawn(function()
		if not plr:FindFirstChild("leaderstats") then
			plr:WaitForChild("leaderstats", 15)
		end
		watchLeaderstats(plr)
	end)
end

-- Yeni oyuncuları izle
Players.PlayerAdded:Connect(function(plr)
	task.spawn(function()
		plr:WaitForChild("leaderstats", 15)
		watchLeaderstats(plr)
	end)
end)

-- Periyodik güncelleme (güvenlik için)
task.spawn(function()
	while true do
		task.wait(5)
		if panelOpen then
			updateLeaderboard()
		end
	end
end)

-- Custom leaderboard active.
