local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local player = game.Players.LocalPlayer

-- Envanter modülünü güvenli yükle (script.Parent ile hızlı erişim)
local InventoryData = nil
local invModule = script.Parent:WaitForChild("InventoryData", 5)

if not invModule then
	warn("[TestRNGVisual] InventoryData module not found in script.Parent! Trying ReplicatedStorage...")
	invModule = ReplicatedStorage:FindFirstChild("InventoryData") or ReplicatedStorage:WaitForChild("InventoryData", 5)
end

if invModule then
	local ok, result = pcall(require, invModule)
	if ok then
		InventoryData = result
		-- InventoryData loaded successfully.
	else
		warn("[TestRNGVisual] InventoryData load error: " .. tostring(result))
	end
else
	warn("[TestRNGVisual] InventoryData module not found!")
end
local playerGui = player:WaitForChild("PlayerGui")

-- Clean up any existing duplicate Dev Panel GUI
local existingGui = playerGui:FindFirstChild("TestRNG_GUI")
if existingGui then
	existingGui:Destroy()
end

local testGui = Instance.new("ScreenGui")
testGui.Name = "TestRNG_GUI"
testGui.Parent = playerGui
testGui.IgnoreGuiInset = true
testGui.ResetOnSpawn = false

-- =======================================================
-- SELF-SERVICE SAVE DATA RESET
-- =======================================================
local resetDataButton = Instance.new("TextButton")
resetDataButton.Name = "ResetDataButton"
resetDataButton.Size = UDim2.fromOffset(112, 34)
resetDataButton.Position = UDim2.fromOffset(18, 18)
resetDataButton.BackgroundColor3 = Color3.fromRGB(35, 39, 50)
resetDataButton.BorderSizePixel = 0
resetDataButton.Text = "RESET DATA"
resetDataButton.TextColor3 = Color3.fromRGB(255, 120, 125)
resetDataButton.Font = Enum.Font.GothamBold
resetDataButton.TextSize = 11
resetDataButton.AutoButtonColor = false
resetDataButton.ZIndex = 90
resetDataButton.Parent = testGui
Instance.new("UICorner", resetDataButton).CornerRadius = UDim.new(0, 10)
local resetButtonStroke = Instance.new("UIStroke", resetDataButton)
resetButtonStroke.Color = Color3.fromRGB(137, 61, 68)
resetButtonStroke.Transparency = 0.25
resetButtonStroke.Thickness = 1

local resetOverlay = Instance.new("Frame")
resetOverlay.Name = "ResetDataOverlay"
resetOverlay.Size = UDim2.fromScale(1, 1)
resetOverlay.BackgroundColor3 = Color3.fromRGB(5, 7, 12)
resetOverlay.BackgroundTransparency = 0.25
resetOverlay.BorderSizePixel = 0
resetOverlay.Visible = false
resetOverlay.ZIndex = 100
resetOverlay.Parent = testGui

local resetCard = Instance.new("Frame")
resetCard.Size = UDim2.fromOffset(420, 310)
resetCard.AnchorPoint = Vector2.new(0.5, 0.5)
resetCard.Position = UDim2.fromScale(0.5, 0.5)
resetCard.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
resetCard.BorderSizePixel = 0
resetCard.ZIndex = 101
resetCard.Parent = resetOverlay
Instance.new("UICorner", resetCard).CornerRadius = UDim.new(0, 18)
local resetCardStroke = Instance.new("UIStroke", resetCard)
resetCardStroke.Color = Color3.fromRGB(112, 46, 53)
resetCardStroke.Thickness = 1.5
resetCardStroke.Transparency = 0.15

local resetTitle = Instance.new("TextLabel")
resetTitle.Size = UDim2.new(1, -48, 0, 34)
resetTitle.Position = UDim2.fromOffset(24, 24)
resetTitle.BackgroundTransparency = 1
resetTitle.Text = "DELETE SAVE DATA"
resetTitle.TextColor3 = Color3.fromRGB(255, 235, 236)
resetTitle.Font = Enum.Font.GothamBlack
resetTitle.TextSize = 21
resetTitle.TextXAlignment = Enum.TextXAlignment.Left
resetTitle.ZIndex = 102
resetTitle.Parent = resetCard

local resetDescription = Instance.new("TextLabel")
resetDescription.Size = UDim2.new(1, -48, 0, 62)
resetDescription.Position = UDim2.fromOffset(24, 68)
resetDescription.BackgroundTransparency = 1
resetDescription.Text = "Coins, X Coins, inventory, equipped parts, upgrades, rolls, rebirths and luck will be permanently erased."
resetDescription.TextColor3 = Color3.fromRGB(174, 180, 194)
resetDescription.Font = Enum.Font.Gotham
resetDescription.TextSize = 13
resetDescription.TextWrapped = true
resetDescription.TextXAlignment = Enum.TextXAlignment.Left
resetDescription.TextYAlignment = Enum.TextYAlignment.Top
resetDescription.ZIndex = 102
resetDescription.Parent = resetCard

local resetInput = Instance.new("TextBox")
resetInput.Size = UDim2.new(1, -48, 0, 46)
resetInput.Position = UDim2.fromOffset(24, 142)
resetInput.BackgroundColor3 = Color3.fromRGB(13, 16, 23)
resetInput.BorderSizePixel = 0
resetInput.PlaceholderText = "Type RESET to confirm"
resetInput.Text = ""
resetInput.TextColor3 = Color3.fromRGB(245, 247, 252)
resetInput.PlaceholderColor3 = Color3.fromRGB(103, 110, 125)
resetInput.Font = Enum.Font.GothamMedium
resetInput.TextSize = 14
resetInput.ClearTextOnFocus = false
resetInput.ZIndex = 102
resetInput.Parent = resetCard
Instance.new("UICorner", resetInput).CornerRadius = UDim.new(0, 10)

local resetFeedback = Instance.new("TextLabel")
resetFeedback.Size = UDim2.new(1, -48, 0, 24)
resetFeedback.Position = UDim2.fromOffset(24, 194)
resetFeedback.BackgroundTransparency = 1
resetFeedback.Text = ""
resetFeedback.TextColor3 = Color3.fromRGB(255, 130, 135)
resetFeedback.Font = Enum.Font.GothamMedium
resetFeedback.TextSize = 11
resetFeedback.TextXAlignment = Enum.TextXAlignment.Left
resetFeedback.ZIndex = 102
resetFeedback.Parent = resetCard

local cancelResetButton = Instance.new("TextButton")
cancelResetButton.Size = UDim2.fromOffset(174, 46)
cancelResetButton.Position = UDim2.fromOffset(24, 240)
cancelResetButton.BackgroundColor3 = Color3.fromRGB(43, 48, 61)
cancelResetButton.BorderSizePixel = 0
cancelResetButton.Text = "CANCEL"
cancelResetButton.TextColor3 = Color3.fromRGB(220, 225, 235)
cancelResetButton.Font = Enum.Font.GothamBold
cancelResetButton.TextSize = 12
cancelResetButton.ZIndex = 102
cancelResetButton.Parent = resetCard
Instance.new("UICorner", cancelResetButton).CornerRadius = UDim.new(0, 11)

local confirmResetButton = Instance.new("TextButton")
confirmResetButton.Size = UDim2.fromOffset(174, 46)
confirmResetButton.Position = UDim2.fromOffset(222, 240)
confirmResetButton.BackgroundColor3 = Color3.fromRGB(92, 40, 47)
confirmResetButton.BorderSizePixel = 0
confirmResetButton.Text = "DELETE DATA"
confirmResetButton.TextColor3 = Color3.fromRGB(255, 215, 218)
confirmResetButton.Font = Enum.Font.GothamBold
confirmResetButton.TextSize = 12
confirmResetButton.ZIndex = 102
confirmResetButton.Parent = resetCard
Instance.new("UICorner", confirmResetButton).CornerRadius = UDim.new(0, 11)

local resetRequestBusy = false
local stopRollAutomationForReset = nil
resetDataButton.MouseButton1Click:Connect(function()
	resetInput.Text = ""
	resetFeedback.Text = ""
	resetFeedback.TextColor3 = Color3.fromRGB(255, 130, 135)
	resetOverlay.Visible = true
end)

cancelResetButton.MouseButton1Click:Connect(function()
	if not resetRequestBusy then resetOverlay.Visible = false end
end)

confirmResetButton.MouseButton1Click:Connect(function()
	if resetRequestBusy then return end
	if string.upper(resetInput.Text) ~= "RESET" then
		resetFeedback.Text = "Type RESET exactly to continue."
		return
	end

	local resetRemote = ReplicatedStorage:FindFirstChild("ResetPlayerDataRequest")
	if not resetRemote then
		resetFeedback.Text = "Reset service is not available. Rejoin and try again."
		return
	end

	resetRequestBusy = true
	confirmResetButton.Text = "DELETING..."
	local callOk, success, message = pcall(function()
		return resetRemote:InvokeServer("RESET")
	end)
	resetRequestBusy = false
	confirmResetButton.Text = "DELETE DATA"

	if not callOk or not success then
		resetFeedback.TextColor3 = Color3.fromRGB(255, 130, 135)
		resetFeedback.Text = callOk and (message or "Reset failed.") or "Reset request failed."
		return
	end

	if stopRollAutomationForReset then
		stopRollAutomationForReset()
	end
	resetFeedback.TextColor3 = Color3.fromRGB(105, 235, 166)
	resetFeedback.Text = message or "All save data was reset."
	resetInput.Text = ""
	task.delay(1.5, function()
		resetOverlay.Visible = false
	end)
end)

-- Dynamically updated MainUI variables to handle character respawns/resets
local currentMainUI = nil
local rollBtn = nil
local rollSpeedIcon = nil
local rsText = nil
local origRsSize = nil

local hasHideRollUnlocked = true 
local isAutoRolling = false
local isHideRoll = false
local isRolling = false
local autoRollBtn = nil
local hideRollBtn = nil
local USE_CINEMATIC_ROLL_V2 = false -- Denemelik V2 geri alındı; eski roll görünümü aktif.
local activeRollContext = nil
local applyLiveRollMode = nil

-- Roblox'un yerleşik sesleri kullanılır; harici asset ID/type hatası oluşturmaz.
for _, soundName in ipairs({"RollMechanicalTick", "RollFinalTick", "RollStopLock", "RollStopClick", "RollMechanicalStop"}) do
	local oldSound = SoundService:FindFirstChild(soundName)
	if oldSound then oldSound:Destroy() end
end

local rollTickSound = Instance.new("Sound")
rollTickSound.Name = "RollMechanicalTick"
rollTickSound.SoundId = "rbxasset://sounds/switch.wav"
rollTickSound.Volume = 0.16
rollTickSound.PlaybackSpeed = 1.28
rollTickSound.Parent = SoundService

local rollFinalTick = Instance.new("Sound")
rollFinalTick.Name = "RollFinalTick"
rollFinalTick.SoundId = "rbxasset://sounds/switch.wav"
rollFinalTick.Volume = 0.24
rollFinalTick.PlaybackSpeed = 0.96
rollFinalTick.Parent = SoundService

local lastRollTickAt = 0
local lastRollStopAt = 0
local function playRollTick(progress)
	local now = os.clock()
	if now - lastRollTickAt < 0.025 then return end
	lastRollTickAt = now

	rollTickSound.PlaybackSpeed = 1.12 + (math.clamp(progress or 0, 0, 1) * 0.34)
	rollTickSound.TimePosition = 0
	rollTickSound:Play()
end

local function playRollStop()
	local now = os.clock()
	if now - lastRollStopAt < 0.08 then return end
	lastRollStopAt = now
	rollFinalTick.TimePosition = 0
	rollFinalTick:Play()
end

local function getRarityInfo(chance)
	if InventoryData then
		return {Color = InventoryData.getRarityColor(chance), Title = InventoryData.getRarityText(chance)}
	end
	return {Color = Color3.fromRGB(255, 255, 255), Title = "1 in " .. chance}
end



-- =======================================================
-- VIEWPORT / 3D MODEL SYSTEM
-- =======================================================
local ItemModels = game.ReplicatedStorage:WaitForChild("ItemModels", 5)
local RunService = game:GetService("RunService")

local CATEGORY_MODEL_MAP = {
	["CPU"] = "CPU",
	["GPU"] = "VCARD",
	["RAM"] = "RAM",
	["SSD"] = "HDD",
	["Motherboard"] = "Model"
}

local activeViewports = {}

local function createViewportIcon(itemName, categoryName)
	local vpf = Instance.new("ViewportFrame")
	vpf.Size = UDim2.new(1, 0, 1, 0)
	vpf.Position = UDim2.new(0, 0, 0, 0)
	vpf.BackgroundTransparency = 1
	vpf.LightColor = Color3.fromRGB(255, 255, 255)
	vpf.LightDirection = Vector3.new(-1, -1, -1)
	vpf.Ambient = Color3.fromRGB(150, 150, 150)
	
	if not ItemModels then return vpf end
	
	local template = ItemModels:FindFirstChild(itemName)
	if not template then
		if categoryName == "SSD" then
			local lowerName = string.lower(itemName)
			if string.find(lowerName, "ssd") then
				template = ItemModels:FindFirstChild("pansungSSD")
			elseif string.find(lowerName, "hdd") then
				template = ItemModels:FindFirstChild("HDD")
			end
		end
		
		if not template then
			local catName = CATEGORY_MODEL_MAP[categoryName] or categoryName
			template = ItemModels:FindFirstChild(catName)
		end
	end
	
	if not template then 
		template = ItemModels:FindFirstChildWhichIsA("Model") or ItemModels:FindFirstChildWhichIsA("BasePart")
	end
	
	if template then
		local clone = template:Clone()
		
		local cframe, size
		if clone:IsA("Model") then
			cframe, size = clone:GetBoundingBox()
			clone:PivotTo(cframe:Inverse() * clone:GetPivot())
		elseif clone:IsA("BasePart") then
			cframe = clone.CFrame
			size = clone.Size
			clone.CFrame = CFrame.new(0, 0, 0)
		end
		
		clone.Parent = vpf
		
		local cam = Instance.new("Camera")
		cam.CameraType = Enum.CameraType.Scriptable
		
		local maxDim = math.max(size.X, size.Y, size.Z)
		local fov = math.rad(cam.FieldOfView)
		local distance = (maxDim / 2) / math.tan(fov / 2) * 1.1
		
		cam.CFrame = CFrame.new(Vector3.new(0, distance * 0.7, distance), Vector3.new(0, 0, 0))
		
		vpf.CurrentCamera = cam
		cam.Parent = vpf
		
		table.insert(activeViewports, {Camera = cam, Distance = distance, YOffset = distance * 0.7})
	end
	
	return vpf
end

RunService.RenderStepped:Connect(function(dt)
	local tickTime = tick()
	for i = #activeViewports, 1, -1 do
		local vp = activeViewports[i]
		if not vp.Camera.Parent then
			table.remove(activeViewports, i)
		else
			local angle = tickTime * 1.5
			local camX = math.sin(angle) * vp.Distance
			local camZ = math.cos(angle) * vp.Distance
			vp.Camera.CFrame = CFrame.new(Vector3.new(camX, vp.YOffset, camZ), Vector3.new(0, 0, 0))
		end
	end
end)

