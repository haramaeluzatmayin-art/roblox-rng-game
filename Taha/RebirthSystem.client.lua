-- ================================================================
-- TAHA - REBIRTH + X PARASI SİSTEMİ (PANEL VERSİYONU)
-- RebirthButton (MainUI) → Panel açılır
-- REBIRTTBUTTON2 (REBIRTUI) → Gerçek rebirth yapılır
-- CloseButton3 → Panel kapanır
-- ================================================================

local Players        = game:GetService("Players")
local TS             = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player         = Players.LocalPlayer
local playerGui      = player:WaitForChild("PlayerGui")
local mainUI         = playerGui:WaitForChild("MainUI")

local rebirthRequest = ReplicatedStorage:WaitForChild("RebirthRequest", 15)

-- =========================================
-- YARDIMCI FONKSİYONLAR
-- =========================================
local suffixes = {
	"K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No",
	"Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod",
	"Vg", "Uvg", "Dvg", "Tvg", "Qavg", "Qivg", "Sxvg", "Spvg", "Ocvg", "Novg",
	"Tg", "Utg", "Dtg"
}
local CURRENCY_FONT = Enum.Font.LuckiestGuy

local function formatNumber(n)
	if type(n) ~= "number" then return "0" end
	local isNegative = n < 0
	local absN = math.abs(n)
	
	local result = ""
	if absN < 1000 then
		result = absN % 1 == 0 and tostring(absN) or string.format("%.1f", absN)
	else
		local index = math.floor(math.log10(absN) / 3)
		if index > #suffixes then
			return (isNegative and "-" or "") .. string.format("%.2e", absN):gsub("e%+", "e")
		end
		local divisor = 10 ^ (index * 3)
		local formatted = string.format("%.1f", absN / divisor)
		if formatted:sub(-2) == ".0" then formatted = formatted:sub(1, -3) end
		result = formatted .. suffixes[index]
	end
	
	return (isNegative and "-" or "") .. result
end

-- Rebirth Maliyeti: Başlangıç 50, her seferinde 2.5x katlanır
local function getRebirthCost(rebirths)
	return math.floor(50 * (2.5 ^ rebirths))
end

local function styleCurrencyText(label, textColor)
	if not label then return end

	for _, child in ipairs(label:GetChildren()) do
		if child:IsA("UIAspectRatioConstraint") then
			child:Destroy()
		end
	end

	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.new(1, 18, 0.5, 0)
	label.Size = UDim2.fromOffset(130, 34)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.TextScaled = true
	label.Font = CURRENCY_FONT
	label.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextStrokeTransparency = 0
	label.ZIndex = math.max(label.ZIndex, (label.Parent and label.Parent.ZIndex or 1) + 1)

	local constraint = label:FindFirstChild("CurrencyTextSize") or label:FindFirstChild("RebirthCoinTextSize")
	if not constraint then
		constraint = Instance.new("UITextSizeConstraint")
		constraint.Name = "CurrencyTextSize"
		constraint.Parent = label
	end
	constraint.MinTextSize = 18
	constraint.MaxTextSize = 30
end

