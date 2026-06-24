--[[
	UpgradesMenu - Slime RNG tarzı altıgen (hexagon) yetenek ağacı
	- Satın alınan özellikler artık OYUNA BİLDİRİLİYOR (Attribute ile)
	- İkonlar ve yazılar orijinal ortalanmış konumuna alındı.
	- Yazılara okunabilirliği artırmak için FredokaOne + kalın yuvarlak siyah kenarlık (UIStroke) eklendi.
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local UpgradeNodes = require(script.Parent:WaitForChild("UpgradeNodes"))

-- ============================================
-- SAYI FORMATLAMA (K, M, B)
-- ============================================
local suffixes = {
	"K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No",
	"Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod",
	"Vg", "Uvg", "Dvg", "Tvg", "Qavg", "Qivg", "Sxvg", "Spvg", "Ocvg", "Novg",
	"Tg", "Utg", "Dtg"
}

local function formatNumber(n)
	if type(n) ~= "number" then return "0" end
	local sign = n < 0 and "-" or ""
	local absN = math.abs(n)
	if absN < 1000 then
		return sign .. (absN % 1 == 0 and tostring(absN) or string.format("%.1f", absN))
	end
	local index = math.floor(math.log10(absN) / 3)
	if index > #suffixes then
		return sign .. string.format("%.2e", absN):gsub("e%+", "e")
	end
	local divisor = 10 ^ (index * 3)
	local formatted = string.format("%.1f", absN / divisor)
	if formatted:sub(-2) == ".0" then
		formatted = formatted:sub(1, -3)
	end
	return sign .. formatted .. suffixes[index]
end

-- ============================================
-- GÖRSEL SABİTLER 
-- ============================================
local HEX_SIZE = 0.07142857142857142
local HEX_SCALE = 0.66
local HEX_IMAGE_RATIO = 1.5151515151515151
local ASPECT_RATIO = 1.86799501867995

local HEX_BLUE  = "rbxassetid://125848145845587"
local HEX_BLACK = "rbxassetid://127271823919078"
local HEX_BLANK = "rbxassetid://79923053998398"
local COIN_ICON = "rbxassetid://118920528823059"

local softClickSound = Instance.new("Sound")
softClickSound.Name = "HexagonSoftClick"
softClickSound.SoundId = "rbxassetid://18202483174"
softClickSound.Volume = 0.8
softClickSound.Parent = SoundService

-- ============================================
-- ANA EKRAN GUI & ÜST PARA BARI
-- ============================================
local upgradesUI = Instance.new("ScreenGui")
upgradesUI.Name = "UpgradesMenu"
upgradesUI.ResetOnSpawn = false
upgradesUI.Enabled = false
upgradesUI.DisplayOrder = 10
upgradesUI.Parent = pg

local bgBlur = Instance.new("BlurEffect")
bgBlur.Name = "UpgradesMenuBlur"
bgBlur.Size = 0
bgBlur.Parent = Lighting

local background = Instance.new("ImageButton")
background.Name = "Background"
background.Size = UDim2.fromScale(1, 1)
background.BackgroundTransparency = 1
background.AutoButtonColor = false
background.Parent = upgradesUI

-- PARA GÖSTERGESİ 
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.fromOffset(300, 60)
topBar.Position = UDim2.new(0.5, 0, 0, 20)
topBar.AnchorPoint = Vector2.new(0.5, 0)
topBar.BackgroundTransparency = 1 
topBar.ZIndex = 20
topBar.Parent = upgradesUI

local coinIconTop = Instance.new("ImageLabel")
coinIconTop.Size = UDim2.fromOffset(50, 50)
coinIconTop.Position = UDim2.fromOffset(0, 5)
coinIconTop.BackgroundTransparency = 1
coinIconTop.Image = COIN_ICON
coinIconTop.ZIndex = 21
coinIconTop.Parent = topBar

local coinTextTop = Instance.new("TextLabel")
coinTextTop.Size = UDim2.new(1, -60, 1, 0)
coinTextTop.Position = UDim2.fromOffset(60, 0)
coinTextTop.BackgroundTransparency = 1
coinTextTop.Font = Enum.Font.FredokaOne
coinTextTop.TextSize = 36 
coinTextTop.TextColor3 = Color3.fromRGB(255, 255, 255)
coinTextTop.TextXAlignment = Enum.TextXAlignment.Left
coinTextTop.ZIndex = 21
coinTextTop.Parent = topBar

local coinTextStroke = Instance.new("UIStroke")
coinTextStroke.Thickness = 3
coinTextStroke.Parent = coinTextTop

local contentFrame = Instance.new("Frame")
contentFrame.Name = "UpgradeContent"
contentFrame.Size = UDim2.fromScale(1, 1)
contentFrame.Position = UDim2.fromScale(0.5, 0.5)
contentFrame.AnchorPoint = Vector2.new(0.5, 0.5)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = upgradesUI

local contentScale = Instance.new("UIScale")
contentScale.Scale = 1
contentScale.Parent = contentFrame

local tilesFrame = Instance.new("Frame")
tilesFrame.Name = "TilesContainer"
tilesFrame.Position = UDim2.fromScale(0.5, 0.5)
tilesFrame.AnchorPoint = Vector2.new(0.5, 0.5)
tilesFrame.BackgroundTransparency = 1
tilesFrame.Parent = contentFrame

local aspect = Instance.new("UIAspectRatioConstraint")
aspect.AspectRatio = ASPECT_RATIO
aspect.Parent = tilesFrame

local zoomLevel = 3.5
local minZoom = 1.5
local maxZoom = 5.0

local function applyZoom()
	tilesFrame.Size = UDim2.fromScale(zoomLevel, zoomLevel)
end
applyZoom()

local panOffset = UDim2.fromScale(0, 0)
local isDragging = false
local dragStart = nil
local isMoving = false

-- ============================================
-- TOOLTIP (HOVER INFO)
-- ============================================
local tooltip = Instance.new("Frame")
tooltip.Name = "HoverInfo"
tooltip.Size = UDim2.fromOffset(360, 190) 
tooltip.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
tooltip.Visible = false
tooltip.ZIndex = 30
tooltip.Parent = upgradesUI

local tooltipCorner = Instance.new("UICorner")
tooltipCorner.CornerRadius = UDim.new(0, 12)
tooltipCorner.Parent = tooltip

local tooltipStroke = Instance.new("UIStroke")
tooltipStroke.Color = Color3.fromRGB(0, 0, 0)
tooltipStroke.Thickness = 4
tooltipStroke.Parent = tooltip

local ttName = Instance.new("TextLabel")
ttName.Size = UDim2.new(1, -20, 0, 36)
ttName.Position = UDim2.fromOffset(10, 12)
ttName.BackgroundTransparency = 1
ttName.Font = Enum.Font.FredokaOne
ttName.TextSize = 30
ttName.TextColor3 = Color3.fromRGB(255, 255, 255)
ttName.TextWrapped = true
ttName.ZIndex = 31
ttName.Parent = tooltip

local ttNameStroke = Instance.new("UIStroke")
ttNameStroke.Thickness = 2
ttNameStroke.Parent = ttName

local ttDesc = Instance.new("TextLabel")
ttDesc.Size = UDim2.new(1, -20, 0, 60)
ttDesc.Position = UDim2.fromOffset(10, 52)
ttDesc.BackgroundTransparency = 1
ttDesc.Font = Enum.Font.FredokaOne
ttDesc.TextSize = 24
ttDesc.TextColor3 = Color3.fromRGB(240, 240, 240)
ttDesc.TextWrapped = true
ttDesc.ZIndex = 31
ttDesc.Parent = tooltip

local ttDescStroke = Instance.new("UIStroke")
ttDescStroke.Thickness = 1.5
ttDescStroke.Parent = ttDesc

local ttPriceContainer = Instance.new("Frame")
ttPriceContainer.Size = UDim2.new(1, -20, 0, 36)
ttPriceContainer.Position = UDim2.fromOffset(10, 115)
ttPriceContainer.BackgroundTransparency = 1
ttPriceContainer.ZIndex = 31
ttPriceContainer.Parent = tooltip

local ttListLayout = Instance.new("UIListLayout")
ttListLayout.FillDirection = Enum.FillDirection.Horizontal
ttListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ttListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ttListLayout.Padding = UDim.new(0, 8)
ttListLayout.Parent = ttPriceContainer

local ttPriceIcon = Instance.new("ImageLabel")
ttPriceIcon.Size = UDim2.fromOffset(32, 32)
ttPriceIcon.BackgroundTransparency = 1
ttPriceIcon.Image = COIN_ICON
ttPriceIcon.ZIndex = 31
ttPriceIcon.LayoutOrder = 1
ttPriceIcon.Parent = ttPriceContainer

local ttPriceText = Instance.new("TextLabel")
ttPriceText.AutomaticSize = Enum.AutomaticSize.X
ttPriceText.Size = UDim2.fromScale(0, 1)
ttPriceText.BackgroundTransparency = 1
ttPriceText.Font = Enum.Font.FredokaOne
ttPriceText.TextSize = 30 
ttPriceText.TextColor3 = Color3.fromRGB(255, 255, 255)
ttPriceText.ZIndex = 31
ttPriceText.LayoutOrder = 2
ttPriceText.Parent = ttPriceContainer

local ttPriceStroke = Instance.new("UIStroke")
ttPriceStroke.Thickness = 2
ttPriceStroke.Parent = ttPriceText

local ttStatus = Instance.new("TextLabel")
ttStatus.Size = UDim2.fromOffset(250, 30)
ttStatus.AnchorPoint = Vector2.new(0.5, 0.5)
ttStatus.Position = UDim2.new(0.5, 0, 1, -22)
ttStatus.BackgroundTransparency = 1
ttStatus.Font = Enum.Font.FredokaOne
ttStatus.TextSize = 26 
ttStatus.ZIndex = 31
ttStatus.Parent = tooltip

local ttStatusStroke = Instance.new("UIStroke")
ttStatusStroke.Thickness = 2
ttStatusStroke.Parent = ttStatus

-- ============================================
-- PAN & ZOOM KONTROL
-- ============================================
UserInputService.InputBegan:Connect(function(input, gpe)
	if not upgradesUI.Enabled then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDragging = true
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		isMoving = false
	end
end)

UserInputService.InputChanged:Connect(function(input, gpe)
	if not upgradesUI.Enabled then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		if tooltip.Visible then
			local posX = input.Position.X + 15
			local posY = input.Position.Y + 15
			tooltip.Position = UDim2.fromOffset(posX, posY)
		end
	end
	
	if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local current = Vector2.new(input.Position.X, input.Position.Y)
		if not isMoving then
			if dragStart and (current - dragStart).Magnitude > 10 then
				isMoving = true
				tooltip.Visible = false
			end
		end
		
		if isMoving and dragStart then
			local delta = current - dragStart
			panOffset = panOffset + UDim2.fromOffset(delta.X, delta.Y)
			tilesFrame.Position = UDim2.fromScale(0.5, 0.5) + panOffset
			dragStart = current
		end
	end
	
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		zoomLevel = math.clamp(zoomLevel + input.Position.Z * 0.3, minZoom, maxZoom)
		applyZoom()
	end
end)

UserInputService.InputEnded:Connect(function(input, gpe)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDragging = false
		isMoving = false
	end
end)

-- ============================================
-- DÜĞÜM (NODE) SİSTEMİ & AĞAÇ GÜNCELLEME
-- ============================================
local visualNodes = {}
local visualLines = {}
local purchasedNodes = {}
local nodeById = {}
local hoveredNodeId = nil
local updateAvailableBadge = nil

for _, nd in ipairs(UpgradeNodes) do
	nodeById[nd.Id] = nd
end

local categoryColors = {
	Luck = Color3.fromRGB(60, 190, 255),
	Speed = Color3.fromRGB(255, 210, 70),
	Multiplier = Color3.fromRGB(100, 255, 150),
	Double = Color3.fromRGB(255, 90, 190),
	Clover = Color3.fromRGB(80, 255, 120),
	Fortune = Color3.fromRGB(175, 110, 255),
	Default = Color3.fromRGB(0, 175, 255),
}

local function getNodeAccent(nodeData)
	local id = string.lower(nodeData.Id or "")
	local name = string.lower(nodeData.Name or "")
	
	if id:find("luck") or name:find("luck") then
		return categoryColors.Luck
	elseif id:find("speed") or name:find("speed") or name:find("rapid") or name:find("quick") or name:find("lightning") then
		return categoryColors.Speed
	elseif id:find("extra") or name:find("double") then
		return categoryColors.Double
	elseif id:find("clover") or name:find("clover") then
		return categoryColors.Clover
	elseif id:find("fortune") or name:find("fortune") then
		return categoryColors.Fortune
	elseif id:find("golden") or name:find("multiplier") then
		return categoryColors.Multiplier
	end
	
	return categoryColors.Default
end

local function setNodePulse(vNode, enabled, accentColor)
	if enabled and not vNode.pulseTween then
		vNode.pulseScale.Scale = 1
		vNode.glowStroke.Visible = true
		vNode.glowStroke.ImageColor3 = accentColor
		vNode.glowStroke.ImageTransparency = 0.45
		vNode.pulseTween = TweenService:Create(
			vNode.pulseScale,
			TweenInfo.new(0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{Scale = 1.08}
		)
		vNode.pulseTween:Play()
	elseif not enabled and vNode.pulseTween then
		vNode.pulseTween:Cancel()
		vNode.pulseTween = nil
		vNode.pulseScale.Scale = 1
	end
end

local function setLineStyle(line, color, glowEnabled, transparency)
	if not line then return end
	line.BackgroundColor3 = color
	line.BackgroundTransparency = transparency or 0
	
	local glow = line:FindFirstChild("LineGlow")
	if glow then
		glow.Enabled = glowEnabled
		glow.Color = color
		glow.Transparency = glowEnabled and 0.35 or 1
	end
end

local function playUnlockBurst(vNode)
	if not vNode then return end
	
	local accent = getNodeAccent(vNode.data)
	local originalSize = vNode.btn.Size
	local burst = Instance.new("ImageLabel")
	burst.Name = "UnlockBurst"
	burst.Size = UDim2.fromScale(HEX_IMAGE_RATIO, HEX_IMAGE_RATIO)
	burst.AnchorPoint = Vector2.new(0.5, 0.5)
	burst.Position = UDim2.fromScale(0.5, 0.5)
	burst.BackgroundTransparency = 1
	burst.Image = HEX_BLUE
	burst.ImageColor3 = accent
	burst.ImageTransparency = 0.2
	burst.ScaleType = Enum.ScaleType.Fit
	burst.ZIndex = 0
	burst.Parent = vNode.btn
	
	TweenService:Create(vNode.btn, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(HEX_SIZE * HEX_SCALE * 1.22, HEX_SIZE * HEX_SCALE * 1.22)
	}):Play()
	task.delay(0.12, function()
		if vNode.btn and vNode.btn.Parent then
			TweenService:Create(vNode.btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = originalSize
			}):Play()
		end
	end)
	
	local burstTween = TweenService:Create(burst, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(HEX_IMAGE_RATIO * 2.2, HEX_IMAGE_RATIO * 2.2),
		ImageTransparency = 1
	})
	burstTween:Play()
	task.delay(0.5, function()
		if burst and burst.Parent then
			burst:Destroy()
		end
	end)