-- =======================================================
-- ADMIN PANEL VARIABLES & YENİ HIZ HESAPLAMA SİSTEMİ
-- =======================================================
local currentLuckMultiplier = player:GetAttribute("AdminLuckMultiplier") or 1
local currentRollSpeed = player:GetAttribute("AdminRollSpeedMultiplier") or 1

local function calculateTotalRollSpeed()
	local speedIncrease = 0
	
	-- Animasyonun orijinali 10 saniye olduğu için çarpanları çok daha fazla arttırdım!
	if player:GetAttribute("Upgrade_rollSpeed") then speedIncrease += 0.20 end  -- +%20 Hız
	if player:GetAttribute("Upgrade_rollSpeed1") then speedIncrease += 0.30 end -- +%30 Hız
	if player:GetAttribute("Upgrade_rollSpeed2") then speedIncrease += 0.30 end -- +%30 Hız
	if player:GetAttribute("Upgrade_rollSpeed3") then speedIncrease += 0.40 end -- +%40 Hız
	if player:GetAttribute("Upgrade_rollSpeed4") then speedIncrease += 0.50 end -- +%50 Hız
	if player:GetAttribute("Upgrade_rollSpeed5") then speedIncrease += 0.70 end -- +%70 Hız

	-- Temel hızı admin paneli çarpanıyla çarpıyoruz
	return (1.0 + speedIncrease) * currentRollSpeed 
end

local function calculateTreeLuck()
	local luckIncrease = 0
	
	if player:GetAttribute("Upgrade_luck1") then luckIncrease += 0.5 end
	if player:GetAttribute("Upgrade_luck2") then luckIncrease += 0.5 end
	if player:GetAttribute("Upgrade_luck3") then luckIncrease += 1.0 end
	if player:GetAttribute("Upgrade_luck4") then luckIncrease += 1.0 end
	if player:GetAttribute("Upgrade_luck5") then luckIncrease += 1.5 end
	if player:GetAttribute("Upgrade_luck6") then luckIncrease += 1.5 end
	if player:GetAttribute("Upgrade_luck7") then luckIncrease += 2.0 end
	if player:GetAttribute("Upgrade_luck8") then luckIncrease += 2.5 end
	if player:GetAttribute("Upgrade_luck9") then luckIncrease += 3.0 end
	if player:GetAttribute("Upgrade_luck10") then luckIncrease += 3.0 end
	if player:GetAttribute("Upgrade_luck11") then luckIncrease += 3.5 end
	if player:GetAttribute("Upgrade_luck12") then luckIncrease += 4.0 end

	-- Max açıldığında 25.0 döndürür
	return 1.0 + luckIncrease 
end

local function updateRollSpeedDisplay()
	local finalSpeed = calculateTotalRollSpeed()
	local totalTime = 10.5 / finalSpeed
	
	-- Look up rsText dynamically if it became stale or wasn't loaded
	if not rsText or not rsText.Parent then
		if rollSpeedIcon and rollSpeedIcon.Parent then
			rsText = rollSpeedIcon:FindFirstChild("RollSpeedInfoText") or rollSpeedIcon:FindFirstChildWhichIsA("TextLabel")
		end
	end
	
	if rsText then
		rsText.Text = string.format("%.1fs", totalTime)
	end
	
	if rollSpeedIcon and rollSpeedIcon.Parent then
		if not origRsSize then
			origRsSize = rollSpeedIcon.Size
		end
		
		if origRsSize then
			local popSize = UDim2.new(
				origRsSize.X.Scale * 1.3, origRsSize.X.Offset * 1.3,
				origRsSize.Y.Scale * 1.3, origRsSize.Y.Offset * 1.3
			)
			local popIn = TweenService:Create(rollSpeedIcon, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = popSize})
			local popOut = TweenService:Create(rollSpeedIcon, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Size = origRsSize})
			
			popIn:Play()
			popIn.Completed:Connect(function() popOut:Play() end)
		end
	end
end

local speedUpgrades = {"Upgrade_rollSpeed", "Upgrade_rollSpeed1", "Upgrade_rollSpeed2", "Upgrade_rollSpeed3", "Upgrade_rollSpeed4", "Upgrade_rollSpeed5"}
for _, upg in ipairs(speedUpgrades) do
	player:GetAttributeChangedSignal(upg):Connect(updateRollSpeedDisplay)
end

updateRollSpeedDisplay()

-- =======================================================
-- ADMIN PANEL GUI
-- =======================================================
local ADMIN_THEME = {
	Panel = Color3.fromRGB(11, 14, 24),
	Card = Color3.fromRGB(19, 24, 38),
	Input = Color3.fromRGB(12, 16, 28),
	Stroke = Color3.fromRGB(48, 58, 82),
	Text = Color3.fromRGB(242, 245, 255),
	Muted = Color3.fromRGB(142, 153, 181),
	Pink = Color3.fromRGB(255, 55, 132),
	Purple = Color3.fromRGB(139, 92, 246),
	Blue = Color3.fromRGB(51, 145, 255),
	Cyan = Color3.fromRGB(36, 211, 238),
	Green = Color3.fromRGB(34, 211, 153),
	Gold = Color3.fromRGB(250, 190, 55),
	Red = Color3.fromRGB(239, 68, 68)
}

local function addCorner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 12)
	corner.Parent = instance
	return corner
end

local function addStroke(instance, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or ADMIN_THEME.Stroke
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0
	stroke.Parent = instance
	return stroke
end

local function addGradient(instance, colorA, colorB, rotation)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(colorA, colorB)
	gradient.Rotation = rotation or 0
	gradient.Parent = instance
	return gradient
end

local adminToggleBtn = Instance.new("TextButton")
adminToggleBtn.Name = "AdminToggleButton"
adminToggleBtn.Size = UDim2.fromOffset(54, 54)
local aspect = Instance.new("UIAspectRatioConstraint", adminToggleBtn)
aspect.AspectRatio = 1
adminToggleBtn.AnchorPoint = Vector2.new(1, 0)
adminToggleBtn.Position = UDim2.new(1, -20, 0, 20)
adminToggleBtn.BackgroundColor3 = ADMIN_THEME.Panel
adminToggleBtn.Text = "DEV"
adminToggleBtn.TextColor3 = ADMIN_THEME.Text
adminToggleBtn.Font = Enum.Font.GothamBlack
adminToggleBtn.TextSize = 13
adminToggleBtn.Visible = RunService:IsStudio()
adminToggleBtn.Parent = testGui
addCorner(adminToggleBtn, 17)

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(255, 0, 80)
toggleStroke.Thickness = 2
toggleStroke.Parent = adminToggleBtn

local toggleGrad = Instance.new("UIGradient")
toggleGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 128)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 170, 255))
})
toggleGrad.Parent = toggleStroke

-- Toggle Button Hover Animasyonu
local tScale = Instance.new("UIScale", adminToggleBtn)
adminToggleBtn.MouseEnter:Connect(function()
	TweenService:Create(tScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.15}):Play()
	TweenService:Create(adminToggleBtn, TweenInfo.new(0.2), {Rotation = 15}):Play()
end)
adminToggleBtn.MouseLeave:Connect(function()
	TweenService:Create(tScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.0}):Play()
	TweenService:Create(adminToggleBtn, TweenInfo.new(0.2), {Rotation = 0}):Play()
end)

local adminPanel = Instance.new("Frame")
adminPanel.Name = "AdminPanel"
adminPanel.Size = UDim2.fromOffset(430, 800)
local minSize = Instance.new("UISizeConstraint", adminPanel)
minSize.MinSize = Vector2.new(360, 560)
minSize.MaxSize = Vector2.new(460, 880)
adminPanel.AnchorPoint = Vector2.new(1, 0.5)
adminPanel.Position = UDim2.new(1, 500, 0.5, 0)
adminPanel.BackgroundColor3 = ADMIN_THEME.Panel
adminPanel.BackgroundTransparency = 0.02
adminPanel.Visible = false
adminPanel.Parent = testGui

-- Responsive scaling using UIScale
local panelScale = Instance.new("UIScale", adminPanel)

local function updatePanelScale()
	local camera = workspace.CurrentCamera
	if camera then
		local viewportSize = camera.ViewportSize
		local scale = math.clamp(math.min(viewportSize.Y / 900, viewportSize.X / 1100), 0.68, 1.05)
		panelScale.Scale = scale
	end
end

local camera = workspace.CurrentCamera
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(updatePanelScale)
end
updatePanelScale()
addCorner(adminPanel, 22)

-- Glassmorphism stroke with gradient
local adminStroke = Instance.new("UIStroke")
adminStroke.Thickness = 2
adminStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
adminStroke.Parent = adminPanel

local strokeGrad = Instance.new("UIGradient")
strokeGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, ADMIN_THEME.Pink),
	ColorSequenceKeypoint.new(0.5, ADMIN_THEME.Purple),
	ColorSequenceKeypoint.new(1, ADMIN_THEME.Cyan)
})
strokeGrad.Rotation = 25
strokeGrad.Parent = adminStroke

local topGlow = Instance.new("Frame")
topGlow.Name = "TopGlow"
topGlow.Size = UDim2.new(1, -4, 0, 4)
topGlow.Position = UDim2.fromOffset(2, 2)
topGlow.BorderSizePixel = 0
topGlow.BackgroundColor3 = ADMIN_THEME.Pink
topGlow.Parent = adminPanel
addCorner(topGlow, 8)
addGradient(topGlow, ADMIN_THEME.Pink, ADMIN_THEME.Cyan)

local headerIcon = Instance.new("TextLabel")
headerIcon.Size = UDim2.fromOffset(48, 48)
headerIcon.Position = UDim2.fromOffset(18, 20)
headerIcon.BackgroundColor3 = Color3.fromRGB(33, 24, 53)
headerIcon.Text = "</>"
headerIcon.TextColor3 = Color3.fromRGB(224, 198, 255)
headerIcon.Font = Enum.Font.GothamBlack
headerIcon.TextSize = 15
headerIcon.Parent = adminPanel
addCorner(headerIcon, 14)
addStroke(headerIcon, ADMIN_THEME.Purple, 1.5, 0.2)

local adminTitle = Instance.new("TextLabel")
adminTitle.Size = UDim2.new(1, -150, 0, 28)
adminTitle.Position = UDim2.fromOffset(78, 19)
adminTitle.BackgroundTransparency = 1
adminTitle.Text = "DEVELOPER CONSOLE"
adminTitle.TextColor3 = ADMIN_THEME.Text
adminTitle.Font = Enum.Font.GothamBlack
adminTitle.TextSize = 20
adminTitle.TextXAlignment = Enum.TextXAlignment.Left
adminTitle.Parent = adminPanel

local adminSubtitle = Instance.new("TextLabel")
adminSubtitle.Size = UDim2.new(1, -150, 0, 20)
adminSubtitle.Position = UDim2.fromOffset(78, 47)
adminSubtitle.BackgroundTransparency = 1
adminSubtitle.Text = "Live tools / Studio environment"
adminSubtitle.TextColor3 = ADMIN_THEME.Muted
adminSubtitle.Font = Enum.Font.GothamMedium
adminSubtitle.TextSize = 11
adminSubtitle.TextXAlignment = Enum.TextXAlignment.Left
adminSubtitle.Parent = adminPanel

local onlinePill = Instance.new("Frame")
onlinePill.Size = UDim2.fromOffset(82, 26)
onlinePill.Position = UDim2.new(1, -98, 0, 30)
onlinePill.BackgroundColor3 = Color3.fromRGB(12, 45, 38)
onlinePill.Parent = adminPanel
addCorner(onlinePill, 13)
addStroke(onlinePill, ADMIN_THEME.Green, 1, 0.55)

local onlineDot = Instance.new("Frame")
onlineDot.Size = UDim2.fromOffset(7, 7)
onlineDot.Position = UDim2.fromOffset(12, 10)
onlineDot.BackgroundColor3 = ADMIN_THEME.Green
onlineDot.Parent = onlinePill
addCorner(onlineDot, 4)

local onlineText = Instance.new("TextLabel")
onlineText.Size = UDim2.new(1, -25, 1, 0)
onlineText.Position = UDim2.fromOffset(24, 0)
onlineText.BackgroundTransparency = 1
onlineText.Text = "ONLINE"
onlineText.TextColor3 = Color3.fromRGB(150, 255, 214)
onlineText.Font = Enum.Font.GothamBold
onlineText.TextSize = 10
onlineText.TextXAlignment = Enum.TextXAlignment.Left
onlineText.Parent = onlinePill

local headerDivider = Instance.new("Frame")
headerDivider.Size = UDim2.new(1, -32, 0, 1)
headerDivider.Position = UDim2.fromOffset(16, 82)
headerDivider.BorderSizePixel = 0
headerDivider.BackgroundColor3 = ADMIN_THEME.Stroke
headerDivider.BackgroundTransparency = 0.35
headerDivider.Parent = adminPanel

local adminToast = Instance.new("TextLabel")
adminToast.Size = UDim2.new(1, -40, 0, 42)
adminToast.AnchorPoint = Vector2.new(0.5, 1)
adminToast.Position = UDim2.new(0.5, 0, 1, -16)
adminToast.BackgroundColor3 = Color3.fromRGB(15, 55, 45)
adminToast.BackgroundTransparency = 0.04
adminToast.Text = ""
adminToast.TextColor3 = ADMIN_THEME.Text
adminToast.Font = Enum.Font.GothamBold
adminToast.TextSize = 12
adminToast.TextWrapped = true
adminToast.Visible = false
adminToast.ZIndex = 80
adminToast.Parent = adminPanel
addCorner(adminToast, 12)
local adminToastStroke = addStroke(adminToast, ADMIN_THEME.Green, 1, 0.25)

local toastVersion = 0
local function showAdminToast(message, success)
	toastVersion = toastVersion + 1
	local currentVersion = toastVersion
	adminToast.Text = message
	adminToast.BackgroundColor3 = success and Color3.fromRGB(15, 55, 45) or Color3.fromRGB(72, 25, 35)
	adminToastStroke.Color = success and ADMIN_THEME.Green or ADMIN_THEME.Red
	adminToast.Visible = true
	adminToast.Position = UDim2.new(0.5, 0, 1, 10)
	TweenService:Create(adminToast, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 1, -16)
	}):Play()
	task.delay(4.5, function()
		if currentVersion ~= toastVersion then return end
		local tween = TweenService:Create(adminToast, TweenInfo.new(0.2), {
			Position = UDim2.new(0.5, 0, 1, 10)
		})
		tween:Play()
		tween.Completed:Connect(function()
			if currentVersion == toastVersion then
				adminToast.Visible = false
			end
		end)
	end)
end

-- Body Scrolling Frame
local body = Instance.new("ScrollingFrame")
body.Name = "Body"
body.Size = UDim2.new(1, -28, 1, -110)
body.Position = UDim2.fromOffset(14, 94)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.CanvasSize = UDim2.fromOffset(0, 0)
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.ScrollBarThickness = 4
body.ScrollBarImageColor3 = ADMIN_THEME.Purple
body.ScrollBarImageTransparency = 0.12
body.Active = true
body.Selectable = true
body.Parent = adminPanel

local bodyLayout = Instance.new("UIListLayout")
bodyLayout.FillDirection = Enum.FillDirection.Vertical
bodyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Padding = UDim.new(0, 10)
bodyLayout.Parent = body