local function playCurrencyGainEffect(anchor, amount, colorA, colorB, suffix)
	if not anchor or not anchor.Parent or amount <= 0 then return end

	local pop = Instance.new("TextLabel")
	pop.Name = "CurrencyGainPop"
	pop.AnchorPoint = Vector2.new(0.5, 0.5)
	pop.Size = UDim2.fromOffset(118, 34)
	pop.Position = UDim2.new(0.5, 18, 0.5, -22)
	pop.BackgroundTransparency = 1
	pop.Text = "+" .. formatNumber(amount) .. (suffix or "")
	pop.TextColor3 = colorA
	pop.Font = CURRENCY_FONT
	pop.TextScaled = true
	pop.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	pop.TextStrokeTransparency = 0.08
	pop.ZIndex = math.max(anchor.ZIndex + 8, 40)
	pop.Parent = anchor

	local sizeConstraint = Instance.new("UITextSizeConstraint")
	sizeConstraint.MinTextSize = 14
	sizeConstraint.MaxTextSize = 26
	sizeConstraint.Parent = pop

	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, colorA),
		ColorSequenceKeypoint.new(1, colorB)
	})
	gradient.Rotation = 90
	gradient.Parent = pop

	local scale = Instance.new("UIScale")
	scale.Scale = 0.76
	scale.Parent = pop

	local anchorScale = anchor:FindFirstChild("CurrencyPulseScale")
	if not anchorScale then
		anchorScale = Instance.new("UIScale")
		anchorScale.Name = "CurrencyPulseScale"
		anchorScale.Parent = anchor
	end
	anchorScale.Scale = 1

	TS:Create(anchorScale, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.08}):Play()
	task.delay(0.1, function()
		if anchorScale and anchorScale.Parent then
			TS:Create(anchorScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Scale = 1}):Play()
		end
	end)

	local floatInfo = TweenInfo.new(0.72, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	TS:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	TS:Create(pop, floatInfo, {
		Position = UDim2.new(0.5, 18, 0.5, -56),
		TextTransparency = 1,
		TextStrokeTransparency = 1
	}):Play()

	task.delay(0.78, function()
		if pop then pop:Destroy() end
	end)
end

-- ================================================================
-- X PARASI (RebirthCoin) GÖSTERGE BAĞLANTISI (MainUI üstündeki)
-- ================================================================
local function updateRebirthCoinDisplay()
	local rc = player:GetAttribute("RebirthCoins") or 0
	local rebirthCoinText = mainUI:FindFirstChild("RebirthCoinText", true)
	if rebirthCoinText then
		styleCurrencyText(rebirthCoinText, Color3.fromRGB(214, 239, 255))
		rebirthCoinText.Text = formatNumber(rc)
	end
end

player:GetAttributeChangedSignal("RebirthCoins"):Connect(updateRebirthCoinDisplay)

-- ================================================================
-- X PARASI KAZANMA SİSTEMİ
-- Normal para kazanırken %50 şansla 1-10 arası X parası düşer.
-- ================================================================
local function createXPopupLegacy(amount)
	local pop = Instance.new("TextLabel")
	pop.Name = "XPopup"
	pop.BackgroundTransparency = 1
	pop.Size = UDim2.new(0, 200, 0, 32)
	pop.Position = UDim2.new(0.5, 0, 0.4, 0)
	pop.AnchorPoint = Vector2.new(0.5, 0.5)
	pop.Text = "✨ +" .. formatNumber(amount) .. " X"
	pop.TextColor3 = Color3.fromRGB(255, 200, 50)
	pop.Font = Enum.Font.GothamBlack
	pop.TextSize = 22
	pop.TextScaled = true
	pop.TextStrokeTransparency = 0
	pop.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	pop.ZIndex = 10
	pop.Parent = mainUI

	local targetPos = pop.Position - UDim2.new(0, 0, 0, 60)
	local tweenInfo = TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

	TS:Create(pop, tweenInfo, {Position = targetPos}):Play()
	local fadeTween = TS:Create(pop, tweenInfo, {TextTransparency = 1, TextStrokeTransparency = 1})
	fadeTween:Play()
	fadeTween.Completed:Connect(function()
		pop:Destroy()
	end)
end

-- RebirthCoin ödülü sunucuda verilir; client yalnızca artışı görselleştirir.
local function createXPopup(amount)
	local rebirthCoinText = mainUI:FindFirstChild("RebirthCoinText", true)
	local anchor = rebirthCoinText and rebirthCoinText.Parent
	if not anchor or not anchor:IsA("GuiObject") then
		anchor = rebirthCoinText
	end

	playCurrencyGainEffect(anchor, amount, Color3.fromRGB(75, 184, 255), Color3.fromRGB(18, 122, 255), " X")
end

local isRebirthCoinsLoaded = false
task.delay(2.5, function()
	isRebirthCoinsLoaded = true
end)

local lastRebirthCoins = player:GetAttribute("RebirthCoins") or 0
player:GetAttributeChangedSignal("RebirthCoins"):Connect(function()
	local currentRebirthCoins = player:GetAttribute("RebirthCoins") or 0
	local difference = currentRebirthCoins - lastRebirthCoins
	if isRebirthCoinsLoaded and difference > 0 then
		task.spawn(createXPopup, difference)
	end
	lastRebirthCoins = currentRebirthCoins
end)

-- ================================================================
-- REBIRTH EFEKTLERİ
-- ================================================================
local function playRebirthEffectsV2(rebirthNumber, newLuck)
	local SoundService = game:GetService("SoundService")
	local Lighting = game:GetService("Lighting")
	local Debris = game:GetService("Debris")

	local oldEffect = mainUI:FindFirstChild("RebirthCinematic")
	if oldEffect then oldEffect:Destroy() end

	local root = Instance.new("Frame")
	root.Name = "RebirthCinematic"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 1000
	root.Parent = mainUI

	local shade = Instance.new("Frame")
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.fromRGB(4, 7, 13)
	shade.BackgroundTransparency = 1
	shade.BorderSizePixel = 0
	shade.ZIndex = 1000
	shade.Parent = root

	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.fromRGB(220, 255, 231)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.ZIndex = 1015
	flash.Parent = root

	local blur = Instance.new("BlurEffect")
	blur.Name = "RebirthCinematicBlur"
	blur.Size = 0
	blur.Parent = Lighting

	local color = Instance.new("ColorCorrectionEffect")
	color.Name = "RebirthCinematicColor"
	color.Brightness = 0
	color.Contrast = 0
	color.Saturation = 0
	color.TintColor = Color3.fromRGB(255, 255, 255)
	color.Parent = Lighting

	local function newRing(startSize, colorValue, thickness)
		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromScale(startSize, startSize)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.fromScale(0.5, 0.47)
		ring.BackgroundTransparency = 1
		ring.ZIndex = 1004
		ring.Parent = root

		local aspect = Instance.new("UIAspectRatioConstraint")
		aspect.AspectRatio = 1
		aspect.Parent = ring

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = ring

		local stroke = Instance.new("UIStroke")
		stroke.Color = colorValue
		stroke.Thickness = thickness
		stroke.Transparency = 0
		stroke.Parent = ring
		return ring, stroke
	end

	local glow = Instance.new("Frame")
	glow.Size = UDim2.fromScale(0.02, 0.02)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.47)
	glow.BackgroundColor3 = Color3.fromRGB(85, 255, 150)
	glow.BackgroundTransparency = 0.15
	glow.ZIndex = 1003
	glow.Parent = root
	Instance.new("UIAspectRatioConstraint", glow).AspectRatio = 1
	Instance.new("UICorner", glow).CornerRadius = UDim.new(1, 0)

	local glowGradient = Instance.new("UIGradient")
	glowGradient.Color = ColorSequence.new(Color3.fromRGB(230, 255, 238), Color3.fromRGB(34, 197, 94))
	glowGradient.Parent = glow

	local clover = Instance.new("ImageLabel")
	clover.Size = UDim2.fromScale(0.17, 0.17)
	clover.AnchorPoint = Vector2.new(0.5, 0.5)
	clover.Position = UDim2.fromScale(0.5, 0.47)
	clover.BackgroundTransparency = 1
	clover.Image = "rbxassetid://77890402687224"
	clover.ImageColor3 = Color3.fromRGB(225, 255, 232)
	clover.ImageTransparency = 1
	clover.ZIndex = 1008
	clover.Parent = root
	Instance.new("UIAspectRatioConstraint", clover).AspectRatio = 1

	local cloverScale = Instance.new("UIScale")
	cloverScale.Scale = 0.35
	cloverScale.Parent = clover

	local eyebrow = Instance.new("TextLabel")
	eyebrow.Size = UDim2.fromScale(0.5, 0.035)
	eyebrow.AnchorPoint = Vector2.new(0.5, 0.5)
	eyebrow.Position = UDim2.fromScale(0.5, 0.22)
	eyebrow.BackgroundTransparency = 1
	eyebrow.Text = "SYSTEM ASCENSION"
	eyebrow.TextColor3 = Color3.fromRGB(126, 237, 164)
	eyebrow.TextTransparency = 1
	eyebrow.Font = Enum.Font.GothamBold
	eyebrow.TextSize = 15
	eyebrow.ZIndex = 1008
	eyebrow.Parent = root

	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(0.8, 0.11)
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.fromScale(0.5, 0.29)
	title.BackgroundTransparency = 1
	title.Text = "REBIRTH " .. tostring(rebirthNumber)
	title.TextColor3 = Color3.fromRGB(248, 255, 250)
	title.TextTransparency = 1
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.ZIndex = 1008
	title.Parent = root

	local titleConstraint = Instance.new("UITextSizeConstraint")
	titleConstraint.MaxTextSize = 62
	titleConstraint.MinTextSize = 28
	titleConstraint.Parent = title

	local titleStroke = Instance.new("UIStroke")
	titleStroke.Color = Color3.fromRGB(15, 45, 28)
	titleStroke.Thickness = 2
	titleStroke.Transparency = 1
	titleStroke.Parent = title

	local titleScale = Instance.new("UIScale")
	titleScale.Scale = 0.86
	titleScale.Parent = title

	local statCard = Instance.new("Frame")
	statCard.Size = UDim2.fromOffset(310, 68)
	statCard.AnchorPoint = Vector2.new(0.5, 0.5)
	statCard.Position = UDim2.fromScale(0.5, 0.72)
	statCard.BackgroundColor3 = Color3.fromRGB(13, 25, 20)
	statCard.BackgroundTransparency = 1
	statCard.ZIndex = 1008
	statCard.Parent = root
	Instance.new("UICorner", statCard).CornerRadius = UDim.new(0, 15)

	local statStroke = Instance.new("UIStroke")
	statStroke.Color = Color3.fromRGB(68, 210, 120)
	statStroke.Thickness = 1.5
	statStroke.Transparency = 1
	statStroke.Parent = statCard

	local statLabel = Instance.new("TextLabel")
	statLabel.Size = UDim2.fromScale(1, 0.38)
	statLabel.Position = UDim2.fromScale(0, 0.12)
	statLabel.BackgroundTransparency = 1
	statLabel.Text = "NEW LUCK MULTIPLIER"
	statLabel.TextColor3 = Color3.fromRGB(132, 164, 143)
	statLabel.TextTransparency = 1
	statLabel.Font = Enum.Font.GothamBold
	statLabel.TextSize = 11
	statLabel.ZIndex = 1009
	statLabel.Parent = statCard

	local statValue = Instance.new("TextLabel")
	statValue.Size = UDim2.fromScale(1, 0.48)
	statValue.Position = UDim2.fromScale(0, 0.43)
	statValue.BackgroundTransparency = 1
	statValue.Text = formatNumber(newLuck) .. "x"
	statValue.TextColor3 = Color3.fromRGB(111, 255, 159)
	statValue.TextTransparency = 1
	statValue.Font = Enum.Font.GothamBlack
	statValue.TextSize = 27
	statValue.ZIndex = 1009
	statValue.Parent = statCard

	local function playSound(id, volume, speed)
		local sound = Instance.new("Sound")
		sound.SoundId = id
		sound.Volume = volume
		sound.PlaybackSpeed = speed or 1
		sound.Parent = SoundService
		sound:Play()
		Debris:AddItem(sound, 5)
	end

	TS:Create(shade, TweenInfo.new(0.35), {BackgroundTransparency = 0.18}):Play()
	TS:Create(blur, TweenInfo.new(0.45), {Size = 18}):Play()
	TS:Create(color, TweenInfo.new(0.45), {
		Contrast = 0.12,
		Saturation = -0.25,
		TintColor = Color3.fromRGB(218, 255, 230)
	}):Play()
	TS:Create(glow, TweenInfo.new(0.8, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(0.2, 0.2),
		BackgroundTransparency = 0.45
	}):Play()
	playSound("rbxassetid://6066151435", 0.45, 0.85)

	task.delay(0.32, function()
		if not root.Parent then return end
		TS:Create(clover, TweenInfo.new(0.48, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			ImageTransparency = 0
		}):Play()
		TS:Create(cloverScale, TweenInfo.new(0.58, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1
		}):Play()
		TS:Create(clover, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Rotation = 18
		}):Play()
	end)

	task.delay(0.9, function()
		if not root.Parent then return end
		flash.BackgroundTransparency = 0.05
		TS:Create(flash, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1
		}):Play()
		playSound("rbxassetid://9069609268", 0.9, 1)

		for index = 1, 3 do
			local ring, ringStroke = newRing(0.12, index == 2 and Color3.fromRGB(255, 220, 112) or Color3.fromRGB(91, 255, 151), 3 - index * 0.35)
			task.delay((index - 1) * 0.08, function()
				TS:Create(ring, TweenInfo.new(0.75, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					Size = UDim2.fromScale(0.48 + index * 0.08, 0.48 + index * 0.08)
				}):Play()
				local fade = TS:Create(ringStroke, TweenInfo.new(0.75), {Transparency = 1})
				fade:Play()
				fade.Completed:Connect(function() ring:Destroy() end)
			end)
		end

		for index = 1, 30 do
			local particle = Instance.new("Frame")
			local size = math.random(3, 7)
			particle.Size = UDim2.fromOffset(size, size)
			particle.AnchorPoint = Vector2.new(0.5, 0.5)
			particle.Position = UDim2.fromScale(0.5, 0.47)
			particle.BackgroundColor3 = index % 4 == 0 and Color3.fromRGB(255, 218, 112) or Color3.fromRGB(103, 255, 157)
			particle.BorderSizePixel = 0
			particle.Rotation = 45
			particle.ZIndex = 1007
			particle.Parent = root

			local angle = math.rad((360 / 30) * index + math.random(-7, 7))
			local distance = math.random(16, 37) / 100
			local target = UDim2.fromScale(0.5 + math.cos(angle) * distance, 0.47 + math.sin(angle) * distance)
			local tween = TS:Create(particle, TweenInfo.new(math.random(65, 105) / 100, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Position = target,
				BackgroundTransparency = 1,
				Rotation = 225
			})
			tween:Play()
			Debris:AddItem(particle, 1.3)
		end

		TS:Create(eyebrow, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
		TS:Create(title, TweenInfo.new(0.35), {TextTransparency = 0}):Play()
		TS:Create(titleStroke, TweenInfo.new(0.35), {Transparency = 0.2}):Play()
		TS:Create(titleScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	end)

	task.delay(1.45, function()
		if not root.Parent then return end
		TS:Create(statCard, TweenInfo.new(0.35), {BackgroundTransparency = 0.08}):Play()
		TS:Create(statStroke, TweenInfo.new(0.35), {Transparency = 0.2}):Play()
		TS:Create(statLabel, TweenInfo.new(0.35), {TextTransparency = 0}):Play()
		TS:Create(statValue, TweenInfo.new(0.35), {TextTransparency = 0}):Play()
	end)

	task.delay(3.15, function()
		if not root.Parent then return end
		TS:Create(shade, TweenInfo.new(0.45), {BackgroundTransparency = 1}):Play()
		TS:Create(blur, TweenInfo.new(0.45), {Size = 0}):Play()
		TS:Create(color, TweenInfo.new(0.45), {
			Contrast = 0,
			Saturation = 0,
			TintColor = Color3.fromRGB(255, 255, 255)
		}):Play()

		for _, descendant in ipairs(root:GetDescendants()) do
			if descendant:IsA("TextLabel") then
				TS:Create(descendant, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
			elseif descendant:IsA("ImageLabel") then
				TS:Create(descendant, TweenInfo.new(0.35), {ImageTransparency = 1}):Play()
			elseif descendant:IsA("Frame") and descendant ~= shade then
				TS:Create(descendant, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
			elseif descendant:IsA("UIStroke") then
				TS:Create(descendant, TweenInfo.new(0.35), {Transparency = 1}):Play()
			end
		end
	end)

	task.delay(3.7, function()
		if root then root:Destroy() end
		if blur then blur:Destroy() end
		if color then color:Destroy() end
	end)
end

-- ================================================================
-- REBIRTH V3 — CINEMATIC IMPACT
-- V2 yukarıda geri dönüş için tutuluyor.
-- ================================================================
local function playRebirthEffects(rebirthNumber, newLuck)
	local Lighting = game:GetService("Lighting")
	local SoundService = game:GetService("SoundService")
	local Debris = game:GetService("Debris")
	local camera = workspace.CurrentCamera
	local originalFov = camera and camera.FieldOfView or 70

	for _, name in ipairs({"RebirthCinematic", "RebirthCinematicPro"}) do
		local previous = mainUI:FindFirstChild(name)
		if previous then previous:Destroy() end
	end
	for _, effectName in ipairs({"RebirthCinematicBlur", "RebirthCinematicColor", "RebirthProBlur", "RebirthProColor"}) do
		local previous = Lighting:FindFirstChild(effectName)
		if previous then previous:Destroy() end
	end

	local root = Instance.new("Frame")
	root.Name = "RebirthCinematicPro"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ZIndex = 2000
	root.Parent = mainUI

	local shade = Instance.new("Frame")
	shade.Name = "Shade"
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundColor3 = Color3.fromRGB(3, 6, 10)
	shade.BackgroundTransparency = 1
	shade.BorderSizePixel = 0
	shade.ZIndex = 2000
	shade.Parent = root

	local vignette = Instance.new("ImageLabel")
	vignette.Name = "Vignette"
	vignette.Size = UDim2.fromScale(1.15, 1.15)
	vignette.AnchorPoint = Vector2.new(0.5, 0.5)
	vignette.Position = UDim2.fromScale(0.5, 0.5)
	vignette.BackgroundTransparency = 1
	vignette.Image = "rbxassetid://4576475446"
	vignette.ImageColor3 = Color3.fromRGB(0, 0, 0)
	vignette.ImageTransparency = 1
	vignette.ZIndex = 2001
	vignette.Parent = root

	local topBar = Instance.new("Frame")
	topBar.Name = "TopLetterbox"
	topBar.Size = UDim2.fromScale(1, 0)
	topBar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 2050
	topBar.Parent = root

	local bottomBar = topBar:Clone()
	bottomBar.Name = "BottomLetterbox"
	bottomBar.AnchorPoint = Vector2.new(0, 1)
	bottomBar.Position = UDim2.fromScale(0, 1)
	bottomBar.Parent = root

	local flash = Instance.new("Frame")
	flash.Name = "ImpactFlash"
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.fromRGB(225, 255, 236)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.ZIndex = 2045
	flash.Parent = root

	local blur = Instance.new("BlurEffect")
	blur.Name = "RebirthProBlur"
	blur.Size = 0
	blur.Parent = Lighting

	local color = Instance.new("ColorCorrectionEffect")
	color.Name = "RebirthProColor"
	color.Brightness = 0
	color.Contrast = 0
	color.Saturation = 0
	color.TintColor = Color3.fromRGB(255, 255, 255)
	color.Parent = Lighting

	local center = UDim2.fromScale(0.5, 0.47)

	local horizonGlow = Instance.new("Frame")
	horizonGlow.Name = "HorizonGlow"
	horizonGlow.Size = UDim2.fromScale(0, 0.004)
	horizonGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	horizonGlow.Position = center
	horizonGlow.BackgroundColor3 = Color3.fromRGB(126, 255, 168)
	horizonGlow.BackgroundTransparency = 0.15
	horizonGlow.BorderSizePixel = 0
	horizonGlow.ZIndex = 2005
	horizonGlow.Parent = root

	local horizonGradient = Instance.new("UIGradient")
	horizonGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.35),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.8, 0.35),
		NumberSequenceKeypoint.new(1, 1)
	})
	horizonGradient.Parent = horizonGlow

	local core = Instance.new("Frame")
	core.Name = "Core"
	core.Size = UDim2.fromOffset(12, 12)
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.Position = center
	core.BackgroundColor3 = Color3.fromRGB(235, 255, 241)
	core.BackgroundTransparency = 1
	core.BorderSizePixel = 0
	core.ZIndex = 2010
	core.Parent = root
	Instance.new("UICorner", core).CornerRadius = UDim.new(1, 0)

	local coreStroke = Instance.new("UIStroke")
	coreStroke.Color = Color3.fromRGB(90, 255, 146)
	coreStroke.Thickness = 3
	coreStroke.Transparency = 1
	coreStroke.Parent = core

	local clover = Instance.new("ImageLabel")
	clover.Name = "Clover"
	clover.Size = UDim2.fromScale(0.15, 0.15)
	clover.AnchorPoint = Vector2.new(0.5, 0.5)
	clover.Position = center
	clover.BackgroundTransparency = 1
	clover.Image = "rbxassetid://77890402687224"
	clover.ImageColor3 = Color3.fromRGB(235, 255, 241)
	clover.ImageTransparency = 1
	clover.ZIndex = 2020
	clover.Parent = root
	Instance.new("UIAspectRatioConstraint", clover).AspectRatio = 1

	local cloverScale = Instance.new("UIScale")
	cloverScale.Scale = 0.18
	cloverScale.Parent = clover

	local ghostLeft = clover:Clone()
	ghostLeft.Name = "GhostLeft"
	ghostLeft.ImageColor3 = Color3.fromRGB(36, 255, 166)
	ghostLeft.ImageTransparency = 1
	ghostLeft.ZIndex = 2018
	ghostLeft.Parent = root
	ghostLeft:FindFirstChildOfClass("UIScale").Scale = 1

	local ghostRight = clover:Clone()
	ghostRight.Name = "GhostRight"
	ghostRight.ImageColor3 = Color3.fromRGB(255, 204, 92)
	ghostRight.ImageTransparency = 1
	ghostRight.ZIndex = 2017
	ghostRight.Parent = root
	ghostRight:FindFirstChildOfClass("UIScale").Scale = 1

	local kicker = Instance.new("TextLabel")
	kicker.Size = UDim2.fromScale(0.7, 0.035)
	kicker.AnchorPoint = Vector2.new(0.5, 0.5)
	kicker.Position = UDim2.fromScale(0.5, 0.235)
	kicker.BackgroundTransparency = 1
	kicker.Text = "R E B I R T H   C O M P L E T E"
	kicker.TextColor3 = Color3.fromRGB(127, 218, 157)
	kicker.TextTransparency = 1
	kicker.Font = Enum.Font.GothamMedium
	kicker.TextSize = 13
	kicker.ZIndex = 2025
	kicker.Parent = root

	local number = Instance.new("TextLabel")
	number.Size = UDim2.fromScale(0.72, 0.12)
	number.AnchorPoint = Vector2.new(0.5, 0.5)
	number.Position = UDim2.fromScale(0.5, 0.315)
	number.BackgroundTransparency = 1
	number.Text = tostring(rebirthNumber)
	number.TextColor3 = Color3.fromRGB(249, 255, 251)
	number.TextTransparency = 1
	number.Font = Enum.Font.GothamBlack
	number.TextScaled = true
	number.ZIndex = 2025
	number.Parent = root

	local numberConstraint = Instance.new("UITextSizeConstraint")
	numberConstraint.MinTextSize = 44
	numberConstraint.MaxTextSize = 92
	numberConstraint.Parent = number

	local numberScale = Instance.new("UIScale")
	numberScale.Scale = 1.35
	numberScale.Parent = number

	local luckLine = Instance.new("Frame")
	luckLine.Size = UDim2.fromOffset(0, 1)
	luckLine.AnchorPoint = Vector2.new(0.5, 0.5)
	luckLine.Position = UDim2.fromScale(0.5, 0.695)
	luckLine.BackgroundColor3 = Color3.fromRGB(74, 201, 119)
	luckLine.BackgroundTransparency = 0.35
	luckLine.BorderSizePixel = 0
	luckLine.ZIndex = 2024
	luckLine.Parent = root

	local luckLabel = Instance.new("TextLabel")
	luckLabel.Size = UDim2.fromScale(0.6, 0.04)
	luckLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	luckLabel.Position = UDim2.fromScale(0.5, 0.735)
	luckLabel.BackgroundTransparency = 1
	luckLabel.Text = "LUCK MULTIPLIER"
	luckLabel.TextColor3 = Color3.fromRGB(126, 151, 135)
	luckLabel.TextTransparency = 1
	luckLabel.Font = Enum.Font.GothamBold
	luckLabel.TextSize = 11
	luckLabel.ZIndex = 2025
	luckLabel.Parent = root

	local luckValue = Instance.new("TextLabel")
	luckValue.Size = UDim2.fromScale(0.6, 0.075)
	luckValue.AnchorPoint = Vector2.new(0.5, 0.5)
	luckValue.Position = UDim2.fromScale(0.5, 0.785)
	luckValue.BackgroundTransparency = 1
	luckValue.Text = formatNumber(newLuck) .. "x"
	luckValue.TextColor3 = Color3.fromRGB(107, 255, 158)
	luckValue.TextTransparency = 1
	luckValue.Font = Enum.Font.GothamBlack
	luckValue.TextSize = 31
	luckValue.ZIndex = 2025
	luckValue.Parent = root

	local function playSound(id, volume, speed)
		local sound = Instance.new("Sound")
		sound.SoundId = id
		sound.Volume = volume
		sound.PlaybackSpeed = speed or 1
		sound.Parent = SoundService
		sound:Play()
		Debris:AddItem(sound, 5)
	end

	local function createRing(size, ringColor, thickness, zIndex)
		local ring = Instance.new("Frame")
		ring.Size = UDim2.fromScale(size, size)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = center
		ring.BackgroundTransparency = 1
		ring.ZIndex = zIndex or 2008
		ring.Parent = root
		Instance.new("UIAspectRatioConstraint", ring).AspectRatio = 1
		Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)

		local stroke = Instance.new("UIStroke")
		stroke.Color = ringColor
		stroke.Thickness = thickness
		stroke.Transparency = 0
		stroke.Parent = ring
		return ring, stroke
	end

	-- PHASE 1: compression
	TS:Create(shade, TweenInfo.new(0.28), {BackgroundTransparency = 0.1}):Play()
	TS:Create(vignette, TweenInfo.new(0.35), {ImageTransparency = 0.16}):Play()
	TS:Create(topBar, TweenInfo.new(0.38, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1, 0.095)}):Play()
	TS:Create(bottomBar, TweenInfo.new(0.38, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1, 0.095)}):Play()
	TS:Create(blur, TweenInfo.new(0.42), {Size = 10}):Play()
	TS:Create(color, TweenInfo.new(0.42), {
		Contrast = 0.2,
		Saturation = -0.48,
		TintColor = Color3.fromRGB(212, 236, 220)
	}):Play()
	if camera then
		TS:Create(camera, TweenInfo.new(0.78, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			FieldOfView = originalFov + 9
		}):Play()
	end
	playSound("rbxassetid://6066151435", 0.5, 0.72)

	TS:Create(horizonGlow, TweenInfo.new(0.65, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(0.62, 0.004)
	}):Play()
	TS:Create(core, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(54, 54),
		BackgroundTransparency = 0.3
	}):Play()
	TS:Create(coreStroke, TweenInfo.new(0.45), {Transparency = 0.1}):Play()

	for index = 1, 18 do
		local angle = math.rad((360 / 18) * index)
		local startDistance = 0.39
		local streak = Instance.new("Frame")
		streak.Size = UDim2.fromOffset(math.random(18, 38), 2)
		streak.AnchorPoint = Vector2.new(0.5, 0.5)
		streak.Position = UDim2.fromScale(
			0.5 + math.cos(angle) * startDistance,
			0.47 + math.sin(angle) * startDistance
		)
		streak.Rotation = math.deg(angle)
		streak.BackgroundColor3 = index % 5 == 0 and Color3.fromRGB(255, 211, 103) or Color3.fromRGB(91, 235, 139)
		streak.BackgroundTransparency = 0.2
		streak.BorderSizePixel = 0
		streak.ZIndex = 2007
		streak.Parent = root

		local delayTime = math.random(0, 18) / 100
		task.delay(delayTime, function()
			if not streak.Parent then return end
			local tween = TS:Create(streak, TweenInfo.new(0.58, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
				Position = center,
				Size = UDim2.fromOffset(4, 2),
				BackgroundTransparency = 0.8
			})
			tween:Play()
			tween.Completed:Connect(function() streak:Destroy() end)
		end)
	end

	task.delay(0.2, function()
		if not root.Parent then return end
		TS:Create(clover, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			ImageTransparency = 0.08,
			Rotation = -8
		}):Play()
		TS:Create(cloverScale, TweenInfo.new(0.62, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Scale = 0.72
		}):Play()
	end)

	-- PHASE 2: impact
	task.delay(0.82, function()
		if not root.Parent then return end
		flash.BackgroundTransparency = 0
		TS:Create(flash, TweenInfo.new(0.34, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1
		}):Play()
		TS:Create(blur, TweenInfo.new(0.08), {Size = 28}):Play()
		task.delay(0.09, function()
			if blur.Parent then TS:Create(blur, TweenInfo.new(0.5), {Size = 7}):Play() end
		end)
		if camera then
			camera.FieldOfView = originalFov - 4
			TS:Create(camera, TweenInfo.new(0.52, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				FieldOfView = originalFov
			}):Play()
		end
		playSound("rbxassetid://9069609268", 1, 0.92)

		TS:Create(core, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(190, 190),
			BackgroundTransparency = 1
		}):Play()
		TS:Create(coreStroke, TweenInfo.new(0.28), {Transparency = 1}):Play()
		TS:Create(cloverScale, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1.08}):Play()
		TS:Create(clover, TweenInfo.new(0.38), {ImageTransparency = 0, Rotation = 0}):Play()

		ghostLeft.Position = UDim2.new(0.5, -7, 0.47, 0)
		ghostRight.Position = UDim2.new(0.5, 7, 0.47, 0)
		ghostLeft.ImageTransparency = 0.48
		ghostRight.ImageTransparency = 0.55
		TS:Create(ghostLeft, TweenInfo.new(0.22), {ImageTransparency = 1, Position = center}):Play()
		TS:Create(ghostRight, TweenInfo.new(0.22), {ImageTransparency = 1, Position = center}):Play()

		for index = 1, 4 do
			local ringColor = index == 2 and Color3.fromRGB(255, 213, 106) or Color3.fromRGB(90, 255, 148)
			local ring, ringStroke = createRing(0.07 + index * 0.015, ringColor, 3.4 - index * 0.45, 2009 - index)
			task.delay((index - 1) * 0.055, function()
				if not ring.Parent then return end
				TS:Create(ring, TweenInfo.new(0.72, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					Size = UDim2.fromScale(0.46 + index * 0.085, 0.46 + index * 0.085)
				}):Play()
				local fade = TS:Create(ringStroke, TweenInfo.new(0.72), {Transparency = 1})
				fade:Play()
				fade.Completed:Connect(function() ring:Destroy() end)
			end)
		end

		for index = 1, 42 do
			local shard = Instance.new("Frame")
			local long = math.random(8, 24)
			shard.Size = UDim2.fromOffset(long, math.random(2, 4))
			shard.AnchorPoint = Vector2.new(0.5, 0.5)
			shard.Position = center
			shard.BackgroundColor3 = index % 6 == 0 and Color3.fromRGB(255, 216, 119) or Color3.fromRGB(112, 255, 161)
			shard.BorderSizePixel = 0
			shard.ZIndex = 2012
			shard.Parent = root

			local angle = math.rad((360 / 42) * index + math.random(-5, 5))
			local distance = math.random(18, 42) / 100
			shard.Rotation = math.deg(angle)
			local tween = TS:Create(shard, TweenInfo.new(math.random(52, 92) / 100, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.fromScale(
					0.5 + math.cos(angle) * distance,
					0.47 + math.sin(angle) * distance
				),
				Size = UDim2.fromOffset(2, 2),
				BackgroundTransparency = 1
			})
			tween:Play()
			Debris:AddItem(shard, 1.1)
		end
	end)

	-- PHASE 3: result
	task.delay(1.08, function()
		if not root.Parent then return end
		TS:Create(kicker, TweenInfo.new(0.32), {TextTransparency = 0}):Play()
		TS:Create(number, TweenInfo.new(0.32), {TextTransparency = 0}):Play()
		TS:Create(numberScale, TweenInfo.new(0.48, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1}):Play()
	end)

	task.delay(1.42, function()
		if not root.Parent then return end
		TS:Create(luckLine, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(260, 1)
		}):Play()
		TS:Create(luckLabel, TweenInfo.new(0.32), {TextTransparency = 0}):Play()
		TS:Create(luckValue, TweenInfo.new(0.32), {TextTransparency = 0}):Play()
	end)

	task.delay(2.75, function()
		if not root.Parent then return end
		TS:Create(cloverScale, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {Scale = 0.86}):Play()
		TS:Create(clover, TweenInfo.new(0.4), {ImageTransparency = 1}):Play()
		TS:Create(horizonGlow, TweenInfo.new(0.4), {Size = UDim2.fromScale(0, 0.004), BackgroundTransparency = 1}):Play()
		for _, object in ipairs({kicker, number, luckLabel, luckValue}) do
			TS:Create(object, TweenInfo.new(0.36), {TextTransparency = 1}):Play()
		end
		TS:Create(luckLine, TweenInfo.new(0.36), {BackgroundTransparency = 1}):Play()
	end)

	task.delay(3.0, function()
		if not root.Parent then return end
		TS:Create(topBar, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.fromScale(1, 0)}):Play()
		TS:Create(bottomBar, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.fromScale(1, 0)}):Play()
		TS:Create(shade, TweenInfo.new(0.42), {BackgroundTransparency = 1}):Play()
		TS:Create(vignette, TweenInfo.new(0.42), {ImageTransparency = 1}):Play()
		TS:Create(blur, TweenInfo.new(0.42), {Size = 0}):Play()
		TS:Create(color, TweenInfo.new(0.42), {
			Contrast = 0,
			Saturation = 0,
			TintColor = Color3.fromRGB(255, 255, 255)
		}):Play()
		if camera then
			TS:Create(camera, TweenInfo.new(0.42), {FieldOfView = originalFov}):Play()
		end
	end)

	task.delay(3.5, function()
		if camera then camera.FieldOfView = originalFov end
		if root then root:Destroy() end
		if blur then blur:Destroy() end
		if color then color:Destroy() end
	end)
