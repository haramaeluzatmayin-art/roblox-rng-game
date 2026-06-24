local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local RunService = game:GetService("RunService")

-- DataStore setup
local RNGDataStore = DataStoreService:GetDataStore("PlayerRNGDataStore_v2")

-- Require shared ModuleScript
local AhmetFolder = StarterPlayer:WaitForChild("StarterPlayerScripts"):WaitForChild("Ahmet")
local InventoryData = require(AhmetFolder:WaitForChild("InventoryData"))
local UpgradeNodes = require(StarterPlayer:WaitForChild("StarterPlayerScripts"):WaitForChild("Arda"):WaitForChild("UpgradeNodes"))

-- Dynamic Remote Setup
local function getOrCreateRemote(className, name)
	local remote = ReplicatedStorage:FindFirstChild(name)
	if not remote then
		remote = Instance.new(className)
		remote.Name = name
		remote.Parent = ReplicatedStorage
	end
	return remote
end

local syncEvent = getOrCreateRemote("RemoteEvent", "SyncInventory")
local equipEvent = getOrCreateRemote("RemoteEvent", "EquipEvent")
local rollRequest = getOrCreateRemote("RemoteFunction", "RollRequest")
local upgradeRequest = getOrCreateRemote("RemoteFunction", "UpgradeRequest")
local rebirthRequest = getOrCreateRemote("RemoteFunction", "RebirthRequest")
local adminEvent = getOrCreateRemote("RemoteEvent", "AdminEvent")
local adminFeedback = getOrCreateRemote("RemoteEvent", "AdminFeedback")
local toggleGoldRollPause = getOrCreateRemote("RemoteEvent", "ToggleGoldRollPause")
local resetPlayerDataRequest = getOrCreateRemote("RemoteFunction", "ResetPlayerDataRequest")

-- Player Session Profiles
local sessionProfiles = {}
local lastRollTimes = {}
local adminLuckMultipliers = {}
local adminRollSpeedMultipliers = {}
local lastDataResetTimes = {}
local dataResetVersions = {}
local incomeElapsedTimes = {}
local incomeLastUpdates = {}
local incomeStatsCache = {}
local lastEquipBestTimes = {}

local VALID_CATEGORIES = {}
for _, category in ipairs(InventoryData.SLOT_ORDER) do
	VALID_CATEGORIES[category] = true
end

local UPGRADE_BY_ID = {}
for _, node in ipairs(UpgradeNodes) do
	UPGRADE_BY_ID[node.Id] = node
end

local DEFAULT_PROFILE = {
	Coins = 0,
	Rebirths = 0,
	RebirthCoins = 0,
	LuckMultiplier = 1,
	Upgrades = {}, -- { [upgradeId] = true }
	Inventory = {}, -- { {Name = string, Variation = table, Count = number} }
	Equipped = {}, -- { [category] = {Name = string, VariationName = string} }
	Rolls = 0,
	BestRoll = 0,
	GoldCounter = 7,
	GoldRollPaused = false
}

-- Deep copy table
local function deepCopy(t)
	local copy = {}
	for k, v in pairs(t) do
		if type(v) == "table" then
			copy[k] = deepCopy(v)
		else
			copy[k] = v
		end
	end
	return copy
end

local function findBasePartByName(itemName)
	for _, part in ipairs(InventoryData.pcParts) do
		if part.Name == itemName then
			return part
		end
	end
	return nil
end