local function createSectionHeader(text, layoutOrder)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -8, 0, 30)
	container.BackgroundTransparency = 1
	container.LayoutOrder = layoutOrder
	
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 1, 0)
	lbl.Position = UDim2.fromOffset(8, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text:upper()
	lbl.TextColor3 = ADMIN_THEME.Muted
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = container
	
	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, -8, 0, 1)
	line.Position = UDim2.new(0, 4, 1, -1)
	line.BackgroundColor3 = ADMIN_THEME.Stroke
	line.BackgroundTransparency = 0.45
	line.BorderSizePixel = 0
	line.Parent = container
	
	container.Parent = body
	return container
end

local function styleCard(frame)
	frame.BackgroundTransparency = 0
	frame.BackgroundColor3 = ADMIN_THEME.Card
	addCorner(frame, 14)
	addStroke(frame, ADMIN_THEME.Stroke, 1, 0.35)
end

local function styleInput(input, accent)
	input.BackgroundColor3 = ADMIN_THEME.Input
	input.TextColor3 = accent or ADMIN_THEME.Text
	input.PlaceholderColor3 = ADMIN_THEME.Muted
	addCorner(input, 10)
	addStroke(input, accent or ADMIN_THEME.Stroke, 1, 0.55)
end

local function styleActionButton(button, colorA, colorB)
	button.BackgroundColor3 = colorA
	button.TextColor3 = ADMIN_THEME.Text
	addCorner(button, 10)
	addStroke(button, colorB or colorA, 1, 0.35)
	addGradient(button, colorA, colorB or colorA, 12)
end

local function applyHoverEffect(btn, scaleAmount)
	local uiScale = btn:FindFirstChildWhichIsA("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale", btn)
	end
	
	btn.MouseEnter:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = scaleAmount or 1.04}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(uiScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.0}):Play()
	end)
end

local function formatAdminNumber(n)
	return InventoryData and InventoryData.formatShort and InventoryData.formatShort(n) or tostring(tonumber(n) or 0)
end

local function parseAdminAmount(text)
	local cleaned = tostring(text or ""):gsub("%s+", ""):gsub(",", "")
	local direct = tonumber(cleaned)
	if direct then return direct end

	local numberText, suffixText = cleaned:match("^([%+%-]?[%d%.]+)([%a]+)$")
	local baseValue = tonumber(numberText)
	if not baseValue or not suffixText or not InventoryData or not InventoryData.NUMBER_SUFFIXES then
		return nil
	end

	local wantedSuffix = string.lower(suffixText)
	for index, suffix in ipairs(InventoryData.NUMBER_SUFFIXES) do
		if string.lower(suffix) == wantedSuffix then
			return baseValue * (10 ^ (index * 3))
		end
	end
	return nil
end

local function getAdminRemote()
	return ReplicatedStorage:FindFirstChild("AdminEvent")
end

local function fireAdminCommand(command, ...)
	local adminEvent = getAdminRemote()
	if not adminEvent then
		showAdminToast("AdminEvent not found. Start server / Rojo sync first.", false)
		return false
	end
	adminEvent:FireServer(command, ...)
	return true
end

local function countDictionary(dict)
	local count = 0
	if type(dict) ~= "table" then return 0 end
	for _ in pairs(dict) do
		count += 1
	end
	return count
end

local function countInventoryStacks()
	local totalStacks = 0
	local totalItems = 0
	if InventoryData and InventoryData.inventory then
		for _, item in ipairs(InventoryData.inventory) do
			totalStacks += 1
			totalItems += item.Count or 1
		end
	end
	return totalStacks, totalItems
end

-- 0. LIVE SNAPSHOT
createSectionHeader("Live Snapshot", 5)

local snapshotFrame = Instance.new("Frame")
snapshotFrame.Size = UDim2.new(1, -8, 0, 132)
snapshotFrame.LayoutOrder = 6
snapshotFrame.Parent = body
styleCard(snapshotFrame)

local snapshotGrid = Instance.new("UIGridLayout")
snapshotGrid.CellSize = UDim2.new(0.333, -12, 0, 52)
snapshotGrid.CellPadding = UDim2.fromOffset(8, 8)
snapshotGrid.SortOrder = Enum.SortOrder.LayoutOrder
snapshotGrid.Parent = snapshotFrame

local snapshotPadding = Instance.new("UIPadding")
snapshotPadding.PaddingTop = UDim.new(0, 12)
snapshotPadding.PaddingLeft = UDim.new(0, 12)
snapshotPadding.PaddingRight = UDim.new(0, 12)
snapshotPadding.Parent = snapshotFrame

local statCards = {}
local function createStatCard(key, title, accent, order)
	local card = Instance.new("Frame")
	card.Name = key .. "Stat"
	card.LayoutOrder = order
	card.BackgroundColor3 = Color3.fromRGB(16, 20, 31)
	card.BorderSizePixel = 0
	card.Parent = snapshotFrame
	addCorner(card, 12)
	addStroke(card, accent, 1, 0.55)

	local glow = Instance.new("Frame")
	glow.Size = UDim2.new(0, 4, 1, -16)
	glow.Position = UDim2.fromOffset(8, 8)
	glow.BackgroundColor3 = accent
	glow.BorderSizePixel = 0
	glow.Parent = card
	addCorner(glow, 4)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -24, 0, 16)
	titleLabel.Position = UDim2.fromOffset(18, 7)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = title
	titleLabel.TextColor3 = ADMIN_THEME.Muted
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 9
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = card

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(1, -24, 0, 22)
	valueLabel.Position = UDim2.fromOffset(18, 23)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Text = "-"
	valueLabel.TextColor3 = ADMIN_THEME.Text
	valueLabel.Font = Enum.Font.GothamBlack
	valueLabel.TextSize = 14
	valueLabel.TextXAlignment = Enum.TextXAlignment.Left
	valueLabel.Parent = card

	statCards[key] = valueLabel
	return valueLabel
end

createStatCard("Coins", "COINS", ADMIN_THEME.Gold, 1)
createStatCard("XCoins", "X COINS", ADMIN_THEME.Purple, 2)
createStatCard("Luck", "LUCK", ADMIN_THEME.Green, 3)
createStatCard("Rebirths", "REBIRTHS", ADMIN_THEME.Cyan, 4)
createStatCard("Inventory", "ITEMS", ADMIN_THEME.Blue, 5)
createStatCard("Equipped", "EQUIPPED", ADMIN_THEME.Pink, 6)

local function updateSnapshot()
	if statCards.Coins then statCards.Coins.Text = formatAdminNumber(player:GetAttribute("Coins") or 0) end
	if statCards.XCoins then statCards.XCoins.Text = formatAdminNumber(player:GetAttribute("RebirthCoins") or 0) end
	if statCards.Luck then statCards.Luck.Text = formatAdminNumber(player:GetAttribute("LuckMultiplier") or 1) .. "x" end
	if statCards.Rebirths then statCards.Rebirths.Text = formatAdminNumber(player:GetAttribute("Rebirths") or 0) end
	if statCards.Inventory then
		local stacks, items = countInventoryStacks()
		statCards.Inventory.Text = tostring(items) .. " / " .. tostring(stacks)
	end
	if statCards.Equipped then
		statCards.Equipped.Text = tostring(countDictionary(InventoryData and InventoryData.equipped)) .. "/5"
	end
end

for _, attr in ipairs({"Coins", "RebirthCoins", "LuckMultiplier", "Rebirths"}) do
	player:GetAttributeChangedSignal(attr):Connect(updateSnapshot)
end
if InventoryData and InventoryData.onChange then
	InventoryData:onChange(updateSnapshot)
end
updateSnapshot()

-- 0.5 QUICK TEST PRESETS
createSectionHeader("Quick Test Presets", 7)

local presetsFrame = Instance.new("Frame")
presetsFrame.Size = UDim2.new(1, -8, 0, 122)
presetsFrame.LayoutOrder = 8
presetsFrame.Parent = body
styleCard(presetsFrame)

local presetsLayout = Instance.new("UIListLayout")
presetsLayout.FillDirection = Enum.FillDirection.Vertical
presetsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
presetsLayout.SortOrder = Enum.SortOrder.LayoutOrder
presetsLayout.Padding = UDim.new(0, 8)
presetsLayout.Parent = presetsFrame

local presetsPadding = Instance.new("UIPadding")
presetsPadding.PaddingTop = UDim.new(0, 12)
presetsPadding.PaddingLeft = UDim.new(0, 12)
presetsPadding.PaddingRight = UDim.new(0, 12)
presetsPadding.Parent = presetsFrame

local presetRows = {}
for rowIndex = 1, 2 do
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 43)
	row.BackgroundTransparency = 1
	row.LayoutOrder = rowIndex
	row.Parent = presetsFrame

	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rowLayout.Padding = UDim.new(0, 8)
	rowLayout.Parent = row
	table.insert(presetRows, row)
end

local function createPresetButton(row, text, colorA, colorB, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.5, -4, 1, 0)
	btn.Text = text
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.Parent = row
	local constraint = Instance.new("UITextSizeConstraint", btn)
	constraint.MinTextSize = 9
	constraint.MaxTextSize = 12
	styleActionButton(btn, colorA, colorB)
	applyHoverEffect(btn, 1.04)
	btn.MouseButton1Click:Connect(callback)
	return btn
end

createPresetButton(presetRows[1], "+1T COINS", ADMIN_THEME.Gold, Color3.fromRGB(255, 150, 20), function()
	if fireAdminCommand("GiveCoins", 1000000000000) then
		showAdminToast("Added 1T coins for economy testing.", true)
	end
end)

createPresetButton(presetRows[1], "+100K X", ADMIN_THEME.Purple, Color3.fromRGB(92, 55, 190), function()
	if fireAdminCommand("GiveRC", 100000) then
		showAdminToast("Added 100K X coins for rebirth testing.", true)
	end
end)

createPresetButton(presetRows[2], "GOD + EQUIP BEST", ADMIN_THEME.Pink, ADMIN_THEME.Purple, function()
	local ok = fireAdminCommand("GiveGodTierPart")
	local equipRemote = ReplicatedStorage:FindFirstChild("EquipEvent")
	if equipRemote then
		task.delay(0.15, function()
			equipRemote:FireServer("EquipBest")
		end)
	end
	if ok then showAdminToast("God-tier item granted. Equip best requested.", true) end
end)

createPresetButton(presetRows[2], "RESET DEV BOOSTS", Color3.fromRGB(42, 49, 67), Color3.fromRGB(67, 79, 108), function()
	local okLuck = fireAdminCommand("SetLuck", 1)
	local okSpeed = fireAdminCommand("SetRollSpeed", 1)
	if okLuck or okSpeed then
		showAdminToast("Admin luck and roll speed reset to 1x.", true)
	end
end)

-- 1. SETTINGS SECTION
createSectionHeader("Settings", 10)

local settingsFrame = Instance.new("Frame")
settingsFrame.Size = UDim2.new(1, -8, 0, 104)
settingsFrame.LayoutOrder = 11
settingsFrame.Parent = body
styleCard(settingsFrame)

-- Luck Multiplier Group
local luckLabel = Instance.new("TextLabel")
luckLabel.Size = UDim2.new(0.4, -8, 0, 34)
luckLabel.Position = UDim2.fromOffset(14, 12)
luckLabel.BackgroundTransparency = 1
luckLabel.Text = "Luck Multiplier:"
luckLabel.TextColor3 = ADMIN_THEME.Text
luckLabel.Font = Enum.Font.GothamBold
luckLabel.TextScaled = true
local luckLabelConstraint = Instance.new("UITextSizeConstraint", luckLabel)
luckLabelConstraint.MaxTextSize = 13
luckLabel.TextXAlignment = Enum.TextXAlignment.Left
luckLabel.Parent = settingsFrame

local luckInput = Instance.new("TextBox")
luckInput.Size = UDim2.new(0.53, -14, 0, 34)
luckInput.Position = UDim2.new(0.47, 0, 0, 12)
luckInput.BackgroundColor3 = ADMIN_THEME.Input
luckInput.TextColor3 = ADMIN_THEME.Green
luckInput.Font = Enum.Font.GothamBold
luckInput.TextScaled = true
local luckInputConstraint = Instance.new("UITextSizeConstraint", luckInput)
luckInputConstraint.MaxTextSize = 14
luckInput.Text = tostring(currentLuckMultiplier)
luckInput.Parent = settingsFrame
Instance.new("UICorner", luckInput).CornerRadius = UDim.new(0.25, 0)
local luckStroke = Instance.new("UIStroke")
luckStroke.Color = Color3.fromRGB(45, 45, 55)
luckStroke.Thickness = 1
luckStroke.Parent = luckInput

if not player:GetAttribute("AdminLuckMultiplier") then
	player:SetAttribute("AdminLuckMultiplier", currentLuckMultiplier)
end

luckInput.FocusLost:Connect(function()
	local num = tonumber(luckInput.Text)
	if num and num > 0 then
		currentLuckMultiplier = num
		luckInput.Text = tostring(num)
	else
		luckInput.Text = tostring(currentLuckMultiplier)
	end
	local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
	if adminEvent then
		adminEvent:FireServer("SetLuck", currentLuckMultiplier)
	end
end)

player:GetAttributeChangedSignal("AdminLuckMultiplier"):Connect(function()
	local val = player:GetAttribute("AdminLuckMultiplier") or 1
	currentLuckMultiplier = val
	luckInput.Text = tostring(val)
end)

-- Roll Speed Group
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.4, 0, 0, 30)
speedLabel.Position = UDim2.fromOffset(14, 58)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Roll Speed:"
speedLabel.TextColor3 = ADMIN_THEME.Text
speedLabel.Font = Enum.Font.GothamBold
speedLabel.TextScaled = true
local speedLabelConstraint = Instance.new("UITextSizeConstraint", speedLabel)
speedLabelConstraint.MaxTextSize = 13
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = settingsFrame

local speedContainer = Instance.new("Frame")
speedContainer.Size = UDim2.new(0.53, -14, 0, 30)
speedContainer.Position = UDim2.new(0.47, 0, 0, 58)
speedContainer.BackgroundTransparency = 1
speedContainer.Parent = settingsFrame

local speedLayout = Instance.new("UIListLayout")
speedLayout.FillDirection = Enum.FillDirection.Horizontal
speedLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
speedLayout.Padding = UDim.new(0.08, 0)
speedLayout.Parent = speedContainer

local speedOptions = {1, 2, 5, 10}
local speedBtns = {}
for i, speed in ipairs(speedOptions) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.21, 0, 1, 0)
	btn.BackgroundColor3 = (speed == currentRollSpeed) and ADMIN_THEME.Pink or ADMIN_THEME.Input
	btn.Text = speed.."x"
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	local btnConstraint = Instance.new("UITextSizeConstraint", btn)
	btnConstraint.MaxTextSize = 12
	btn.Parent = speedContainer
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0.25, 0)
	
	local speedBtnStroke = Instance.new("UIStroke")
	speedBtnStroke.Color = (speed == currentRollSpeed) and ADMIN_THEME.Pink or ADMIN_THEME.Stroke
	speedBtnStroke.Thickness = 1
	speedBtnStroke.Parent = btn
	
	speedBtns[speed] = {Btn = btn, Stroke = speedBtnStroke}
	applyHoverEffect(btn, 1.1)
	
	btn.MouseButton1Click:Connect(function()
		local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
		if adminEvent then
			adminEvent:FireServer("SetRollSpeed", speed)
		end
	end)