end

-- ================================================================
-- REBIRTH V4 — SYSTEM REBUILD / BIOS BOOT
-- Oyunun PC temasına özel. V2 ve V3 geri dönüş için yukarıda duruyor.
-- ================================================================
local function playRebirthEffectsV4(rebirthNumber, newLuck)
	local Lighting = game:GetService("Lighting")
	local SoundService = game:GetService("SoundService")
	local Debris = game:GetService("Debris")
	local camera = workspace.CurrentCamera
	local originalFov = camera and camera.FieldOfView or 70
	local oldLuck = math.max(1, newLuck / 2)

	for _, name in ipairs({"RebirthCinematic", "RebirthCinematicPro", "RebirthSystemRebuild"}) do
		local previous = mainUI:FindFirstChild(name)
		if previous then previous:Destroy() end
	end
	for _, name in ipairs({"RebirthCinematicBlur", "RebirthCinematicColor", "RebirthProBlur", "RebirthProColor", "RebirthBootBlur", "RebirthBootColor"}) do
		local previous = Lighting:FindFirstChild(name)
		if previous then previous:Destroy() end
	end

	local CYAN = Color3.fromRGB(77, 223, 255)
	local CYAN_SOFT = Color3.fromRGB(134, 236, 255)
	local AMBER = Color3.fromRGB(255, 190, 76)
	local GREEN = Color3.fromRGB(79, 231, 151)
	local TEXT = Color3.fromRGB(221, 232, 239)
	local MUTED = Color3.fromRGB(91, 111, 124)
	local PANEL = Color3.fromRGB(8, 15, 20)

	local function corner(parent, radius)
		local value = Instance.new("UICorner")
		value.CornerRadius = UDim.new(0, radius)
		value.Parent = parent
		return value
	end

	local function stroke(parent, colorValue, thickness, transparency)
		local value = Instance.new("UIStroke")
		value.Color = colorValue
		value.Thickness = thickness
		value.Transparency = transparency or 0
		value.Parent = parent
		return value
	end

	local function sound(id, volume, speed)
		local value = Instance.new("Sound")
		value.SoundId = id
		value.Volume = volume
		value.PlaybackSpeed = speed or 1
		value.Parent = SoundService
		value:Play()
		Debris:AddItem(value, 5)
	end

	local root = Instance.new("Frame")
	root.Name = "RebirthSystemRebuild"
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = Color3.fromRGB(2, 6, 9)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.ClipsDescendants = true
	root.ZIndex = 3000
	root.Parent = mainUI

	local grid = Instance.new("Frame")
	grid.Name = "DiagnosticGrid"
	grid.Size = UDim2.fromScale(1.2, 1.2)
	grid.AnchorPoint = Vector2.new(0.5, 0.5)
	grid.Position = UDim2.fromScale(0.5, 0.5)
	grid.BackgroundTransparency = 1
	grid.Rotation = -4
	grid.ZIndex = 3001
	grid.Parent = root

	for index = 1, 13 do
		local horizontal = Instance.new("Frame")
		horizontal.Size = UDim2.new(1, 0, 0, 1)
		horizontal.Position = UDim2.fromScale(0, index / 14)
		horizontal.BackgroundColor3 = CYAN
		horizontal.BackgroundTransparency = 0.94
		horizontal.BorderSizePixel = 0
		horizontal.ZIndex = 3001
		horizontal.Parent = grid
	end
	for index = 1, 19 do
		local vertical = Instance.new("Frame")
		vertical.Size = UDim2.new(0, 1, 1, 0)
		vertical.Position = UDim2.fromScale(index / 20, 0)
		vertical.BackgroundColor3 = CYAN
		vertical.BackgroundTransparency = 0.95
		vertical.BorderSizePixel = 0
		vertical.ZIndex = 3001
		vertical.Parent = grid
	end

	local scanline = Instance.new("Frame")
	scanline.Size = UDim2.new(1, 0, 0, 2)
	scanline.Position = UDim2.fromScale(0, -0.04)
	scanline.BackgroundColor3 = CYAN_SOFT
	scanline.BackgroundTransparency = 0.72
	scanline.BorderSizePixel = 0
	scanline.ZIndex = 3040
	scanline.Parent = root

	local scanGradient = Instance.new("UIGradient")
	scanGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.25, 0.4),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.75, 0.4),
		NumberSequenceKeypoint.new(1, 1)
	})
	scanGradient.Parent = scanline

	local blur = Instance.new("BlurEffect")
	blur.Name = "RebirthBootBlur"
	blur.Size = 0
	blur.Parent = Lighting

	local color = Instance.new("ColorCorrectionEffect")
	color.Name = "RebirthBootColor"
	color.Contrast = 0
	color.Saturation = 0
	color.TintColor = Color3.fromRGB(255, 255, 255)
	color.Parent = Lighting

	local topStatus = Instance.new("TextLabel")
	topStatus.Size = UDim2.new(0.5, 0, 0, 26)
	topStatus.Position = UDim2.fromOffset(28, 22)
	topStatus.BackgroundTransparency = 1
	topStatus.Text = "RNG/OS  //  REBUILD ENVIRONMENT"
	topStatus.TextColor3 = MUTED
	topStatus.TextTransparency = 1
	topStatus.Font = Enum.Font.RobotoMono
	topStatus.TextSize = 12
	topStatus.TextXAlignment = Enum.TextXAlignment.Left
	topStatus.ZIndex = 3020
	topStatus.Parent = root

	local sessionId = Instance.new("TextLabel")
	sessionId.Size = UDim2.new(0.42, 0, 0, 26)
	sessionId.AnchorPoint = Vector2.new(1, 0)
	sessionId.Position = UDim2.new(1, -28, 0, 22)
	sessionId.BackgroundTransparency = 1
	sessionId.Text = string.format("GEN_%03d  /  USER_%d", rebirthNumber, player.UserId % 10000)
	sessionId.TextColor3 = MUTED
	sessionId.TextTransparency = 1
	sessionId.Font = Enum.Font.RobotoMono
	sessionId.TextSize = 11
	sessionId.TextXAlignment = Enum.TextXAlignment.Right
	sessionId.ZIndex = 3020
	sessionId.Parent = root

	local terminal = Instance.new("Frame")
	terminal.Name = "BootTerminal"
	terminal.Size = UDim2.fromOffset(310, 184)
	terminal.AnchorPoint = Vector2.new(0, 0.5)
	terminal.Position = UDim2.new(0, 34, 0.5, 0)
	terminal.BackgroundColor3 = PANEL
	terminal.BackgroundTransparency = 1
	terminal.ZIndex = 3010
	terminal.Parent = root
	corner(terminal, 8)
	local terminalStroke = stroke(terminal, Color3.fromRGB(42, 72, 85), 1, 1)

	local terminalHeader = Instance.new("TextLabel")
	terminalHeader.Size = UDim2.new(1, -24, 0, 34)
	terminalHeader.Position = UDim2.fromOffset(12, 4)
	terminalHeader.BackgroundTransparency = 1
	terminalHeader.Text = "> REBIRTH_SEQUENCE.EXE"
	terminalHeader.TextColor3 = CYAN_SOFT
	terminalHeader.TextTransparency = 1
	terminalHeader.Font = Enum.Font.RobotoMono
	terminalHeader.TextSize = 12
	terminalHeader.TextXAlignment = Enum.TextXAlignment.Left
	terminalHeader.ZIndex = 3011
	terminalHeader.Parent = terminal

	local terminalRule = Instance.new("Frame")
	terminalRule.Size = UDim2.new(1, -24, 0, 1)
	terminalRule.Position = UDim2.fromOffset(12, 36)
	terminalRule.BackgroundColor3 = Color3.fromRGB(34, 55, 65)
	terminalRule.BackgroundTransparency = 0.35
	terminalRule.BorderSizePixel = 0
	terminalRule.ZIndex = 3011
	terminalRule.Parent = terminal

	local logMessages = {
		"[ OK ] profile snapshot locked",
		"[ OK ] inventory cache released",
		"[ .. ] purging previous generation",
		"[ .. ] rebuilding probability kernel",
		"[ .. ] recalibrating luck pipeline",
		"[ .. ] initializing generation " .. tostring(rebirthNumber)
	}
	local logLabels = {}
	for index, message in ipairs(logMessages) do
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -24, 0, 20)
		label.Position = UDim2.fromOffset(12, 43 + (index - 1) * 22)
		label.BackgroundTransparency = 1
		label.Text = message
		label.TextColor3 = index <= 2 and GREEN or Color3.fromRGB(153, 174, 184)
		label.TextTransparency = 1
		label.Font = Enum.Font.RobotoMono
		label.TextSize = 10
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 3011
		label.Parent = terminal
		table.insert(logLabels, label)
	end

	local board = Instance.new("Frame")
	board.Name = "CoreBoard"
	board.Size = UDim2.fromOffset(330, 240)
	board.AnchorPoint = Vector2.new(0.5, 0.5)
	board.Position = UDim2.fromScale(0.63, 0.48)
	board.BackgroundColor3 = Color3.fromRGB(7, 19, 24)
	board.BackgroundTransparency = 1
	board.ZIndex = 3010
	board.Parent = root
	corner(board, 18)
	local boardStroke = stroke(board, Color3.fromRGB(38, 91, 105), 1.5, 1)

	local boardScale = Instance.new("UIScale")
	boardScale.Scale = 0.88
	boardScale.Parent = board

	local circuitLines = {}
	local circuitSpecs = {
		{UDim2.fromOffset(0, 55), UDim2.fromOffset(96, 2)},
		{UDim2.new(1, -96, 0, 55), UDim2.fromOffset(96, 2)},
		{UDim2.fromOffset(0, 182), UDim2.fromOffset(104, 2)},
		{UDim2.new(1, -104, 0, 182), UDim2.fromOffset(104, 2)},
		{UDim2.fromOffset(72, 0), UDim2.fromOffset(2, 76)},
		{UDim2.new(1, -74, 0, 0), UDim2.fromOffset(2, 76)},
		{UDim2.new(0, 72, 1, -76), UDim2.fromOffset(2, 76)},
		{UDim2.new(1, -74, 1, -76), UDim2.fromOffset(2, 76)}
	}
	for _, spec in ipairs(circuitSpecs) do
		local line = Instance.new("Frame")
		line.Position = spec[1]
		line.Size = spec[2]
		line.BackgroundColor3 = CYAN
		line.BackgroundTransparency = 0.88
		line.BorderSizePixel = 0
		line.ZIndex = 3011
		line.Parent = board
		table.insert(circuitLines, line)
	end

	local chip = Instance.new("Frame")
	chip.Name = "ProbabilityCore"
	chip.Size = UDim2.fromOffset(116, 116)
	chip.AnchorPoint = Vector2.new(0.5, 0.5)
	chip.Position = UDim2.fromScale(0.5, 0.5)
	chip.BackgroundColor3 = Color3.fromRGB(13, 29, 35)
	chip.BackgroundTransparency = 1
	chip.ZIndex = 3014
	chip.Parent = board
	corner(chip, 10)
	local chipStroke = stroke(chip, CYAN, 2, 1)

	for side = 1, 4 do
		for index = 1, 6 do
			local pin = Instance.new("Frame")
			pin.BackgroundColor3 = Color3.fromRGB(94, 129, 139)
			pin.BackgroundTransparency = 1
			pin.BorderSizePixel = 0
			pin.ZIndex = 3013
			if side == 1 then
				pin.Size = UDim2.fromOffset(14, 3)
				pin.Position = UDim2.fromOffset(-14, 12 + index * 13)
			elseif side == 2 then
				pin.Size = UDim2.fromOffset(14, 3)
				pin.Position = UDim2.new(1, 0, 0, 12 + index * 13)
			elseif side == 3 then
				pin.Size = UDim2.fromOffset(3, 14)
				pin.Position = UDim2.fromOffset(12 + index * 13, -14)
			else
				pin.Size = UDim2.fromOffset(3, 14)
				pin.Position = UDim2.new(0, 12 + index * 13, 1, 0)
			end
			pin.Parent = chip
		end
	end

	local chipCode = Instance.new("TextLabel")
	chipCode.Size = UDim2.new(1, -16, 0, 22)
	chipCode.Position = UDim2.fromOffset(8, 22)
	chipCode.BackgroundTransparency = 1
	chipCode.Text = "RNG CORE"
	chipCode.TextColor3 = MUTED
	chipCode.TextTransparency = 1
	chipCode.Font = Enum.Font.RobotoMono
	chipCode.TextSize = 10
	chipCode.ZIndex = 3015
	chipCode.Parent = chip

	local generationText = Instance.new("TextLabel")
	generationText.Size = UDim2.new(1, -16, 0, 45)
	generationText.Position = UDim2.fromOffset(8, 43)
	generationText.BackgroundTransparency = 1
	generationText.Text = string.format("G%02d", rebirthNumber)
	generationText.TextColor3 = CYAN_SOFT
	generationText.TextTransparency = 1
	generationText.Font = Enum.Font.GothamBlack
	generationText.TextSize = 32
	generationText.ZIndex = 3015
	generationText.Parent = chip

	local coreState = Instance.new("TextLabel")
	coreState.Size = UDim2.new(1, -16, 0, 18)
	coreState.Position = UDim2.fromOffset(8, 87)
	coreState.BackgroundTransparency = 1
	coreState.Text = "OFFLINE"
	coreState.TextColor3 = AMBER
	coreState.TextTransparency = 1
	coreState.Font = Enum.Font.RobotoMono
	coreState.TextSize = 9
	coreState.ZIndex = 3015
	coreState.Parent = chip

	local progressBack = Instance.new("Frame")
	progressBack.Size = UDim2.new(1, -68, 0, 4)
	progressBack.Position = UDim2.new(0, 34, 1, -62)
	progressBack.BackgroundColor3 = Color3.fromRGB(20, 34, 40)
	progressBack.BackgroundTransparency = 1
	progressBack.BorderSizePixel = 0
	progressBack.ZIndex = 3020
	progressBack.Parent = root
	corner(progressBack, 2)

	local progressFill = Instance.new("Frame")
	progressFill.Size = UDim2.fromScale(0, 1)
	progressFill.BackgroundColor3 = CYAN
	progressFill.BackgroundTransparency = 0
	progressFill.BorderSizePixel = 0
	progressFill.ZIndex = 3021
	progressFill.Parent = progressBack
	corner(progressFill, 2)

	local progressText = Instance.new("TextLabel")
	progressText.Size = UDim2.new(1, -68, 0, 24)
	progressText.Position = UDim2.new(0, 34, 1, -51)
	progressText.BackgroundTransparency = 1
	progressText.Text = "PREPARING REBUILD                                      000%"
	progressText.TextColor3 = MUTED
	progressText.TextTransparency = 1
	progressText.Font = Enum.Font.RobotoMono
	progressText.TextSize = 10
	progressText.TextXAlignment = Enum.TextXAlignment.Left
	progressText.ZIndex = 3020
	progressText.Parent = root

	local finalGroup = Instance.new("Frame")
	finalGroup.Size = UDim2.fromScale(1, 0.36)
	finalGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	finalGroup.Position = UDim2.fromScale(0.5, 0.5)
	finalGroup.BackgroundTransparency = 1
	finalGroup.Visible = false
	finalGroup.ZIndex = 3050
	finalGroup.Parent = root

	local finalKicker = Instance.new("TextLabel")
	finalKicker.Size = UDim2.fromScale(1, 0.12)
	finalKicker.BackgroundTransparency = 1
	finalKicker.Text = "BOOT SEQUENCE COMPLETE"
	finalKicker.TextColor3 = CYAN
	finalKicker.TextTransparency = 1
	finalKicker.Font = Enum.Font.RobotoMono
	finalKicker.TextSize = 12
	finalKicker.ZIndex = 3051
	finalKicker.Parent = finalGroup

	local finalTitle = Instance.new("TextLabel")
	finalTitle.Size = UDim2.fromScale(1, 0.38)
	finalTitle.Position = UDim2.fromScale(0, 0.13)
	finalTitle.BackgroundTransparency = 1
	finalTitle.Text = "SYSTEM REBUILT"
	finalTitle.TextColor3 = TEXT
	finalTitle.TextTransparency = 1
	finalTitle.Font = Enum.Font.GothamBlack
	finalTitle.TextScaled = true
	finalTitle.ZIndex = 3051
	finalTitle.Parent = finalGroup
	local finalConstraint = Instance.new("UITextSizeConstraint")
	finalConstraint.MinTextSize = 32
	finalConstraint.MaxTextSize = 68
	finalConstraint.Parent = finalTitle
	local finalScale = Instance.new("UIScale")
	finalScale.Scale = 0.92
	finalScale.Parent = finalTitle

	local generationResult = Instance.new("TextLabel")
	generationResult.Size = UDim2.fromScale(1, 0.16)
	generationResult.Position = UDim2.fromScale(0, 0.52)
	generationResult.BackgroundTransparency = 1
	generationResult.Text = string.format("GENERATION %02d", rebirthNumber)
	generationResult.TextColor3 = Color3.fromRGB(148, 166, 176)
	generationResult.TextTransparency = 1
	generationResult.Font = Enum.Font.RobotoMono
	generationResult.TextSize = 14
	generationResult.ZIndex = 3051
	generationResult.Parent = finalGroup

	local luckResult = Instance.new("TextLabel")
	luckResult.Size = UDim2.fromScale(1, 0.2)
	luckResult.Position = UDim2.fromScale(0, 0.72)
	luckResult.BackgroundTransparency = 1
	luckResult.Text = string.format("LUCK PIPELINE   %s  >  %s", formatNumber(oldLuck) .. "x", formatNumber(newLuck) .. "x")
	luckResult.TextColor3 = GREEN
	luckResult.TextTransparency = 1
	luckResult.Font = Enum.Font.RobotoMono
	luckResult.TextSize = 15
	luckResult.ZIndex = 3051
	luckResult.Parent = finalGroup

	local progressValue = Instance.new("NumberValue")
	progressValue.Value = 0
	progressValue.Parent = root
	progressValue.Changed:Connect(function(value)
		local percent = math.clamp(math.floor(value + 0.5), 0, 100)
		progressFill.Size = UDim2.fromScale(percent / 100, 1)
		local state
		if percent < 28 then
			state = "PURGING PREVIOUS GENERATION"
		elseif percent < 58 then
			state = "REBUILDING PROBABILITY KERNEL"
		elseif percent < 82 then
			state = "CALIBRATING LUCK PIPELINE"
		else
			state = "BOOTING NEW GENERATION"
		end
		progressText.Text = string.format("%-52s %03d%%", state, percent)
	end)

	-- BOOT: ekranı devral
	TS:Create(root, TweenInfo.new(0.22), {BackgroundTransparency = 0.03}):Play()
	TS:Create(blur, TweenInfo.new(0.3), {Size = 9}):Play()
	TS:Create(color, TweenInfo.new(0.3), {
		Contrast = 0.16,
		Saturation = -0.58,
		TintColor = Color3.fromRGB(208, 229, 234)
	}):Play()
	if camera then
		TS:Create(camera, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			FieldOfView = originalFov + 6
		}):Play()
	end
	TS:Create(topStatus, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
	TS:Create(sessionId, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
	TS:Create(scanline, TweenInfo.new(1.25, Enum.EasingStyle.Linear), {Position = UDim2.fromScale(0, 1.04)}):Play()
	sound("rbxassetid://6066151435", 0.4, 0.62)

	task.delay(0.18, function()
		if not root.Parent then return end
		TS:Create(terminal, TweenInfo.new(0.25), {BackgroundTransparency = 0.08}):Play()
		TS:Create(terminalStroke, TweenInfo.new(0.25), {Transparency = 0.28}):Play()
		TS:Create(terminalHeader, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
		TS:Create(board, TweenInfo.new(0.35), {BackgroundTransparency = 0.08}):Play()
		TS:Create(boardStroke, TweenInfo.new(0.35), {Transparency = 0.3}):Play()
		TS:Create(boardScale, TweenInfo.new(0.42, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1}):Play()
		TS:Create(progressBack, TweenInfo.new(0.25), {BackgroundTransparency = 0.15}):Play()
		TS:Create(progressText, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
	end)

	for index, label in ipairs(logLabels) do
		task.delay(0.28 + index * 0.16, function()
			if not label.Parent then return end
			TS:Create(label, TweenInfo.new(0.12), {TextTransparency = 0}):Play()
			if index >= 3 then
				label.TextColor3 = index == #logLabels and AMBER or CYAN_SOFT
			end
		end)
	end

	task.delay(0.28, function()
		if not root.Parent then return end
		TS:Create(chip, TweenInfo.new(0.35), {BackgroundTransparency = 0.04}):Play()
		TS:Create(chipStroke, TweenInfo.new(0.35), {Transparency = 0.25}):Play()
		TS:Create(chipCode, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
		TS:Create(generationText, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
		TS:Create(coreState, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
		for _, child in ipairs(chip:GetChildren()) do
			if child:IsA("Frame") then
				TS:Create(child, TweenInfo.new(0.3), {BackgroundTransparency = 0.18}):Play()
			end
		end
	end)

	TS:Create(progressValue, TweenInfo.new(1.45, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Value = 76}):Play()

	-- Veri paketleri çekirdeğe akar
	for index = 1, 28 do
		task.delay(0.3 + index * 0.035, function()
			if not root.Parent then return end
			local packet = Instance.new("Frame")
			packet.Size = UDim2.fromOffset(math.random(4, 9), 2)
			packet.AnchorPoint = Vector2.new(0.5, 0.5)
			local fromLeft = index % 2 == 0
			packet.Position = UDim2.fromScale(fromLeft and -0.02 or 1.02, math.random(22, 78) / 100)
			packet.BackgroundColor3 = index % 7 == 0 and AMBER or CYAN
			packet.BorderSizePixel = 0
			packet.ZIndex = 3018
			packet.Parent = root
			local targetX = board.Position.X.Scale + math.random(-8, 8) / 100
			local targetY = board.Position.Y.Scale + math.random(-9, 9) / 100
			local tween = TS:Create(packet, TweenInfo.new(math.random(35, 58) / 100, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(targetX, targetY),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(2, 2)
			})
			tween:Play()
			Debris:AddItem(packet, 0.8)
		end)
	end

	-- POWER CYCLE
	task.delay(1.52, function()
		if not root.Parent then return end
		coreState.Text = "POWER CYCLING"
		coreState.TextColor3 = AMBER
		sound("rbxassetid://9069609268", 0.85, 0.78)
		if camera then
			camera.FieldOfView = originalFov - 3
			TS:Create(camera, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				FieldOfView = originalFov
			}):Play()
		end

		local flash = Instance.new("Frame")
		flash.Size = UDim2.fromScale(1, 1)
		flash.BackgroundColor3 = Color3.fromRGB(210, 249, 255)
		flash.BackgroundTransparency = 0
		flash.BorderSizePixel = 0
		flash.ZIndex = 3090
		flash.Parent = root
		TS:Create(flash, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1
		}):Play()
		Debris:AddItem(flash, 0.4)

		TS:Create(blur, TweenInfo.new(0.06), {Size = 25}):Play()
		task.delay(0.07, function()
			if blur.Parent then TS:Create(blur, TweenInfo.new(0.4), {Size = 5}):Play() end
		end)

		for _, line in ipairs(circuitLines) do
			line.BackgroundTransparency = 0.08
			TS:Create(line, TweenInfo.new(0.55), {BackgroundTransparency = 0.72}):Play()
		end
		chip.BackgroundColor3 = Color3.fromRGB(12, 41, 44)
		chipStroke.Color = GREEN
		chipStroke.Transparency = 0.08
		generationText.TextColor3 = Color3.fromRGB(191, 255, 215)
		coreState.Text = "ONLINE"
		coreState.TextColor3 = GREEN

		for index = 1, 24 do
			local spark = Instance.new("Frame")
			spark.Size = UDim2.fromOffset(math.random(5, 16), 2)
			spark.AnchorPoint = Vector2.new(0.5, 0.5)
			spark.Position = board.Position
			spark.BackgroundColor3 = index % 5 == 0 and AMBER or GREEN
			spark.BorderSizePixel = 0
			spark.ZIndex = 3025
			spark.Parent = root
			local angle = math.rad((360 / 24) * index + math.random(-5, 5))
			local distance = math.random(12, 28) / 100
			spark.Rotation = math.deg(angle)
			TS:Create(spark, TweenInfo.new(math.random(40, 70) / 100, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				Position = UDim2.fromScale(
					board.Position.X.Scale + math.cos(angle) * distance,
					board.Position.Y.Scale + math.sin(angle) * distance
				),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(2, 2)
			}):Play()
			Debris:AddItem(spark, 0.8)
		end

		TS:Create(progressValue, TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Value = 100}):Play()
	end)

	-- FINAL BOOT SCREEN
	task.delay(2.2, function()
		if not root.Parent then return end
		for _, object in ipairs({terminal, board, progressBack}) do
			TS:Create(object, TweenInfo.new(0.28), {BackgroundTransparency = 1}):Play()
		end
		TS:Create(terminalStroke, TweenInfo.new(0.22), {Transparency = 1}):Play()
		TS:Create(boardStroke, TweenInfo.new(0.22), {Transparency = 1}):Play()
		TS:Create(progressText, TweenInfo.new(0.22), {TextTransparency = 1}):Play()
		TS:Create(progressFill, TweenInfo.new(0.22), {BackgroundTransparency = 1}):Play()
		TS:Create(terminalRule, TweenInfo.new(0.22), {BackgroundTransparency = 1}):Play()
		TS:Create(topStatus, TweenInfo.new(0.22), {TextTransparency = 1}):Play()
		TS:Create(sessionId, TweenInfo.new(0.22), {TextTransparency = 1}):Play()
		for _, line in ipairs(circuitLines) do
			TS:Create(line, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
		end
		for _, label in ipairs(logLabels) do
			TS:Create(label, TweenInfo.new(0.18), {TextTransparency = 1}):Play()
		end
		for _, object in ipairs({terminalHeader, chipCode, generationText, coreState}) do
			TS:Create(object, TweenInfo.new(0.18), {TextTransparency = 1}):Play()
		end
		TS:Create(chip, TweenInfo.new(0.24), {BackgroundTransparency = 1}):Play()
		TS:Create(chipStroke, TweenInfo.new(0.24), {Transparency = 1}):Play()
		for _, child in ipairs(chip:GetChildren()) do
			if child:IsA("Frame") then
				TS:Create(child, TweenInfo.new(0.18), {BackgroundTransparency = 1}):Play()
			end
		end

		finalGroup.Visible = true
		TS:Create(finalKicker, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
		TS:Create(finalTitle, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
		TS:Create(finalScale, TweenInfo.new(0.42, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale = 1}):Play()
		task.delay(0.18, function()
			if not root.Parent then return end
			TS:Create(generationResult, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
			TS:Create(luckResult, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
		end)
	end)

	task.delay(3.6, function()
		if not root.Parent then return end
		for _, object in ipairs({finalKicker, finalTitle, generationResult, luckResult}) do
			TS:Create(object, TweenInfo.new(0.28), {TextTransparency = 1}):Play()
		end
		TS:Create(root, TweenInfo.new(0.38), {BackgroundTransparency = 1}):Play()
		TS:Create(grid, TweenInfo.new(0.38), {BackgroundTransparency = 1}):Play()
		TS:Create(blur, TweenInfo.new(0.38), {Size = 0}):Play()
		TS:Create(color, TweenInfo.new(0.38), {
			Contrast = 0,
			Saturation = 0,
			TintColor = Color3.fromRGB(255, 255, 255)
		}):Play()
		if camera then
			TS:Create(camera, TweenInfo.new(0.38), {FieldOfView = originalFov}):Play()
		end
	end)

	task.delay(4.05, function()
		if camera then camera.FieldOfView = originalFov end
		if root then root:Destroy() end
		if blur then blur:Destroy() end
		if color then color:Destroy() end
	end)
end

-- ================================================================
-- REBIRT PANELİ — GÖSTERGE GÜNCELLEME
-- bg = REBIRTBG Frame'i
-- ================================================================
local function getBG(screenGui)
	return screenGui:FindFirstChild("REBIRTBG")
end

-- ================================================================
-- REBIRT PANELİ — PROGRESS BAR DESTEĞİ
-- ================================================================
local function getProgressBarLegacy(bg)
	local bar = bg:FindFirstChild("RebirthProgressBar", true) 
		or bg:FindFirstChild("ProgressBar", true)
		or bg:FindFirstChild("ProgressFrame", true)
		or bg:FindFirstChild("Progress", true)
		
	if not bar then
		-- Dinamik olarak Progress Bar oluşturuyoruz (Roblox Studio'da yoksa kırılmasın)
		bar = Instance.new("Frame")
		bar.Name = "RebirthProgressBar"
		bar.Size = UDim2.new(0.42, 0, 0.07, 0)
		
		-- Azıcık daha sola ve biraz daha yukarı
		bar.AnchorPoint = Vector2.new(0.5, 0)
		bar.Position = UDim2.new(0.55, 0, 0.01, 0)
		
		-- Üstteki "Rebirth" başlık yazısının yanına hizalamak istersen diye alternatif (Kullanmadık, direkt ortaya koyduk)
		local title = bg:FindFirstChild("Rebirth", true) or bg:FindFirstChild("Title", true)
		if title then
			bar.Position = UDim2.new(title.Position.X.Scale + 0.25, 0, title.Position.Y.Scale, 0)
			bar.AnchorPoint = Vector2.new(0, 0)
		end
		
		bar.BackgroundColor3 = Color3.fromRGB(45, 45, 45) -- Koyu gri kapsül arka plan
		bar.BorderSizePixel = 0
		bar.ZIndex = 5
		bar.Parent = bg
		
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0) -- Tam kapsül yuvarlaklığı
		corner.Parent = bar
		
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(0, 0, 0)
		stroke.Thickness = 2
		stroke.Parent = bar

		-- Yeşil dolgu barı
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.new(0, 0, 1, 0) -- Başlangıçta boş
		fill.BackgroundColor3 = Color3.fromRGB(0, 180, 50) -- Canlı yeşil
		fill.BorderSizePixel = 0
		fill.ZIndex = 6
		fill.Parent = bar
		
		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(0.5, 0)
		fillCorner.Parent = fill
		
		-- Yüzde yazı etiketi
		local label = Instance.new("TextLabel")
		label.Name = "PercentText"
		label.Size = UDim2.new(1, 0, 1, 0)
		label.Position = UDim2.new(0, 0, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = "%0"
		label.TextColor3 = Color3.fromRGB(255, 255, 255)
		label.Font = Enum.Font.FredokaOne
		label.TextSize = 18 -- Buradaki sayıyı (18) değiştirerek yazının boyutunu ayarlayabilirsin
		label.TextStrokeTransparency = 0
		label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		label.ZIndex = 7
		label.Parent = bar
	end
	
	return bar
end

local function getProgressBar(bg)
	local bar = bg:FindFirstChild("RebirthProgressBar", true)
		or bg:FindFirstChild("ProgressBar", true)
		or bg:FindFirstChild("ProgressFrame", true)
		or bg:FindFirstChild("Progress", true)

	if not bar then
		bar = Instance.new("Frame")
		bar.Name = "RebirthProgressBar"
		bar.Parent = bg
	end

	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.new(0.56, 0, 0.017, 0)
	bar.Size = UDim2.new(0.42, 0, 0.066, 0)
	bar.BackgroundColor3 = Color3.fromRGB(22, 29, 36)
	bar.BackgroundTransparency = 0.04
	bar.BorderSizePixel = 0
	bar.ClipsDescendants = true
	bar.ZIndex = 18

	local corner = bar:FindFirstChild("RebirthProgressCorner") or bar:FindFirstChildWhichIsA("UICorner")
	if not corner then
		corner = Instance.new("UICorner")
		corner.Name = "RebirthProgressCorner"
		corner.Parent = bar
	end
	corner.CornerRadius = UDim.new(1, 0)

	local stroke = bar:FindFirstChild("RebirthProgressStroke") or bar:FindFirstChildWhichIsA("UIStroke")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Name = "RebirthProgressStroke"
		stroke.Parent = bar
	end
	stroke.Color = Color3.fromRGB(8, 10, 12)
	stroke.Thickness = 3
	stroke.Transparency = 0

	local bgGradient = bar:FindFirstChild("RebirthProgressBGGradient")
	if not bgGradient then
		bgGradient = Instance.new("UIGradient")
		bgGradient.Name = "RebirthProgressBGGradient"
		bgGradient.Parent = bar
	end
	bgGradient.Rotation = 90
	bgGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(57, 65, 74)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 30, 36))
	})

	local fill = bar:FindFirstChild("Fill", true) or bar:FindFirstChild("Bar", true)
	if not fill then
		fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.Parent = bar
	end
	fill.Name = "Fill"
	fill.BackgroundColor3 = Color3.fromRGB(19, 190, 76)
	fill.BorderSizePixel = 0
	fill.ClipsDescendants = true
	fill.ZIndex = bar.ZIndex + 1

	local fillCorner = fill:FindFirstChild("FillCorner") or fill:FindFirstChildWhichIsA("UICorner")
	if not fillCorner then
		fillCorner = Instance.new("UICorner")
		fillCorner.Name = "FillCorner"
		fillCorner.Parent = fill
	end
	fillCorner.CornerRadius = UDim.new(1, 0)

	local fillGradient = fill:FindFirstChild("FillGradient")
	if not fillGradient then
		fillGradient = Instance.new("UIGradient")
		fillGradient.Name = "FillGradient"
		fillGradient.Parent = fill
	end
	fillGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 174, 63)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(43, 231, 101)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 255, 88))
	})

	local shine = fill:FindFirstChild("TopShine")
	if shine then
		shine:Destroy()
	end

	local label = bar:FindFirstChild("PercentText", true) or bar:FindFirstChildWhichIsA("TextLabel", true)
	if not label then
		label = Instance.new("TextLabel")
		label.Name = "PercentText"
		label.Parent = bar
	end
	label.Name = "PercentText"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.Position = UDim2.new(0, 0, 0, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.TextStrokeTransparency = 0.05
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.ZIndex = bar.ZIndex + 3

	local labelSize = label:FindFirstChild("PercentTextSize")
	if not labelSize then
		labelSize = Instance.new("UITextSizeConstraint")
		labelSize.Name = "PercentTextSize"
		labelSize.Parent = label
	end
	labelSize.MinTextSize = 12
	labelSize.MaxTextSize = 22

	return bar
end

local function updatePanelDisplays(bg)
	local coins    = player:GetAttribute("Coins") or 0
	local btc      = player:GetAttribute("RebirthCoins") or 0
	local luck     = player:GetAttribute("LuckMultiplier") or 1
	local rebirths = player:GetAttribute("Rebirths") or 0
	local cost     = getRebirthCost(rebirths)

	-- Sol taraf (ÖNCE)
	local coinSayi1  = bg:FindFirstChild("COİNSAYI1",  true)
	local btcSayi1   = bg:FindFirstChild("BTCSAYI1",   true)
	local luckSayi1  = bg:FindFirstChild("LUCKSAYI1",  true)

	-- Sağ taraf (SONRA)
	local coinSayi2  = bg:FindFirstChild("COINSAYI2",  true) or bg:FindFirstChild("COİNSAYI2", true)
	local btcSayi2   = bg:FindFirstChild("BTCSAYISI2", true) or bg:FindFirstChild("BTCSAYI2", true)
	local luckSayi2  = bg:FindFirstChild("LUCKSAYI2",  true)

	-- Maliyet ve Rebirth Sayısı
	local btcGereken  = bg:FindFirstChild("BTCGEREKEN", true)
	local anlikRebirt = bg:FindFirstChild("ANLIKREBIRT", true)

	-- SOL (şu anki değerler)
	if coinSayi1  then coinSayi1.Text  = formatNumber(coins) end
	if btcSayi1   then btcSayi1.Text   = formatNumber(btc) end
	if luckSayi1  then luckSayi1.Text  = formatNumber(luck) .. "x" end

	-- SAĞ (rebirth sonrası)
	if coinSayi2  then coinSayi2.Text  = "0" end
	
	if btcSayi2   then 
		local remainingBtc = btc - cost
		btcSayi2.Text = formatNumber(remainingBtc)
		if remainingBtc < 0 then
			btcSayi2.TextColor3 = Color3.fromRGB(255, 75, 75) -- Yetersiz (Kırmızı)
		else
			btcSayi2.TextColor3 = Color3.fromRGB(75, 255, 75) -- Yeterli (Yeşil)
		end
	end
	
	if luckSayi2  then luckSayi2.Text  = formatNumber(luck * 2) .. "x" end

	-- Maliyet (Büyük Kutu)
	if btcGereken then 
		btcGereken.Text = formatNumber(btc) .. " / " .. formatNumber(cost) 
	end

	-- Buton Yanındaki Rebirth Sayısı
	if anlikRebirt then 
		anlikRebirt.Text = tostring(rebirths) 
	end

	-- Progress Bar'ı Güncelle/Oluştur
	local progressBar = getProgressBar(bg)
	if progressBar then
		local fill = progressBar:FindFirstChild("Fill", true) or progressBar:FindFirstChild("Bar", true)
		local label = progressBar:FindFirstChild("PercentText", true) or progressBar:FindFirstChild("TextLabel", true) or progressBar:FindFirstChildWhichIsA("TextLabel", true)
		
		local ratio = math.clamp(btc / cost, 0, 1)
		local percent = math.floor(ratio * 100)
		
		if label then
			label.Text = "%" .. tostring(percent)
		end
		
		if fill then
			-- Pürüzsüz animasyonlu dolum
			TS:Create(fill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.new(ratio, 0, 1, 0)
			}):Play()
		end
	end
end

local function styleRebirthButton(button)
	if not button then return end

	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.BackgroundColor3 = Color3.fromRGB(5, 124, 30)
	button.BorderSizePixel = 0
	button.ClipsDescendants = true
	button.ZIndex = math.max(button.ZIndex, 20)

	if button:IsA("TextButton") then
		button.Text = "REBIRTH!"
		button.TextColor3 = Color3.fromRGB(255, 255, 255)
		button.TextScaled = true
		button.Font = Enum.Font.FredokaOne
		button.TextXAlignment = Enum.TextXAlignment.Center
		button.TextYAlignment = Enum.TextYAlignment.Center
		button.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		button.TextStrokeTransparency = 0.08
	end

	local corner = button:FindFirstChild("RebirthButtonCorner") or button:FindFirstChildWhichIsA("UICorner")
	if not corner then
		corner = Instance.new("UICorner")
		corner.Name = "RebirthButtonCorner"
		corner.Parent = button
	end
	corner.CornerRadius = UDim.new(0, 20)

	local stroke = button:FindFirstChild("RebirthButtonStroke") or button:FindFirstChildWhichIsA("UIStroke")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Name = "RebirthButtonStroke"
		stroke.Parent = button
	end
	stroke.Color = Color3.fromRGB(3, 58, 14)
	stroke.Thickness = 5
	stroke.Transparency = 0

	local gradient = button:FindFirstChild("RebirthButtonGradient")
	if not gradient then
		gradient = Instance.new("UIGradient")
		gradient.Name = "RebirthButtonGradient"
		gradient.Parent = button
	end
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 196, 61)),
		ColorSequenceKeypoint.new(0.52, Color3.fromRGB(4, 137, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 98, 25))
	})

	local titleLabel = button:FindFirstChild("RebirthButtonTitle")
	if not titleLabel then
		titleLabel = Instance.new("TextLabel")
		titleLabel.Name = "RebirthButtonTitle"
		titleLabel.Parent = button
	end

	local textTargets = {titleLabel}
	for _, child in ipairs(button:GetDescendants()) do
		if child:IsA("TextLabel") or child:IsA("TextButton") then
			local txt = string.upper(child.Text or "")
			if child == titleLabel or string.find(txt, "REBIRTH") or child.Name == "TextLabel" or child.Name == "Label" then
				table.insert(textTargets, child)
			end
		end
	end

	for _, child in ipairs(textTargets) do
		if child and child.Parent then
				for _, grandChild in ipairs(child:GetChildren()) do
					if grandChild:IsA("UIAspectRatioConstraint") then
						grandChild:Destroy()
					end
				end
				child.AnchorPoint = Vector2.new(0.5, 0.5)
				child.Position = UDim2.new(0.5, 0, 0.5, 0)
				child.Size = UDim2.new(1, -22, 1, -14)
				child.BackgroundTransparency = 1
				child.Text = "REBIRTH!"
				child.TextColor3 = Color3.fromRGB(255, 255, 255)
				child.TextScaled = true
				child.Font = Enum.Font.FredokaOne
				child.TextXAlignment = Enum.TextXAlignment.Center
				child.TextYAlignment = Enum.TextYAlignment.Center
				child.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
				child.TextStrokeTransparency = 0.08
				child.ZIndex = button.ZIndex + 2

				local sizeConstraint = child:FindFirstChild("RebirthButtonTextSize")
				if not sizeConstraint then
					sizeConstraint = Instance.new("UITextSizeConstraint")
					sizeConstraint.Name = "RebirthButtonTextSize"
					sizeConstraint.Parent = child
				end
				sizeConstraint.MinTextSize = 18
				sizeConstraint.MaxTextSize = 34
		end
	end