local function sanitizeProfile(profile)
	profile.Coins = math.max(0, tonumber(profile.Coins) or 0)
	profile.Rebirths = math.max(0, math.floor(tonumber(profile.Rebirths) or 0))
	profile.RebirthCoins = math.max(0, tonumber(profile.RebirthCoins) or 0)
	profile.LuckMultiplier = math.max(1, tonumber(profile.LuckMultiplier) or 1)
	profile.Rolls = math.max(0, math.floor(tonumber(profile.Rolls) or 0))
	profile.BestRoll = math.max(0, tonumber(profile.BestRoll) or 0)
	profile.GoldCounter = math.clamp(math.floor(tonumber(profile.GoldCounter) or 7), 0, 7)
	profile.GoldRollPaused = profile.GoldRollPaused == true

	if type(profile.Upgrades) ~= "table" then profile.Upgrades = {} end
	if type(profile.Inventory) ~= "table" then profile.Inventory = {} end
	if type(profile.Equipped) ~= "table" then profile.Equipped = {} end

	for i = #profile.Inventory, 1, -1 do
		local item = profile.Inventory[i]
		local basePart = type(item) == "table" and findBasePartByName(item.Name) or nil
		if not basePart then
			table.remove(profile.Inventory, i)
		else
			item.Category = basePart.Category
			item.Count = math.max(1, math.floor(tonumber(item.Count) or 1))
			item.Variation = InventoryData.normalizeVariation and InventoryData.normalizeVariation(item.Variation) or (item.Variation or {Name = "Normal", RarityMult = 1, IncomeMult = 1})
		end
	end

	for cat, eqInfo in pairs(profile.Equipped) do
		local valid = VALID_CATEGORIES[cat] and type(eqInfo) == "table" and findBasePartByName(eqInfo.Name)
		if valid then
			local targetVar = eqInfo.VariationName or "Normal"
			local hasItem = false
			for _, item in ipairs(profile.Inventory) do
				local itemVar = item.Variation and item.Variation.Name or "Normal"
				if item.Name == eqInfo.Name and item.Category == cat and itemVar == targetVar then
					hasItem = true
					break
				end
			end
			if not hasItem then
				profile.Equipped[cat] = nil
			end
		else
			profile.Equipped[cat] = nil
		end
	end
end

local function getSerializableProfile(profile)
	local copy = deepCopy(profile)
	for _, item in ipairs(copy.Inventory) do
		if item.Variation then
			-- Roblox datatypes such as Color3 cannot be stored in DataStore.
			item.Variation.Color = nil
		end
	end
	return copy
end

local function clearUpgradeAttributes(player)
	for name in pairs(player:GetAttributes()) do
		if string.sub(name, 1, 8) == "Upgrade_" then
			player:SetAttribute(name, nil)
		end
	end
end

-- Helper functions for calculating server-side stats
local CATEGORY_INCOME_WEIGHT = {
	GPU = 1.0,
	CPU = 0.6,
	Motherboard = 0.3,
	RAM = 0.05,
	SSD = 0.05
}

local function getPartIncome(item)
	if not item then return 0 end
	local baseChance = item.Chance or 0
	local cat = item.Category or "GPU"
	local weight = CATEGORY_INCOME_WEIGHT[cat] or 0.3
	local varData = InventoryData.normalizeVariation and InventoryData.normalizeVariation(item.Variation) or (item.Variation or {Name = "Normal", RarityMult = 1, IncomeMult = 1})
	
	-- Calculate total chance with variation rarity multiplier
	local totalChance = (InventoryData.getItemTotalChance and InventoryData.getItemTotalChance(item)) or (baseChance * (varData.RarityMult or 1.0))
	
	-- Weight and variation income multiplier
	local weightIncome = math.floor(totalChance * weight)
	return math.floor(weightIncome * (varData.IncomeMult or 1.0))
end

local function getBaseIncome(equipped)
	local total = 0
	for _, item in pairs(equipped) do
		total = total + getPartIncome(item)
	end
	return total
end

local function getIncomeSpeed(equipped)
	local ramSpeed = 1.0
	local ssdSpeed = 1.0
	
	local ram = equipped["RAM"]
	if ram then
		local chance = (InventoryData.getItemTotalChance and InventoryData.getItemTotalChance(ram)) or ((ram.Chance or 0) * (ram.Variation and ram.Variation.RarityMult or 1))
		if chance > 1 then
			ramSpeed = 1 + math.log10(chance) * 0.08
		end
	end
	
	local ssd = equipped["SSD"]
	if ssd then
		local chance = (InventoryData.getItemTotalChance and InventoryData.getItemTotalChance(ssd)) or ((ssd.Chance or 0) * (ssd.Variation and ssd.Variation.RarityMult or 1))
		if chance > 1 then
			ssdSpeed = 1 + math.log10(chance) * 0.08
		end
	end
	
	return ramSpeed * ssdSpeed
end

local function getIncomeInterval(equipped)
	local speed = getIncomeSpeed(equipped)
	return 5 / speed
