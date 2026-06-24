local TweenService = game:GetService("TweenService")
local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- =======================================================
-- ARAYÜZ REFERANSLARI
-- =======================================================
local screenGui = playerGui:WaitForChild("MainUI", 10)
local backpackGui = playerGui:WaitForChild("Backpack", 10)
local mainBackpackGui = playerGui:WaitForChild("MainBackpack", 10)

if not screenGui or not backpackGui then
	warn("Main UIs could not be loaded!")
	return
end

local pcButton = screenGui:WaitForChild("PCButton")
local backpackUI = backpackGui:WaitForChild("BackpackUI")

local itemsGui = playerGui:WaitForChild("Items", 10)
local itemsUI = itemsGui and itemsGui:WaitForChild("ItemsUI", 10)

local mainBackpackBG = mainBackpackGui and mainBackpackGui:FindFirstChild("MainBackpackBG")

if not itemsUI then warn("ItemsUI not found.") end
if not mainBackpackBG then warn("MainBackpackBG not found.") end

-- =======================================================
-- SAYFA SİSTEMİ (3 SAYFA: Items, PC Case, Backpack)
-- =======================================================
local pages = {itemsUI, backpackUI, mainBackpackBG}
local TARGET_SCALE = 1.15 -- Enlarged scale to make pages larger and more readable
local currentIndex = 2 -- Başlangıçta Your PC Case açılsın

local currentSortMode = "Rarity"
local sortButton = mainBackpackBG and (mainBackpackBG:FindFirstChild("SortButton3") or mainBackpackBG:FindFirstChild("SortButton"))

local isOpen = false
local isSliding = false
local refreshMenuIfDirty = nil
local slideTweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
local origAlpha = backpackUI.BackgroundTransparency

-- =======================================================
-- 1. TÜM BUTONLARA TEMAS (HOVER) VE TIKLAMA EFEKTİ
-- =======================================================
local function applyButtonEffects(btn)
	if not btn:IsA("GuiButton") then return end
	
	local scale = btn:FindFirstChild("HoverScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Name = "HoverScale"
		scale.Parent = btn
	end
	
	local btnTweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	
	btn.MouseEnter:Connect(function() TweenService:Create(scale, btnTweenInfo, {Scale = 1.08}):Play() end)
	btn.MouseLeave:Connect(function() TweenService:Create(scale, btnTweenInfo, {Scale = 1.0}):Play() end)
	btn.MouseButton1Down:Connect(function() TweenService:Create(scale, btnTweenInfo, {Scale = 0.9}):Play() end)
	btn.MouseButton1Up:Connect(function() TweenService:Create(scale, btnTweenInfo, {Scale = 1.08}):Play() end)
end

-- =======================================================
-- 2. SAYFA KURULUMU VE BAŞLANGIÇ DURUMLARI
-- =======================================================
local function setupPage(page)
	if not page then return end
	local scale = page:FindFirstChild("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = page
	end
	scale.Scale = 0
	page.Position = UDim2.new(0.5, 0, 0.5, 0)
	page.Visible = false
	page.BackgroundTransparency = origAlpha
	
	for _, child in ipairs(page:GetChildren()) do
		applyButtonEffects(child)
	end
	page.ChildAdded:Connect(applyButtonEffects)
end

for _, page in ipairs(pages) do
	setupPage(page)
end

-- =======================================================
-- 3. AÇILMA / KAPANMA (BOUNCE TWEEN)
-- =======================================================
local bounceInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

local function popIn()
	if isOpen then return end
	local activePage = pages[currentIndex]
	if not activePage then return end
	if refreshMenuIfDirty then refreshMenuIfDirty() end
	
	activePage.Visible = true
	activePage.Position = UDim2.new(0.5, 0, 0.5, 0)
	
	local scale = activePage:FindFirstChild("UIScale")
	TweenService:Create(activePage, bounceInfo, {BackgroundTransparency = origAlpha}):Play()
	
	local t1 = TweenService:Create(scale, bounceInfo, {Scale = TARGET_SCALE * 1.2})
	local t2 = TweenService:Create(scale, bounceInfo, {Scale = TARGET_SCALE * 0.8})
	local t3 = TweenService:Create(scale, bounceInfo, {Scale = TARGET_SCALE})
	
	t1:Play()
	t1.Completed:Connect(function()
		t2:Play()
		t2.Completed:Connect(function() t3:Play() end)
	end)
	
	isOpen = true
end

local function popOut()
	if not isOpen or isSliding then return end
	local activePage = pages[currentIndex]
	if not activePage then return end
	
	local scale = activePage:FindFirstChild("UIScale")
	local sTween = TweenService:Create(scale, bounceInfo, {Scale = 0})
	local aTween = TweenService:Create(activePage, bounceInfo, {BackgroundTransparency = 1})
	
	sTween:Play()
	aTween:Play()
	
	sTween.Completed:Connect(function()
		activePage.Visible = false
		isOpen = false
	end)
end

-- =======================================================
-- 4. SAYFALAR ARASI KAYMA (SLIDE) - WRAP AROUND MANTIK
-- Menü 3'te sağa basınca → Menü 1'e, Menü 1'de sola basınca → Menü 3'e
-- =======================================================
local function goToPage(newIndex)
	if not isOpen or isSliding or newIndex == currentIndex then return end
	if newIndex < 1 or newIndex > #pages then return end
	
	local oldPage = pages[currentIndex]
	local newPage = pages[newIndex]
	if not oldPage or not newPage then return end
	
	isSliding = true
	
	-- Wrap-around yönünü belirle
	local isMovingRight
	if currentIndex == #pages and newIndex == 1 then
		isMovingRight = true -- Son sayfadan ilk sayfaya = sağa git
	elseif currentIndex == 1 and newIndex == #pages then
		isMovingRight = false -- İlk sayfadan son sayfaya = sola git
	else
		isMovingRight = newIndex > currentIndex
	end
	
	local oldTargetX = isMovingRight and -0.5 or 1.5
	local newStartX = isMovingRight and 1.5 or -0.5
	
	local newScale = newPage:FindFirstChild("UIScale")
	if refreshMenuIfDirty then refreshMenuIfDirty() end
	newScale.Scale = TARGET_SCALE
	newPage.BackgroundTransparency = origAlpha
	newPage.Position = UDim2.new(newStartX, 0, 0.5, 0)
	newPage.Visible = true
	
	local outTween = TweenService:Create(oldPage, slideTweenInfo, {Position = UDim2.new(oldTargetX, 0, 0.5, 0)})
	local inTween = TweenService:Create(newPage, slideTweenInfo, {Position = UDim2.new(0.5, 0, 0.5, 0)})
	
	outTween:Play()
	inTween:Play()
	
	inTween.Completed:Connect(function()
		oldPage.Visible = false
		currentIndex = newIndex
		isSliding = false
	end)
end

-- Wrap-around: sağa basınca sonraki sayfa, son sayfadaysa 1'e dön
local function goRight()
	local next = currentIndex + 1
	if next > #pages then next = 1 end
	goToPage(next)
end

-- Wrap-around: sola basınca önceki sayfa, 1. sayfadaysa sona dön
local function goLeft()
	local prev = currentIndex - 1
	if prev < 1 then prev = #pages end
	goToPage(prev)
end

-- =======================================================
-- 5. BUTON BAĞLANTILARI (3 SAYFA)
-- =======================================================
pcButton.MouseButton1Click:Connect(function()
	if isOpen then popOut() else popIn() end
end)

-- Sayfa 1: Items
if itemsUI then
	local rightBtn = itemsUI:FindFirstChild("RightButton2")
	local leftBtn = itemsUI:FindFirstChild("LeftButton2")
	local closeBtn = itemsUI:FindFirstChild("CloseButton2")
	if rightBtn then rightBtn.MouseButton1Click:Connect(goRight) end
	if leftBtn then leftBtn.MouseButton1Click:Connect(goLeft) end
	if closeBtn then closeBtn.MouseButton1Click:Connect(popOut) end
end

-- Sayfa 2: Your PC Case
if backpackUI then
	local rightBtn = backpackUI:FindFirstChild("RightButton")
	local leftBtn = backpackUI:FindFirstChild("LeftButton")
	local closeBtn = backpackUI:FindFirstChild("CloseButton")
	if rightBtn then rightBtn.MouseButton1Click:Connect(goRight) end
	if leftBtn then leftBtn.MouseButton1Click:Connect(goLeft) end
	if closeBtn then closeBtn.MouseButton1Click:Connect(popOut) end
end

-- Sayfa 3: Main Backpack
if mainBackpackBG then
	local rightBtn = mainBackpackBG:FindFirstChild("RightButton3")
	local leftBtn = mainBackpackBG:FindFirstChild("LeftButton3")
	local closeBtn = mainBackpackBG:FindFirstChild("CloseButton3")
	if rightBtn then rightBtn.MouseButton1Click:Connect(goRight) end
	if leftBtn then leftBtn.MouseButton1Click:Connect(goLeft) end
	if closeBtn then closeBtn.MouseButton1Click:Connect(popOut) end
end

-- PC Butonu zıplama hover efekti
local originalBtnPos = pcButton.Position
local pcHoverTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
pcButton.MouseEnter:Connect(function()
	TweenService:Create(pcButton, pcHoverTweenInfo, {Position = UDim2.new(originalBtnPos.X.Scale, originalBtnPos.X.Offset, originalBtnPos.Y.Scale, originalBtnPos.Y.Offset - 15)}):Play()
end)
pcButton.MouseLeave:Connect(function()
	TweenService:Create(pcButton, pcHoverTweenInfo, {Position = originalBtnPos}):Play()
end)

-- =======================================================
-- 6. ENVANTER VE EQUİP SİSTEMİ (PAYLAŞIMLI MODÜL)
-- =======================================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local invModule = script.Parent:WaitForChild("InventoryData", 5)

if not invModule then
	warn("[PCMenuController] InventoryData module not found in script.Parent! Trying ReplicatedStorage...")
	invModule = ReplicatedStorage:FindFirstChild("InventoryData") or ReplicatedStorage:WaitForChild("InventoryData", 5)
end

if not invModule then
	warn("[PCMenuController] InventoryData module not found! Inventory system disabled.")
	return
end
local InventoryData = require(invModule)
-- InventoryData loaded successfully.

-- =======================================================
-- VIEWPORT / 3D MODEL SYSTEM
-- =======================================================
local ItemModels = ReplicatedStorage:WaitForChild("ItemModels", 5)

local CATEGORY_MODEL_MAP = {
	["CPU"] = "CPU",
	["GPU"] = "VCARD",
	["RAM"] = "RAM",
	["SSD"] = "HDD", -- Varsayılan
	["Motherboard"] = "Model"
}

-- Sadece statik gösterim yapacağımız için PCMenuController'da RenderStepped dönmesine gerek yok.
-- Ama istenirse ileride eklenebilir. Şimdilik düz güzel açıyla duran bir Viewport oluşturuyoruz.
local CATEGORY_ICON_MAP = {
	["CPU"] = "rbxassetid://10709813383",
	["GPU"] = "rbxassetid://10734896881",
	["RAM"] = "rbxassetid://10709818996",
	["SSD"] = "rbxassetid://10723405749",
	["Motherboard"] = "rbxassetid://7734053426"
}

local function createViewportIcon(itemName, categoryName)
	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(0.52, 0, 0.52, 0)
	img.Position = UDim2.new(0.5, 0, 0.5, 0)
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.BackgroundTransparency = 1
	img.Image = CATEGORY_ICON_MAP[categoryName] or "rbxassetid://7733765398" -- Fallback to crown icon
	img.ImageColor3 = Color3.fromRGB(255, 255, 255) -- Full original colors, no dark tint
	img.ImageTransparency = 0.78
	img.ZIndex = 1
	return img
end

local function addTextOutline(label, thickness, color)
	if not label then return end
	local stroke = label:FindFirstChild("TextOutline")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Name = "TextOutline"
		stroke.Parent = label
	end
	stroke.Thickness = thickness or 1.2
	stroke.Color = color or Color3.fromRGB(0, 0, 0)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
end

local function applyGradient(frame, color1, color2)
	if not frame then return end
	local grad = frame:FindFirstChild("CardGradient")
	if not grad then
		grad = Instance.new("UIGradient")
		grad.Name = "CardGradient"
		grad.Parent = frame
	end
	grad.Color = ColorSequence.new(color1, color2)
	grad.Rotation = 90
end

local MENU_THEME = {
	Surface = Color3.fromRGB(12, 16, 27),
	Surface2 = Color3.fromRGB(18, 24, 39),
	Card = Color3.fromRGB(22, 28, 45),
	CardDark = Color3.fromRGB(12, 16, 27),
	Stroke = Color3.fromRGB(61, 73, 104),
	Text = Color3.fromRGB(242, 246, 255),
	Muted = Color3.fromRGB(145, 158, 188),
	Cyan = Color3.fromRGB(47, 210, 255),
	Blue = Color3.fromRGB(68, 132, 255),
	Purple = Color3.fromRGB(151, 91, 255),
	Green = Color3.fromRGB(55, 226, 141),
	Gold = Color3.fromRGB(255, 197, 66),
	Red = Color3.fromRGB(255, 79, 105)
}

local CATEGORY_ACCENT = {
	CPU = Color3.fromRGB(64, 181, 255),
	GPU = Color3.fromRGB(255, 83, 119),
	RAM = Color3.fromRGB(255, 200, 68),
	SSD = Color3.fromRGB(177, 97, 255),
	Motherboard = Color3.fromRGB(61, 224, 139)
}

local function ensureCorner(instance, radius)
	local corner = instance:FindFirstChildOfClass("UICorner")
	if not corner then
		corner = Instance.new("UICorner")
		corner.Parent = instance
	end
	corner.CornerRadius = UDim.new(0, radius or 14)
	return corner
end

local function ensureStroke(instance, name, color, thickness, transparency)
	local stroke = instance:FindFirstChild(name or "ModernStroke")
	if not stroke or not stroke:IsA("UIStroke") then
		stroke = Instance.new("UIStroke")
		stroke.Name = name or "ModernStroke"
		stroke.Parent = instance
	end
	stroke.Color = color or MENU_THEME.Stroke
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0
	return stroke
end

local function styleMenuButton(button, accent)
	if not button or not button:IsA("GuiButton") then return end
	accent = accent or MENU_THEME.Cyan
	button.AutoButtonColor = false
	button.BackgroundColor3 = Color3.fromRGB(21, 28, 46)
	button.BackgroundTransparency = 0.05
	ensureCorner(button, 11)
	local stroke = ensureStroke(button, "ModernButtonStroke", accent, 1.4, 0.3)
	applyGradient(button, Color3.fromRGB(30, 39, 63), Color3.fromRGB(15, 20, 34))

	local label = button:FindFirstChildWhichIsA("TextLabel")
	if label then
		label.Font = Enum.Font.GothamBold
		label.TextColor3 = MENU_THEME.Text
	elseif button:IsA("TextButton") then
		button.Font = Enum.Font.GothamBold
		button.TextColor3 = MENU_THEME.Text
	end

	local scale = button:FindFirstChild("ModernHoverScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Name = "ModernHoverScale"
		scale.Parent = button
		button.MouseEnter:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.045}):Play()
			TweenService:Create(stroke, TweenInfo.new(0.15), {Transparency = 0.05, Thickness = 2}):Play()
		end)
		button.MouseLeave:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
			TweenService:Create(stroke, TweenInfo.new(0.15), {Transparency = 0.3, Thickness = 1.4}):Play()
		end)
	end