end

-- ================================================================
-- PANEL AÇ / KAPAT — REBIRTBG.Visible (Bounce Efektiyle)
-- ================================================================
local isAnimating = false
local panelOrigSizes = {}

local function makeTween(frame, origSize, scl, tInfo)
	local newSize = UDim2.new(
		origSize.X.Scale * scl,
		origSize.X.Offset * scl,
		origSize.Y.Scale * scl,
		origSize.Y.Offset * scl
	)
	return TS:Create(frame, tInfo, {Size = newSize})
end

local function openPanel(screenGui)
	local bg = getBG(screenGui)
	if not bg then
		warn("[Taha Rebirth] REBIRTBG bulunamadı! REBIRTUI içinde 'REBIRTBG' adlı Frame olmalı.")
		return
	end
	if isAnimating then return end

	updatePanelDisplays(bg)
	styleRebirthButton(bg:FindFirstChild("REBÄ°RTBUTTON2", true) or bg:FindFirstChild("REBIRTBUTTON2", true) or bg:FindFirstChild("REBIRTTBUTTON2", true))

	if not panelOrigSizes[bg] then
		panelOrigSizes[bg] = bg.Size
	end
	local origSize = panelOrigSizes[bg]

	bg.Size = UDim2.new(0, 0, 0, 0)
	bg.BackgroundTransparency = 1 -- Arka plan görünmez kalacak
	bg.Visible = true

	isAnimating = true

	local tInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	
	local tweens = {
		makeTween(bg, origSize, 1.2, tInfo),
		makeTween(bg, origSize, 0.8, tInfo),
		makeTween(bg, origSize, 1, tInfo)
	}

	tweens[1]:Play()
	tweens[1].Completed:Connect(function()
		tweens[2]:Play()
	end)
	tweens[2].Completed:Connect(function()
		tweens[3]:Play()
	end)
	tweens[3].Completed:Connect(function()
		isAnimating = false
	end)
