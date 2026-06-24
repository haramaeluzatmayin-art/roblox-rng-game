local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local player = Players.LocalPlayer

local playerGui = player:WaitForChild("PlayerGui")
local mainUI = playerGui:WaitForChild("MainUI")

local coinIcon = mainUI:WaitForChild("CoinIcon")
local coinText = coinIcon:WaitForChild("CoinText")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AhmetFolder = script.Parent.Parent:WaitForChild("Ahmet", 5)
local invModule = AhmetFolder and AhmetFolder:WaitForChild("InventoryData", 5)

if not invModule then
	warn("InventoryData module not found in PlayerScripts.Ahmet! Trying ReplicatedStorage...")
	invModule = ReplicatedStorage:FindFirstChild("InventoryData") or ReplicatedStorage:WaitForChild("InventoryData", 5)
end
local InventoryData = require(invModule)
local origIconSize = coinIcon.Size
local suffixes = {"K", "M", "B", "T", "Qa", "Qi"}
local CURRENCY_FONT = Enum.Font.LuckiestGuy
local formatNumber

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

	local constraint = label:FindFirstChild("CurrencyTextSize")
	if not constraint then
		constraint = Instance.new("UITextSizeConstraint")
		constraint.Name = "CurrencyTextSize"
		constraint.Parent = label
	end
	constraint.MinTextSize = 18
	constraint.MaxTextSize = 30
end

local function playCurrencyGainEffect(anchor, amount, colorA, colorB)
	if not anchor or not anchor.Parent or amount <= 0 then return end

	local pop = Instance.new("TextLabel")
	pop.Name = "CoinGainPop"
	pop.AnchorPoint = Vector2.new(0.5, 0.5)
	pop.Size = UDim2.fromOffset(118, 34)
	pop.Position = UDim2.new(0.5, 18, 0.5, -22)
	pop.BackgroundTransparency = 1
	pop.Text = "+" .. formatNumber(amount)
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

function formatNumber(n)
    if type(n) ~= "number" then return "0" end
	local sign = n < 0 and "-" or ""
	local absN = math.abs(n)
    if absN < 1000 then
        return sign .. (absN % 1 == 0 and tostring(absN) or string.format("%.1f", absN))
    end
    
    local index = math.floor(math.log10(absN) / 3)
    if index > #suffixes then index = #suffixes end
    
    local divisor = 10 ^ (index * 3)
    local formatted = string.format("%.1f", absN / divisor)
    
    if formatted:sub(-2) == ".0" then
        formatted = formatted:sub(1, -3)
    end
    
    return sign .. formatted .. suffixes[index]
end

local previousCoins = player:GetAttribute("Coins") or 0

local function updateCoinUI(newValue)
	styleCurrencyText(coinText, Color3.fromRGB(255, 246, 210))
    coinText.Text = formatNumber(newValue)
    
    local difference = newValue - previousCoins
    
    -- Orta seviye (Sade ve Şık) Efekt: Sadece tatlı bir zıplama
    if difference > 0 then
	    local midPopSize = UDim2.new(
	        origIconSize.X.Scale * 1.15, origIconSize.X.Offset * 1.15,
	        origIconSize.Y.Scale * 1.15, origIconSize.Y.Offset * 1.15
	    )
	    
	    -- Ne çok yavaş, ne çok sert. Tam kararında tok bir animasyon.
	    local popIn = TS:Create(coinIcon, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = midPopSize})
	    local popOut = TS:Create(coinIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Size = origIconSize})
	    
	    popIn:Play()
	    popIn.Completed:Connect(function()
	        popOut:Play()
	    end)

		playCurrencyGainEffect(coinIcon, difference, Color3.fromRGB(255, 228, 92), Color3.fromRGB(255, 170, 20))
    end
    
    previousCoins = newValue
end

player:GetAttributeChangedSignal("Coins"):Connect(function()
    local currentCoins = player:GetAttribute("Coins") or 0
    updateCoinUI(currentCoins)
end)

updateCoinUI(player:GetAttribute("Coins") or 0)