end

local function shakeButton(btn)
	local originalPosition = btn.Position
	local offsets = {-10, 10, -7, 7, -3, 3, 0}
	
	task.spawn(function()
		for _, offset in ipairs(offsets) do
			if not btn or not btn.Parent then return end
			local tween = TweenService:Create(btn, TweenInfo.new(0.045, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = originalPosition + UDim2.fromOffset(offset, 0)
			})
			tween:Play()
			tween.Completed:Wait()
		end
		
		if btn and btn.Parent then
			btn.Position = originalPosition
		end
	end)
end

local function updateTooltipForNode(nodeData)
	local req = nodeData.Requires
	local parentPurchased = (req == "" or purchasedNodes[req])
	local isPurchased = purchasedNodes[nodeData.Id]
	local coins = player:GetAttribute("Coins") or 0
	local price = nodeData.Price or 0
	local requiredNode = nodeById[req]
	
	ttName.Text = string.upper(nodeData.Name)
	ttDesc.Text = nodeData.Description or ("Unlock " .. nodeData.Name .. " to progress further.")
	
	if isPurchased then
		ttPriceContainer.Visible = false
		ttStatus.Text = "OWNED"
		ttStatus.TextColor3 = Color3.fromRGB(165, 255, 165)
		tooltip.Size = UDim2.fromOffset(360, 160)
		ttStatus.Position = UDim2.new(0.5, 0, 1, -20)
	elseif not parentPurchased then
		ttPriceContainer.Visible = false
		ttStatus.Text = requiredNode and ("REQUIRES " .. string.upper(requiredNode.Name)) or "LOCKED"
		ttStatus.TextColor3 = Color3.fromRGB(170, 190, 220)
		tooltip.Size = UDim2.fromOffset(360, 170)
		ttStatus.Position = UDim2.new(0.5, 0, 1, -22)
	else
		ttPriceContainer.Visible = true
		ttPriceText.Text = formatNumber(price)
		tooltip.Size = UDim2.fromOffset(360, 190)
		ttStatus.Position = UDim2.new(0.5, 0, 1, -22)
		
		if coins >= price then
			ttPriceText.TextColor3 = Color3.fromRGB(255, 255, 255)
			ttStatus.Text = "CLICK TO UNLOCK"
			ttStatus.TextColor3 = Color3.fromRGB(255, 230, 90)
		else
			ttPriceText.TextColor3 = Color3.fromRGB(255, 100, 100)
			ttStatus.Text = "NOT ENOUGH COINS"
			ttStatus.TextColor3 = Color3.fromRGB(255, 100, 100)
		end
	end
	
	if updateAvailableBadge then
		updateAvailableBadge()
	end