end

local function addPageAccent(page, accent)
	if not page then return end
	page.BackgroundColor3 = MENU_THEME.Surface
	page.BackgroundTransparency = 0.03
	ensureCorner(page, 22)
	ensureStroke(page, "PageModernStroke", Color3.fromRGB(82, 98, 140), 1.5, 0.28)
	applyGradient(page, Color3.fromRGB(18, 24, 40), Color3.fromRGB(8, 12, 22))

	local accentLine = page:FindFirstChild("ModernAccentLine")
	if not accentLine then
		accentLine = Instance.new("Frame")
		accentLine.Name = "ModernAccentLine"
		accentLine.Size = UDim2.new(0.86, 0, 0, 3)
		accentLine.AnchorPoint = Vector2.new(0.5, 0)
		accentLine.Position = UDim2.new(0.5, 0, 0, 5)
		accentLine.BorderSizePixel = 0
		accentLine.ZIndex = 20
		accentLine.Parent = page
		ensureCorner(accentLine, 3)
	end
	accentLine.BackgroundColor3 = accent
	local lineGradient = accentLine:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	lineGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 28, 46)),
		ColorSequenceKeypoint.new(0.5, accent),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 28, 46))
	})
	lineGradient.Parent = accentLine
end

local function applyCellHoverEffects(cell, btn, stroke, defaultThickness, defaultTransparency)
	local scale = cell:FindFirstChild("CellScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Name = "CellScale"
		scale.Parent = cell
	end
	
	local cellTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	local defThick = defaultThickness or 1.5
	local defTrans = defaultTransparency or 0.4
	
	local targetThick = defThick + 0.7
	local targetTrans = math.max(0, defTrans - 0.25)
	
	btn.MouseEnter:Connect(function()
		TweenService:Create(scale, cellTweenInfo, {Scale = 1.05}):Play()
		if stroke then
			TweenService:Create(stroke, cellTweenInfo, {Transparency = targetTrans, Thickness = targetThick}):Play()
		end
	end)
	
	btn.MouseLeave:Connect(function()
		TweenService:Create(scale, cellTweenInfo, {Scale = 1.0}):Play()
		if stroke then
			TweenService:Create(stroke, cellTweenInfo, {Transparency = defTrans, Thickness = defThick}):Play()
		end
	end)
end

-- =======================================================
-- 6a. YOUR PC CASE - SİYAH KUTULAR (BLACK1-5) + UNEQUIP + DETAYLI TOOLTIP
-- =======================================================
local blackBox = backpackUI:FindFirstChild("BlackBox")
local equipBestBtn = backpackUI:FindFirstChild("EquipBestButton")

local slotLabels = {}

-- -------------------------------------------------------
-- DETAYLI SLOT TOOLTIP (PC Case slot'ları için zengin bilgi kutusu)
-- -------------------------------------------------------
local slotTooltip = nil
if backpackUI then
	slotTooltip = Instance.new("Frame")
	slotTooltip.Name = "SlotTooltip"
	slotTooltip.Size = UDim2.new(0, 280, 0, 178)
	slotTooltip.BackgroundColor3 = MENU_THEME.Surface2
	slotTooltip.BackgroundTransparency = 0.01
	slotTooltip.BorderSizePixel = 0
	slotTooltip.Visible = false
	slotTooltip.ZIndex = 50
	slotTooltip.Parent = backpackUI
	ensureCorner(slotTooltip, 14)

	local tipStroke = Instance.new("UIStroke")
	tipStroke.Name = "TipStroke"
	tipStroke.Thickness = 1.5
	tipStroke.Color = MENU_THEME.Cyan
	tipStroke.Transparency = 0.12
	tipStroke.Parent = slotTooltip
	applyGradient(slotTooltip, Color3.fromRGB(27, 34, 54), Color3.fromRGB(12, 17, 29))

	-- Satır 1: Parça Adı
	local tipName = Instance.new("TextLabel")
	tipName.Name = "TipName"
	tipName.Size = UDim2.new(0.9, 0, 0, 22)
	tipName.Position = UDim2.new(0.05, 0, 0, 10)
	tipName.BackgroundTransparency = 1
	tipName.Font = Enum.Font.GothamBlack
	tipName.TextSize = 14
	tipName.TextScaled = true
	tipName.TextXAlignment = Enum.TextXAlignment.Left
	tipName.TextColor3 = Color3.fromRGB(255, 255, 255)
	tipName.Parent = slotTooltip

	-- Satır 2: Kategori + Rol
	local tipCat = Instance.new("TextLabel")
	tipCat.Name = "TipCat"
	tipCat.Size = UDim2.new(0.9, 0, 0, 14)
	tipCat.Position = UDim2.new(0.05, 0, 0, 36)
	tipCat.BackgroundTransparency = 1
	tipCat.Font = Enum.Font.GothamBold
	tipCat.TextSize = 11
	tipCat.TextScaled = true
	tipCat.TextXAlignment = Enum.TextXAlignment.Left
	tipCat.TextColor3 = Color3.fromRGB(140, 140, 160)
	tipCat.Parent = slotTooltip

	-- Ayırıcı çizgi
	local separator = Instance.new("Frame")
	separator.Name = "Separator"
	separator.Size = UDim2.new(0.9, 0, 0, 1)
	separator.Position = UDim2.new(0.05, 0, 0, 55)
	separator.BackgroundColor3 = MENU_THEME.Stroke
	separator.BackgroundTransparency = 0.35
	separator.BorderSizePixel = 0
	separator.Parent = slotTooltip

	-- Satır 3: Nadirlik
	local tipRarity = Instance.new("TextLabel")
	tipRarity.Name = "TipRarity"
	tipRarity.Size = UDim2.new(0.9, 0, 0, 14)
	tipRarity.Position = UDim2.new(0.05, 0, 0, 62)
	tipRarity.BackgroundTransparency = 1
	tipRarity.Font = Enum.Font.Gotham
	tipRarity.TextSize = 11
	tipRarity.TextScaled = true
	tipRarity.TextXAlignment = Enum.TextXAlignment.Left
	tipRarity.TextColor3 = Color3.fromRGB(180, 180, 180)
	tipRarity.Parent = slotTooltip

	-- Satır 4: Gelir (yeşil)
	local tipIncome = Instance.new("TextLabel")
	tipIncome.Name = "TipIncome"
	tipIncome.Size = UDim2.new(0.9, 0, 0, 14)
	tipIncome.Position = UDim2.new(0.05, 0, 0, 82)
	tipIncome.BackgroundTransparency = 1
	tipIncome.Font = Enum.Font.GothamBold
	tipIncome.TextSize = 12
	tipIncome.TextScaled = true
	tipIncome.TextXAlignment = Enum.TextXAlignment.Left
	tipIncome.TextColor3 = Color3.fromRGB(80, 230, 80)
	tipIncome.Parent = slotTooltip

	-- Satır 5: Hız Bonusu (sarı, sadece RAM/SSD için)
	local tipSpeed = Instance.new("TextLabel")
	tipSpeed.Name = "TipSpeed"
	tipSpeed.Size = UDim2.new(0.9, 0, 0, 14)
	tipSpeed.Position = UDim2.new(0.05, 0, 0, 102)
	tipSpeed.BackgroundTransparency = 1
	tipSpeed.Font = Enum.Font.GothamBold
	tipSpeed.TextSize = 11
	tipSpeed.TextScaled = true
	tipSpeed.TextXAlignment = Enum.TextXAlignment.Left
	tipSpeed.TextColor3 = Color3.fromRGB(255, 220, 50)
	tipSpeed.Parent = slotTooltip

	-- Satır 6: Varyasyon
	local tipVar = Instance.new("TextLabel")
	tipVar.Name = "TipVar"
	tipVar.Size = UDim2.new(0.9, 0, 0, 14)
	tipVar.Position = UDim2.new(0.05, 0, 0, 122)
	tipVar.BackgroundTransparency = 1
	tipVar.Font = Enum.Font.GothamBold
	tipVar.TextSize = 11
	tipVar.TextScaled = true
	tipVar.TextXAlignment = Enum.TextXAlignment.Left
	tipVar.TextColor3 = Color3.fromRGB(200, 200, 200)
	tipVar.Parent = slotTooltip

	-- Alt bilgi: Çıkarma ipucu
	local tipHint = Instance.new("TextLabel")
	tipHint.Name = "TipHint"
	tipHint.Size = UDim2.new(0.9, 0, 0, 12)
	tipHint.Position = UDim2.new(0.05, 0, 0, 148)
	tipHint.BackgroundTransparency = 1
	tipHint.Font = Enum.Font.Gotham
	tipHint.TextSize = 9
	tipHint.TextScaled = true
	tipHint.TextXAlignment = Enum.TextXAlignment.Left
	tipHint.TextColor3 = Color3.fromRGB(255, 80, 80)
	tipHint.Text = "Click to Unequip"
	tipHint.Parent = slotTooltip
end

local function showSlotTooltip(item, slotFrame)
	if not slotTooltip then return end

	local var = item.Variation or {Name = "Normal", Color = Color3.fromRGB(255, 255, 255), RarityMult = 1.0}
	local totalChance = InventoryData.getItemTotalChance and InventoryData.getItemTotalChance(item) or (item.TotalChance or (item.Chance or 0))
	local rarityColor = InventoryData.getRarityColor(totalChance)
	local cat = item.Category or "?"

	-- İsim
	local tipName = slotTooltip:FindFirstChild("TipName")
	if var.Name == "Normal" then
		tipName.Text = item.Name
		tipName.TextColor3 = rarityColor
	else
		tipName.Text = string.upper(var.Name) .. " " .. item.Name
		tipName.TextColor3 = var.Color
	end

	-- Kenar rengi
	local tipStroke = slotTooltip:FindFirstChild("TipStroke")
	if tipStroke then tipStroke.Color = (var.Name == "Normal") and rarityColor or var.Color end

	-- Kategori + Rol
	local role = InventoryData.CATEGORY_ROLE and InventoryData.CATEGORY_ROLE[cat] or ""
	slotTooltip:FindFirstChild("TipCat").Text = cat .. " — " .. role

	-- Nadirlik
	local tipRarity = slotTooltip:FindFirstChild("TipRarity")
	tipRarity.Text = InventoryData.getRarityText(totalChance)
	tipRarity.TextColor3 = rarityColor

	-- Gelir
	local partIncome = InventoryData:getPartIncome(item)
	local weight = InventoryData.CATEGORY_INCOME_WEIGHT[cat] or 0.3
	slotTooltip:FindFirstChild("TipIncome").Text = "Income: $" .. InventoryData.formatShort(partIncome) .. "/tick (" .. tostring(math.floor(weight * 100)) .. "% weight)"

	-- Hız Bonusu (sadece RAM/SSD için göster)
	local tipSpeed = slotTooltip:FindFirstChild("TipSpeed")
	if cat == "RAM" or cat == "SSD" then
		local chance = totalChance
		local speedBonus = 1.0
		if chance > 1 then
			speedBonus = 1 + math.log10(chance) * 0.08
		end
		tipSpeed.Text = "Speed Bonus: " .. string.format("%.2f", speedBonus) .. "x income speed"
		tipSpeed.Visible = true
	else
		tipSpeed.Text = ""
		tipSpeed.Visible = false
	end

	-- Varyasyon
	slotTooltip:FindFirstChild("TipVar").Text = "Variation: " .. var.Name

	-- Tooltip pozisyonu: slot'un üstünde (Offset kullanarak, NaN hatasını önlemek için)
	local slotPos = slotFrame.AbsolutePosition
	local slotSize = slotFrame.AbsoluteSize
	local bgPos = backpackUI.AbsolutePosition
	local bgSize = backpackUI.AbsoluteSize

	local tipX = slotPos.X + slotSize.X / 2 - 140 - bgPos.X
	local tipY = slotPos.Y - bgPos.Y - 188

	-- Ekrandan taşarsa aşağıya al
	if tipY < 0 then tipY = slotPos.Y - bgPos.Y + slotSize.Y + 5 end
	-- Yatay taşma kontrolü
	if tipX < 0 then tipX = 5 end
	if bgSize.X > 0 and tipX + 280 > bgSize.X then tipX = bgSize.X - 285 end

	slotTooltip.Position = UDim2.new(0, tipX, 0, tipY)
	slotTooltip.Visible = true
end

local function hideSlotTooltip()
	if slotTooltip then slotTooltip.Visible = false end
end

-- -------------------------------------------------------
-- SLOT KURULUMU + UNEQUIP + HOVER
-- -------------------------------------------------------
if blackBox then
	for i, slotName in ipairs(InventoryData.SLOT_FRAMES) do
		local slot = blackBox:FindFirstChild(slotName)
		if slot then
			local category = InventoryData.SLOT_ORDER[i]
			local categoryAccent = CATEGORY_ACCENT[category] or MENU_THEME.Cyan
			ensureCorner(slot, 14)
			ensureStroke(slot, "SlotBaseStroke", Color3.fromRGB(65, 72, 88), 1, 0.5)

			local topAccent = slot:FindFirstChild("SlotTopAccent")
			if not topAccent then
				topAccent = Instance.new("Frame")
				topAccent.Name = "SlotTopAccent"
				topAccent.Size = UDim2.new(0.28, 0, 0, 2)
				topAccent.Position = UDim2.fromOffset(9, 6)
				topAccent.BorderSizePixel = 0
				topAccent.ZIndex = 8
				topAccent.Parent = slot
				ensureCorner(topAccent, 3)
			end
			topAccent.BackgroundColor3 = categoryAccent

			local categoryChip = slot:FindFirstChild("CategoryChip")
			if not categoryChip then
				categoryChip = Instance.new("TextLabel")
				categoryChip.Name = "CategoryChip"
				categoryChip.Size = UDim2.new(0, 50, 0, 17)
				categoryChip.Position = UDim2.fromOffset(8, 12)
				categoryChip.BackgroundColor3 = categoryAccent
				categoryChip.BackgroundTransparency = 0.88
				categoryChip.TextColor3 = categoryAccent
				categoryChip.Font = Enum.Font.GothamBold
				categoryChip.TextSize = 9
				categoryChip.ZIndex = 9
				categoryChip.Parent = slot
				ensureCorner(categoryChip, 7)
				ensureStroke(categoryChip, "ChipStroke", categoryAccent, 1, 0.65)
			end
			if category == "Motherboard" then
				categoryChip.Size = UDim2.new(0, 82, 0, 17)
			end
			categoryChip.Text = string.upper(category)

			-- Parça adı yazısı (üst kısım)
			local nameLabel = slot:FindFirstChild("ItemNameLabel")
			if not nameLabel then
				nameLabel = Instance.new("TextLabel")
				nameLabel.Name = "ItemNameLabel"
				nameLabel.Size = UDim2.new(0.88, 0, 0.28, 0)
				nameLabel.Position = UDim2.new(0.06, 0, 0.28, 0)
				nameLabel.BackgroundTransparency = 1
				nameLabel.Text = ""
				nameLabel.TextColor3 = Color3.fromRGB(80, 80, 80)
				nameLabel.Font = Enum.Font.GothamSemibold
				nameLabel.TextSize = 10
				nameLabel.TextScaled = true
				nameLabel.TextWrapped = true
				nameLabel.ZIndex = 3
				nameLabel.Parent = slot
			end

			-- Nadirlik yazısı (alt kısım)
			local rarityLabel = slot:FindFirstChild("RarityLabel")
			if not rarityLabel then
				rarityLabel = Instance.new("TextLabel")
				rarityLabel.Name = "RarityLabel"
				rarityLabel.Size = UDim2.new(0.88, 0, 0.15, 0)
				rarityLabel.Position = UDim2.new(0.06, 0, 0.57, 0)
				rarityLabel.BackgroundTransparency = 1
				rarityLabel.Text = ""
				rarityLabel.TextColor3 = Color3.fromRGB(120, 120, 120)
				rarityLabel.Font = Enum.Font.Gotham
				rarityLabel.TextSize = 9
				rarityLabel.TextScaled = true
				rarityLabel.ZIndex = 3
				rarityLabel.Parent = slot
			end

			-- Gelir yazısı (altta)
			local incomeLabel = slot:FindFirstChild("SlotIncomeLabel")
			if not incomeLabel then
				incomeLabel = Instance.new("TextLabel")
				incomeLabel.Name = "SlotIncomeLabel"
				incomeLabel.Size = UDim2.new(0.9, 0, 0.18, 0)
				incomeLabel.Position = UDim2.new(0.05, 0, 0.64, 0)
				incomeLabel.BackgroundTransparency = 1
				incomeLabel.Text = ""
				incomeLabel.TextColor3 = Color3.fromRGB(80, 230, 80)
				incomeLabel.Font = Enum.Font.GothamBold
				incomeLabel.TextSize = 9
				incomeLabel.TextScaled = true
				incomeLabel.ZIndex = 3
				incomeLabel.Parent = slot
			end

			-- Çıkarma (Unequip) butonu — sağ üst köşede ❌
			local unequipBtn = slot:FindFirstChild("UnequipBtn")
			if not unequipBtn then
				unequipBtn = Instance.new("TextButton")
				unequipBtn.Name = "UnequipBtn"
				unequipBtn.Size = UDim2.new(0, 20, 0, 20)
				unequipBtn.Position = UDim2.new(1, -25, 0, 8)
				unequipBtn.BackgroundColor3 = Color3.fromRGB(79, 28, 41)
				unequipBtn.BackgroundTransparency = 0.05
				unequipBtn.Text = "×"
				unequipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
				unequipBtn.Font = Enum.Font.GothamBlack
				unequipBtn.TextSize = 12
				unequipBtn.Visible = false
				unequipBtn.ZIndex = 15
				unequipBtn.Parent = slot
				ensureCorner(unequipBtn, 8)
				ensureStroke(unequipBtn, "UnequipStroke", MENU_THEME.Red, 1, 0.25)
			end

			slotLabels[slotName] = {name = nameLabel, rarity = rarityLabel, income = incomeLabel, slot = slot, unequipBtn = unequipBtn}

			-- Unequip butonu tıklama
			local catIndex = i
			unequipBtn.MouseButton1Click:Connect(function()
				local cat = InventoryData.SLOT_ORDER[catIndex]
				local equipRemote = ReplicatedStorage:FindFirstChild("EquipEvent")
				if equipRemote then
					equipRemote:FireServer("Unequip", cat)
				else
					InventoryData.equipped[cat] = nil
					InventoryData:_fireChanged()
				end
				hideSlotTooltip()
			end)

			-- Hover tooltip göster
			local slotScale = slot:FindFirstChild("SlotScale")
			if not slotScale then
				slotScale = Instance.new("UIScale")
				slotScale.Name = "SlotScale"
				slotScale.Parent = slot
			end
			
			local slotHoverTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
			
			slot.MouseEnter:Connect(function()
				local cat = InventoryData.SLOT_ORDER[catIndex]
				local item = InventoryData.equipped[cat]
				if item then
					showSlotTooltip(item, slot)
					TweenService:Create(slotScale, slotHoverTweenInfo, {Scale = 1.04}):Play()
					local equipStroke = slot:FindFirstChild("EquipStroke")
					if equipStroke then
						TweenService:Create(equipStroke, slotHoverTweenInfo, {Transparency = 0.05, Thickness = 2.8}):Play()
					end
				end
			end)
			slot.MouseLeave:Connect(function()
				hideSlotTooltip()
				TweenService:Create(slotScale, slotHoverTweenInfo, {Scale = 1.0}):Play()
				local equipStroke = slot:FindFirstChild("EquipStroke")
				if equipStroke then
					TweenService:Create(equipStroke, slotHoverTweenInfo, {Transparency = 0.2, Thickness = 2.0}):Play()
				end
			end)
		end
	end
end

-- =======================================================
-- 6b. MAİN BACKPACK - ENVANTER LİSTESİ (GRID + STACKING)
-- =======================================================
local backpackScroll = mainBackpackBG and (mainBackpackBG:FindFirstChild("ScrollingFrame") or mainBackpackBG:FindFirstChildWhichIsA("ScrollingFrame"))

-- =======================================================
-- 6c. HOVER TOOLTIP (Backpack itemlerinin üstüne gelince detay kutusu)
-- =======================================================
local tooltip = nil
if mainBackpackBG then
	tooltip = Instance.new("Frame")
	tooltip.Name = "ItemTooltip"
	tooltip.Size = UDim2.new(0, 250, 0, 132)
	tooltip.BackgroundColor3 = MENU_THEME.Surface2
	tooltip.BackgroundTransparency = 0.01
	tooltip.BorderSizePixel = 0
	tooltip.Visible = false
	tooltip.ZIndex = 50
	tooltip.Parent = mainBackpackBG
	ensureCorner(tooltip, 14)
	
	local tipStroke = Instance.new("UIStroke")
	tipStroke.Name = "TipStroke"
	tipStroke.Thickness = 1.5
	tipStroke.Color = MENU_THEME.Purple
	tipStroke.Transparency = 0.1
	tipStroke.Parent = tooltip
	applyGradient(tooltip, Color3.fromRGB(29, 34, 57), Color3.fromRGB(13, 17, 30))
	
	-- Tooltip içi: İsim
	local tipName = Instance.new("TextLabel")
	tipName.Name = "TipName"
	tipName.Size = UDim2.new(0.9, 0, 0, 22)
	tipName.Position = UDim2.new(0.05, 0, 0, 8)
	tipName.BackgroundTransparency = 1
	tipName.Font = Enum.Font.GothamBlack
	tipName.TextSize = 15
	tipName.TextScaled = true
	tipName.TextXAlignment = Enum.TextXAlignment.Left
	tipName.TextColor3 = Color3.fromRGB(255, 255, 255)
	tipName.Parent = tooltip
	
	-- Tooltip içi: Kategori
	local tipCat = Instance.new("TextLabel")
	tipCat.Name = "TipCat"
	tipCat.Size = UDim2.new(0.9, 0, 0, 16)
	tipCat.Position = UDim2.new(0.05, 0, 0, 32)
	tipCat.BackgroundTransparency = 1
	tipCat.Font = Enum.Font.GothamBold
	tipCat.TextSize = 11
	tipCat.TextScaled = true
	tipCat.TextXAlignment = Enum.TextXAlignment.Left
	tipCat.TextColor3 = Color3.fromRGB(140, 140, 160)
	tipCat.Parent = tooltip
	
	-- Tooltip içi: Nadirlik
	local tipRarity = Instance.new("TextLabel")
	tipRarity.Name = "TipRarity"
	tipRarity.Size = UDim2.new(0.9, 0, 0, 16)
	tipRarity.Position = UDim2.new(0.05, 0, 0, 52)
	tipRarity.BackgroundTransparency = 1
	tipRarity.Font = Enum.Font.Gotham
	tipRarity.TextSize = 12
	tipRarity.TextScaled = true
	tipRarity.TextXAlignment = Enum.TextXAlignment.Left
	tipRarity.TextColor3 = Color3.fromRGB(180, 180, 180)
	tipRarity.Parent = tooltip
	
	-- Tooltip içi: Gelir
	local tipIncome = Instance.new("TextLabel")
	tipIncome.Name = "TipIncome"
	tipIncome.Size = UDim2.new(0.9, 0, 0, 16)
	tipIncome.Position = UDim2.new(0.05, 0, 0, 72)
	tipIncome.BackgroundTransparency = 1
	tipIncome.Font = Enum.Font.GothamBold
	tipIncome.TextSize = 13
	tipIncome.TextScaled = true
	tipIncome.TextXAlignment = Enum.TextXAlignment.Left
	tipIncome.TextColor3 = Color3.fromRGB(80, 230, 80)
	tipIncome.Parent = tooltip
	
	-- Tooltip içi: Adet
	local tipCount = Instance.new("TextLabel")
	tipCount.Name = "TipCount"
	tipCount.Size = UDim2.new(0.9, 0, 0, 16)
	tipCount.Position = UDim2.new(0.05, 0, 0, 92)
	tipCount.BackgroundTransparency = 1
	tipCount.Font = Enum.Font.GothamBold
	tipCount.TextSize = 12
	tipCount.TextScaled = true
	tipCount.TextXAlignment = Enum.TextXAlignment.Left
	tipCount.TextColor3 = Color3.fromRGB(200, 200, 200)
	tipCount.Parent = tooltip
end

local function showTooltip(item, cellFrame, displayCount)
	if not tooltip then return end
	
	local tipName = tooltip:FindFirstChild("TipName")
	
	local var = item.Variation or {Name = "Normal", Color = Color3.fromRGB(255, 255, 255), RarityMult = 1.0}
	local totalChance = InventoryData.getItemTotalChance and InventoryData.getItemTotalChance(item) or (item.TotalChance or (item.Chance or 0))
	local rarityColor = InventoryData.getRarityColor(totalChance)
	
	-- Tooltip isim: Varyasyonlu tam isim
	if var.Name == "Normal" then
		tipName.Text = item.Name
		tipName.TextColor3 = rarityColor
	else
		tipName.Text = string.upper(var.Name) .. " " .. item.Name
		tipName.TextColor3 = var.Color
	end
	
	-- Tooltip kenar rengini ayarla
	local tipStroke = tooltip:FindFirstChild("TipStroke")
	if tipStroke then tipStroke.Color = (var.Name == "Normal") and rarityColor or var.Color end
	
	tooltip:FindFirstChild("TipCat").Text = "Category: " .. (item.Category or "?") .. " — " .. (InventoryData.CATEGORY_ROLE and InventoryData.CATEGORY_ROLE[item.Category] or "")
	tooltip:FindFirstChild("TipRarity").Text = "Chance: " .. InventoryData.getRarityText(totalChance)
	local partIncome = InventoryData:getPartIncome(item)
	tooltip:FindFirstChild("TipIncome").Text = "Income: $" .. InventoryData.formatShort(partIncome) .. "/tick | " .. var.Name
	tooltip:FindFirstChild("TipCount").Text = "Amount: x" .. tostring(displayCount or item.Count or 1)
	
	-- Tooltip pozisyonu: hücrenin sağ üstünde (Offset kullanarak, NaN hatasını önlemek için)
	local cellPos = cellFrame.AbsolutePosition
	local cellSize = cellFrame.AbsoluteSize
	local bgPos = mainBackpackBG.AbsolutePosition
	local bgSize = mainBackpackBG.AbsoluteSize
	
	local tipX = cellPos.X + cellSize.X - bgPos.X
	local tipY = cellPos.Y - bgPos.Y - 125
	
	if bgSize.X > 0 and tipX + 250 > bgSize.X then tipX = cellPos.X - bgPos.X - 255 end
	if tipY < 0 then tipY = cellPos.Y - bgPos.Y + cellSize.Y + 8 end
	
	tooltip.Position = UDim2.new(0, tipX, 0, tipY)
	tooltip.Visible = true
end

local function hideTooltip()
	if tooltip then tooltip.Visible = false end
end

-- =======================================================
-- 6d. UI GÜNCELLEME FONKSİYONLARI
-- =======================================================

-- Equip slotlarını güncelle (parça adı, nadirlik, gelir, unequip butonu)
local function updateSlots()
	for i, slotName in ipairs(InventoryData.SLOT_FRAMES) do
		local labels = slotLabels[slotName]
		if labels then
			local cat = InventoryData.SLOT_ORDER[i]
			local item = InventoryData.equipped[cat]
			
			-- Ensure UICorner exists on the slot
			local corner = labels.slot:FindFirstChildOfClass("UICorner")
			if not corner then
				corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0.08, 0)
				corner.Parent = labels.slot
			end
			
			if item then
				local var = item.Variation or {Name = "Normal", Color = Color3.fromRGB(255, 255, 255), RarityMult = 1.0}
				local totalChance = InventoryData.getItemTotalChance and InventoryData.getItemTotalChance(item) or (item.TotalChance or (item.Chance or 0))
				local rarityColor = InventoryData.getRarityColor(totalChance)
				
				-- Destroy empty state stroke if it exists
				local emptyStroke = labels.slot:FindFirstChild("EmptyStroke")
				if emptyStroke then emptyStroke:Destroy() end
				
				-- Style the slot card base
				local categoryAccent = CATEGORY_ACCENT[cat] or MENU_THEME.Cyan
				labels.slot.BackgroundColor3 = Color3.fromRGB(43, 47, 56)
				labels.slot.BackgroundTransparency = 0.02
				applyGradient(labels.slot, Color3.fromRGB(50, 55, 65), Color3.fromRGB(34, 38, 47))
				local baseStroke = labels.slot:FindFirstChild("SlotBaseStroke")
				if baseStroke then
					baseStroke.Color = Color3.fromRGB(91, 99, 116)
					baseStroke.Transparency = 0.38
				end
				
				-- Style the name label
				labels.name.Font = Enum.Font.GothamSemibold
				labels.name.Size = UDim2.new(0.86, 0, 0.26, 0)
				labels.name.Position = UDim2.new(0.07, 0, 0.29, 0)
				addTextOutline(labels.name, 0.8)
				if var.Name == "Normal" then
					labels.name.Text = item.Name
					labels.name.TextColor3 = Color3.fromRGB(235, 238, 245)
				else
					labels.name.Text = string.upper(var.Name) .. " " .. item.Name
					labels.name.TextColor3 = var.Color:Lerp(Color3.fromRGB(240, 240, 240), 0.18)
				end
				
				-- Style the rarity label
				labels.rarity.Font = Enum.Font.GothamBold
				labels.rarity.Size = UDim2.new(0.9, 0, 0.16, 0)
				labels.rarity.Position = UDim2.new(0.06, 0, 0.57, 0)
				labels.rarity.Text = InventoryData.getRarityText(totalChance)
				labels.rarity.TextColor3 = Color3.fromRGB(139, 145, 158)
				addTextOutline(labels.rarity, 0.7)
				
				-- Create a beautiful pill badge for Income/Speed
				local badge = labels.slot:FindFirstChild("IncomeBadge")
				if not badge then
					badge = Instance.new("Frame")
					badge.Name = "IncomeBadge"
					badge.Size = UDim2.new(0.82, 0, 0.18, 0)
					badge.Position = UDim2.new(0.09, 0, 0.76, 0)
					badge.ZIndex = 4
					badge.Parent = labels.slot
					Instance.new("UICorner", badge).CornerRadius = UDim.new(0.3, 0)
					
					-- Parent labels.income to this badge
					labels.income.Parent = badge
					labels.income.Size = UDim2.new(1, 0, 0.9, 0)
					labels.income.Position = UDim2.new(0, 0, 0.05, 0)
					labels.income.ZIndex = 5
				end
				badge.Visible = true
				addTextOutline(labels.income, 1.0)
				
				-- Style the badge based on type
				local partIncome = InventoryData:getPartIncome(item)
				if cat == "RAM" or cat == "SSD" then
					local chance = totalChance
					local speedBonus = 1.0
					if chance > 1 then
						speedBonus = 1 + math.log10(chance) * 0.08
					end
					labels.income.Text = string.format("%.1f", speedBonus) .. "x speed"
					labels.income.TextColor3 = Color3.fromRGB(232, 195, 86)
					badge.BackgroundColor3 = Color3.fromRGB(43, 38, 25)
					badge.BackgroundTransparency = 0.25
					applyGradient(badge, Color3.fromRGB(48, 42, 27), Color3.fromRGB(28, 25, 18))
				else
					labels.income.Text = "$" .. InventoryData.formatShort(partIncome) .. "/tick"
					labels.income.TextColor3 = Color3.fromRGB(105, 218, 151)
					badge.BackgroundColor3 = Color3.fromRGB(23, 42, 32)
					badge.BackgroundTransparency = 0.25
					applyGradient(badge, Color3.fromRGB(27, 48, 36), Color3.fromRGB(17, 29, 24))
				end
				
				-- 2D ICON
				local oldVpf = labels.slot:FindFirstChild("SlotViewport")
				local iconKey = tostring(item.Name) .. "|" .. tostring(item.Category)
				if not oldVpf or oldVpf:GetAttribute("IconKey") ~= iconKey then
					if oldVpf then oldVpf:Destroy() end
					local vpf = createViewportIcon(item.Name, item.Category)
					vpf.Name = "SlotViewport"
					vpf:SetAttribute("IconKey", iconKey)
					vpf.ZIndex = 1
					vpf.Parent = labels.slot
				end
				
				-- Rarity border stroke
				local stroke = labels.slot:FindFirstChild("EquipStroke")
				if not stroke then
					stroke = Instance.new("UIStroke")
					stroke.Name = "EquipStroke"
					stroke.Thickness = 2
					stroke.Parent = labels.slot
				end
				stroke.Color = rarityColor
				stroke.Transparency = 0.48
				stroke.Thickness = 1.2
				
				-- Unequip butonu göster
				if labels.unequipBtn then
					labels.unequipBtn.Visible = true
				end
			else
				-- Empty State styling
				labels.name.Text = "Empty"
				labels.name.TextColor3 = Color3.fromRGB(191, 197, 209)
				labels.name.Font = Enum.Font.GothamSemibold
				labels.name.Size = UDim2.new(0.9, 0, 0.24, 0)
				labels.name.Position = UDim2.new(0.05, 0, 0.39, 0)
				addTextOutline(labels.name, 1.0)
				
				labels.rarity.Text = "No component equipped"
				labels.rarity.TextColor3 = Color3.fromRGB(128, 136, 153)
				labels.rarity.Font = Enum.Font.GothamMedium
				labels.rarity.Size = UDim2.new(0.9, 0, 0.14, 0)
				labels.rarity.Position = UDim2.new(0.05, 0, 0.59, 0)
				addTextOutline(labels.rarity, 1.0)
				
				local badge = labels.slot:FindFirstChild("IncomeBadge")
				if badge then badge.Visible = false end
				
				local oldVpf = labels.slot:FindFirstChild("SlotViewport")
				if oldVpf then oldVpf:Destroy() end
				
				local stroke = labels.slot:FindFirstChild("EquipStroke")
				if stroke then stroke:Destroy() end
				
				-- Thin grey stroke for empty state
				local emptyStroke = labels.slot:FindFirstChild("EmptyStroke")
				if not emptyStroke then
					emptyStroke = Instance.new("UIStroke")
					emptyStroke.Name = "EmptyStroke"
					emptyStroke.Thickness = 1
					emptyStroke.Color = Color3.fromRGB(91, 99, 116)
					emptyStroke.Transparency = 0.38
					emptyStroke.Parent = labels.slot
				end
				
				labels.slot.BackgroundColor3 = Color3.fromRGB(40, 44, 52)
				labels.slot.BackgroundTransparency = 0.02
				applyGradient(labels.slot, Color3.fromRGB(47, 51, 61), Color3.fromRGB(33, 37, 45))
				
				-- Unequip butonu gizle
				if labels.unequipBtn then
					labels.unequipBtn.Visible = false
				end
			end
		end
	end
end

-- Income yazısını güncelle (yeni ağırlıklı sistem + tick interval)
local function updateIncome()
	local okBase, base = pcall(function() return InventoryData:getBaseIncome() end)
	local okInt, intv = pcall(function() return InventoryData:getIncomeInterval() end)
	
	if not okBase then
		warn("Error in InventoryData:getBaseIncome(): " .. tostring(base))
		base = 0
	end
	if not okInt then
		warn("Error in InventoryData:getIncomeInterval(): " .. tostring(intv))
		intv = 5
	end
	
	local formattedBase = base > 0 and InventoryData.formatShort(base) or "0"
	local formattedInterval = (intv % 1 == 0) and tostring(math.floor(intv)) or string.format("%.1f", intv)
	
	local greenLabel
	local whiteLabel = backpackUI:FindFirstChild("IncomeText")
	
	-- Gather all children named "TextLabel"
	local textLabels = {}
	for _, child in ipairs(backpackUI:GetChildren()) do
		if child:IsA("TextLabel") and child.Name == "TextLabel" then
			table.insert(textLabels, child)
		end
	end
	
	-- Sort TextLabels by horizontal position to identify the green label (left-most)
	if #textLabels >= 1 then
		table.sort(textLabels, function(a, b)
			if a.Position.X.Scale == b.Position.X.Scale then
				return a.Position.X.Offset < b.Position.X.Offset
			end
			return a.Position.X.Scale < b.Position.X.Scale
		end)
		greenLabel = textLabels[1]
		
		-- Clear any duplicate TextLabels to prevent overlapping
		for i = 2, #textLabels do
			textLabels[i].Text = ""
			textLabels[i].Visible = false
		end
	end
	
	if whiteLabel then
		whiteLabel.Text = ""
		whiteLabel.Visible = false
	end
	
	if greenLabel then
		local incomeBar = backpackUI:FindFirstChild("ModernIncomeBar")
		if incomeBar then incomeBar:Destroy() end

		local constraintG = greenLabel:FindFirstChildOfClass("UITextSizeConstraint")
		if constraintG then constraintG:Destroy() end
		greenLabel.TextWrapped = false
		greenLabel.TextScaled = false
		greenLabel.RichText = true
		greenLabel.TextSize = 34
		greenLabel.Font = Enum.Font.GothamBlack
		greenLabel.TextXAlignment = Enum.TextXAlignment.Center
		greenLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		greenLabel.Size = UDim2.new(0.8, 0, 0, 40)
		greenLabel.Position = UDim2.new(0.5, 0, 0.92, 0) -- Centered at the bottom
		greenLabel.Text = '<font color="#44D944">Income:</font> <font color="#FFFFFF">$' .. formattedBase .. " / " .. formattedInterval .. "</font>"
		greenLabel.Visible = true
		addTextOutline(greenLabel, 1.2)
	end
	
	-- Remove the stats dashboard if it exists (as requested by user)
	local dashboard = backpackUI:FindFirstChild("StatsDashboard")
	if dashboard then dashboard:Destroy() end
end

-- Backpack envanter listesini güncelle (Grid kutular + stack sayısı)
local function updateBackpackDisplay()
	if not backpackScroll then return end
	
	-- Destroy any studio UIGridLayout if present to let UIListLayout manage headers
	local studioGrid = backpackScroll:FindFirstChildOfClass("UIGridLayout")
	if studioGrid then studioGrid:Destroy() end
	
	-- Clean previous child frames (except layouts/paddings/corners)
	for _, child in ipairs(backpackScroll:GetChildren()) do
		if not child:IsA("UIGridLayout") and not child:IsA("UIListLayout") 
			and not child:IsA("UIPadding") and not child:IsA("UICorner")
			and not child:IsA("UIAspectRatioConstraint") then
			child:Destroy()
		end
	end
	
	-- Setup main vertical list layout for sectioning
	local mainListLayout = backpackScroll:FindFirstChildOfClass("UIListLayout")
	if not mainListLayout then
		mainListLayout = Instance.new("UIListLayout")
		mainListLayout.FillDirection = Enum.FillDirection.Vertical
		mainListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		mainListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		mainListLayout.Padding = UDim.new(0, 16)
		mainListLayout.Parent = backpackScroll
	end
	
	-- Setup scroll padding
	local padding = backpackScroll:FindFirstChildOfClass("UIPadding")
	if not padding then
		padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 12)
		padding.PaddingRight = UDim.new(0, 12)
		padding.PaddingTop = UDim.new(0, 12)
		padding.PaddingBottom = UDim.new(0, 12)
		padding.Parent = backpackScroll
	end
	
	-- Define updateCanvasSize before the section rendering loop
	local function updateCanvasSize()
		local totalHeight = 0
		local paddingY = padding.PaddingTop.Offset + padding.PaddingBottom.Offset
		
		local spacing = mainListLayout and mainListLayout.Padding.Offset or 16
		
		local count = 0
		local childrenHeight = 0
		for _, child in ipairs(backpackScroll:GetChildren()) do
			if child:IsA("Frame") and (
				child.Name:sub(1, 7) == "Header_"
				or child.Name:sub(1, 5) == "Grid_"
				or child.Name == "EmptyBackpackState"
			) then
				childrenHeight = childrenHeight + child.Size.Y.Offset
				count = count + 1
			end
		end
		
		if count > 0 then
			totalHeight = paddingY + childrenHeight + (count - 1) * spacing
		else
			totalHeight = paddingY
		end
		
		backpackScroll.CanvasSize = UDim2.new(0, 0, 0, totalHeight + 10)
	end
	
	-- Collect all parts in backpack
	local displayInventory = {}
	for _, item in ipairs(InventoryData.inventory) do
		local displayCount = item.Count or 1
		local isEq = false
		for _, eq in pairs(InventoryData.equipped) do
			if eq == item then
				isEq = true
				break
			end
		end
		
		local itemIncome = InventoryData:getPartIncome(item)
		table.insert(displayInventory, {
			ref = item,
			count = displayCount,
			chance = InventoryData.getItemTotalChance and InventoryData.getItemTotalChance(item) or (item.TotalChance or item.Chance),
			income = itemIncome,
			equipped = isEq
		})
	end

	if #displayInventory == 0 then
		local emptyState = Instance.new("Frame")
		emptyState.Name = "EmptyBackpackState"
		emptyState.Size = UDim2.new(0.9, 0, 0, 170)
		emptyState.BackgroundColor3 = MENU_THEME.Card
		emptyState.BackgroundTransparency = 0.08
		emptyState.LayoutOrder = 1
		emptyState.Parent = backpackScroll
		ensureCorner(emptyState, 16)
		ensureStroke(emptyState, "EmptyStateStroke", MENU_THEME.Purple, 1.2, 0.55)
		applyGradient(emptyState, Color3.fromRGB(25, 28, 48), Color3.fromRGB(12, 16, 28))

		local icon = Instance.new("TextLabel")
		icon.Size = UDim2.fromOffset(56, 56)
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.new(0.5, 0, 0, 22)
		icon.BackgroundColor3 = Color3.fromRGB(42, 32, 69)
		icon.BackgroundTransparency = 0.1
		icon.Text = "◇"
		icon.TextColor3 = MENU_THEME.Purple
		icon.Font = Enum.Font.GothamBlack
		icon.TextSize = 32
		icon.Parent = emptyState
		ensureCorner(icon, 16)

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -30, 0, 28)
		title.Position = UDim2.fromOffset(15, 88)
		title.BackgroundTransparency = 1
		title.Text = "YOUR BACKPACK IS EMPTY"
		title.TextColor3 = MENU_THEME.Text
		title.Font = Enum.Font.GothamBlack
		title.TextSize = 15
		title.Parent = emptyState

		local hint = Instance.new("TextLabel")
		hint.Size = UDim2.new(1, -30, 0, 34)
		hint.Position = UDim2.fromOffset(15, 119)
		hint.BackgroundTransparency = 1
		hint.Text = "Roll for PC parts to build your first setup."
		hint.TextColor3 = MENU_THEME.Muted
		hint.Font = Enum.Font.GothamMedium
		hint.TextSize = 11
		hint.TextWrapped = true
		hint.Parent = emptyState

		updateCanvasSize()
		return
	end
	
	-- Group inventory items into sections based on active sorting mode
	local sections = {}
	if currentSortMode == "Category" then
		sections = {
			{Title = "CPU PROCESSORS", Color = Color3.fromRGB(80, 180, 255), Category = "CPU", Items = {}},
			{Title = "GPU GRAPHICS CHIPS", Color = Color3.fromRGB(255, 80, 100), Category = "GPU", Items = {}},
			{Title = "RAM SYSTEM MEMORIES", Color = Color3.fromRGB(255, 200, 50), Category = "RAM", Items = {}},
			{Title = "SSD STORAGE DRIVES", Color = Color3.fromRGB(200, 80, 255), Category = "SSD", Items = {}},
			{Title = "MOTHERBOARD BASES", Color = Color3.fromRGB(80, 255, 120), Category = "Motherboard", Items = {}}
		}
		for _, data in ipairs(displayInventory) do
			for _, sec in ipairs(sections) do
				if data.ref.Category == sec.Category then
					table.insert(sec.Items, data)
					break
				end
			end
		end
	elseif currentSortMode == "Rarity" then
		sections = {
			{Title = "LEGENDARY HARDWARE", Color = Color3.fromRGB(255, 80, 80), MinRarity = 100000, Items = {}},
			{Title = "EPIC COMPONENTS", Color = Color3.fromRGB(200, 80, 255), MinRarity = 1000, MaxRarity = 99999.9, Items = {}},
			{Title = "RARE PARTS", Color = Color3.fromRGB(80, 180, 255), MinRarity = 50, MaxRarity = 999.9, Items = {}},
			{Title = "COMMON GEAR", Color = Color3.fromRGB(160, 160, 170), MaxRarity = 49.9, Items = {}}
		}
		for _, data in ipairs(displayInventory) do
			local chance = data.chance or 0
			for _, sec in ipairs(sections) do
				local minOk = not sec.MinRarity or (chance >= sec.MinRarity)
				local maxOk = not sec.MaxRarity or (chance <= sec.MaxRarity)
				if minOk and maxOk then
					table.insert(sec.Items, data)
					break
				end
			end
		end
	elseif currentSortMode == "Income" then
		sections = {
			{Title = "ULTRA INCOME COMPONENTS", Color = Color3.fromRGB(80, 255, 120), MinIncome = 10000, Items = {}},
			{Title = "HIGH INCOME COMPONENTS", Color = Color3.fromRGB(80, 220, 80), MinIncome = 100, MaxIncome = 9999, Items = {}},
			{Title = "LOW INCOME COMPONENTS", Color = Color3.fromRGB(150, 200, 150), MinIncome = 1, MaxIncome = 99, Items = {}},
			{Title = "SYSTEM SPEED BOOSTERS", Color = Color3.fromRGB(255, 200, 50), IsSpeed = true, Items = {}}
		}
		for _, data in ipairs(displayInventory) do
			local cat = data.ref.Category
			local income = data.income or 0
			if cat == "RAM" or cat == "SSD" then
				table.insert(sections[4].Items, data)
			else
				for _, sec in ipairs(sections) do
					if not sec.IsSpeed then
						local minOk = not sec.MinIncome or (income >= sec.MinIncome)
						local maxOk = not sec.MaxIncome or (income <= sec.MaxIncome)
						if minOk and maxOk then
							table.insert(sec.Items, data)
							break
						end
					end
				end
			end
		end
	end
	
	-- Sort items inside sections
	for _, sec in ipairs(sections) do
		if currentSortMode == "Rarity" or currentSortMode == "Category" then
			table.sort(sec.Items, function(a, b) return (a.chance or 0) > (b.chance or 0) end)
		else
			table.sort(sec.Items, function(a, b)
				if a.income == b.income then
					return (a.chance or 0) > (b.chance or 0)
				end
				return (a.income or 0) > (b.income or 0)
			end)
		end
	end
	
	-- Render each section sequentially
	local sectionIdx = 0
	for _, sec in ipairs(sections) do
		if #sec.Items > 0 then
			sectionIdx = sectionIdx + 1
			
			-- 1. Section Header Frame
			local headerFrame = Instance.new("Frame")
			headerFrame.Name = "Header_" .. sec.Title
			headerFrame.Size = UDim2.new(0.96, 0, 0, 28)
			headerFrame.BackgroundTransparency = 1
			headerFrame.LayoutOrder = sectionIdx * 2 - 1
			headerFrame.Parent = backpackScroll
			
			local titleText = Instance.new("TextLabel")
			titleText.Size = UDim2.new(0, 230, 1, 0)
			titleText.Position = UDim2.fromOffset(2, 0)
			titleText.BackgroundTransparency = 1
			titleText.Text = sec.Title
			titleText.TextColor3 = sec.Color:Lerp(Color3.fromRGB(230, 230, 235), 0.25)
			titleText.Font = Enum.Font.GothamBlack
			titleText.TextSize = 12
			titleText.TextXAlignment = Enum.TextXAlignment.Left
			titleText.Parent = headerFrame
			addTextOutline(titleText, 1.2)
			
			local line = Instance.new("Frame")
			line.Size = UDim2.new(1, -285, 0, 1)
			line.Position = UDim2.new(0, 238, 0.5, 0)
			line.BackgroundColor3 = sec.Color
			line.BackgroundTransparency = 0.72
			line.BorderSizePixel = 0
			line.Parent = headerFrame

			local countText = Instance.new("TextLabel")
			countText.Size = UDim2.fromOffset(38, 20)
			countText.AnchorPoint = Vector2.new(1, 0.5)
			countText.Position = UDim2.new(1, -2, 0.5, 0)
			countText.BackgroundTransparency = 1
			countText.Text = tostring(#sec.Items)
			countText.TextColor3 = Color3.fromRGB(128, 133, 146)
			countText.Font = Enum.Font.GothamBold
			countText.TextSize = 10
			countText.Parent = headerFrame
			
			-- 2. Section Grid Container
			-- 2. Section Grid Container
			local gridFrame = Instance.new("Frame")
			gridFrame.Name = "Grid_" .. sec.Title
			gridFrame.Size = UDim2.new(0.96, 0, 0, 110)
			gridFrame.BackgroundTransparency = 1
			gridFrame.LayoutOrder = sectionIdx * 2
			gridFrame.Parent = backpackScroll
			
			local gridLayout = Instance.new("UIGridLayout")
			gridLayout.CellSize = UDim2.new(0, 110, 0, 110)
			gridLayout.CellPadding = UDim2.new(0, 8, 0, 8)
			gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
			gridLayout.Parent = gridFrame
			
			local function updateGridHeight()
				local itemCount = #sec.Items
				if itemCount == 0 then
					gridFrame.Size = UDim2.new(0.96, 0, 0, 0)
					updateCanvasSize()
					return
				end
				local cols = 7
				local scrollWidth = backpackScroll.AbsoluteSize.X
				if scrollWidth > 0 then
					local page = backpackScroll.Parent
					local uiScale = page and page:FindFirstChildOfClass("UIScale")
					local currentScale = uiScale and uiScale.Scale or 1
					if currentScale <= 0 then currentScale = 1 end
					
					local unscaledWidth = scrollWidth / currentScale
					local paddingX = padding.PaddingLeft.Offset + padding.PaddingRight.Offset
					
					-- gridFrame width is 0.96 scale of the padded scroll width
					local gridFrameWidth = 0.96 * (unscaledWidth - paddingX)
					cols = math.floor((gridFrameWidth + 8) / 118)
					cols = math.max(1, cols)
				end
				local rows = math.ceil(itemCount / cols)
				local gridHeight = rows * 110 + (rows - 1) * 8
				gridFrame.Size = UDim2.new(0.96, 0, 0, gridHeight)
				updateCanvasSize()
			end
			
			updateGridHeight()
			
			local sizeConn = backpackScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateGridHeight)
			gridFrame.Destroying:Connect(function()
				sizeConn:Disconnect()
			end)
			
			-- Populate cell frames inside this grid container
			for cellIdx, data in ipairs(sec.Items) do
				local item = data.ref
				local displayCount = data.count
				local totalChance = data.chance
				local partIncome = data.income
				
				local cell = Instance.new("Frame")
				cell.Name = "Cell_" .. cellIdx
				cell.BackgroundColor3 = Color3.fromRGB(40, 44, 53)
				cell.BackgroundTransparency = 0.02
				cell.LayoutOrder = cellIdx
				cell.Parent = gridFrame
				ensureCorner(cell, 10)
				applyGradient(cell, Color3.fromRGB(48, 53, 64), Color3.fromRGB(32, 36, 45))
				
				-- Click Equip Button
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.new(1, 0, 1, 0)
				btn.BackgroundTransparency = 1
				btn.Text = ""
				btn.ZIndex = 10
				btn.Parent = cell
				
				btn.MouseButton1Click:Connect(function()
					local equipRemote = ReplicatedStorage:FindFirstChild("EquipEvent")
					if equipRemote then
						equipRemote:FireServer("Equip", item.Category, item.Name, item.Variation and item.Variation.Name or "Normal")
					else
						InventoryData.equipped[item.Category] = item
						InventoryData:_fireChanged()
					end
				end)
				
				-- Watermark Background Icon
				local vpf = createViewportIcon(item.Name, item.Category)
				vpf.ZIndex = 1
				vpf.Parent = cell
				
				-- Rarity frame outline stroke
				local stroke = Instance.new("UIStroke")
				stroke.Thickness = 1
				stroke.Color = Color3.fromRGB(91, 99, 116)
				stroke.Transparency = 0.32
				stroke.Parent = cell

				local rarityAccent = Instance.new("Frame")
				rarityAccent.Size = UDim2.new(0.22, 0, 0, 2)
				rarityAccent.Position = UDim2.fromOffset(7, 5)
				rarityAccent.BackgroundColor3 = InventoryData.getRarityColor(totalChance)
				rarityAccent.BorderSizePixel = 0
				rarityAccent.ZIndex = 4
				rarityAccent.Parent = cell
				ensureCorner(rarityAccent, 3)
				
				-- Category Tag Badge (Top-Left)
				local catBadge = Instance.new("Frame")
				catBadge.Size = UDim2.new(0.36, 0, 0.16, 0)
				catBadge.Position = UDim2.new(0.06, 0, 0.08, 0)
				local categoryAccent = CATEGORY_ACCENT[item.Category] or MENU_THEME.Cyan
				catBadge.BackgroundColor3 = categoryAccent
				catBadge.BackgroundTransparency = 0.9
				catBadge.ZIndex = 2
				catBadge.Parent = cell
				Instance.new("UICorner", catBadge).CornerRadius = UDim.new(0.25, 0)
				
				local catLabel = Instance.new("TextLabel")
				catLabel.Size = UDim2.new(0.9, 0, 0.9, 0)
				catLabel.Position = UDim2.new(0.05, 0, 0.05, 0)
				catLabel.BackgroundTransparency = 1
				catLabel.Text = item.Category or "?"
				catLabel.TextColor3 = categoryAccent
				catLabel.Font = Enum.Font.GothamBold
				catLabel.TextSize = 10
				catLabel.TextScaled = true
				catLabel.ZIndex = 3
				catLabel.Parent = catBadge
				addTextOutline(catLabel, 1.0)
				ensureStroke(catBadge, "CategoryStroke", categoryAccent, 1, 0.72)
				
				-- Stack Count Badge (Top-Right)
				if displayCount > 1 then
					local countBadge = Instance.new("Frame")
					countBadge.Size = UDim2.new(0.24, 0, 0.16, 0)
					countBadge.Position = UDim2.new(0.70, 0, 0.08, 0)
					countBadge.BackgroundColor3 = Color3.fromRGB(50, 40, 25)
					countBadge.BackgroundTransparency = 0.4
					countBadge.ZIndex = 2
					countBadge.Parent = cell
					Instance.new("UICorner", countBadge).CornerRadius = UDim.new(0.25, 0)
					
					local countLabel = Instance.new("TextLabel")
					countLabel.Size = UDim2.new(0.9, 0, 0.9, 0)
					countLabel.Position = UDim2.new(0.05, 0, 0.05, 0)
					countLabel.BackgroundTransparency = 1
					countLabel.Text = "x" .. tostring(displayCount)
					countLabel.TextColor3 = Color3.fromRGB(255, 210, 80)
					countLabel.Font = Enum.Font.GothamBlack
					countLabel.TextSize = 11
					countLabel.TextScaled = true
					countLabel.ZIndex = 3
					countLabel.Parent = countBadge
					addTextOutline(countLabel, 1.0)
				end
				
				-- Item Name (Centered)
				local nameText = Instance.new("TextLabel")
				nameText.Size = UDim2.new(0.88, 0, 0.23, 0)
				nameText.Position = UDim2.new(0.06, 0, 0.37, 0)
				nameText.BackgroundTransparency = 1
				nameText.ZIndex = 3
				
				local var = item.Variation or {Name = "Normal", Color = Color3.fromRGB(255, 255, 255), RarityMult = 1.0}
				local rarityColor = InventoryData.getRarityColor(totalChance)
				
				nameText.Text = item.Name or "Unknown"
				nameText.TextColor3 = Color3.fromRGB(236, 238, 243)
				
				nameText.Font = Enum.Font.GothamSemibold
				nameText.TextSize = 11
				nameText.TextScaled = true
				nameText.TextWrapped = true
				nameText.Parent = cell
				addTextOutline(nameText, 0.8)

				local variationText = Instance.new("TextLabel")
				variationText.Size = UDim2.new(0.86, 0, 0.1, 0)
				variationText.Position = UDim2.new(0.07, 0, 0.26, 0)
				variationText.BackgroundTransparency = 1
				variationText.Text = var.Name ~= "Normal" and string.upper(tostring(var.Name)) or ""
				variationText.TextColor3 = var.Color or rarityColor
				variationText.Font = Enum.Font.GothamBold
				variationText.TextSize = 8
				variationText.TextScaled = false
				variationText.TextTruncate = Enum.TextTruncate.AtEnd
				variationText.TextXAlignment = Enum.TextXAlignment.Center
				variationText.ZIndex = 3
				variationText.Parent = cell
				
				-- Rarity Chance Text
				local rarityText = Instance.new("TextLabel")
				rarityText.Size = UDim2.new(0.88, 0, 0.16, 0)
				rarityText.Position = UDim2.new(0.06, 0, 0.61, 0)
				rarityText.BackgroundTransparency = 1
				rarityText.Text = InventoryData.getRarityText(totalChance)
				rarityText.TextColor3 = Color3.fromRGB(134, 139, 151)
				rarityText.Font = Enum.Font.GothamMedium
				rarityText.TextSize = 10
				rarityText.TextScaled = true
				rarityText.ZIndex = 3
				rarityText.Parent = cell
				addTextOutline(rarityText, 0.7)
				
				-- Bottom Status/Stat Pill Badge
				local statusBadge = Instance.new("Frame")
				statusBadge.Size = UDim2.new(0.84, 0, 0.17, 0)
				statusBadge.Position = UDim2.new(0.08, 0, 0.77, 0)
				statusBadge.ZIndex = 2
				statusBadge.Parent = cell
				Instance.new("UICorner", statusBadge).CornerRadius = UDim.new(0.3, 0)
				
				local statusLabel = Instance.new("TextLabel")
				statusLabel.Size = UDim2.new(0.9, 0, 0.9, 0)
				statusLabel.Position = UDim2.new(0.05, 0, 0.05, 0)
				statusLabel.BackgroundTransparency = 1
				statusLabel.Font = Enum.Font.GothamBlack
				statusLabel.TextSize = 9
				statusLabel.TextScaled = true
				statusLabel.ZIndex = 3
				statusLabel.Parent = statusBadge
				addTextOutline(statusLabel, 1.0)
				
				if data.equipped then
					statusBadge.BackgroundColor3 = Color3.fromRGB(24, 47, 35)
					statusBadge.BackgroundTransparency = 0.18
					statusLabel.Text = "EQUIPPED"
					statusLabel.TextColor3 = Color3.fromRGB(111, 221, 155)
					applyGradient(statusBadge, Color3.fromRGB(28, 53, 39), Color3.fromRGB(18, 31, 25))
					
					stroke.Color = Color3.fromRGB(76, 135, 99)
					stroke.Thickness = 1.2
					stroke.Transparency = 0.28
					
					applyCellHoverEffects(cell, btn, stroke, 1.2, 0.28)
				else
					statusBadge.BackgroundTransparency = 0.22
					if item.Category == "RAM" or item.Category == "SSD" then
						statusBadge.BackgroundColor3 = Color3.fromRGB(42, 37, 25)
						applyGradient(statusBadge, Color3.fromRGB(47, 41, 27), Color3.fromRGB(27, 24, 18))
						local chance = totalChance
						local speedBonus = 1.0
						if chance > 1 then
							speedBonus = 1 + math.log10(chance) * 0.08
						end
						statusLabel.Text = string.format("%.1f", speedBonus) .. "x speed"
						statusLabel.TextColor3 = Color3.fromRGB(227, 190, 89)
					else
						statusBadge.BackgroundColor3 = Color3.fromRGB(23, 41, 31)
						applyGradient(statusBadge, Color3.fromRGB(27, 46, 35), Color3.fromRGB(17, 28, 23))
						statusLabel.Text = "+" .. InventoryData.formatShort(partIncome) .. "/tick"
						statusLabel.TextColor3 = Color3.fromRGB(105, 216, 149)
					end
					
					applyCellHoverEffects(cell, btn, stroke, 1, 0.25)
				end
				
				-- Hover Tooltip
				local thisItem = item
				btn.MouseEnter:Connect(function()
					showTooltip(thisItem, cell, displayCount)
				end)
				btn.MouseLeave:Connect(function()
					hideTooltip()
				end)
			end
		end
	end
	
	-- Update canvas size at the end of display setup
	updateCanvasSize()