end

local function closePanel(screenGui)
	local bg = getBG(screenGui)
	if not bg then return end
	if isAnimating then return end

	if not panelOrigSizes[bg] then
		panelOrigSizes[bg] = bg.Size
	end
	local origSize = panelOrigSizes[bg]

	isAnimating = true

	local tInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	local tOut = makeTween(bg, origSize, 0, tInfo)
	
	tOut:Play()
	tOut.Completed:Connect(function()
		bg.Visible = false
		bg.Size = origSize
		bg.BackgroundTransparency = 1 -- Gizliyken ve açıldığında hep 1 kalsın
		isAnimating = false
	end)
end

-- ================================================================
-- REBIRTH İŞLEMİ
-- ================================================================
local isRebirthing = false
local function doRebirth(screenGui)
	if isRebirthing then return end
	isRebirthing = true

	local bg = getBG(screenGui)
	local btc      = player:GetAttribute("RebirthCoins") or 0
	local rebirths = player:GetAttribute("Rebirths") or 0
	local cost     = getRebirthCost(rebirths)

	if btc < cost then
		-- Yetersiz BTC: Butonu salla
		local btn = bg and (bg:FindFirstChild("REBİRTBUTTON2", true) or bg:FindFirstChild("REBIRTBUTTON2", true) or bg:FindFirstChild("REBIRTTBUTTON2", true))
		if btn then
			local origPos = btn.Position
			local shakeInfo = TweenInfo.new(0.06)
			local s1 = TS:Create(btn, shakeInfo, {Position = origPos - UDim2.new(0, 8, 0, 0)})
			local s2 = TS:Create(btn, shakeInfo, {Position = origPos + UDim2.new(0, 8, 0, 0)})
			local s3 = TS:Create(btn, shakeInfo, {Position = origPos})
			s1:Play()
			s1.Completed:Connect(function()
				s2:Play()
				s2.Completed:Connect(function()
					s3:Play()
				end)
			end)
		end
		warn("[Taha Rebirth] Rebirth başarısız! Yetersiz BTC. Gereken: " .. tostring(cost) .. ", Sahip olunan: " .. tostring(btc))
		task.delay(0.3, function()
			isRebirthing = false
		end)
		return
	end

	if not rebirthRequest then
		warn("[Taha Rebirth] RebirthRequest bulunamadı; işlem iptal edildi.")
		isRebirthing = false
		return
	end

	local ok, success, newRebirths, newLuck = pcall(function()
		return rebirthRequest:InvokeServer()
	end)
	if not ok or not success then
		warn("[Taha Rebirth] Sunucu rebirth işlemini reddetti.")
		isRebirthing = false
		return
	end

	-- Efektleri çalıştır ve paneli kapat
	closePanel(screenGui)
	playRebirthEffects(newRebirths, newLuck)
	
	-- Butonu bul ve 3 saniyelik geri sayım (bekleme) ekle
	local btn = bg and (bg:FindFirstChild("REBİRTBUTTON2", true) or bg:FindFirstChild("REBIRTBUTTON2", true) or bg:FindFirstChild("REBIRTTBUTTON2", true))
	if btn then
		local overlay = Instance.new("TextLabel")
		overlay.Name = "CooldownOverlay"
		overlay.Size = UDim2.new(1, 0, 1, 0)
		overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		overlay.BackgroundTransparency = 0.5
		overlay.TextScaled = true
		overlay.TextColor3 = Color3.fromRGB(255, 255, 255)
		overlay.Font = Enum.Font.GothamBlack
		overlay.ZIndex = 100
		overlay.Parent = btn
		
		task.spawn(function()
			for i = 3, 1, -1 do
				overlay.Text = "Wait " .. i
				task.wait(1)
			end
			overlay:Destroy()
			isRebirthing = false
		end)
	else
		task.delay(3, function()
			isRebirthing = false
		end)
	end