end

local function getFullEquipped(profile)
	local fullEquipped = {}
	for cat, eqInfo in pairs(profile.Equipped) do
		local basePart = findBasePartByName(eqInfo.Name)
		if basePart then
			local savedVariation = nil
			for _, inventoryItem in ipairs(profile.Inventory) do
				local inventoryVariationName = inventoryItem.Variation and inventoryItem.Variation.Name or "Normal"
				if inventoryItem.Name == eqInfo.Name and inventoryVariationName == (eqInfo.VariationName or "Normal") then
					savedVariation = inventoryItem.Variation
					break
				end
			end

			fullEquipped[cat] = {
				Name = eqInfo.Name,
				Category = basePart.Category,
				Chance = basePart.Chance,
				Variation = (InventoryData.normalizeVariation and InventoryData.normalizeVariation(savedVariation)) or savedVariation or {
					Name = "Normal",
					RarityMult = 1,
					IncomeMult = 1
				}
			}
		end
	end
	return fullEquipped
end

local function getIncomeStats(player, profile)
	local cached = incomeStatsCache[player]
	if cached then return cached.BaseIncome, cached.Interval end

	local fullEquipped = getFullEquipped(profile)
	local baseIncome = getBaseIncome(fullEquipped)
	local interval = getIncomeInterval(fullEquipped)
	incomeStatsCache[player] = {BaseIncome = baseIncome, Interval = interval}
	return baseIncome, interval
end

-- Sync player profile helper
local function syncPlayer(player)
	local profile = sessionProfiles[player]
	if not profile then return end
	
	-- Set replicated attributes
	player:SetAttribute("Coins", profile.Coins)
	player:SetAttribute("Rebirths", profile.Rebirths)
	player:SetAttribute("RebirthCoins", profile.RebirthCoins)
	player:SetAttribute("LuckMultiplier", profile.LuckMultiplier)
	
	for upgId, unlocked in pairs(profile.Upgrades) do
		player:SetAttribute("Upgrade_" .. upgId, unlocked)
	end
	
	-- Replicate Gold Roll State
	player:SetAttribute("GoldCounter", profile.GoldCounter or 7)
	player:SetAttribute("GoldRollPaused", profile.GoldRollPaused == true)
	
	-- Update leaderstats values
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local bestRollVal = leaderstats:FindFirstChild("Best Roll")
		if bestRollVal then
			bestRollVal.Value = profile.BestRoll or 0
		end
		local rollsVal = leaderstats:FindFirstChild("Rolls")
		if rollsVal then
			rollsVal.Value = profile.Rolls or 0
		end
	end
	
	-- Fire sync event for inventory and equipped items
	syncEvent:FireClient(player, profile.Inventory, profile.Equipped)
end

-- Load player data
local function loadData(player)
	local key = "Player_" .. player.UserId
	local success, data = pcall(function()
		return RNGDataStore:GetAsync(key)
	end)

	if not success then
		warn("Failed to load data for " .. player.Name .. ": " .. tostring(data))
		if not RunService:IsStudio() then
			player:Kick("Your data could not be loaded safely. Please rejoin.")
			return
		end
	end
	
	local profile = deepCopy(DEFAULT_PROFILE)
	if success and data then
		-- Merge loaded data into profile template to handle schema updates
		for k, v in pairs(data) do
			if k == "Upgrades" or k == "Inventory" or k == "Equipped" then
				profile[k] = v
			elseif type(v) ~= "table" then
				profile[k] = v
			end
		end
	end
	sanitizeProfile(profile)
	
	sessionProfiles[player] = profile
	
	-- Create/ensure leaderstats folder
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		leaderstats = Instance.new("Folder")
		leaderstats.Name = "leaderstats"
		leaderstats.Parent = player
	end
	
	local bestRollVal = leaderstats:FindFirstChild("Best Roll")
	if not bestRollVal then
		bestRollVal = Instance.new("IntValue")
		bestRollVal.Name = "Best Roll"
		bestRollVal.Parent = leaderstats
	end
	bestRollVal.Value = profile.BestRoll or 0
	
	local rollsVal = leaderstats:FindFirstChild("Rolls")
	if not rollsVal then
		rollsVal = Instance.new("IntValue")
		rollsVal.Name = "Rolls"
		rollsVal.Parent = leaderstats
	end
	rollsVal.Value = profile.Rolls or 0
	
	syncPlayer(player)