end

function updateTree()
	for id, vNode in pairs(visualNodes) do
		local req = vNode.data.Requires
		local isPurchased = purchasedNodes[id]
		local parentPurchased = (req == "" or purchasedNodes[req])
		local accent = getNodeAccent(vNode.data)
		
		if isPurchased then
			setNodePulse(vNode, false, accent)
			vNode.btn.Visible = true
			vNode.hexFrame.Image = HEX_BLUE
			vNode.icon.Visible = true
			vNode.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
			vNode.nameLabel.Visible = true
			vNode.nameLabel.Text = vNode.data.Name
			vNode.nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			vNode.glowStroke.Visible = true
			vNode.glowStroke.ImageColor3 = accent
			vNode.glowStroke.ImageTransparency = 0.5
			
			if visualLines[id] then
				visualLines[id].Visible = true
				setLineStyle(visualLines[id], accent, true, 0)
			end
			
		elseif parentPurchased then
			local coins = player:GetAttribute("Coins") or 0
			local canAfford = coins >= (vNode.data.Price or 0)
			
			vNode.btn.Visible = true
			vNode.hexFrame.Image = HEX_BLACK
			vNode.icon.Visible = true
			vNode.icon.ImageColor3 = Color3.fromRGB(150, 150, 150)
			vNode.nameLabel.Visible = true
			vNode.nameLabel.Text = vNode.data.Name
			vNode.nameLabel.TextColor3 = Color3.fromRGB(200, 200, 200) 
			vNode.glowStroke.Visible = canAfford
			vNode.glowStroke.ImageColor3 = accent
			vNode.glowStroke.ImageTransparency = canAfford and 0.55 or 1
			setNodePulse(vNode, canAfford, accent)
			
			if vNode.btn.Size == UDim2.fromScale(0, 0) then
				local entryScale = Instance.new("UIScale")
				entryScale.Scale = 0
				entryScale.Parent = vNode.btn
				vNode.btn.Size = UDim2.fromScale(HEX_SIZE * HEX_SCALE, HEX_SIZE * HEX_SCALE)
				TweenService:Create(entryScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
				task.delay(0.4, function() if entryScale and entryScale.Parent then entryScale:Destroy() end end)
			end
			
			if visualLines[id] then
				visualLines[id].Visible = true
				setLineStyle(visualLines[id], Color3.fromRGB(40, 60, 90), false, 0)
			end
			
		else
			setNodePulse(vNode, false, accent)
			vNode.glowStroke.Visible = false
			
			local grandparentOpen = false
			if req ~= "" then
				local parentReq = nil
				for _, nd in ipairs(UpgradeNodes) do
					if nd.Id == req then parentReq = nd.Requires break end
				end
				if parentReq and (parentReq == "" or purchasedNodes[parentReq]) then
					grandparentOpen = true
				end
			end
			
			if grandparentOpen then
				vNode.btn.Visible = true
				vNode.hexFrame.Image = HEX_BLANK
				vNode.icon.Visible = false
				vNode.nameLabel.Visible = false
				if visualLines[id] then
					visualLines[id].Visible = true
					setLineStyle(visualLines[id], Color3.fromRGB(25, 35, 50), false, 0.15)
				end
			else
				vNode.btn.Visible = false
				if visualLines[id] then visualLines[id].Visible = false end
			end
		end
	end
	
	if updateAvailableBadge then
		updateAvailableBadge()
	end
end

local function createTile(nodeData)
	local btn = Instance.new("ImageButton")
	btn.Name = nodeData.Id .. "Tile"
	btn.Size = UDim2.fromScale(HEX_SIZE * HEX_SCALE, HEX_SIZE * HEX_SCALE)
	btn.SizeConstraint = Enum.SizeConstraint.RelativeYY
	btn.Position = UDim2.fromScale(0.5 + nodeData.X * HEX_SIZE, 0.5 + nodeData.Y * HEX_SIZE)
	btn.AnchorPoint = Vector2.new(0.5, 0.5)
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	btn.Visible = false
	btn.ZIndex = 2
	btn.Parent = tilesFrame
	
	local hexFrame = Instance.new("ImageLabel")
	hexFrame.Name = "HexFrame"
	hexFrame.Size = UDim2.fromScale(HEX_IMAGE_RATIO, HEX_IMAGE_RATIO)
	hexFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	hexFrame.Position = UDim2.fromScale(0.5, 0.5)
	hexFrame.BackgroundTransparency = 1
	hexFrame.Image = HEX_BLACK 
	hexFrame.ScaleType = Enum.ScaleType.Fit
	hexFrame.ZIndex = 1
	hexFrame.Parent = btn
	
	local pulseScale = Instance.new("UIScale")
	pulseScale.Scale = 1
	pulseScale.Parent = btn
	
	local glowStroke = Instance.new("ImageLabel")
	glowStroke.Name = "UnlockGlow"
	glowStroke.Size = UDim2.fromScale(HEX_IMAGE_RATIO * 1.18, HEX_IMAGE_RATIO * 1.18)
	glowStroke.AnchorPoint = Vector2.new(0.5, 0.5)
	glowStroke.Position = UDim2.fromScale(0.5, 0.5)
	glowStroke.BackgroundTransparency = 1
	glowStroke.Image = HEX_BLUE
	glowStroke.ImageColor3 = getNodeAccent(nodeData)
	glowStroke.ImageTransparency = 0.55
	glowStroke.ScaleType = Enum.ScaleType.Fit
	glowStroke.Visible = false
	glowStroke.ZIndex = 0
	glowStroke.Parent = btn
	
	-- ============================================
	-- İKON AYARI 
	-- ============================================
	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.fromScale(0.55, 0.755) 
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.45) 
	icon.BackgroundTransparency = 1
	icon.Image = nodeData.Icon or ""
	icon.ScaleType = Enum.ScaleType.Fit
	icon.ZIndex = 3
	icon.Visible = false
	icon.Parent = hexFrame
	
	-- ============================================
	-- İSİM YAZISI AYARI 
	-- ============================================
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.fromScale(0.8, 0.16)
	nameLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	nameLabel.Position = UDim2.fromScale(0.5, 0.5) 
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = nodeData.Name
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.FredokaOne
	nameLabel.ZIndex = 5
	nameLabel.Visible = false
	nameLabel.Parent = hexFrame
	
	local nameStroke = Instance.new("UIStroke")
	nameStroke.Color = Color3.fromRGB(0, 0, 0)
	nameStroke.Thickness = 4 
	nameStroke.LineJoinMode = Enum.LineJoinMode.Round 
	nameStroke.Parent = nameLabel
	
	visualNodes[nodeData.Id] = {
		btn = btn,
		hexFrame = hexFrame,
		icon = icon,
		nameLabel = nameLabel,
		pulseScale = pulseScale,
		glowStroke = glowStroke,
		pulseTween = nil,
		data = nodeData
	}
	
	btn.MouseButton1Down:Connect(function()
		if not isMoving then
			SoundService:PlayLocalSound(softClickSound)
		end
	end)
	
	btn.MouseButton1Click:Connect(function()
		if isMoving then return end
		
		if not purchasedNodes[nodeData.Id] and (nodeData.Requires == "" or purchasedNodes[nodeData.Requires]) then
			local coins = player:GetAttribute("Coins") or 0
			local price = nodeData.Price or 0
			
			if coins < price then
				shakeButton(btn)
				if tooltip.Visible then
					updateTooltipForNode(nodeData)
				end
				return
			end
			
			if coins >= price then
				local ReplicatedStorage = game:GetService("ReplicatedStorage")
				local upgradeRequestRemote = ReplicatedStorage:FindFirstChild("UpgradeRequest")
				if not upgradeRequestRemote then
					shakeButton(btn)
				end
				
				if upgradeRequestRemote then
					local requestOk, success = pcall(function()
						return upgradeRequestRemote:InvokeServer(nodeData.Id)
					end)
					if requestOk and success then
						purchasedNodes[nodeData.Id] = true
						updateTree()
						playUnlockBurst(visualNodes[nodeData.Id])
						
						if tooltip.Visible then
							updateTooltipForNode(nodeData)
						end
					elseif requestOk then
						shakeButton(btn)
						warn("[UpgradesMenu] Server rejected upgrade purchase for: " .. nodeData.Id)
					else
						shakeButton(btn)
						warn("[UpgradesMenu] Upgrade request failed for: " .. nodeData.Id)
					end
				else
					warn("[UpgradesMenu] UpgradeRequest bulunamadı; satın alma iptal edildi.")
				end
			end
		end
	end)
	
	btn.MouseEnter:Connect(function()
		if not isMoving then
			TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromScale(HEX_SIZE * HEX_SCALE * 1.08, HEX_SIZE * HEX_SCALE * 1.08)}):Play()
			
			if btn.Visible then
				local mPos = UserInputService:GetMouseLocation()
				tooltip.Position = UDim2.fromOffset(mPos.X + 15, mPos.Y + 15)
				hoveredNodeId = nodeData.Id
				updateTooltipForNode(nodeData)
				
				tooltip.Visible = true
			end
		end
	end)
	
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.fromScale(HEX_SIZE * HEX_SCALE, HEX_SIZE * HEX_SCALE)}):Play()
		tooltip.Visible = false
		if hoveredNodeId == nodeData.Id then
			hoveredNodeId = nil
		end
	end)