end

-- ================================================================
-- REBIRT BUTONUNU BAĞLA (MainUI'daki açıcı buton)
-- ================================================================
local function setupRebirthButton(rebirthButton)
	-- Hover efekti
	local hoverScale = rebirthButton:FindFirstChild("HoverScale") or Instance.new("UIScale")
	hoverScale.Name = "HoverScale"
	hoverScale.Scale = 1
	hoverScale.Parent = rebirthButton

	local hoverInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
	rebirthButton.MouseEnter:Connect(function()
		TS:Create(hoverScale, hoverInfo, {Scale = 1.08}):Play()
	end)
	rebirthButton.MouseLeave:Connect(function()
		TS:Create(hoverScale, hoverInfo, {Scale = 1.0}):Play()
	end)

	-- Tıklayınca: REBIRTBG açık mı kapalı mı kontrol et
	local function onToggle()
		local panel = playerGui:FindFirstChild("REBIRTUI")
		if panel then
			local bg = getBG(panel)
			if bg and bg.Visible then
				closePanel(panel)
			else
				openPanel(panel)
			end
		else
			warn("[Taha Rebirth] REBIRTUI bulunamadı! PlayerGui altında 'REBIRTUI' adlı ScreenGui olmalı.")
		end
	end

	if rebirthButton:IsA("GuiButton") then
		rebirthButton.MouseButton1Click:Connect(onToggle)
	else
		local innerBtn = rebirthButton:FindFirstChildWhichIsA("GuiButton", true)
		if innerBtn then
			innerBtn.MouseButton1Click:Connect(onToggle)
		else
			rebirthButton.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					onToggle()
				end
			end)
		end
	end