end

-- Save player data
local function saveData(player)
	local profile = sessionProfiles[player]
	if not profile then return end
	sanitizeProfile(profile)
	
	local key = "Player_" .. player.UserId
	local dataToSave = getSerializableProfile(profile)
	local saveVersion = dataResetVersions[player] or 0
	local success = false
	local lastError = nil

	for attempt = 1, 3 do
		success, lastError = pcall(function()
			RNGDataStore:UpdateAsync(key, function()
				if (dataResetVersions[player] or 0) ~= saveVersion then
					return nil
				end
				return dataToSave
			end)
		end)
		if success then
			break
		end
		task.wait(attempt)
	end

	if not success then
		warn("Failed to save data for " .. player.Name .. ": " .. tostring(lastError))
	end
end

Players.PlayerAdded:Connect(loadData)
Players.PlayerRemoving:Connect(function(player)
	saveData(player)
	sessionProfiles[player] = nil
	lastRollTimes[player] = nil
	adminLuckMultipliers[player] = nil
	adminRollSpeedMultipliers[player] = nil
	lastDataResetTimes[player] = nil
	dataResetVersions[player] = nil
	incomeElapsedTimes[player] = nil
	incomeLastUpdates[player] = nil
	incomeStatsCache[player] = nil
	lastEquipBestTimes[player] = nil
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		saveData(player)
	end
end)

task.spawn(function()
	while true do
		task.wait(120)
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(saveData, player)
		end
	end
end)

-- Authoritative Coin Generation Loop
task.spawn(function()
	while true do
		task.wait(0.1)
		local now = os.clock()
		for _, player in ipairs(Players:GetPlayers()) do
			local profile = sessionProfiles[player]
			if profile then
				local lastUpdate = incomeLastUpdates[player] or now
				local deltaTime = math.clamp(now - lastUpdate, 0, 1)
				incomeLastUpdates[player] = now

				local baseIncome, interval = getIncomeStats(player, profile)

				if baseIncome > 0 and interval > 0 then
					local elapsed = (incomeElapsedTimes[player] or 0) + deltaTime
					local payouts = math.min(5, math.floor(elapsed / interval))
					if payouts > 0 then
						elapsed -= payouts * interval
						profile.Coins += baseIncome * payouts
						player:SetAttribute("Coins", profile.Coins)

						for _ = 1, payouts do
							if math.random(1, 100) <= 50 then
								profile.RebirthCoins += math.random(1, 3)
							end
						end
						player:SetAttribute("RebirthCoins", profile.RebirthCoins)
					end
					incomeElapsedTimes[player] = elapsed
				else
					incomeElapsedTimes[player] = 0
				end
			end
		end
	end
end)