end

local function drawConnection(parentData, childData)
	local parentPos = Vector2.new(0.5 + parentData.X * HEX_SIZE, 0.5 + parentData.Y * HEX_SIZE)
	local childPos = Vector2.new(0.5 + childData.X * HEX_SIZE, 0.5 + childData.Y * HEX_SIZE)
	
	local line = Instance.new("Frame")
	line.Name = childData.Id .. "Line"
	line.BackgroundColor3 = Color3.fromRGB(40, 60, 90)
	line.BorderSizePixel = 0
	line.ZIndex = 0
	
	local dx = childPos.X - parentPos.X
	local dy = childPos.Y - parentPos.Y
	local dist = math.sqrt(dx*dx + dy*dy)
	local angle = math.deg(math.atan2(dy, dx)) - 90
	
	local lineThickness = HEX_SIZE * 0.08
	
	line.Size = UDim2.fromScale(lineThickness, dist)
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.fromScale((parentPos.X + childPos.X) / 2, (parentPos.Y + childPos.Y) / 2)
	line.Rotation = angle
	line.Parent = tilesFrame
	
	local lineGlow = Instance.new("UIStroke")
	lineGlow.Name = "LineGlow"
	lineGlow.Thickness = 4
	lineGlow.Transparency = 1
	lineGlow.Enabled = false
	lineGlow.Parent = line
	
	return line