end

if not player:GetAttribute("AdminRollSpeedMultiplier") then
	player:SetAttribute("AdminRollSpeedMultiplier", currentRollSpeed)
end

player:GetAttributeChangedSignal("AdminRollSpeedMultiplier"):Connect(function()
	local val = player:GetAttribute("AdminRollSpeedMultiplier") or 1
	currentRollSpeed = val
	updateRollSpeedDisplay()
	for s, data in pairs(speedBtns) do
		local isActive = (s == currentRollSpeed)
		TweenService:Create(data.Btn, TweenInfo.new(0.2), {
			BackgroundColor3 = isActive and ADMIN_THEME.Pink or ADMIN_THEME.Input
		}):Play()
		TweenService:Create(data.Stroke, TweenInfo.new(0.2), {
			Color = isActive and ADMIN_THEME.Pink or ADMIN_THEME.Stroke
		}):Play()
	end
end)

-- 2. ITEM SPAWNER
createSectionHeader("Item Spawner", 20)

local spawnerFrame = Instance.new("Frame")
spawnerFrame.Size = UDim2.new(1, -8, 0, 120)
spawnerFrame.LayoutOrder = 21
spawnerFrame.Parent = body
styleCard(spawnerFrame)

local spawnInput = Instance.new("TextBox")
spawnInput.Size = UDim2.new(0.68, -18, 0, 38)
spawnInput.Position = UDim2.fromOffset(12, 12)
spawnInput.BackgroundColor3 = ADMIN_THEME.Input
spawnInput.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnInput.Font = Enum.Font.GothamMedium
spawnInput.TextScaled = true
local spawnInputConstraint = Instance.new("UITextSizeConstraint", spawnInput)
spawnInputConstraint.MaxTextSize = 13
spawnInput.PlaceholderText = "Type part name..."
spawnInput.PlaceholderColor3 = Color3.fromRGB(100, 100, 110)
spawnInput.Text = ""
spawnInput.Parent = spawnerFrame
Instance.new("UICorner", spawnInput).CornerRadius = UDim.new(0.25, 0)
local spawnInputStroke = Instance.new("UIStroke")
spawnInputStroke.Color = Color3.fromRGB(45, 45, 55)
spawnInputStroke.Thickness = 1
spawnInputStroke.Parent = spawnInput

local spawnBtn = Instance.new("TextButton")
spawnBtn.Size = UDim2.new(0.32, -18, 0, 38)
spawnBtn.Position = UDim2.new(0.68, 6, 0, 12)
spawnBtn.BackgroundColor3 = ADMIN_THEME.Green
spawnBtn.Text = "GIVE ITEM"
spawnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnBtn.Font = Enum.Font.GothamBold
spawnBtn.TextScaled = true
local spawnBtnConstraint = Instance.new("UITextSizeConstraint", spawnBtn)
spawnBtnConstraint.MaxTextSize = 13
spawnBtn.Parent = spawnerFrame
Instance.new("UICorner", spawnBtn).CornerRadius = UDim.new(0.25, 0)
local spawnBtnStroke = Instance.new("UIStroke")
spawnBtnStroke.Color = Color3.fromRGB(50, 230, 160)
spawnBtnStroke.Thickness = 1
spawnBtnStroke.Parent = spawnBtn
applyHoverEffect(spawnBtn, 1.05)

local spawnFeedback = Instance.new("TextLabel")
spawnFeedback.Size = UDim2.new(1, 0, 0, 20)
spawnFeedback.Position = UDim2.new(0, 0, 0, 88)
spawnFeedback.BackgroundTransparency = 1
spawnFeedback.Text = ""
spawnFeedback.TextColor3 = Color3.fromRGB(200, 200, 200)
spawnFeedback.Font = Enum.Font.GothamMedium
spawnFeedback.TextScaled = true
local spawnFeedbackConstraint = Instance.new("UITextSizeConstraint", spawnFeedback)
spawnFeedbackConstraint.MaxTextSize = 12
spawnFeedback.Parent = spawnerFrame

local spawnPreview = Instance.new("TextLabel")
spawnPreview.Size = UDim2.new(1, -24, 0, 22)
spawnPreview.Position = UDim2.fromOffset(12, 60)
spawnPreview.BackgroundColor3 = Color3.fromRGB(13, 18, 29)
spawnPreview.BackgroundTransparency = 0.12
spawnPreview.Text = "Search a part name to preview the match."
spawnPreview.TextColor3 = ADMIN_THEME.Muted
spawnPreview.Font = Enum.Font.GothamMedium
spawnPreview.TextSize = 11
spawnPreview.TextXAlignment = Enum.TextXAlignment.Center
spawnPreview.Parent = spawnerFrame
addCorner(spawnPreview, 9)
addStroke(spawnPreview, ADMIN_THEME.Stroke, 1, 0.55)

local function findAdminPart(queryText)
	local query = string.lower(queryText or "")
	if query == "" then return nil end
	local found = nil
	for _, part in ipairs(InventoryData.pcParts) do
		if string.find(string.lower(part.Name), query) then
			found = part
			break
		end
	end
	return found
end

local function updateSpawnPreview()
	local found = findAdminPart(spawnInput.Text)
	if found then
		spawnPreview.Text = "MATCH  •  " .. found.Name .. "  •  " .. found.Category .. "  •  1 in " .. formatAdminNumber(found.Chance)
		spawnPreview.TextColor3 = ADMIN_THEME.Green
	else
		spawnPreview.Text = spawnInput.Text == "" and "Search a part name to preview the match." or "No exact partial match found."
		spawnPreview.TextColor3 = spawnInput.Text == "" and ADMIN_THEME.Muted or ADMIN_THEME.Red
	end
end

local function giveSpawnerItem()
	local found = findAdminPart(spawnInput.Text)
	if not found then
		spawnFeedback.Text = "Item not found!"
		spawnFeedback.TextColor3 = Color3.fromRGB(255, 100, 100)
		task.delay(2, function() spawnFeedback.Text = "" end)
		return
	end

	if found then
		if getAdminRemote() then
			local var = (InventoryData.rollVariation and InventoryData.rollVariation()) or {Name = "Normal", IncomeMult = 1.0, RarityMult = 1.0, Color = Color3.fromRGB(255, 255, 255)}
			fireAdminCommand("GivePart", found.Name, var.Name)
			spawnFeedback.Text = "Added: " .. (var.Name ~= "Normal" and var.Name.." " or "") .. found.Name
			spawnFeedback.TextColor3 = Color3.fromRGB(100, 255, 100)
			showAdminToast("Item granted: " .. found.Name, true)
		else
			warn("[Admin] AdminEvent not found on server!")
		end
	end
	task.delay(2, function() spawnFeedback.Text = "" end)
end

spawnInput:GetPropertyChangedSignal("Text"):Connect(updateSpawnPreview)
spawnInput.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		giveSpawnerItem()
	end
end)
updateSpawnPreview()

spawnBtn.MouseButton1Click:Connect(function()
	giveSpawnerItem()
end)

-- 3. COIN MANAGER
createSectionHeader("Coin Manager", 30)

local coinsFrame = Instance.new("Frame")
coinsFrame.Size = UDim2.new(1, -8, 0, 96)
coinsFrame.LayoutOrder = 31
coinsFrame.Parent = body
styleCard(coinsFrame)

local coinInput = Instance.new("TextBox")
coinInput.Size = UDim2.new(0.55, -18, 0, 38)
coinInput.Position = UDim2.fromOffset(12, 12)
coinInput.BackgroundColor3 = ADMIN_THEME.Input
coinInput.TextColor3 = Color3.fromRGB(255, 215, 0) -- Gold text color
coinInput.Font = Enum.Font.GothamBold
coinInput.TextScaled = true
local coinInputConstraint = Instance.new("UITextSizeConstraint", coinInput)
coinInputConstraint.MaxTextSize = 13
coinInput.PlaceholderText = "1e99 or 1Dtg"
coinInput.PlaceholderColor3 = Color3.fromRGB(130, 110, 50)
coinInput.Text = "10000" -- Default amount
coinInput.Parent = coinsFrame
Instance.new("UICorner", coinInput).CornerRadius = UDim.new(0.25, 0)
local coinInputStroke = Instance.new("UIStroke")
coinInputStroke.Color = Color3.fromRGB(55, 45, 25)
coinInputStroke.Thickness = 1
coinInputStroke.Parent = coinInput

local coinBtn = Instance.new("TextButton")
coinBtn.Size = UDim2.new(0.45, -18, 0, 38)
coinBtn.Position = UDim2.new(0.55, 6, 0, 12)
coinBtn.BackgroundColor3 = ADMIN_THEME.Gold
coinBtn.Text = "ADD COINS"
coinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
coinBtn.Font = Enum.Font.GothamBold
coinBtn.TextScaled = true
local coinBtnConstraint = Instance.new("UITextSizeConstraint", coinBtn)
coinBtnConstraint.MaxTextSize = 12
coinBtn.Parent = coinsFrame
Instance.new("UICorner", coinBtn).CornerRadius = UDim.new(0.25, 0)
local coinBtnStroke = Instance.new("UIStroke")
coinBtnStroke.Color = Color3.fromRGB(255, 215, 0)
coinBtnStroke.Thickness = 1
coinBtnStroke.Parent = coinBtn
applyHoverEffect(coinBtn, 1.05)

-- Quick coin add buttons underneath
local quickCoinContainer = Instance.new("Frame")
quickCoinContainer.Size = UDim2.new(1, 0, 0, 25)
quickCoinContainer.Size = UDim2.new(1, -24, 0, 26)
quickCoinContainer.Position = UDim2.fromOffset(12, 59)
quickCoinContainer.BackgroundTransparency = 1
quickCoinContainer.Parent = coinsFrame

local quickCoinLayout = Instance.new("UIListLayout")
quickCoinLayout.FillDirection = Enum.FillDirection.Horizontal
quickCoinLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
quickCoinLayout.Padding = UDim.new(0.05, 0)
quickCoinLayout.Parent = quickCoinContainer

local quickOptions = {
	{Text = "+1Qi", Amount = 1e18},
	{Text = "+1No", Amount = 1e30},
	{Text = "+1Dtg", Amount = 1e99}
}

for _, opt in ipairs(quickOptions) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.3, 0, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(30, 25, 15)
	btn.Text = opt.Text
	btn.TextColor3 = Color3.fromRGB(255, 200, 50)
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	local quickBtnConstraint = Instance.new("UITextSizeConstraint", btn)
	quickBtnConstraint.MaxTextSize = 11
	btn.Parent = quickCoinContainer
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0.25, 0)
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(80, 65, 30)
	stroke.Thickness = 1
	stroke.Parent = btn
	
	applyHoverEffect(btn, 1.08)
	
	btn.MouseButton1Click:Connect(function()
		local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
		if adminEvent then
			adminEvent:FireServer("GiveCoins", opt.Amount)
			spawnFeedback.Text = "Added " .. opt.Text .. " Coins!"
			spawnFeedback.TextColor3 = Color3.fromRGB(255, 215, 0)
		end
		task.delay(2, function() spawnFeedback.Text = "" end)
	end)
end

coinBtn.MouseButton1Click:Connect(function()
	local amount = parseAdminAmount(coinInput.Text)
	if amount and amount > 0 and amount <= 1e99 then
		local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
		if adminEvent then
			adminEvent:FireServer("GiveCoins", amount)
			spawnFeedback.Text = "Added " .. formatAdminNumber(amount) .. " Coins!"
			spawnFeedback.TextColor3 = Color3.fromRGB(255, 215, 0)
		end
	else
		spawnFeedback.Text = "Invalid amount. Maximum: 1Dtg (1e99)"
		spawnFeedback.TextColor3 = Color3.fromRGB(255, 100, 100)
	end
	task.delay(2, function() spawnFeedback.Text = "" end)
end)

-- 3.5 REBIRTH COIN MANAGER
createSectionHeader("Rebirth Coins", 35)

local rcFrame = Instance.new("Frame")
rcFrame.Size = UDim2.new(1, -8, 0, 96)
rcFrame.LayoutOrder = 36
rcFrame.Parent = body
styleCard(rcFrame)

local rcInput = Instance.new("TextBox")
rcInput.Size = UDim2.new(0.55, -18, 0, 38)
rcInput.Position = UDim2.fromOffset(12, 12)
rcInput.BackgroundColor3 = ADMIN_THEME.Input
rcInput.TextColor3 = Color3.fromRGB(180, 100, 255) -- Purple text color
rcInput.Font = Enum.Font.GothamBold
rcInput.TextScaled = true
local rcInputConstraint = Instance.new("UITextSizeConstraint", rcInput)
rcInputConstraint.MaxTextSize = 13
rcInput.PlaceholderText = "1e99 or 1Dtg"
rcInput.PlaceholderColor3 = Color3.fromRGB(100, 70, 150)
rcInput.Text = "100" -- Default amount
rcInput.Parent = rcFrame
Instance.new("UICorner", rcInput).CornerRadius = UDim.new(0.25, 0)
local rcInputStroke = Instance.new("UIStroke")
rcInputStroke.Color = Color3.fromRGB(70, 40, 120)
rcInputStroke.Thickness = 1
rcInputStroke.Parent = rcInput

local rcBtn = Instance.new("TextButton")
rcBtn.Size = UDim2.new(0.45, -18, 0, 38)
rcBtn.Position = UDim2.new(0.55, 6, 0, 12)
rcBtn.BackgroundColor3 = ADMIN_THEME.Purple
rcBtn.Text = "GIVE X"
rcBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
rcBtn.Font = Enum.Font.GothamBold
rcBtn.TextScaled = true
local rcBtnConstraint = Instance.new("UITextSizeConstraint", rcBtn)
rcBtnConstraint.MaxTextSize = 12
rcBtn.Parent = rcFrame
Instance.new("UICorner", rcBtn).CornerRadius = UDim.new(0.25, 0)
local rcBtnStroke = Instance.new("UIStroke")
rcBtnStroke.Color = Color3.fromRGB(180, 100, 255)
rcBtnStroke.Thickness = 1
rcBtnStroke.Parent = rcBtn
applyHoverEffect(rcBtn, 1.05)

-- Quick RC add buttons underneath
local quickRCContainer = Instance.new("Frame")
quickRCContainer.Size = UDim2.new(1, 0, 0, 25)
quickRCContainer.Size = UDim2.new(1, -24, 0, 26)
quickRCContainer.Position = UDim2.fromOffset(12, 59)
quickRCContainer.BackgroundTransparency = 1
quickRCContainer.Parent = rcFrame

local quickRCLayout = Instance.new("UIListLayout")
quickRCLayout.FillDirection = Enum.FillDirection.Horizontal
quickRCLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
quickRCLayout.Padding = UDim.new(0.05, 0)
quickRCLayout.Parent = quickRCContainer

local quickRCOptions = {
	{Text = "+1Qa", Amount = 1e15},
	{Text = "+1No", Amount = 1e30},
	{Text = "+1Dtg", Amount = 1e99}
}