end

-- Tüm UI'ı tek seferde güncelle
local function getInventorySignature()
	local parts = {}
	for index, item in ipairs(InventoryData.inventory) do
		local variationName = item.Variation and item.Variation.Name or "Normal"
		parts[index] = table.concat({
			tostring(item.Name),
			variationName,
			tostring(item.Count or 1),
		}, "|")
	end
	return table.concat(parts, ";")
end

local function getEquippedSignature()
	local parts = {}
	for _, category in ipairs(InventoryData.SLOT_ORDER) do
		local item = InventoryData.equipped[category]
		local variationName = item and item.Variation and item.Variation.Name or "Normal"
		parts[#parts + 1] = item and (category .. "|" .. tostring(item.Name) .. "|" .. variationName) or (category .. "|EMPTY")
	end
	return table.concat(parts, ";")
end

local lastInventorySignature = nil
local lastEquippedSignature = nil
local refreshQueued = false
local menuDirty = true

local function performRefresh(force)
	local inventorySignature = getInventorySignature()
	local equippedSignature = getEquippedSignature()
	local inventoryChanged = force or inventorySignature ~= lastInventorySignature
	local equippedChanged = force or equippedSignature ~= lastEquippedSignature

	if not isOpen and not force then
		menuDirty = menuDirty or inventoryChanged or equippedChanged
		return
	end

	if equippedChanged then
		updateSlots()
		updateIncome()
	end
	if inventoryChanged or equippedChanged then
		updateBackpackDisplay()
	end

	lastInventorySignature = inventorySignature
	lastEquippedSignature = equippedSignature
	menuDirty = false
end

local function refreshUI()
	if not isOpen then
		menuDirty = true
		return
	end
	if refreshQueued then return end
	refreshQueued = true
	task.defer(function()
		refreshQueued = false
		performRefresh(false)
	end)
end

refreshMenuIfDirty = function()
	if menuDirty then
		performRefresh(true)
	end
end

-- Menü açılana kadar pahalı kart oluşturmayı ertele.
menuDirty = true

local function setSortButtonText(text)
	if not sortButton then return end
	local label = sortButton:FindFirstChildOfClass("TextLabel")
	if label then
		label.Text = string.upper(text)
	else
		pcall(function() sortButton.Text = string.upper(text) end)
	end
end

if sortButton then
	setSortButtonText("Sort: " .. currentSortMode)
	sortButton.MouseButton1Click:Connect(function()
		if currentSortMode == "Rarity" then
			currentSortMode = "Income"
		elseif currentSortMode == "Income" then
			currentSortMode = "Category"
		else
			currentSortMode = "Rarity"
		end
		setSortButtonText("Sort: " .. currentSortMode)
		updateBackpackDisplay()
	end)
end

-- Envanter her değiştiğinde otomatik güncelle
InventoryData:onChange(refreshUI)

-- =======================================================
-- 6e. EQUİP BEST BUTONU
-- =======================================================
if equipBestBtn then
	local equipBestBusy = false
	equipBestBtn.MouseButton1Click:Connect(function()
		if equipBestBusy then return end
		equipBestBusy = true
		InventoryData:equipBest()
		task.delay(0.6, function()
			equipBestBusy = false
		end)
	end)
end