end

for _, nd in ipairs(UpgradeNodes) do
	createTile(nd)
end

for _, nd in ipairs(UpgradeNodes) do
	if nd.Requires ~= "" then
		local parentData = nil
		for _, pnd in ipairs(UpgradeNodes) do
			if pnd.Id == nd.Requires then parentData = pnd break end
		end
		if parentData then
			visualLines[nd.Id] = drawConnection(parentData, nd)
		end
	end
end

-- ===============================================
-- OYUNCUNUN SAHİP OLDUĞU ÖZELLİKLERİ YÜKLE & DİNLE
-- ===============================================
for _, nd in ipairs(UpgradeNodes) do
	player:GetAttributeChangedSignal("Upgrade_" .. nd.Id):Connect(function()
		local isUnlocked = player:GetAttribute("Upgrade_" .. nd.Id) or false
		purchasedNodes[nd.Id] = isUnlocked
		updateTree()
	end)
	
	purchasedNodes[nd.Id] = player:GetAttribute("Upgrade_" .. nd.Id) or false
end

updateTree()

-- ============================================
-- COİN DEĞİŞİMİ DİNLEYİCİSİ (Canlı Para Takibi)
-- ============================================
local function updateMenuCoins()
	local currentCoins = player:GetAttribute("Coins") or 0
	coinTextTop.Text = formatNumber(currentCoins)
	updateTree()
	
	if tooltip.Visible and hoveredNodeId and visualNodes[hoveredNodeId] then
		updateTooltipForNode(visualNodes[hoveredNodeId].data)
	end