for _, opt in ipairs(quickRCOptions) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.3, 0, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(25, 15, 35)
	btn.Text = opt.Text
	btn.TextColor3 = Color3.fromRGB(200, 120, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	local quickBtnConstraint = Instance.new("UITextSizeConstraint", btn)
	quickBtnConstraint.MaxTextSize = 11
	btn.Parent = quickRCContainer
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0.25, 0)
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(80, 50, 120)
	stroke.Thickness = 1
	stroke.Parent = btn
	
	applyHoverEffect(btn, 1.08)
	
	btn.MouseButton1Click:Connect(function()
		local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
		if adminEvent then
			adminEvent:FireServer("GiveRC", opt.Amount)
			spawnFeedback.Text = "Added " .. opt.Text .. " Rebirth Coins!"
			spawnFeedback.TextColor3 = Color3.fromRGB(200, 120, 255)
		end
		task.delay(2, function() spawnFeedback.Text = "" end)
	end)
end

rcBtn.MouseButton1Click:Connect(function()
	local amount = parseAdminAmount(rcInput.Text)
	if amount and amount > 0 and amount <= 1e99 then
		local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
		if adminEvent then
			adminEvent:FireServer("GiveRC", amount)
			spawnFeedback.Text = "Added " .. formatAdminNumber(amount) .. " Rebirth Coins!"
			spawnFeedback.TextColor3 = Color3.fromRGB(200, 120, 255)
		end
	else
		spawnFeedback.Text = "Invalid amount. Maximum: 1Dtg (1e99)"
		spawnFeedback.TextColor3 = Color3.fromRGB(255, 100, 100)
	end
	task.delay(2, function() spawnFeedback.Text = "" end)
end)

-- 4. COMMANDS
createSectionHeader("Commands", 40)

local commandsFrame = Instance.new("Frame")
commandsFrame.Size = UDim2.new(1, -8, 0, 248)
commandsFrame.LayoutOrder = 41
commandsFrame.Parent = body
styleCard(commandsFrame)

local giveGodTierBtn = Instance.new("TextButton")
giveGodTierBtn.Size = UDim2.new(1, -24, 0, 44)
giveGodTierBtn.Position = UDim2.fromOffset(12, 12)
giveGodTierBtn.Text = "GIVE GOD-TIER PART"
giveGodTierBtn.Font = Enum.Font.GothamBold
giveGodTierBtn.TextScaled = true
local giveGodTierConstraint = Instance.new("UITextSizeConstraint", giveGodTierBtn)
giveGodTierConstraint.MaxTextSize = 13
giveGodTierBtn.Parent = commandsFrame
styleActionButton(giveGodTierBtn, ADMIN_THEME.Pink, ADMIN_THEME.Purple)
applyHoverEffect(giveGodTierBtn, 1.04)

local giveAllBtn = Instance.new("TextButton")
giveAllBtn.Size = UDim2.new(1, -24, 0, 44)
giveAllBtn.Position = UDim2.fromOffset(12, 68)
giveAllBtn.Text = "GIVE ALL PARTS"
giveAllBtn.Font = Enum.Font.GothamBold
giveAllBtn.TextScaled = true
local giveAllConstraint = Instance.new("UITextSizeConstraint", giveAllBtn)
giveAllConstraint.MaxTextSize = 13
giveAllBtn.Parent = commandsFrame
styleActionButton(giveAllBtn, ADMIN_THEME.Blue, ADMIN_THEME.Cyan)
applyHoverEffect(giveAllBtn, 1.04)

local wipeBtn = Instance.new("TextButton")
wipeBtn.Size = UDim2.new(1, -24, 0, 44)
wipeBtn.Position = UDim2.fromOffset(12, 124)
wipeBtn.Text = "WIPE INVENTORY"
wipeBtn.Font = Enum.Font.GothamBold
wipeBtn.TextScaled = true
local wipeBtnConstraint = Instance.new("UITextSizeConstraint", wipeBtn)
wipeBtnConstraint.MaxTextSize = 13
wipeBtn.Parent = commandsFrame
styleActionButton(wipeBtn, Color3.fromRGB(180, 48, 58), ADMIN_THEME.Red)
applyHoverEffect(wipeBtn, 1.04)

giveGodTierBtn.MouseButton1Click:Connect(function()
	local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
	if adminEvent then
		adminEvent:FireServer("GiveGodTierPart")
		spawnFeedback.Text = "GAVE GOD-TIER PART!"
		spawnFeedback.TextColor3 = Color3.fromRGB(255, 100, 255)
	end
	task.delay(3, function() spawnFeedback.Text = "" end)
end)

giveAllBtn.MouseButton1Click:Connect(function()
	local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
	if adminEvent then
		adminEvent:FireServer("GiveAllParts")
		spawnFeedback.Text = "GAVE ALL PARTS!"
		spawnFeedback.TextColor3 = Color3.fromRGB(100, 255, 100)
	end
	task.delay(3, function() spawnFeedback.Text = "" end)
end)

wipeBtn.MouseButton1Click:Connect(function()
	local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
	if adminEvent then
		adminEvent:FireServer("WipeInventory")
		spawnFeedback.Text = "INVENTORY WIPED!"
		spawnFeedback.TextColor3 = Color3.fromRGB(255, 100, 100)
	end
	task.delay(3, function() spawnFeedback.Text = "" end)
end)

local resetDataBtn = Instance.new("TextButton")
resetDataBtn.Size = UDim2.new(1, -24, 0, 56)
resetDataBtn.Position = UDim2.fromOffset(12, 180)
resetDataBtn.BackgroundColor3 = Color3.fromRGB(105, 25, 38)
resetDataBtn.Text = "DELETE PLAYER DATABASE\nCoins, upgrades, rebirths, luck and inventory"
resetDataBtn.TextColor3 = Color3.fromRGB(255, 225, 229)
resetDataBtn.Font = Enum.Font.GothamBold
resetDataBtn.TextScaled = true
resetDataBtn.TextWrapped = true
local resetDataConstraint = Instance.new("UITextSizeConstraint", resetDataBtn)
resetDataConstraint.MaxTextSize = 12
resetDataConstraint.MinTextSize = 9
resetDataBtn.Parent = commandsFrame
addCorner(resetDataBtn, 10)
addStroke(resetDataBtn, ADMIN_THEME.Red, 1.5, 0.15)
applyHoverEffect(resetDataBtn, 1.04)

local confirmOverlay = Instance.new("Frame")
confirmOverlay.Name = "DeleteConfirmation"
confirmOverlay.Size = UDim2.fromScale(1, 1)
confirmOverlay.BackgroundColor3 = Color3.fromRGB(3, 5, 10)
confirmOverlay.BackgroundTransparency = 0.12
confirmOverlay.Visible = false
confirmOverlay.ZIndex = 100
confirmOverlay.Parent = adminPanel
addCorner(confirmOverlay, 22)

local confirmCard = Instance.new("Frame")
confirmCard.Size = UDim2.new(1, -56, 0, 330)
confirmCard.AnchorPoint = Vector2.new(0.5, 0.5)
confirmCard.Position = UDim2.fromScale(0.5, 0.5)
confirmCard.BackgroundColor3 = Color3.fromRGB(20, 16, 27)
confirmCard.ZIndex = 101
confirmCard.Parent = confirmOverlay
addCorner(confirmCard, 18)
addStroke(confirmCard, ADMIN_THEME.Red, 2, 0.1)

local warningBadge = Instance.new("TextLabel")
warningBadge.Size = UDim2.fromOffset(58, 58)
warningBadge.AnchorPoint = Vector2.new(0.5, 0)
warningBadge.Position = UDim2.new(0.5, 0, 0, 24)
warningBadge.BackgroundColor3 = Color3.fromRGB(82, 24, 35)
warningBadge.Text = "!"
warningBadge.TextColor3 = Color3.fromRGB(255, 220, 224)
warningBadge.Font = Enum.Font.GothamBlack
warningBadge.TextSize = 34
warningBadge.ZIndex = 102
warningBadge.Parent = confirmCard
addCorner(warningBadge, 18)
addStroke(warningBadge, ADMIN_THEME.Red, 1.5, 0.2)

local confirmTitle = Instance.new("TextLabel")
confirmTitle.Size = UDim2.new(1, -32, 0, 32)
confirmTitle.Position = UDim2.fromOffset(16, 96)
confirmTitle.BackgroundTransparency = 1
confirmTitle.Text = "PERMANENT DATA DELETE"
confirmTitle.TextColor3 = ADMIN_THEME.Text
confirmTitle.Font = Enum.Font.GothamBlack
confirmTitle.TextSize = 19
confirmTitle.ZIndex = 102
confirmTitle.Parent = confirmCard

local confirmDescription = Instance.new("TextLabel")
confirmDescription.Size = UDim2.new(1, -44, 0, 58)
confirmDescription.Position = UDim2.fromOffset(22, 132)
confirmDescription.BackgroundTransparency = 1
confirmDescription.Text = "This erases coins, X coins, inventory, equipped parts, upgrades, rolls, rebirths and luck. Type DELETE below."
confirmDescription.TextColor3 = ADMIN_THEME.Muted
confirmDescription.Font = Enum.Font.GothamMedium
confirmDescription.TextSize = 12
confirmDescription.TextWrapped = true
confirmDescription.ZIndex = 102
confirmDescription.Parent = confirmCard

local confirmInput = Instance.new("TextBox")
confirmInput.Size = UDim2.new(1, -44, 0, 42)
confirmInput.Position = UDim2.fromOffset(22, 202)
confirmInput.BackgroundColor3 = ADMIN_THEME.Input
confirmInput.PlaceholderText = "TYPE DELETE"
confirmInput.PlaceholderColor3 = Color3.fromRGB(126, 91, 99)
confirmInput.Text = ""
confirmInput.TextColor3 = ADMIN_THEME.Text
confirmInput.Font = Enum.Font.GothamBold
confirmInput.TextSize = 14
confirmInput.ClearTextOnFocus = false
confirmInput.ZIndex = 102
confirmInput.Parent = confirmCard
addCorner(confirmInput, 10)
addStroke(confirmInput, ADMIN_THEME.Red, 1, 0.35)

local cancelDeleteBtn = Instance.new("TextButton")
cancelDeleteBtn.Size = UDim2.new(0.42, 0, 0, 42)
cancelDeleteBtn.Position = UDim2.new(0, 22, 1, -62)
cancelDeleteBtn.BackgroundColor3 = Color3.fromRGB(40, 44, 58)
cancelDeleteBtn.Text = "CANCEL"
cancelDeleteBtn.TextColor3 = ADMIN_THEME.Text
cancelDeleteBtn.Font = Enum.Font.GothamBold
cancelDeleteBtn.TextSize = 12
cancelDeleteBtn.ZIndex = 102
cancelDeleteBtn.Parent = confirmCard
addCorner(cancelDeleteBtn, 10)

local confirmDeleteBtn = Instance.new("TextButton")
confirmDeleteBtn.Size = UDim2.new(0.48, -22, 0, 42)
confirmDeleteBtn.Position = UDim2.new(0.52, 0, 1, -62)
confirmDeleteBtn.BackgroundColor3 = Color3.fromRGB(92, 39, 48)
confirmDeleteBtn.Text = "DELETE EVERYTHING"
confirmDeleteBtn.TextColor3 = Color3.fromRGB(176, 135, 143)
confirmDeleteBtn.Font = Enum.Font.GothamBold
confirmDeleteBtn.TextSize = 11
confirmDeleteBtn.AutoButtonColor = false
confirmDeleteBtn.ZIndex = 102
confirmDeleteBtn.Parent = confirmCard
addCorner(confirmDeleteBtn, 10)
local confirmDeleteStroke = addStroke(confirmDeleteBtn, Color3.fromRGB(110, 51, 62), 1, 0.25)

local function updateDeleteButton()
	local enabled = string.upper(confirmInput.Text) == "DELETE"
	confirmDeleteBtn.Active = enabled
	confirmDeleteBtn.BackgroundColor3 = enabled and ADMIN_THEME.Red or Color3.fromRGB(92, 39, 48)
	confirmDeleteBtn.TextColor3 = enabled and ADMIN_THEME.Text or Color3.fromRGB(176, 135, 143)
	confirmDeleteStroke.Color = enabled and Color3.fromRGB(255, 115, 128) or Color3.fromRGB(110, 51, 62)
end

confirmInput:GetPropertyChangedSignal("Text"):Connect(updateDeleteButton)

resetDataBtn.MouseButton1Click:Connect(function()
	confirmInput.Text = ""
	updateDeleteButton()
	confirmOverlay.Visible = true
	confirmCard.Size = UDim2.new(1, -56, 0, 280)
	TweenService:Create(confirmCard, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(1, -56, 0, 330)
	}):Play()
end)

cancelDeleteBtn.MouseButton1Click:Connect(function()
	confirmOverlay.Visible = false
end)

confirmDeleteBtn.MouseButton1Click:Connect(function()
	if string.upper(confirmInput.Text) ~= "DELETE" then return end
	local adminEvent = ReplicatedStorage:FindFirstChild("AdminEvent")
	if adminEvent then
		confirmDeleteBtn.Text = "DELETING..."
		confirmDeleteBtn.Active = false
		adminEvent:FireServer("DeleteDatabase", "DELETE")
	end
end)

local adminFeedback = ReplicatedStorage:FindFirstChild("AdminFeedback") or ReplicatedStorage:WaitForChild("AdminFeedback", 10)
if adminFeedback then
	adminFeedback.OnClientEvent:Connect(function(success, message)
		confirmDeleteBtn.Text = "DELETE EVERYTHING"
		confirmOverlay.Visible = false
		showAdminToast(message or (success and "DATABASE DELETED" or "DELETE FAILED"), success)
	end)
end

local isAdminOpen = false
adminToggleBtn.MouseButton1Click:Connect(function()
	isAdminOpen = not isAdminOpen
	if isAdminOpen then
		adminPanel.Visible = true
		TweenService:Create(adminPanel, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(1, -24, 0.5, 0)
		}):Play()
	else
		confirmOverlay.Visible = false
		local closeTween = TweenService:Create(adminPanel, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Position = UDim2.new(1, 500, 0.5, 0)
		})
		closeTween:Play()
		closeTween.Completed:Connect(function()
			if not isAdminOpen then adminPanel.Visible = false end
		end)
	end
end)