end

-- ================================================================
-- REBIRT PANELİNİ BAĞLA (REBIRTUI içindeki butonlar)
-- ================================================================
local function setupRebirthPanel(screenGui)
	-- REBIRTBG'yi bul ve başlangıçta kapat
	local bg = getBG(screenGui)
	if not bg then
		warn("[Taha Rebirth] REBIRTBG bulunamadı!")
		return
	end
	bg.Visible = false

	-- Kapat butonu
	local closeBtn = bg:FindFirstChild("CloseButton3", true)
	if closeBtn then
		local function onCloseClicked()
			closePanel(screenGui)
		end
		if closeBtn:IsA("GuiButton") then
			closeBtn.MouseButton1Click:Connect(onCloseClicked)
		else
			local innerBtn = closeBtn:FindFirstChildWhichIsA("GuiButton", true)
			if innerBtn then
				innerBtn.MouseButton1Click:Connect(onCloseClicked)
			else
				closeBtn.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						onCloseClicked()
					end
				end)
			end
		end
	end

	-- Info Butonu Hover / Click Efekti
	local infoBtn = bg:FindFirstChild("INFOBUTTON2", true)
	if infoBtn then
		local infoPanel = nil
		
		-- 1. İsme göre ara
		local commonNames = {"InfoPanel", "InfoFrame", "InfoBG", "RebirthInfo", "InfoBox", "InfoLabel", "InfoPopup"}
		for _, name in ipairs(commonNames) do
			infoPanel = screenGui:FindFirstChild(name, true)
			if infoPanel then break end
		end
		
		-- 2. İçeriğe göre PlayerGui genelinde ara
		if not infoPanel then
			for _, child in ipairs(playerGui:GetDescendants()) do
				if child:IsA("TextLabel") and child.Text then
					local textLower = string.lower(child.Text)
					if string.find(textLower, "read this") or string.find(textLower, "before rebirthing") or string.find(textLower, "rebirth info") then
						local current = child
						while current and current.Parent and not current.Parent:IsA("ScreenGui") do
							current = current.Parent
						end
						infoPanel = current
						break
					end
				end
			end
		end

		-- 3. Bulunamazsa dinamik olarak şık bir info panel oluştur
		if not infoPanel then
			-- Info panel was missing; create a lightweight fallback panel.
			local newPanel = Instance.new("Frame")
			newPanel.Name = "DynamicInfoPanel"
			newPanel.Size = UDim2.new(0, 320, 0, 100)
			newPanel.Position = UDim2.new(0.5, 0, 0.15, 0)
			newPanel.AnchorPoint = Vector2.new(0.5, 0.5)
			newPanel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
			newPanel.BackgroundTransparency = 0.15
			newPanel.BorderSizePixel = 0
			newPanel.ZIndex = 100
			newPanel.Visible = false
			newPanel.Parent = screenGui
			
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = newPanel
			
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(80, 80, 80)
			stroke.Thickness = 1.5
			stroke.Parent = newPanel

			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(1, -20, 1, -20)
			label.Position = UDim2.new(0.5, 0, 0.5, 0)
			label.AnchorPoint = Vector2.new(0.5, 0.5)
			label.BackgroundTransparency = 1
			label.Text = "Please read this before Rebirthing -\nIf you rebirth, all your Coins and ??? will be reset, but your luck will get doubled.\nDo you still wish to continue?"
			label.TextColor3 = Color3.fromRGB(255, 255, 255)
			label.TextWrapped = true
			label.Font = Enum.Font.GothamMedium
			label.TextSize = 14
			label.ZIndex = 101
			label.Parent = newPanel
			
			infoPanel = newPanel
		end

		if infoPanel then
			-- Info panel bound.
			infoPanel.Visible = false
			
			-- Hover (Mouse girişi ve çıkışı)
			infoBtn.MouseEnter:Connect(function()
				infoPanel.Visible = true
			end)
			infoBtn.MouseLeave:Connect(function()
				infoPanel.Visible = false
			end)
			
			-- Click / Dokunma desteği (Garanti olması için)
			local function toggleInfo()
				infoPanel.Visible = not infoPanel.Visible
			end
			
			if infoBtn:IsA("GuiButton") then
				infoBtn.Activated:Connect(toggleInfo)
			else
				infoBtn.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						toggleInfo()
					end
				end)
			end
		end
	end

	-- Gerçek Rebirth butonu
	local rebirtBtn = bg:FindFirstChild("REBİRTBUTTON2", true) or bg:FindFirstChild("REBIRTBUTTON2", true) or bg:FindFirstChild("REBIRTTBUTTON2", true)
	if rebirtBtn then
		styleRebirthButton(rebirtBtn)

		local btnScale = rebirtBtn:FindFirstChildWhichIsA("UIScale") or Instance.new("UIScale")
		btnScale.Parent = rebirtBtn
		btnScale.Scale = 1

		local hInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		rebirtBtn.MouseEnter:Connect(function()
			TS:Create(btnScale, hInfo, {Scale = 1.06}):Play()
		end)
		rebirtBtn.MouseLeave:Connect(function()
			TS:Create(btnScale, hInfo, {Scale = 1.0}):Play()
		end)

		local function onRebirthClicked()
			doRebirth(screenGui)
		end

		if rebirtBtn:IsA("GuiButton") then
			rebirtBtn.Activated:Connect(onRebirthClicked)
			rebirtBtn.MouseButton1Click:Connect(onRebirthClicked)
		end
		
		for _, descendant in ipairs(rebirtBtn:GetDescendants()) do
			if descendant:IsA("GuiButton") then
				descendant.Activated:Connect(onRebirthClicked)
				descendant.MouseButton1Click:Connect(onRebirthClicked)
			end
		end

		rebirtBtn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				onRebirthClicked()
			end
		end)
	end

	-- Attribute değiştiğinde panel açıksa güncelle
	player:GetAttributeChangedSignal("Coins"):Connect(function()
		if bg.Visible then updatePanelDisplays(bg) end
	end)
	player:GetAttributeChangedSignal("RebirthCoins"):Connect(function()
		if bg.Visible then updatePanelDisplays(bg) end
	end)
	player:GetAttributeChangedSignal("Rebirths"):Connect(function()
		if bg.Visible then updatePanelDisplays(bg) end
	end)
	player:GetAttributeChangedSignal("LuckMultiplier"):Connect(function()
		if bg.Visible then updatePanelDisplays(bg) end
	end)

	-- Rebirth panel bound.
