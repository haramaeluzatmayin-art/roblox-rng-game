local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local player = Players.LocalPlayer

local playerGui = player:WaitForChild("PlayerGui")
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

	return 1.0 + luckIncrease
end

local origIconSize = nil

local function updateLuckUI()
    local baseLuck = player:GetAttribute("LuckMultiplier") or 1
    local adminLuck = player:GetAttribute("AdminLuckMultiplier") or 1
    local treeLuck = calculateTreeLuck()
    local totalLuck = baseLuck * adminLuck * treeLuck
    
    local mainUI = playerGui:FindFirstChild("MainUI")
    if not mainUI then return end
    
    local cloverIcon = mainUI:FindFirstChild("CloverIcon")
    if not cloverIcon then return end
    
    local luckText = cloverIcon:FindFirstChild("LuckText") or cloverIcon:FindFirstChildWhichIsA("TextLabel")
    if not luckText then return end
    
    -- Şans olduğu için sonuna "x" ekliyoruz (Örn: 1.5Mx)
    luckText.Text = formatNumber(totalLuck) .. "x"
    
    if not origIconSize then
        origIconSize = cloverIcon.Size
    end
    
    -- Coin sistemiyle aynı "Sade ve Şık" tok zıplama efekti
    if origIconSize then
        local midPopSize = UDim2.new(
            origIconSize.X.Scale * 1.15, origIconSize.X.Offset * 1.15,
            origIconSize.Y.Scale * 1.15, origIconSize.Y.Offset * 1.15
        )
        
        local popIn = TS:Create(cloverIcon, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = midPopSize})
        local popOut = TS:Create(cloverIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Size = origIconSize})
        
        popIn:Play()
        popIn.Completed:Connect(function()
            popOut:Play()
        end)
    end
end

-- Şans veya Admin Çarpanı veya Ağaç Yükseltmeleri değiştiği an UI güncellenir ve zıplar
player:GetAttributeChangedSignal("LuckMultiplier"):Connect(updateLuckUI)
player:GetAttributeChangedSignal("AdminLuckMultiplier"):Connect(updateLuckUI)

local luckUpgrades = {
	"Upgrade_luck1", "Upgrade_luck2", "Upgrade_luck3", "Upgrade_luck4",
	"Upgrade_luck5", "Upgrade_luck6", "Upgrade_luck7", "Upgrade_luck8",
	"Upgrade_luck9", "Upgrade_luck10", "Upgrade_luck11", "Upgrade_luck12"
}
for _, upg in ipairs(luckUpgrades) do
	player:GetAttributeChangedSignal(upg):Connect(updateLuckUI)
end

-- UI yüklendiğinde veya değiştiğinde de tetikle
playerGui.ChildAdded:Connect(function(child)
	if child.Name == "MainUI" then
		updateLuckUI()
	end
end)

-- İlk açılış
task.spawn(updateLuckUI)