-- Equip / Unequip Remote Handler
equipEvent.OnServerEvent:Connect(function(player, action, ...)
	local profile = sessionProfiles[player]
	if not profile then return end
	
	local args = {...}
	local equippedChanged = false
	if action == "EquipBest" then
		local now = os.clock()
		if lastEquipBestTimes[player] and now - lastEquipBestTimes[player] < 0.5 then
			return
		end
		lastEquipBestTimes[player] = now

		-- Map inventory to full item lists to run equipBest on server
		local serverInventory = {}
		for _, item in ipairs(profile.Inventory) do
			local basePart = nil
			for _, p in ipairs(InventoryData.pcParts) do
				if p.Name == item.Name then
					basePart = p
					break
				end
			end
			if basePart then
				local varData = (InventoryData.normalizeVariation and InventoryData.normalizeVariation(item.Variation)) or (item.Variation or {Name = "Normal", RarityMult = 1, IncomeMult = 1})
				table.insert(serverInventory, {
					Name = item.Name,
					Category = basePart.Category,
					Chance = basePart.Chance,
					Variation = varData,
					TotalChance = basePart.Chance * (varData.RarityMult or 1.0)
				})
			end
		end
		
		for _, cat in ipairs(InventoryData.SLOT_ORDER) do
			local best = nil
			for _, item in ipairs(serverInventory) do
				if item.Category == cat then
					local itemChance = item.TotalChance or item.Chance or 0
					local bestChance = best and (best.TotalChance or best.Chance or 0) or -1
					if not best or itemChance > bestChance then
						best = item
					end
				end
			end
			if best then
				local variationName = best.Variation and best.Variation.Name or "Normal"
				local current = profile.Equipped[cat]
				if not current or current.Name ~= best.Name or (current.VariationName or "Normal") ~= variationName then
					profile.Equipped[cat] = {Name = best.Name, VariationName = variationName}
					equippedChanged = true
				end
			end
		end
		
	elseif action == "Equip" then
		local cat, itemName, varName = args[1], args[2], args[3]
		if not VALID_CATEGORIES[cat] or type(itemName) ~= "string" or type(varName) ~= "string" then
			return
		end

		-- Validate that the player has this item in their inventory
		local hasItem = false
		for _, item in ipairs(profile.Inventory) do
			local itemVarName = item.Variation and item.Variation.Name or "Normal"
			if item.Name == itemName and itemVarName == varName and item.Category == cat then
				hasItem = true
				break
			end
		end
		if hasItem then
			local current = profile.Equipped[cat]
			if not current or current.Name ~= itemName or (current.VariationName or "Normal") ~= varName then
				profile.Equipped[cat] = {Name = itemName, VariationName = varName}
				equippedChanged = true
			end
		end
		
	elseif action == "Unequip" then
		local cat = args[1]
		if VALID_CATEGORIES[cat] and profile.Equipped[cat] then
			profile.Equipped[cat] = nil
			equippedChanged = true
		end
	end
	
	if equippedChanged then
		incomeElapsedTimes[player] = 0
		incomeLastUpdates[player] = os.clock()
		incomeStatsCache[player] = nil
		syncPlayer(player)
	end
end)

-- BuyUpgrade Remote Handler
upgradeRequest.OnServerInvoke = function(player, upgradeId)
	local profile = sessionProfiles[player]
	if not profile then return false end
	
	if type(upgradeId) ~= "string" then return false end

	local node = UPGRADE_BY_ID[upgradeId]
	
	if not node then return false end
	if profile.Upgrades[upgradeId] then return false end
	if node.Requires ~= "" and not profile.Upgrades[node.Requires] then return false end
	
	-- Check coins
	if profile.Coins >= node.Price then
		profile.Coins = profile.Coins - node.Price
		profile.Upgrades[upgradeId] = true
		player:SetAttribute("Coins", profile.Coins)
		player:SetAttribute("Upgrade_" .. upgradeId, true)
		syncPlayer(player)
		return true
	end
	return false
end

-- Rebirth Remote Handler
rebirthRequest.OnServerInvoke = function(player)
	local profile = sessionProfiles[player]
	if not profile then return false end
	
	local cost = math.floor(50 * (2.5 ^ profile.Rebirths))
	if profile.RebirthCoins >= cost then
		profile.RebirthCoins = profile.RebirthCoins - cost
		profile.Rebirths = profile.Rebirths + 1
		profile.Coins = 0
		profile.LuckMultiplier = profile.LuckMultiplier * 2
		
		-- Keep inventory and equipped parts after rebirth.
		
		syncPlayer(player)
		return true, profile.Rebirths, profile.LuckMultiplier
	end
	return false
end

-- Roll Speed Tree Luck calculation helper
local LUCK_UPGRADE_VALUES = {
	luck1 = 0.5, luck2 = 0.5, luck3 = 1.0, luck4 = 1.0,
	luck5 = 1.5, luck6 = 1.5, luck7 = 2.0, luck8 = 2.5,
	luck9 = 3.0, luck10 = 3.0, luck11 = 3.5, luck12 = 4.0
}
local function calculateTreeLuck(profile)
	local luckIncrease = 0
	for id, val in pairs(LUCK_UPGRADE_VALUES) do
		if profile.Upgrades[id] then
			luckIncrease = luckIncrease + val
		end
	end
	return 1.0 + luckIncrease
end

local ROLL_SPEED_UPGRADE_VALUES = {
	rollSpeed = 0.20,
	rollSpeed1 = 0.30,
	rollSpeed2 = 0.30,
	rollSpeed3 = 0.40,
	rollSpeed4 = 0.50,
	rollSpeed5 = 0.70
}