end

player:GetAttributeChangedSignal("Coins"):Connect(function()
	if upgradesUI.Enabled then
		updateMenuCoins()
	elseif updateAvailableBadge then
		updateAvailableBadge()
	end
end)

-- ============================================
-- AÇ / KAPAT MENÜSÜ & HOVER + FOV EFEKTLERİ
-- ============================================
local mainUI = pg:WaitForChild("MainUI")
local upgradesButton = mainUI:WaitForChild("UpgradesButton")
local camera = workspace.CurrentCamera

local upgradeBadge = Instance.new("Frame")
upgradeBadge.Name = "AvailableUpgradeBadge"
upgradeBadge.Size = UDim2.fromOffset(30, 30)
upgradeBadge.Position = UDim2.new(0.72, 0, 0.2, 0)
upgradeBadge.AnchorPoint = Vector2.new(0.5, 0.5)
upgradeBadge.BackgroundColor3 = Color3.fromRGB(235, 45, 80)
upgradeBadge.Visible = false
upgradeBadge.ZIndex = upgradesButton.ZIndex + 5
upgradeBadge.Parent = upgradesButton

local upgradeBadgeCorner = Instance.new("UICorner")
upgradeBadgeCorner.CornerRadius = UDim.new(1, 0)
upgradeBadgeCorner.Parent = upgradeBadge

