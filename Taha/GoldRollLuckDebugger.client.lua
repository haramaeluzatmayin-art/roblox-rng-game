-- ================================================================
-- TAHA - GOLD ROLL LUCK DEBUGGER (CLIENT SCRIPT)
-- Prints and notifies the player when Gold Roll 5x Luck is active.
-- ================================================================

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer

local lastGoldCounter = nil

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

local function getLuckData()
	local baseLuck = player:GetAttribute("LuckMultiplier") or 1
	local adminLuck = player:GetAttribute("AdminLuckMultiplier") or 1
	local treeLuck = calculateTreeLuck()
	local totalLuck = baseLuck * adminLuck * treeLuck
	return totalLuck
end

local function sendNotification(title, text)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = title,
			Text = text,
			Duration = 5
		})
	end)
end

local function checkGoldRollState()
	local goldCounter = player:GetAttribute("GoldCounter") or 7
	local goldRollPaused = player:GetAttribute("GoldRollPaused") == true
	local normalLuck = getLuckData()
	
	if goldCounter <= 0 and not goldRollPaused then
		local goldLuck = normalLuck * 5
		print(string.format("[GOLD ROLL LUCK DEBUG] ⚡ GOLD ROLL ACTIVE! Luck multiplied by 5x! Normal Luck: %.2fx --> Gold Luck: %.2fx", normalLuck, goldLuck))
		sendNotification("⚡ Gold Roll Active! ⚡", string.format("Your luck is multiplied by 5x!\nLuck: %.1fx (Normal: %.1fx)", goldLuck, normalLuck))
	elseif lastGoldCounter == 0 and goldCounter == 7 then
		print(string.format("[GOLD ROLL LUCK DEBUG] 🔄 Gold Roll completed! Luck reset to normal. Current Luck: %.2fx", normalLuck))
		sendNotification("🔄 Gold Roll Done!", string.format("Reset to normal luck.\nCurrent Luck: %.1fx", normalLuck))
	end
	
	lastGoldCounter = goldCounter
end

-- Listen to attributes
player:GetAttributeChangedSignal("GoldCounter"):Connect(checkGoldRollState)
player:GetAttributeChangedSignal("GoldRollPaused"):Connect(function()
	local goldRollPaused = player:GetAttribute("GoldRollPaused") == true
	print(string.format("[GOLD ROLL LUCK DEBUG] Pause state changed: %s", tostring(goldRollPaused)))
	if goldRollPaused then
		sendNotification("⏸️ Gold Roll Paused", "Counter locked. Gold Roll will not trigger.")
	else
		sendNotification("▶️ Gold Roll Resumed", "Counter unlocked. Rolling will advance counter.")
	end
	checkGoldRollState()
end)

-- Initial check
task.wait(1)
checkGoldRollState()