local function calculateRollSpeed(profile, player)
	local speedIncrease = 0
	for id, value in pairs(ROLL_SPEED_UPGRADE_VALUES) do
		if profile.Upgrades[id] then
			speedIncrease = speedIncrease + value
		end
	end
	return (1 + speedIncrease) * (adminRollSpeedMultipliers[player] or 1)
end

-- Roll Remote Handler
rollRequest.OnServerInvoke = function(player, forceDoubleRoll)
	local profile = sessionProfiles[player]
	if not profile then return nil end

	local now = os.clock()
	local minimumInterval = math.max(0.15, 9.5 / calculateRollSpeed(profile, player))
	if lastRollTimes[player] and now - lastRollTimes[player] < minimumInterval then
		return nil
	end
	lastRollTimes[player] = now
	
	-- Determine Gold Roll
	local isGoldRoll = false
	if not profile.GoldRollPaused then
		if (profile.GoldCounter or 7) <= 0 then
			isGoldRoll = true
			profile.GoldCounter = 7
		else
			profile.GoldCounter = (profile.GoldCounter or 7) - 1
		end
	end

	local baseLuck = profile.LuckMultiplier or 1
	local adminLuck = adminLuckMultipliers[player] or 1
	local treeLuck = calculateTreeLuck(profile)
	local totalLuck = baseLuck * adminLuck * treeLuck
	
	if isGoldRoll then
		totalLuck = totalLuck * 5
	end
	
	-- True Roll logic on server
	local function getTrueRoll()
		local partsByChance = {}
		local chanceTiers = {}
		for _, part in ipairs(InventoryData.pcParts) do
			local chance = math.max(1, tonumber(part.Chance) or 1)
			if not partsByChance[chance] then
				partsByChance[chance] = {}
				table.insert(chanceTiers, chance)
			end
			table.insert(partsByChance[chance], part)
		end

		table.sort(chanceTiers, function(a, b) return a > b end)

		for _, chance in ipairs(chanceTiers) do
			-- Luck hiçbir rarity katmanını garanti etmez.
			local probability = math.min(0.65, totalLuck / chance)
			if math.random() <= probability then
				local tierParts = partsByChance[chance]
				return tierParts[math.random(1, #tierParts)]
			end
		end

		local commonTier = partsByChance[chanceTiers[#chanceTiers]]
		return commonTier[math.random(1, #commonTier)]
	end
	
	local function addRollToInventory(basePart)
		local var = InventoryData.rollVariation(totalLuck)
		local item = {
			Name = basePart.Name,
			Category = basePart.Category,
			Chance = basePart.Chance,
			Variation = var,
			TotalChance = basePart.Chance * var.RarityMult
		}
		
		-- Add item to inventory stack
		local found = false
		for _, existing in ipairs(profile.Inventory) do
			local existingVarName = existing.Variation and existing.Variation.Name or "Normal"
			if existing.Name == item.Name and existingVarName == var.Name then
				existing.Count = (existing.Count or 1) + 1
				found = true
				break
			end
		end
		if not found then
			table.insert(profile.Inventory, {
				Name = item.Name,
				Category = item.Category,
				Variation = var,
				Count = 1
			})
		end
		
		-- Update Rolls stats
		profile.Rolls = (profile.Rolls or 0) + 1
		local totalChance = item.TotalChance or 0
		if totalChance > (profile.BestRoll or 0) then
			profile.BestRoll = totalChance
		end
		
		return item
	end
	
	-- Roll for item
	local basePart1 = getTrueRoll()
	local item1 = addRollToInventory(basePart1)
	
	-- Double Roll upgrade check
	local isDoubleRoll = false
	local item2 = nil
	
	-- Determine Double Roll chance from the dedicated upgrade branch.
	local doubleRollChance = 0
	if profile.Upgrades.extraRollChance then doubleRollChance = 3 end
	if profile.Upgrades.extraRollChance1 then doubleRollChance = 6 end
	if profile.Upgrades.extraRollChance2 then doubleRollChance = 10 end
	
	local forcedInStudio = RunService:IsStudio() and forceDoubleRoll == true
	if forcedInStudio or (doubleRollChance > 0 and math.random(1, 100) <= doubleRollChance) then
		isDoubleRoll = true
		local basePart2 = getTrueRoll()
		item2 = addRollToInventory(basePart2)
	end
	
	syncPlayer(player)
	return item1, isDoubleRoll, item2
end

toggleGoldRollPause.OnServerEvent:Connect(function(player, isPaused)
	local profile = sessionProfiles[player]
	if not profile then return end
	profile.GoldRollPaused = isPaused == true
	syncPlayer(player)
end)

-- Oyuncu yalnızca kendi kayıtlı verisini silebilir.
resetPlayerDataRequest.OnServerInvoke = function(player, confirmation)
	if confirmation ~= "RESET" then
		return false, "Onay kutusuna RESET yazmalısın."
	end

	local now = os.clock()
	if lastDataResetTimes[player] and now - lastDataResetTimes[player] < 10 then
		return false, "Tekrar denemeden önce birkaç saniye bekle."
	end
	lastDataResetTimes[player] = now
	dataResetVersions[player] = (dataResetVersions[player] or 0) + 1

	if not sessionProfiles[player] then
		return false, "Oyuncu verisi henüz hazır değil."
	end

	local key = "Player_" .. player.UserId
	local success = false
	local lastError = nil
	for attempt = 1, 3 do
		success, lastError = pcall(function()
			RNGDataStore:RemoveAsync(key)
		end)
		if success then break end
		task.wait(attempt)
	end

	if not success then
		warn("Player data reset failed for " .. player.Name .. ": " .. tostring(lastError))
		return false, "Veri silinemedi. Biraz sonra tekrar dene."
	end

	clearUpgradeAttributes(player)
	sessionProfiles[player] = deepCopy(DEFAULT_PROFILE)
	lastRollTimes[player] = nil
	incomeElapsedTimes[player] = 0
	incomeLastUpdates[player] = os.clock()
	incomeStatsCache[player] = nil
	adminLuckMultipliers[player] = 1
	adminRollSpeedMultipliers[player] = 1
	player:SetAttribute("AdminLuckMultiplier", 1)
	player:SetAttribute("AdminRollSpeedMultiplier", 1)
	syncPlayer(player)
	task.delay(0.35, function()
		if player.Parent == Players then
			player:Kick("Your data was reset successfully. Please rejoin the game.")
		end
	end)

	return true, "Data reset complete. Rejoining is required."
end

-- Admin Command Remote Handler
adminEvent.OnServerEvent:Connect(function(player, command, ...)
	local profile = sessionProfiles[player]
	if not profile then return end
	if not RunService:IsStudio() then
		warn("Blocked admin command outside Studio from " .. player.Name)
		return
	end
	
	local args = {...}
	if command == "SetLuck" then
		local amount = math.clamp(tonumber(args[1]) or 1, 0.01, 1000000)
		adminLuckMultipliers[player] = amount
		player:SetAttribute("AdminLuckMultiplier", amount)
	elseif command == "SetRollSpeed" then
		local amount = math.clamp(tonumber(args[1]) or 1, 0.1, 100)
		adminRollSpeedMultipliers[player] = amount
		player:SetAttribute("AdminRollSpeedMultiplier", amount)
	elseif command == "GiveCoins" then
		local amount = math.clamp(tonumber(args[1]) or 0, 0, 1e99)
		profile.Coins = math.min(1e300, profile.Coins + amount)
		player:SetAttribute("Coins", profile.Coins)
	elseif command == "GiveRC" then
		local amount = math.clamp(tonumber(args[1]) or 0, 0, 1e99)
		profile.RebirthCoins = math.min(1e300, profile.RebirthCoins + amount)
		player:SetAttribute("RebirthCoins", profile.RebirthCoins)
	elseif command == "GivePart" then
		local itemName = args[1]
		local varName = args[2] or "Normal"
		
		-- Find base part
		local basePart = nil
		for _, p in ipairs(InventoryData.pcParts) do
			if p.Name == itemName then
				basePart = p
				break
			end
		end
		if basePart then
			local var = (InventoryData.normalizeVariation and InventoryData.normalizeVariation({Name = varName})) or {
				Name = varName,
				RarityMult = 1.0,
				IncomeMult = 1.0,
				Color = Color3.fromRGB(255, 255, 255)
			}
			
			-- Add item to inventory stack
			local found = false
			for _, existing in ipairs(profile.Inventory) do
				local existingVarName = existing.Variation and existing.Variation.Name or "Normal"
				if existing.Name == basePart.Name and existingVarName == varName then
					existing.Count = (existing.Count or 1) + 1
					found = true
					break
				end
			end
			if not found then
				table.insert(profile.Inventory, {
					Name = basePart.Name,
					Category = basePart.Category,
					Variation = var,
					Count = 1
				})
			end
		end
	elseif command == "GiveGodTierPart" then
		-- Find a random part
		local part = InventoryData.pcParts[math.random(1, #InventoryData.pcParts)]
		local varName = "OVERCLOCKED MODDED"
		local var = {
			Name = varName,
			RarityMult = 250.0,
			IncomeMult = 45.0,
			Color = Color3.fromRGB(255, 0, 100)
		}
		-- Add to inventory
		local found = false
		for _, existing in ipairs(profile.Inventory) do
			local existingVarName = existing.Variation and existing.Variation.Name or "Normal"
			if existing.Name == part.Name and existingVarName == varName then
				existing.Count = (existing.Count or 1) + 1
				found = true
				break
			end
		end
		if not found then
			table.insert(profile.Inventory, {
				Name = part.Name,
				Category = part.Category,
				Variation = var,
				Count = 1
			})
		end
	elseif command == "GiveAllParts" then
		for _, part in ipairs(InventoryData.pcParts) do
			local var = {Name = "Normal", RarityMult = 1.0, IncomeMult = 1.0, Color = Color3.fromRGB(255, 255, 255)}
			-- Add to inventory
			local found = false
			for _, existing in ipairs(profile.Inventory) do
				local existingVarName = existing.Variation and existing.Variation.Name or "Normal"
				if existing.Name == part.Name and existingVarName == "Normal" then
					existing.Count = (existing.Count or 1) + 1
					found = true
					break
				end
			end
			if not found then
				table.insert(profile.Inventory, {
					Name = part.Name,
					Category = part.Category,
					Variation = var,
					Count = 1
				})
			end
		end
	elseif command == "WipeInventory" then
		profile.Inventory = {}
		profile.Equipped = {}
		incomeElapsedTimes[player] = 0
		incomeLastUpdates[player] = os.clock()
		incomeStatsCache[player] = nil
	elseif command == "DeleteDatabase" then
		local confirmation = args[1]
		if confirmation ~= "DELETE" then
			adminFeedback:FireClient(player, false, "Type DELETE to confirm.")
			return
		end

		local key = "Player_" .. player.UserId
		dataResetVersions[player] = (dataResetVersions[player] or 0) + 1
		local success = false
		local lastError = nil
		for attempt = 1, 3 do
			success, lastError = pcall(function()
				RNGDataStore:RemoveAsync(key)
			end)
			if success then break end
			task.wait(attempt)
		end

		if not success then
			adminFeedback:FireClient(player, false, "Database delete failed: " .. tostring(lastError))
			return
		end

		clearUpgradeAttributes(player)
		sessionProfiles[player] = deepCopy(DEFAULT_PROFILE)
		adminLuckMultipliers[player] = 1
		adminRollSpeedMultipliers[player] = 1
		lastRollTimes[player] = nil
		incomeElapsedTimes[player] = 0
		incomeLastUpdates[player] = os.clock()
		incomeStatsCache[player] = nil
		player:SetAttribute("AdminLuckMultiplier", 1)
		player:SetAttribute("AdminRollSpeedMultiplier", 1)
		syncPlayer(player)
		adminFeedback:FireClient(player, true, "All player data was permanently deleted.")
		return
	elseif command == "ResetAllData" or command == "ResetData" then
		clearUpgradeAttributes(player)
		sessionProfiles[player] = deepCopy(DEFAULT_PROFILE)
		lastRollTimes[player] = nil
		incomeElapsedTimes[player] = 0
		incomeLastUpdates[player] = os.clock()
		incomeStatsCache[player] = nil
	end
	
	syncPlayer(player)
end)