local upgradeBadgeStroke = Instance.new("UIStroke")
upgradeBadgeStroke.Color = Color3.fromRGB(0, 0, 0)
upgradeBadgeStroke.Thickness = 3
upgradeBadgeStroke.LineJoinMode = Enum.LineJoinMode.Round
upgradeBadgeStroke.Parent = upgradeBadge

local upgradeBadgeText = Instance.new("TextLabel")
upgradeBadgeText.Name = "Alert"
upgradeBadgeText.Size = UDim2.fromScale(1, 1)
upgradeBadgeText.Position = UDim2.fromOffset(0, 0)
upgradeBadgeText.BackgroundTransparency = 1
upgradeBadgeText.TextColor3 = Color3.fromRGB(255, 255, 255)
upgradeBadgeText.Font = Enum.Font.FredokaOne
upgradeBadgeText.Text = "!"
upgradeBadgeText.TextSize = 26
upgradeBadgeText.TextScaled = true
upgradeBadgeText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
upgradeBadgeText.TextStrokeTransparency = 0
upgradeBadgeText.TextXAlignment = Enum.TextXAlignment.Center
upgradeBadgeText.TextYAlignment = Enum.TextYAlignment.Center
upgradeBadgeText.ZIndex = upgradeBadge.ZIndex + 1
upgradeBadgeText.Parent = upgradeBadge

local upgradeBadgeTextSize = Instance.new("UITextSizeConstraint")
upgradeBadgeTextSize.MinTextSize = 14
upgradeBadgeTextSize.MaxTextSize = 26
upgradeBadgeTextSize.Parent = upgradeBadgeText

local upgradeBadgeScale = Instance.new("UIScale")
upgradeBadgeScale.Scale = 1
upgradeBadgeScale.Parent = upgradeBadge

local upgradeBadgeBasePosition = upgradeBadge.Position
local upgradeBadgeBobTween = nil
local lastAvailableUpgradeCount = 0

local function setUpgradeBadgeVisible(isVisible)
	upgradeBadge.Visible = isVisible
	
	if isVisible and not upgradeBadgeBobTween then
		upgradeBadge.Position = upgradeBadgeBasePosition
		upgradeBadgeBobTween = TweenService:Create(
			upgradeBadge,
			TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{Position = upgradeBadgeBasePosition + UDim2.fromOffset(0, -5)}
		)
		upgradeBadgeBobTween:Play()
	elseif not isVisible and upgradeBadgeBobTween then
		upgradeBadgeBobTween:Cancel()
		upgradeBadgeBobTween = nil
		upgradeBadge.Position = upgradeBadgeBasePosition
	end
end