local function getRandomFakePart()
	local base = InventoryData.pcParts[math.random(1, #InventoryData.pcParts)]
	local playerLuck = player:GetAttribute("LuckMultiplier") or 1
	local totalLuck = currentLuckMultiplier * playerLuck * calculateTreeLuck()
	local var = (InventoryData and InventoryData.rollVariation and InventoryData.rollVariation(totalLuck)) or {Name = "Normal", IncomeMult = 1.0, RarityMult = 1.0, Color = Color3.fromRGB(255, 255, 255)}
	return {
		Name = base.Name,
		Chance = base.Chance,
		Category = base.Category,
		Variation = var,
		TotalChance = base.Chance * var.RarityMult
	}
end

local function updateBtnUI(btn, isON, textPrefix)
	if not btn then return end
	btn.ImageTransparency = isON and 0 or 0.5
	local txt = btn:FindFirstChildWhichIsA("TextLabel")
	if txt then
		txt.Text = textPrefix .. (isON and ": ON" or ": OFF")
		txt.TextColor3 = isON and Color3.fromRGB(50, 255, 50) or Color3.fromRGB(255, 255, 255)
	end
end

stopRollAutomationForReset = function()
	isAutoRolling = false
	isHideRoll = false
	updateBtnUI(autoRollBtn, false, "Auto")
	updateBtnUI(hideRollBtn, false, "Hide")
	if applyLiveRollMode then
		applyLiveRollMode(false)
	end
	if autoRollBtn then autoRollBtn.Visible = false end
	if hideRollBtn then hideRollBtn.Visible = false end
end

local function addHoverScale(btn)
	if not btn then return end
	local scale = btn:FindFirstChild("HoverScale") or Instance.new("UIScale")
	scale.Name = "HoverScale"
	scale.Scale = 1
	scale.Parent = btn
	local tInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	btn.MouseEnter:Connect(function() TweenService:Create(scale, tInfo, {Scale = 1.08}):Play() end)
	btn.MouseLeave:Connect(function() TweenService:Create(scale, tInfo, {Scale = 1}):Play() end)
end

local function setupMainUIConnections(mainUI)
	currentMainUI = mainUI
	rollBtn = mainUI:WaitForChild("RollButton", 15)
	rollSpeedIcon = mainUI:WaitForChild("Rollspeed", 15)
	autoRollBtn = mainUI:WaitForChild("AutoRollButton", 15)
	hideRollBtn = mainUI:WaitForChild("HideRollButton", 15)
	
	if rollSpeedIcon then
		rsText = rollSpeedIcon:FindFirstChild("RollSpeedInfoText") or rollSpeedIcon:FindFirstChildWhichIsA("TextLabel")
		origRsSize = rollSpeedIcon.Size
	end

	if rollBtn then
		local originalRollPos = rollBtn.Position
		local hoverTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		
		rollBtn.MouseEnter:Connect(function()
			local targetPos = UDim2.new(
				originalRollPos.X.Scale, originalRollPos.X.Offset, 
				originalRollPos.Y.Scale, originalRollPos.Y.Offset - 15
			)
			TweenService:Create(rollBtn, hoverTweenInfo, {Position = targetPos}):Play()
		end)
		
		rollBtn.MouseLeave:Connect(function()
			TweenService:Create(rollBtn, hoverTweenInfo, {Position = originalRollPos}):Play()
		end)

		rollBtn.MouseButton1Click:Connect(function()
			if isHideRoll then
				isHideRoll = false
				updateBtnUI(hideRollBtn, false, "Hide")
				if applyLiveRollMode then
					applyLiveRollMode(false)
				end
				return
			end

			if isAutoRolling then
				local wasAuto = isAutoRolling
				isAutoRolling = false
				isHideRoll = false
				updateBtnUI(autoRollBtn, false, "Auto")
				updateBtnUI(hideRollBtn, false, "Hide")
				if hideRollBtn then hideRollBtn.Visible = false end
				if applyLiveRollMode then
					applyLiveRollMode(false)
				end
				
				if wasAuto or isRolling then return end
			end

			playRollAnimation()
		end)
	end

	if autoRollBtn then
		updateBtnUI(autoRollBtn, isAutoRolling, "Auto")
		autoRollBtn.MouseButton1Click:Connect(function()
			if not player:GetAttribute("Upgrade_autoRoll") then
				warn("[RNG] Auto Roll is not unlocked yet! You must purchase it from the Upgrades menu.")
				return
			end
			
			isAutoRolling = not isAutoRolling
			updateBtnUI(autoRollBtn, isAutoRolling, "Auto")
			
			if not isAutoRolling then
				isHideRoll = false
				updateBtnUI(hideRollBtn, false, "Hide")
			end
			if applyLiveRollMode then
				applyLiveRollMode(isHideRoll)
			end

			if hideRollBtn and hasHideRollUnlocked then
				hideRollBtn.Visible = isAutoRolling
			end

			if isAutoRolling and not isRolling then
				playRollAnimation()
			end
		end)
		addHoverScale(autoRollBtn)
		autoRollBtn.Visible = false
	end

	if hideRollBtn then
		updateBtnUI(hideRollBtn, isHideRoll, "Hide")
		hideRollBtn.MouseButton1Click:Connect(function()
			isHideRoll = not isHideRoll
			updateBtnUI(hideRollBtn, isHideRoll, "Hide")
			if applyLiveRollMode then
				applyLiveRollMode(isHideRoll)
			end
		end)
		addHoverScale(hideRollBtn)
		hideRollBtn.Visible = false
	end

	updateRollSpeedDisplay()
end

playerGui.ChildAdded:Connect(function(child)
	if child.Name == "MainUI" then
		setupMainUIConnections(child)
	end
end)

local startMainUI = playerGui:FindFirstChild("MainUI")
if startMainUI then
	task.spawn(setupMainUIConnections, startMainUI)
end

local globalHiddenChildren = {}
local uiHiddenState = false

local function hideUIs()
	if uiHiddenState then return end
	uiHiddenState = true
	
	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Name ~= "TestRNG_GUI" then
			for _, child in ipairs(gui:GetChildren()) do
				if child:IsA("GuiObject") and child.Visible then
					if child.Name ~= "AutoRollButton" and child.Name ~= "HideRollButton" then
						child.Visible = false
						table.insert(globalHiddenChildren, child)
					end
				end
			end
		end
	end
	
	if adminPanel and adminPanel.Visible then
		adminPanel.Visible = false
		table.insert(globalHiddenChildren, adminPanel)
	end
	if adminToggleBtn and adminToggleBtn.Visible then
		adminToggleBtn.Visible = false
		table.insert(globalHiddenChildren, adminToggleBtn)
	end
end

local function restoreUIs()
	uiHiddenState = false
	
	for _, child in ipairs(globalHiddenChildren) do
		if child and child.Parent then
			child.Visible = true
		end
	end
	globalHiddenChildren = {}
end

applyLiveRollMode = function(shouldHide)
	local context = activeRollContext
	if not isRolling or not context then return end

	context.isHidden = shouldHide
	if context.setHidden then
		context.setHidden(shouldHide)
	end

	if context.mainContainer and context.mainContainer.Parent then
		context.mainContainer.Visible = true
	end
	if context.cinematicBg and context.cinematicBg.Parent then
		context.cinematicBg.Visible = not shouldHide
		if not shouldHide then
			context.cinematicBg.BackgroundTransparency = 0.2
		end
	end
	if context.speedLines and context.speedLines.Parent then
		context.speedLines.Visible = not shouldHide
		if not shouldHide then
			context.speedLines.ImageTransparency = 0.7
		end
	end
	if context.doubleRollText and context.doubleRollText.Parent then
		context.doubleRollText.Visible = not shouldHide
	end
	if context.allContainers then
		local scaleTarget = shouldHide and 0.45 or (context.normalScale or 1)
		local yTarget = shouldHide and 0.15 or 0.5
		for _, container in ipairs(context.allContainers) do
			if container.subContainer and container.subContainer.Parent then
				TweenService:Create(container.subContainer, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.new(container.subContainer.Position.X.Scale, 0, yTarget, 0),
				}):Play()
			end
			if container.uiScale and container.uiScale.Parent then
				TweenService:Create(container.uiScale, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Scale = scaleTarget,
				}):Play()
			end
		end
	end

	if shouldHide then
		restoreUIs()
	else
		hideUIs()
	end

	if shouldHide then
		if autoRollBtn then autoRollBtn.Visible = false end
		if hideRollBtn then hideRollBtn.Visible = false end
	else
		if autoRollBtn then autoRollBtn.Visible = player:GetAttribute("Upgrade_autoRoll") == true end
		if hideRollBtn and hasHideRollUnlocked then
			hideRollBtn.Visible = isAutoRolling
		end
	end
end