end

-- ================================================================
-- BAŞLATMA
-- ================================================================
local function onMainUIAdded(ui)
	updateRebirthCoinDisplay()

	-- MainUI altındaki potansiyel Rebirth göstergesini (ana ekrandaki) bağla
	local function updateMainUIRebirthDisplay()
		local rebirths = player:GetAttribute("Rebirths") or 0
		local rebirthText = ui:FindFirstChild("RebirthText") or ui:FindFirstChild("RebirthsText") or ui:FindFirstChild("RebirthDisplay")
		if rebirthText then
			rebirthText.Text = formatNumber(rebirths)
		end
	end
	player:GetAttributeChangedSignal("Rebirths"):Connect(updateMainUIRebirthDisplay)
	updateMainUIRebirthDisplay()

	-- MainUI'daki açıcı buton
	local rebirthButton = ui:WaitForChild("RebirthButton", 15)
	if rebirthButton then
		setupRebirthButton(rebirthButton)
	else
		warn("[Taha Rebirth] RebirthButton bulunamadı!")
	end
end

local function onRebirthUIAdded(panel)
	setupRebirthPanel(panel)
end

-- Güvenli Yükleme Akışı (WaitForChild ile asenkron bekleme)
task.spawn(function()
	local mainUI = playerGui:WaitForChild("MainUI", 20)
	if mainUI then
		onMainUIAdded(mainUI)
	else
		warn("[Taha Rebirth] MainUI 20 saniye içinde bulunamadı!")
	end
end)

task.spawn(function()
	local rebirthUI = playerGui:WaitForChild("REBIRTUI", 20)
	if rebirthUI then
		onRebirthUIAdded(rebirthUI)
	else
		warn("[Taha Rebirth] REBIRTUI 20 saniye içinde bulunamadı!")
	end
end)

-- Sonradan eklenenler veya yeniden doğanlar için yedek dinleyici
playerGui.ChildAdded:Connect(function(child)
	if child.Name == "MainUI" then
		onMainUIAdded(child)
	elseif child.Name == "REBIRTUI" then
		onRebirthUIAdded(child)
	end
end)

-- Rebirth system active.