updateAvailableBadge = function()
	local coins = player:GetAttribute("Coins") or 0
	local availableCount = 0
	
	for _, nodeData in ipairs(UpgradeNodes) do
		local req = nodeData.Requires
		local parentPurchased = (req == "" or purchasedNodes[req])
		
		if not purchasedNodes[nodeData.Id] and parentPurchased and coins >= (nodeData.Price or 0) then
			availableCount += 1
		end
	end
	
	setUpgradeBadgeVisible(availableCount > 0)
	upgradeBadgeText.Text = "!"
	upgradeBadge.Size = UDim2.fromOffset(30, 30)
	upgradeBadgeTextSize.MaxTextSize = 26
	
	if availableCount > lastAvailableUpgradeCount then
		upgradeBadgeScale.Scale = 0.75
		TweenService:Create(upgradeBadgeScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	end
	
	lastAvailableUpgradeCount = availableCount
end

updateAvailableBadge()

-- UPGRADES BUTONU YUKARI ZIPLAMA (HOVER) EFEKTİ
local originalPos = upgradesButton.Position
local hoverTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

upgradesButton.MouseEnter:Connect(function()
	-- Fare üstüne gelince 15 piksel yukarı zıplar
	local jumpPos = UDim2.new(
		originalPos.X.Scale, originalPos.X.Offset, 
		originalPos.Y.Scale, originalPos.Y.Offset - 15
	)
	TweenService:Create(upgradesButton, hoverTweenInfo, {Position = jumpPos}):Play()
end)

upgradesButton.MouseLeave:Connect(function()
	-- Fare çekilince eski yerine iner
	TweenService:Create(upgradesButton, hoverTweenInfo, {Position = originalPos}):Play()
end)


local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.fromOffset(200, 70)
closeBtn.Position = UDim2.new(0.5, 0, 1, -30)
closeBtn.AnchorPoint = Vector2.new(0.5, 1)
closeBtn.Text = "CLOSE"
closeBtn.Font = Enum.Font.FredokaOne
closeBtn.TextScaled = true
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 40, 40)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.ZIndex = 20
closeBtn.Parent = upgradesUI

local closeBtnCorner = Instance.new("UICorner")
closeBtnCorner.CornerRadius = UDim.new(0, 12)
closeBtnCorner.Parent = closeBtn

local closeBtnStroke = Instance.new("UIStroke")
closeBtnStroke.Color = Color3.fromRGB(150, 20, 20)
closeBtnStroke.Thickness = 3
closeBtnStroke.Parent = closeBtn

local isOpen = false

local function openMenu()
	updateMenuCoins() 
	upgradesUI.Enabled = true
	mainUI.Enabled = false
	
	panOffset = UDim2.fromScale(0, 0)
	tilesFrame.Position = UDim2.fromScale(0.5, 0.5)
	zoomLevel = 3.5
	applyZoom()
	contentScale.Scale = 0.92
	closeBtn.Position = UDim2.new(0.5, 0, 1, 70)
	TweenService:Create(contentScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	TweenService:Create(closeBtn, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 0, 1, -30)}):Play()
	
	-- SİNEMATİK AÇILIŞ (Blur 25'e çıkar, FOV 85'e çıkıp geriye doğru kayar)
	TweenService:Create(bgBlur, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 25}):Play()
	TweenService:Create(camera, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {FieldOfView = 85}):Play()
	
	isOpen = true
end

local function closeMenu()
	isOpen = false
	upgradesUI.Enabled = false
	mainUI.Enabled = true
	
	-- NORMAL OYUNA DÖNÜŞ (Blur sıfırlanır, FOV varsayılan 70'e döner)
	TweenService:Create(bgBlur, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 0}):Play()
	TweenService:Create(camera, TweenInfo.new(0.3, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), {FieldOfView = 70}):Play()
end

upgradesButton.MouseButton1Click:Connect(function()
	if isOpen then closeMenu() else openMenu() end
end)

closeBtn.MouseButton1Click:Connect(function()
	if isOpen then closeMenu() end
	SoundService:PlayLocalSound(softClickSound)
end)

-- ============================================
-- MOBİL İÇİN OTOMATİK UI SCALE (Ekrana Göre Küçülme)
-- ============================================
local uiScale = Instance.new("UIScale")
uiScale.Parent = upgradesUI

local function updateMobileScale()
	local viewport = workspace.CurrentCamera.ViewportSize
	-- Eğer ekran yüksekliği veya genişliği 800 pikselden küçükse (Telefon/Tablet) UI'ı orantılı küçült
	local minDim = math.min(viewport.X, viewport.Y)
	if minDim < 800 then
		uiScale.Scale = minDim / 800
	else
		uiScale.Scale = 1
	end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateMobileScale)
updateMobileScale()

-- ============================================
-- MOBİL İÇİN İKİ PARMAKLA YAKINLAŞTIRMA (PINCH TO ZOOM)
-- ============================================
UserInputService.TouchPinch:Connect(function(touchPositions, scale, velocity, state, gameProcessedEvent)
	if not upgradesUI.Enabled then return end
	if state == Enum.UserInputState.Change then
		-- Parmakları açıp kapattıkça (velocity) zoomLevel'i ayarlar
		zoomLevel = math.clamp(zoomLevel + (velocity * 0.05), minZoom, maxZoom)
		applyZoom()
	end
end)