local function spawnConfetti()
	local colors = {
		Color3.fromRGB(255, 50, 50),   -- Red
		Color3.fromRGB(50, 255, 50),   -- Green
		Color3.fromRGB(50, 150, 255),  -- Blue
		Color3.fromRGB(255, 200, 50),  -- Yellow
		Color3.fromRGB(255, 100, 255), -- Pink
		Color3.fromRGB(50, 255, 255)   -- Cyan
	}
	
	for i = 1, 80 do
		task.spawn(function()
			task.wait(math.random() * 0.4) -- Stagger the spawn
			
			local particle = Instance.new("Frame")
			particle.Name = "Confetti"
			particle.Size = UDim2.new(0, math.random(8, 14), 0, math.random(8, 14))
			particle.Position = UDim2.new(math.random(), 0, -0.05, 0)
			particle.BackgroundColor3 = colors[math.random(#colors)]
			particle.BorderSizePixel = 0
			particle.Rotation = math.random(360)
			particle.Parent = testGui
			
			local corner = Instance.new("UICorner", particle)
			corner.CornerRadius = UDim.new(0.2, 0)
			
			local targetX = particle.Position.X.Scale + (math.random() * 0.2 - 0.1)
			local targetY = 1.05
			local duration = math.random(2.0, 3.5)
			
			local tInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
			
			local moveTween = TweenService:Create(particle, tInfo, {
				Position = UDim2.new(targetX, 0, targetY, 0),
				Rotation = particle.Rotation + math.random(360, 1080)
			})
			moveTween:Play()
			
			-- Fade out near bottom
			task.delay(duration - 0.5, function()
				if particle and particle.Parent then
					TweenService:Create(particle, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
				end
			end)
			
			moveTween.Completed:Connect(function()
				particle:Destroy()
			end)
		end)
	end
end

-- ============================================
-- DOUBLE ROLL TEST BUTONU
-- ============================================
local testDoubleRoll = false

local testDRBtn = Instance.new("TextButton")
testDRBtn.Size = UDim2.new(0, 150, 0, 40)
testDRBtn.Position = UDim2.new(0, 20, 0, 80)
testDRBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
testDRBtn.Text = "TEST: DOUBLE ROLL"
testDRBtn.TextColor3 = Color3.fromRGB(255,255,255)
testDRBtn.Font = Enum.Font.FredokaOne
testDRBtn.TextScaled = true
testDRBtn.ZIndex = 50
testDRBtn.Visible = RunService:IsStudio()
testDRBtn.Parent = testGui
Instance.new("UICorner", testDRBtn).CornerRadius = UDim.new(0.2, 0)

testDRBtn.MouseButton1Click:Connect(function()
	testDoubleRoll = not testDoubleRoll
	testDRBtn.BackgroundColor3 = testDoubleRoll and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
end)

-- ============================================
-- YENİ İKİLİ DESTEKLİ ROLL ANİMASYONU
-- ============================================
function playRollAnimation()
	if isRolling then return end 
	isRolling = true
	activeRollContext = nil

	if autoRollBtn and player:GetAttribute("Upgrade_autoRoll") then 
		autoRollBtn.Visible = not isHideRoll
	end
	if hideRollBtn and hasHideRollUnlocked then
		hideRollBtn.Visible = isAutoRolling and not isHideRoll
	end

	if isHideRoll then
		restoreUIs()
	else
		hideUIs()
	end

	local isDoubleRoll = false
	local winners = {}
	local totalLuck = currentLuckMultiplier * (player:GetAttribute("LuckMultiplier") or 1) * calculateTreeLuck()

	local rollRequestRemote = ReplicatedStorage:FindFirstChild("RollRequest")
	if not rollRequestRemote then
		warn("[TestRNGVisual] RollRequest remote missing; roll cancelled to avoid client-only inventory desync.")
		isRolling = false
		restoreUIs()
		return
	end
	if rollRequestRemote then
		local requestOk, item1, isDoubleRollServer, item2 = pcall(function()
			return rollRequestRemote:InvokeServer(testDoubleRoll)
		end)
		if not requestOk then
			warn("[TestRNGVisual] RollRequest failed: " .. tostring(item1))
			isRolling = false
			restoreUIs()
			return
		end
		if item1 then
			table.insert(winners, item1)
			isDoubleRoll = isDoubleRollServer == true
			if isDoubleRoll and item2 then
				table.insert(winners, item2)
			end
		else
			isRolling = false
			restoreUIs()
			return
		end
	else
		-- Offline / fallback behavior
		local baseRollCount = 1 -- Kullanıcının hali hazırda olan roll sayısı (varsayılan 1)
		local bonusRollChance = 0
		
		if player:GetAttribute("Upgrade_extraRollChance") then bonusRollChance = 3 end
		if player:GetAttribute("Upgrade_extraRollChance1") then bonusRollChance = 6 end
		if player:GetAttribute("Upgrade_extraRollChance2") then bonusRollChance = 10 end
		
		local hasBonusRoll = testDoubleRoll or (bonusRollChance > 0 and math.random(1, 100) <= bonusRollChance)
		isDoubleRoll = hasBonusRoll -- UI animasyonu için
		local rollCount = baseRollCount + (hasBonusRoll and 1 or 0)
		for i = 1, rollCount do
			local partsByChance = {}
			local chanceTiers = {}
			for _, part in ipairs(InventoryData.pcParts) do
				if not partsByChance[part.Chance] then
					partsByChance[part.Chance] = {}
					table.insert(chanceTiers, part.Chance)
				end
				table.insert(partsByChance[part.Chance], part)
			end
			table.sort(chanceTiers, function(a, b) return a > b end)

			local commonParts = partsByChance[chanceTiers[#chanceTiers]]
			local winnerBasePart = commonParts[math.random(1, #commonParts)]
			for _, chance in ipairs(chanceTiers) do
				if math.random() <= math.min(0.65, totalLuck / chance) then
					local tierParts = partsByChance[chance]
					winnerBasePart = tierParts[math.random(1, #tierParts)]
					break
				end
			end
			
			local winnerVar = (InventoryData and InventoryData.rollVariation and InventoryData.rollVariation(totalLuck)) or {Name = "Normal", IncomeMult = 1.0, RarityMult = 1.0, Color = Color3.fromRGB(255, 255, 255)}
			local winnerPart = {
				Name = winnerBasePart.Name, Chance = winnerBasePart.Chance, Category = winnerBasePart.Category,
				Variation = winnerVar, TotalChance = winnerBasePart.Chance * winnerVar.RarityMult
			}
			table.insert(winners, winnerPart)
		end
		
		if InventoryData then
			task.spawn(function()
				for idx, wPart in ipairs(winners) do
					pcall(function() InventoryData:addItem(wPart) end)
					task.wait(0.15)
				end
			end)
		end
	end

	local rollCount = #winners
	local currentRollWasHidden = isHideRoll

	if currentRollWasHidden then
		restoreUIs()
	else
		hideUIs()
	end
	
	local cinematicBg
	local speedLines
	local rollStatusText
	local rollProgressFill
	local cinematicAccent
	
	do
		cinematicBg = Instance.new(USE_CINEMATIC_ROLL_V2 and "CanvasGroup" or "Frame")
		cinematicBg.Name = "RollCinematicV2"
		cinematicBg.Size = UDim2.new(1, 0, 1, 0)
		cinematicBg.BackgroundColor3 = USE_CINEMATIC_ROLL_V2 and Color3.fromRGB(7, 11, 22) or Color3.fromRGB(0, 0, 0)
		cinematicBg.BackgroundTransparency = 1
		cinematicBg.ZIndex = -5
		cinematicBg.Parent = testGui

		if USE_CINEMATIC_ROLL_V2 then
			cinematicBg.GroupTransparency = 1

			local bgGradient = Instance.new("UIGradient")
			bgGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(7, 11, 22)),
				ColorSequenceKeypoint.new(0.48, Color3.fromRGB(14, 21, 38)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 10, 19)),
			})
			bgGradient.Rotation = 115
			bgGradient.Parent = cinematicBg

			local topRule = Instance.new("Frame")
			topRule.Size = UDim2.new(0.72, 0, 0, 1)
			topRule.AnchorPoint = Vector2.new(0.5, 0)
			topRule.Position = UDim2.new(0.5, 0, 0.185, 0)
			topRule.BackgroundColor3 = Color3.fromRGB(63, 142, 255)
			topRule.BackgroundTransparency = 0.45
			topRule.BorderSizePixel = 0
			topRule.Parent = cinematicBg
			local topRuleGradient = Instance.new("UIGradient")
			topRuleGradient.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2, 0),
				NumberSequenceKeypoint.new(0.8, 0),
				NumberSequenceKeypoint.new(1, 1),
			})
			topRuleGradient.Parent = topRule

			local eyebrow = Instance.new("TextLabel")
			eyebrow.Size = UDim2.new(0, 360, 0, 20)
			eyebrow.AnchorPoint = Vector2.new(0.5, 0)
			eyebrow.Position = UDim2.new(0.5, 0, 0.105, 0)
			eyebrow.BackgroundTransparency = 1
			eyebrow.Font = Enum.Font.GothamBold
			eyebrow.Text = "HARDWARE ACQUISITION"
			eyebrow.TextColor3 = Color3.fromRGB(117, 168, 255)
			eyebrow.TextSize = 13
			eyebrow.TextTransparency = 0.08
			eyebrow.Parent = cinematicBg

			rollStatusText = Instance.new("TextLabel")
			rollStatusText.Size = UDim2.new(0, 500, 0, 42)
			rollStatusText.AnchorPoint = Vector2.new(0.5, 0)
			rollStatusText.Position = UDim2.new(0.5, 0, 0.128, 0)
			rollStatusText.BackgroundTransparency = 1
			rollStatusText.Font = Enum.Font.GothamBold
			rollStatusText.Text = "SCANNING COMPONENTS"
			rollStatusText.TextColor3 = Color3.fromRGB(238, 244, 255)
			rollStatusText.TextSize = 25
			rollStatusText.Parent = cinematicBg

			local progressTrack = Instance.new("Frame")
			progressTrack.Size = UDim2.new(0, 240, 0, 4)
			progressTrack.AnchorPoint = Vector2.new(0.5, 0)
			progressTrack.Position = UDim2.new(0.5, 0, 0.178, 0)
			progressTrack.BackgroundColor3 = Color3.fromRGB(38, 49, 69)
			progressTrack.BorderSizePixel = 0
			progressTrack.Parent = cinematicBg
			Instance.new("UICorner", progressTrack).CornerRadius = UDim.new(1, 0)

			rollProgressFill = Instance.new("Frame")
			rollProgressFill.Size = UDim2.new(0, 0, 1, 0)
			rollProgressFill.BackgroundColor3 = Color3.fromRGB(71, 151, 255)
			rollProgressFill.BorderSizePixel = 0
			rollProgressFill.Parent = progressTrack
			Instance.new("UICorner", rollProgressFill).CornerRadius = UDim.new(1, 0)
			local fillGradient = Instance.new("UIGradient")
			fillGradient.Color = ColorSequence.new(Color3.fromRGB(61, 128, 255), Color3.fromRGB(98, 224, 255))
			fillGradient.Parent = rollProgressFill

			cinematicAccent = Instance.new("Frame")
			cinematicAccent.Size = UDim2.new(0, 180, 0, 2)
			cinematicAccent.AnchorPoint = Vector2.new(0.5, 1)
			cinematicAccent.Position = UDim2.new(0.5, 0, 0.89, 0)
			cinematicAccent.BackgroundColor3 = Color3.fromRGB(70, 145, 255)
			cinematicAccent.BackgroundTransparency = 0.2
			cinematicAccent.BorderSizePixel = 0
			cinematicAccent.Parent = cinematicBg
			Instance.new("UICorner", cinematicAccent).CornerRadius = UDim.new(1, 0)

			local footer = Instance.new("TextLabel")
			footer.Size = UDim2.new(0, 360, 0, 20)
			footer.AnchorPoint = Vector2.new(0.5, 1)
			footer.Position = UDim2.new(0.5, 0, 0.93, 0)
			footer.BackgroundTransparency = 1
			footer.Font = Enum.Font.GothamMedium
			footer.Text = "ANALYZING RARITY  •  VERIFYING MODIFIERS"
			footer.TextColor3 = Color3.fromRGB(115, 129, 153)
			footer.TextSize = 11
			footer.Parent = cinematicBg
		end
		
		speedLines = Instance.new("ImageLabel")
		speedLines.Size = UDim2.new(2, 0, 2, 0) 
		speedLines.AnchorPoint = Vector2.new(0.5, 0.5)
		speedLines.Position = UDim2.new(0.5, 0, 0.5, 0)
		speedLines.BackgroundTransparency = 1
		speedLines.Image = "rbxassetid://13220491845" 
		speedLines.ImageColor3 = Color3.fromRGB(200, 200, 200) 
		speedLines.ImageTransparency = 1
		speedLines.ZIndex = -4
		speedLines.Parent = cinematicBg
	end

	local doubleRollText
	if isDoubleRoll then
		doubleRollText = Instance.new("TextLabel")
		doubleRollText.Text = USE_CINEMATIC_ROLL_V2 and "DOUBLE ACQUISITION" or "BONUS ROLL!"
		doubleRollText.Font = USE_CINEMATIC_ROLL_V2 and Enum.Font.GothamBold or Enum.Font.FredokaOne
		doubleRollText.TextColor3 = USE_CINEMATIC_ROLL_V2 and Color3.fromRGB(255, 216, 112) or Color3.fromRGB(255, 215, 0)
		doubleRollText.TextScaled = not USE_CINEMATIC_ROLL_V2
		doubleRollText.TextSize = USE_CINEMATIC_ROLL_V2 and 12 or 14
		doubleRollText.BackgroundColor3 = Color3.fromRGB(42, 31, 16)
		doubleRollText.BackgroundTransparency = USE_CINEMATIC_ROLL_V2 and 0.08 or 1
		doubleRollText.Size = USE_CINEMATIC_ROLL_V2 and UDim2.new(0, 190, 0, 30) or UDim2.new(0.8, 0, 0, 100)
		doubleRollText.AnchorPoint = USE_CINEMATIC_ROLL_V2 and Vector2.new(0.5, 0) or Vector2.new(0, 0)
		doubleRollText.Position = USE_CINEMATIC_ROLL_V2 and UDim2.new(0.5, 0, 0.205, 0) or UDim2.new(0.1, 0, 0.1, 0)
		doubleRollText.ZIndex = 20
		doubleRollText.TextTransparency = 1
		doubleRollText.Parent = testGui
		
		local stroke = Instance.new("UIStroke")
		stroke.Color = USE_CINEMATIC_ROLL_V2 and Color3.fromRGB(151, 105, 39) or Color3.fromRGB(255, 100, 0)
		stroke.Transparency = USE_CINEMATIC_ROLL_V2 and 0.25 or 0
		stroke.Thickness = USE_CINEMATIC_ROLL_V2 and 1 or 4
		stroke.Parent = doubleRollText
		if USE_CINEMATIC_ROLL_V2 then
			Instance.new("UICorner", doubleRollText).CornerRadius = UDim.new(1, 0)
		end
		
		TweenService:Create(doubleRollText, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
	end

	local mainContainer = Instance.new("Frame")
	mainContainer.Size = UDim2.new(1, 0, 1, 0)
	mainContainer.BackgroundTransparency = 1
	mainContainer.Parent = testGui

	activeRollContext = {
		isHidden = currentRollWasHidden,
		mainContainer = mainContainer,
		cinematicBg = cinematicBg,
		speedLines = speedLines,
		doubleRollText = doubleRollText,
		setHidden = function(value)
			currentRollWasHidden = value
		end,
	}
	applyLiveRollMode(currentRollWasHidden)
	
	local allContainers = {}

	for cIdx = 1, rollCount do
		local winnerPart = winners[cIdx]
		local winnerRarityInfo = getRarityInfo(winnerPart.TotalChance)
		local textSize = TextService:GetTextSize(winnerPart.Name, 45, Enum.Font.FredokaOne, Vector2.new(1000, 45))
		local textWidth = math.min(textSize.X, 450)
		local arrowOffset = (textWidth / 2) + 20

		local subContainer = Instance.new("Frame")
		local widthScale = 0.9 / rollCount
		subContainer.Size = UDim2.new(widthScale, 0, 0.5, 0)
		local aspect = Instance.new("UIAspectRatioConstraint", subContainer)
		aspect.AspectRatio = 1
		subContainer.AnchorPoint = Vector2.new(0.5, 0.5) 
		
		local posX = (cIdx - 0.5) / rollCount
		
		subContainer.Position = UDim2.new(posX, 0, 0.5, 0)
		subContainer.BackgroundTransparency = 1 
		subContainer.Parent = mainContainer

		local uiScale = Instance.new("UIScale", subContainer)
		uiScale.Scale = 0.01 

		local scannerCard
		local scannerStroke
		if USE_CINEMATIC_ROLL_V2 then
			scannerCard = Instance.new("Frame")
			scannerCard.Name = "ScannerCard"
			scannerCard.Size = UDim2.new(0.82, 0, 0.9, 0)
			scannerCard.AnchorPoint = Vector2.new(0.5, 0.5)
			scannerCard.Position = UDim2.new(0.5, 0, 0.5, 0)
			scannerCard.BackgroundColor3 = Color3.fromRGB(12, 18, 31)
			scannerCard.BackgroundTransparency = 0.08
			scannerCard.BorderSizePixel = 0
			scannerCard.ZIndex = -2
			scannerCard.Parent = subContainer
			Instance.new("UICorner", scannerCard).CornerRadius = UDim.new(0, 22)

			scannerStroke = Instance.new("UIStroke")
			scannerStroke.Color = Color3.fromRGB(62, 91, 137)
			scannerStroke.Transparency = 0.28
			scannerStroke.Thickness = 1.5
			scannerStroke.Parent = scannerCard

			local cardGradient = Instance.new("UIGradient")
			cardGradient.Color = ColorSequence.new(Color3.fromRGB(20, 30, 49), Color3.fromRGB(8, 13, 24))
			cardGradient.Rotation = 90
			cardGradient.Parent = scannerCard

			local centerLine = Instance.new("Frame")
			centerLine.Size = UDim2.new(0.88, 0, 0, 1)
			centerLine.AnchorPoint = Vector2.new(0.5, 0.5)
			centerLine.Position = UDim2.new(0.5, 0, 0.5, -5)
			centerLine.BackgroundColor3 = Color3.fromRGB(90, 165, 255)
			centerLine.BackgroundTransparency = 0.35
			centerLine.BorderSizePixel = 0
			centerLine.ZIndex = 3
			centerLine.Parent = scannerCard

			local statusChip = Instance.new("TextLabel")
			statusChip.Size = UDim2.new(0, 92, 0, 24)
			statusChip.AnchorPoint = Vector2.new(0.5, 0)
			statusChip.Position = UDim2.new(0.5, 0, 0.045, 0)
			statusChip.BackgroundColor3 = Color3.fromRGB(21, 34, 55)
			statusChip.BackgroundTransparency = 0.08
			statusChip.Font = Enum.Font.GothamBold
			statusChip.Text = "SCANNING"
			statusChip.TextColor3 = Color3.fromRGB(117, 174, 255)
			statusChip.TextSize = 10
			statusChip.ZIndex = 4
			statusChip.Parent = scannerCard
			Instance.new("UICorner", statusChip).CornerRadius = UDim.new(1, 0)
		end

		local glow, winRays
		do
			local totalChance = winnerPart.TotalChance or winnerPart.Chance
			local isRare = totalChance >= (totalLuck * 1000)

			glow = Instance.new("ImageLabel")
			glow.Size = UDim2.new(0, 0, 0, 0) 
			glow.AnchorPoint = Vector2.new(0.5, 0.5)
			glow.Position = isRare and UDim2.new(0.5, 0, 0.48, 0) or UDim2.new(0.5, 0, 0.65, 0) 
			glow.BackgroundTransparency = 1
			glow.ImageTransparency = 1
			glow.Image = "rbxassetid://5028057053" 
			glow.ImageColor3 = winnerRarityInfo.Color 
			glow.ZIndex = 0
			glow.Parent = subContainer

			if isRare then
				winRays = Instance.new("ImageLabel")
				winRays.Size = UDim2.new(0, 0, 0, 0) 
				winRays.AnchorPoint = Vector2.new(0.5, 0.5)
				winRays.Position = UDim2.new(0.5, 0, 0.48, 0) 
				winRays.BackgroundTransparency = 1
				winRays.ImageTransparency = 1
				winRays.Image = "rbxassetid://232918622" 
				winRays.ImageColor3 = winnerRarityInfo.Color
				winRays.ZIndex = 0
				winRays.Parent = subContainer
			end
		end

		local leftSelector = Instance.new("Frame")
		leftSelector.Size = UDim2.new(0.25, 0, 0, 6)
		leftSelector.AnchorPoint = Vector2.new(1, 0.5)
		leftSelector.Position = UDim2.new(0.5, -(arrowOffset + 20), 0.5, -5) 
		leftSelector.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		leftSelector.BorderSizePixel = 0
		leftSelector.ZIndex = 5
		leftSelector.Parent = subContainer
		Instance.new("UICorner", leftSelector).CornerRadius = UDim.new(1, 0)
		local leftGrad = Instance.new("UIGradient", leftSelector)
		leftGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
		local leftGlow = leftSelector:Clone()
		leftGlow.Size = UDim2.new(1, 20, 0, 16)
		leftGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
		leftGlow.AnchorPoint = Vector2.new(0.5, 0.5)
		leftGlow.BackgroundTransparency = 0.6
		leftGlow.ZIndex = 4
		leftGlow.Parent = leftSelector

		local rightSelector = Instance.new("Frame")
		rightSelector.Size = UDim2.new(0.25, 0, 0, 6)
		rightSelector.AnchorPoint = Vector2.new(0, 0.5)
		rightSelector.Position = UDim2.new(0.5, (arrowOffset + 20), 0.5, -5)
		rightSelector.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		rightSelector.BorderSizePixel = 0
		rightSelector.ZIndex = 5
		rightSelector.Parent = subContainer
		Instance.new("UICorner", rightSelector).CornerRadius = UDim.new(1, 0)
		local rightGrad = Instance.new("UIGradient", rightSelector)
		rightGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
		local rightGlow = rightSelector:Clone()
		rightGlow.Size = UDim2.new(1, 20, 0, 16)
		rightGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
		rightGlow.AnchorPoint = Vector2.new(0.5, 0.5)
		rightGlow.BackgroundTransparency = 0.6
		rightGlow.ZIndex = 4
		rightGlow.Parent = rightSelector

		local reelWindow = Instance.new("Frame")
		reelWindow.Size = UDim2.new(1, 0, 1, 0)
		reelWindow.Position = UDim2.new(0, 0, 0, 0)
		reelWindow.BackgroundTransparency = 1
		reelWindow.ClipsDescendants = true
		reelWindow.Parent = subContainer

		local totalItems = 60 
		local winnerIndex = 5 
		local itemHeightScale = 0.5 
		local centerOffsetScale = 0.5 
		local targetStripYScale = centerOffsetScale - ((winnerIndex - 1) * itemHeightScale) - (itemHeightScale / 2)
		local startStripYScale = centerOffsetScale - ((totalItems - 1) * itemHeightScale) - (itemHeightScale / 2)

		local reelStrip = Instance.new("Frame")
		reelStrip.Size = UDim2.new(1, 0, totalItems * itemHeightScale, 0)
		reelStrip.Position = UDim2.new(0, 0, startStripYScale, 0)
		reelStrip.BackgroundTransparency = 1
		reelStrip.Parent = reelWindow

		local winnerVPF = nil

		for j = 1, totalItems do
			local partData = (j == winnerIndex) and winnerPart or getRandomFakePart()
			local totalChance = partData.TotalChance or partData.Chance
			local rarityInfo = getRarityInfo(totalChance)
			local varData = partData.Variation or {Name = "Normal", Color = Color3.fromRGB(255, 255, 255)}
			
			local displayName = (varData.Name == "Normal") and partData.Name or (string.upper(varData.Name) .. " " .. partData.Name)

			local item = Instance.new("Frame")
			item.Name = "Item_" .. j
			item.Size = UDim2.new(1, 0, 1 / totalItems, 0)
			item.Position = UDim2.new(0, 0, (j - 1) / totalItems, 0)
			item.BackgroundTransparency = 1 
			item.Parent = reelStrip
			
			local vpf = createViewportIcon(partData.Name, partData.Category)
			vpf.Size = UDim2.new(0.7, 0, 0.7, 0)
			vpf.AnchorPoint = Vector2.new(0.5, 0.5)
			vpf.Position = UDim2.new(0.5, 0, 0.46, 0) 
			vpf.ZIndex = -1 
			vpf.Parent = item
			if j == winnerIndex then winnerVPF = vpf end

			local textContainer = Instance.new("Frame")
			textContainer.Name = "TextContainer"
			textContainer.Size = UDim2.new(0.95, 0, 0.28, 0)
			textContainer.Position = UDim2.new(0.5, 0, 0.85, 0)
			textContainer.AnchorPoint = Vector2.new(0.5, 0.5)
			textContainer.BackgroundTransparency = 1
			textContainer.Parent = item

			local listLayout = Instance.new("UIListLayout")
			listLayout.FillDirection = Enum.FillDirection.Vertical
			listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			listLayout.Padding = UDim.new(0.015, 0)
			listLayout.Parent = textContainer

			local nameText = Instance.new("TextLabel")
			nameText.Size = UDim2.new(1, 0, 0.36, 0)
			nameText.BackgroundTransparency = 1
			nameText.Font = USE_CINEMATIC_ROLL_V2 and Enum.Font.GothamBold or Enum.Font.FredokaOne
			nameText.TextScaled = true
			nameText.Text = displayName
			nameText.TextColor3 = (varData.Name == "Normal") and Color3.fromRGB(255, 255, 255) or varData.Color
			nameText.TextStrokeTransparency = USE_CINEMATIC_ROLL_V2 and 0.72 or 0
			nameText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			nameText.Parent = textContainer
			Instance.new("UITextSizeConstraint", nameText).MaxTextSize = 22
			
			local rarityLabel = Instance.new("TextLabel")
			rarityLabel.Size = UDim2.new(1, 0, 0.28, 0)
			rarityLabel.BackgroundTransparency = 1
			rarityLabel.Font = USE_CINEMATIC_ROLL_V2 and Enum.Font.GothamMedium or Enum.Font.FredokaOne
			rarityLabel.TextScaled = true
			rarityLabel.Text = rarityInfo.Title
			rarityLabel.TextColor3 = rarityInfo.Color
			rarityLabel.TextStrokeTransparency = USE_CINEMATIC_ROLL_V2 and 0.78 or 0
			rarityLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			rarityLabel.Parent = textContainer
			Instance.new("UITextSizeConstraint", rarityLabel).MaxTextSize = 16
			
			local varLabel = Instance.new("TextLabel")
			varLabel.Size = UDim2.new(1, 0, 0.26, 0)
			varLabel.BackgroundTransparency = 1
			varLabel.Font = USE_CINEMATIC_ROLL_V2 and Enum.Font.GothamBold or Enum.Font.FredokaOne
			varLabel.TextScaled = true
			if varData.Name == "Normal" then
				varLabel.Visible = false
			else
				varLabel.Text = string.upper(varData.Name)
				varLabel.TextColor3 = varData.Color
				varLabel.Visible = true
			end
			varLabel.TextStrokeTransparency = USE_CINEMATIC_ROLL_V2 and 0.8 or 0
			varLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			varLabel.Parent = textContainer
			Instance.new("UITextSizeConstraint", varLabel).MaxTextSize = 14
		end

		local flash = Instance.new("ImageLabel")
		flash.Size = UDim2.new(3, 0, 3, 0)
		flash.Position = UDim2.new(0.5, 0, 0.5, 0)
		flash.AnchorPoint = Vector2.new(0.5, 0.5)
		flash.Image = "rbxassetid://1311283296"
		flash.ImageColor3 = Color3.fromRGB(255, 255, 255)
		flash.BackgroundTransparency = 1
		flash.ImageTransparency = 1
		flash.ZIndex = 10
		flash.Parent = subContainer

		table.insert(allContainers, {
			uiScale = uiScale, glow = glow, winRays = winRays, flash = flash, subContainer = subContainer,
			scannerCard = scannerCard, scannerStroke = scannerStroke,
			leftSelector = leftSelector, rightSelector = rightSelector,
			leftGlow = leftGlow, rightGlow = rightGlow,
			reelStrip = reelStrip, targetStripYScale = targetStripYScale, itemHeightScale = itemHeightScale,
			winnerPart = winnerPart, winnerRarityInfo = winnerRarityInfo, arrowOffset = arrowOffset, winnerVPF = winnerVPF, winnerIndex = winnerIndex
		})
	end

	local targetScale = (rollCount == 2) and 0.85 or 1.0
	activeRollContext.allContainers = allContainers
	activeRollContext.normalScale = targetScale
	applyLiveRollMode(currentRollWasHidden)
	
	if not currentRollWasHidden then
		if USE_CINEMATIC_ROLL_V2 then
			TweenService:Create(cinematicBg, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 0.04,
				GroupTransparency = 0,
			}):Play()
			TweenService:Create(speedLines, TweenInfo.new(0.5), {ImageTransparency = 0.9}):Play()
		else
			TweenService:Create(cinematicBg, TweenInfo.new(0.5), {BackgroundTransparency = 0.2}):Play()
			TweenService:Create(speedLines, TweenInfo.new(0.5), {ImageTransparency = 0.7}):Play()
		end
		local speedLinesRotation = TweenService:Create(speedLines, TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360})
		speedLinesRotation:Play()
	end

	local popInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local rollDuration = 6.0 / calculateTotalRollSpeed()
	local rollInfo = TweenInfo.new(rollDuration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	if rollProgressFill then
		TweenService:Create(rollProgressFill, TweenInfo.new(rollDuration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 1, 0),
		}):Play()
	end

	local completedCount = 0

	for _, c in ipairs(allContainers) do
		local initialScale = currentRollWasHidden and 0.45 or targetScale
		TweenService:Create(c.uiScale, popInfo, {Scale = initialScale}):Play()
		local rollTween = TweenService:Create(c.reelStrip, rollInfo, {Position = UDim2.new(0, 0, c.targetStripYScale, 0)})
		
		local lastCenterIndex = nil
		local originalLeftPos = c.leftSelector.Position
		local originalRightPos = c.rightSelector.Position
		local RunService = game:GetService("RunService")
		
		local connection
		connection = RunService.RenderStepped:Connect(function()
			if not c.reelStrip or not c.reelStrip.Parent then
				if connection then connection:Disconnect() end return
			end
			local currentYScale = c.reelStrip.Position.Y.Scale
			local centerIndex = math.floor((0.5 - currentYScale) / c.itemHeightScale) + 1
			if centerIndex ~= lastCenterIndex then
				lastCenterIndex = centerIndex
				if not currentRollWasHidden then
					local distance = math.abs(c.targetStripYScale - currentYScale)
					local totalDistance = math.max(math.abs(c.targetStripYScale), 0.001)
					playRollTick(1 - math.clamp(distance / totalDistance, 0, 1))
				end
				c.leftSelector.Rotation = 8
				c.leftSelector.Position = originalLeftPos + UDim2.new(0, 0, 0, 3)
				c.rightSelector.Rotation = -8
				c.rightSelector.Position = originalRightPos + UDim2.new(0, 0, 0, 3)
				TweenService:Create(c.leftSelector, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Rotation = 0, Position = originalLeftPos}):Play()
				TweenService:Create(c.rightSelector, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Rotation = 0, Position = originalRightPos}):Play()
			end
		end)
		
		rollTween:Play()
		rollTween.Completed:Connect(function()
			if connection then connection:Disconnect(); connection = nil end
			if not currentRollWasHidden then
				playRollStop()
			end

			local chanceLog = math.log10(math.max(10, c.winnerPart.Chance))
			local intensity = 1 + math.max(0, (chanceLog - 2) * 0.25)
			if c.winnerPart.Variation.Name == "Overclocked" then intensity = intensity * 1.5 end
			if c.winnerPart.Variation.Name == "Modded" then intensity = intensity * 2.5 end

			for _, child in ipairs(c.reelStrip:GetChildren()) do
				if child:IsA("Frame") and child.Name ~= ("Item_" .. c.winnerIndex) then
					child.Visible = false
				end
			end

			local effectColor = (c.winnerPart.Variation.Name ~= "Normal") and c.winnerPart.Variation.Color or c.winnerRarityInfo.Color
			if USE_CINEMATIC_ROLL_V2 then
				if rollStatusText then
					rollStatusText.Text = rollCount > 1 and "COMPONENTS ACQUIRED" or "COMPONENT ACQUIRED"
					rollStatusText.TextColor3 = effectColor
				end
				if cinematicAccent then
					TweenService:Create(cinematicAccent, TweenInfo.new(0.25), {
						BackgroundColor3 = effectColor,
						Size = UDim2.new(0, 300, 0, 3),
					}):Play()
				end
				if c.scannerStroke then
					TweenService:Create(c.scannerStroke, TweenInfo.new(0.3), {
						Color = effectColor,
						Transparency = 0.02,
						Thickness = 2.5,
					}):Play()
				end
				if c.scannerCard then
					TweenService:Create(c.scannerCard, TweenInfo.new(0.3), {
						BackgroundTransparency = 0,
					}):Play()
				end
			end
			if c.winnerVPF then
				TweenService:Create(c.winnerVPF, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0.85, 0, 0.85, 0)}):Play()
			end

			if not currentRollWasHidden then
				local lineTransparency = math.clamp(0.8 - (0.2 * intensity), 0.1, 0.6)
				TweenService:Create(speedLines, TweenInfo.new(0.2), {ImageTransparency = lineTransparency, ImageColor3 = effectColor}):Play()
				
				c.flash.ImageColor3 = effectColor
				c.flash.ImageTransparency = math.clamp(1 - (0.3 * intensity), 0, 0.8)
				TweenService:Create(c.flash, TweenInfo.new(0.6 * intensity), {ImageTransparency = 1}):Play()
				
				local isRare = (c.winnerPart.TotalChance or c.winnerPart.Chance) >= (totalLuck * 1000)
				if isRare then task.spawn(spawnConfetti) end

				if c.glow then
					if isRare then c.glow.Visible = false else
						c.glow.Visible = true
						c.glow.ImageColor3 = effectColor
						local targetGlowTrans = math.clamp(0.85 - (0.05 * intensity), 0.7, 0.95)
						TweenService:Create(c.glow, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {ImageTransparency = targetGlowTrans, Size = UDim2.new(0.80, 0, 0.30, 0)}):Play()
						TweenService:Create(c.glow, TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()
					end
				end

				if isRare and c.winRays then
					c.winRays.ImageColor3 = effectColor
					TweenService:Create(c.winRays, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {ImageTransparency = 0.95, Size = UDim2.new(0.6, 0, 0.6, 0)}):Play()
					TweenService:Create(c.winRays, TweenInfo.new(12, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = -360}):Play()
				end
			end

			c.leftSelector.BackgroundColor3 = effectColor
			c.leftGlow.BackgroundColor3 = effectColor
			c.rightSelector.BackgroundColor3 = effectColor
			c.rightGlow.BackgroundColor3 = effectColor
			TweenService:Create(c.leftSelector, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -c.arrowOffset, 0.5, -5), Rotation = 0}):Play()
			TweenService:Create(c.rightSelector, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, c.arrowOffset, 0.5, -5), Rotation = 0}):Play()

			local resultBaseScale = currentRollWasHidden and 0.45 or targetScale
			local squishScale = resultBaseScale * (1 - (0.05 * intensity))
			local popScale = resultBaseScale * (1 + (0.15 * intensity))
			local settleScale = resultBaseScale * (1 + (0.05 * intensity))
			
			local impactPop1 = TweenService:Create(c.uiScale, TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Scale = squishScale})
			local impactPop2 = TweenService:Create(c.uiScale, TweenInfo.new(0.3, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {Scale = popScale})
			local impactPop3 = TweenService:Create(c.uiScale, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Scale = settleScale})
			impactPop1:Play()
			impactPop1.Completed:Connect(function() impactPop2:Play(); impactPop2.Completed:Connect(function() impactPop3:Play() end) end)
			
			TweenService:Create(c.subContainer, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				Position = UDim2.new(c.subContainer.Position.X.Scale, 0, currentRollWasHidden and 0.15 or 0.5, -10 * intensity)
			}):Play()
			
			completedCount = completedCount + 1
			if completedCount == rollCount then
				local displayTime = 4.5 / calculateTotalRollSpeed()
				task.delay(displayTime, function()
					if doubleRollText then TweenService:Create(doubleRollText, popInfo, {TextTransparency = 1}):Play() end
					for _, ct in ipairs(allContainers) do
						local outTween = TweenService:Create(ct.uiScale, popInfo, {Scale = 0.01}) 
						outTween:Play()
						TweenService:Create(ct.leftSelector, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
						TweenService:Create(ct.leftGlow, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
						TweenService:Create(ct.rightSelector, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
						TweenService:Create(ct.rightGlow, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
					end
					
					if not currentRollWasHidden then
						if USE_CINEMATIC_ROLL_V2 then
							TweenService:Create(cinematicBg, TweenInfo.new(0.3), {
								BackgroundTransparency = 1,
								GroupTransparency = 1,
							}):Play()
						else
							TweenService:Create(cinematicBg, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
						end
					end
					
					task.wait(0.4)
					if doubleRollText then doubleRollText:Destroy() end
					if cinematicBg then cinematicBg:Destroy() end
					mainContainer:Destroy() 
					activeRollContext = nil
					isRolling = false 
					
					if not isAutoRolling then
						if autoRollBtn then autoRollBtn.Visible = false end
						if hideRollBtn then hideRollBtn.Visible = false end
						restoreUIs()
					else
						task.wait(currentRollWasHidden and 0.05 or 0.1)
						playRollAnimation()
					end
				end)
			end
		end)
	end
end
