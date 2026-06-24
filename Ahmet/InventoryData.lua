-- ======================================================
-- InventoryData (ModuleScript)
-- ReplicatedStorage'a koyulacak paylaşımlı veri modülü
-- Hem TestRNGVisual hem PCMenuController bu modülü kullanır
-- ======================================================
local InventoryData = {}

-- Kategori sırası ve o kategoriye denk gelen slot isimleri
InventoryData.SLOT_ORDER = {"CPU", "GPU", "RAM", "SSD", "Motherboard"}
InventoryData.SLOT_FRAMES = {"Black1", "Black2", "Black3", "Black4", "Black5"}

-- Varyasyon/Mutasyon Sistemi (Bağımsız Şanslar)
InventoryData.VARIATIONS = {
	-- Chance: 0.0 to 1.0 (1.0 = 100%)
	{Name = "Rusty", IncomeMult = 0.5, RarityMult = 0.8, Color = Color3.fromRGB(139, 69, 19), Chance = 0.35},
	{Name = "Used", IncomeMult = 0.8, RarityMult = 0.9, Color = Color3.fromRGB(150, 150, 150), Chance = 0.25},
	{Name = "Overclocked", IncomeMult = 3.0, RarityMult = 5.0, Color = Color3.fromRGB(255, 100, 50), Chance = 0.05},
	{Name = "Modded", IncomeMult = 15.0, RarityMult = 50.0, Color = Color3.fromRGB(255, 50, 255), Chance = 0.005}
}

local variationRNG = Random.new()
local VARIATION_COMBO_MULTIPLIER = 0.05

local function getAdjustedVariationChance(variation, luck)
	local safeLuck = math.max(1, tonumber(luck) or 1)
	if variation.Chance < 0.1 then
		local luckBoost = 1 + math.log10(safeLuck) * 0.75
		return math.min(0.20, variation.Chance * luckBoost)
	end
	return math.max(0.01, variation.Chance / math.sqrt(safeLuck))
end

local function pickWeightedVariation(definitions, luck, excludedName, chanceMultiplier)
	local candidates = {}
	local totalChance = 0
	for _, variation in ipairs(definitions) do
		if variation.Name ~= excludedName then
			local chance = getAdjustedVariationChance(variation, luck) * (chanceMultiplier or 1)
			totalChance += chance
			table.insert(candidates, {Definition = variation, Chance = chance})
		end
	end

	local roll = variationRNG:NextNumber()
	if roll > math.min(totalChance, 0.95) then return nil end

	local cursor = 0
	for _, candidate in ipairs(candidates) do
		cursor += candidate.Chance
		if roll <= cursor then return candidate.Definition end
	end
	return nil
end

-- Tek varyasyon temel sonuçtur; ikinci varyasyon ciddi combo cezasıyla gelir.
function InventoryData.rollVariation(luckMultiplier)
	local luck = luckMultiplier or 1
	local rolledVars = {}
	
	local primary = pickWeightedVariation(InventoryData.VARIATIONS, luck)
	if primary then
		table.insert(rolledVars, primary)
		local secondary = pickWeightedVariation(
			InventoryData.VARIATIONS,
			luck,
			primary.Name,
			VARIATION_COMBO_MULTIPLIER
		)
		if secondary then table.insert(rolledVars, secondary) end
	end
	
	-- Eğer hiçbir şey çıkmadıysa Normal'dir
	if #rolledVars == 0 then
		return {Name = "Normal", IncomeMult = 1.0, RarityMult = 1.0, Color = Color3.fromRGB(255, 255, 255)}
	end
	
	-- Çoklu varyasyonları birleştir
	local combinedName = ""
	local totalIncomeMult = 1.0
	local totalRarityMult = 1.0
	local finalColor = rolledVars[1].Color
	local maxRarityMult = 0
	
	for i, v in ipairs(rolledVars) do
		combinedName = combinedName .. string.upper(v.Name) .. (i < #rolledVars and " " or "")
		totalIncomeMult = totalIncomeMult * v.IncomeMult
		totalRarityMult = totalRarityMult * v.RarityMult
		
		-- Rengi belirlemek için en nadir (çarpanı en yüksek) olanı baz al
		if v.RarityMult > maxRarityMult then
			maxRarityMult = v.RarityMult
			finalColor = v.Color
		end
	end
	
	return {
		Name = combinedName,
		IncomeMult = totalIncomeMult,
		RarityMult = totalRarityMult,
		Color = finalColor
	}
end

-- Oyuncunun çıkardığı tüm parçalar (Stack mantığı: her giriş benzersiz, Count alanı var)
InventoryData.inventory = {}

-- Takılı parçalar (her kategoride en fazla 1 parça)
InventoryData.equipped = {}

-- Değişim dinleyicileri (Observer pattern)
InventoryData._callbacks = {}

function InventoryData:onChange(callback)
	table.insert(self._callbacks, callback)
end

function InventoryData:_fireChanged()
	for _, cb in ipairs(self._callbacks) do
		task.spawn(cb) -- Bir callback hata verse bile diğerleri çalışsın
	end
end

-- Kısa sayı formatlama (127000 -> "127K", 5000000 -> "5.0M")
InventoryData.NUMBER_SUFFIXES = {
	"K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No",
	"Dc", "Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod",
	"Vg", "Uvg", "Dvg", "Tvg", "Qavg", "Qivg", "Sxvg", "Spvg", "Ocvg", "Novg",
	"Tg", "Utg", "Dtg"
}

function InventoryData.formatShort(n)
	n = tonumber(n) or 0
	if n ~= n then return "0" end
	if n == math.huge then return "∞" end
	if n == -math.huge then return "-∞" end

	local sign = n < 0 and "-" or ""
	local absN = math.abs(n)
	if absN < 1000 then
		return sign .. (absN % 1 == 0 and tostring(math.floor(absN)) or string.format("%.1f", absN))
	end

	local index = math.floor(math.log10(absN) / 3)
	if index > #InventoryData.NUMBER_SUFFIXES then
		return sign .. string.format("%.2e", absN):gsub("e%+", "e")
	end

	local scaled = absN / (10 ^ (index * 3))
	local text
	if scaled >= 100 then
		text = string.format("%.0f", scaled)
	elseif scaled >= 10 then
		text = string.format("%.1f", scaled)
	else
		text = string.format("%.2f", scaled)
	end
	text = text:gsub("%.?0+$", "")
	return sign .. text .. InventoryData.NUMBER_SUFFIXES[index]
end

-- Uzun sayı formatlama (10000000 -> "10,000,000")
function InventoryData.formatLong(n)
	if not n then return "0" end
	-- Convert to a string with 7 decimal places to eliminate floating point precision issues (at 14th+ digit)
	local s = string.format("%.7f", n)
	-- Strip trailing zeros from the decimal part, and the dot if all decimals are zero
	s = s:gsub("%.([0-9]*[1-9])0+$", ".%1")
	s = s:gsub("%.0+$", "")
	
	-- Now separate into integer and decimal parts
	local dotIndex = s:find("%.")
	local intPart, decPart
	if dotIndex then
		intPart = s:sub(1, dotIndex - 1)
		decPart = s:sub(dotIndex)
	else
		intPart = s
		decPart = ""
	end
	
	-- Format integer part with commas
	local formattedInt = intPart:reverse():gsub("%d%d%d", "%1,"):reverse():gsub("^,", "")
	return formattedInt .. decPart
end

-- Nadirlik rengi (Chance değerine göre)
function InventoryData.getRarityColor(chance)
	if not chance then return Color3.fromRGB(150, 150, 150) end
	if chance <= 4 then return Color3.fromRGB(150, 150, 150) end
	if chance <= 20 then return Color3.fromRGB(200, 200, 200) end
	if chance <= 100 then return Color3.fromRGB(50, 255, 50) end
	if chance <= 1000 then return Color3.fromRGB(50, 150, 255) end
	if chance <= 10000 then return Color3.fromRGB(200, 50, 255) end
	if chance <= 100000 then return Color3.fromRGB(255, 150, 0) end
	if chance <= 1000000 then return Color3.fromRGB(255, 50, 50) end
	if chance <= 10000000 then return Color3.fromRGB(0, 255, 255) end
	if chance <= 50000000 then return Color3.fromRGB(255, 215, 0) end
	return Color3.fromRGB(255, 0, 255)
end

-- Nadirlik yazısı ("1 in 10,000,000")
function InventoryData.getRarityText(chance)
	return "1 in " .. InventoryData.formatLong(chance)
end

local NORMAL_VARIATION = {Name = "Normal", IncomeMult = 1.0, RarityMult = 1.0, Color = Color3.fromRGB(255, 255, 255)}

function InventoryData.normalizeVariation(variation)
	local source = variation or NORMAL_VARIATION
	local name = source.Name or "Normal"
	local upperName = string.upper(name)
	local isNormal = upperName == "" or upperName == "NORMAL"

	local inferredRarityMult = 1.0
	local inferredIncomeMult = 1.0
	local inferredColor = source.Color or NORMAL_VARIATION.Color
	local bestRarityMult = 0
	local matchedAny = false

	if not isNormal then
		for _, definition in ipairs(InventoryData.VARIATIONS) do
			if string.find(upperName, string.upper(definition.Name), 1, true) then
				matchedAny = true
				inferredRarityMult *= definition.RarityMult
				inferredIncomeMult *= definition.IncomeMult
				if definition.RarityMult > bestRarityMult then
					bestRarityMult = definition.RarityMult
					inferredColor = definition.Color
				end
			end
		end
	end

	local normalized = source
	normalized.Name = isNormal and "Normal" or name
	if normalized.RarityMult == nil or (matchedAny and normalized.RarityMult == 1) then
		normalized.RarityMult = inferredRarityMult
	end
	if normalized.IncomeMult == nil or (matchedAny and normalized.IncomeMult == 1) then
		normalized.IncomeMult = inferredIncomeMult
	end
	normalized.Color = normalized.Color or inferredColor

	return normalized
end

function InventoryData.getItemTotalChance(item)
	if not item then return 0 end
	local varData = InventoryData.normalizeVariation(item.Variation)
	local baseChance = item.Chance or item.BaseChance or 0
	if item.TotalChance and not (baseChance > 0 and item.TotalChance == baseChance and (varData.RarityMult or 1.0) ~= 1.0) then
		return item.TotalChance
	end
	return baseChance * (varData.RarityMult or 1.0)
end

-- Envantere item ekle (STACK mantığı: aynı parça varsa Count artar, yoksa yeni satır)
function InventoryData:addItem(item)
	local RunService = game:GetService("RunService")
	if RunService:IsServer() then
		if not item then return end
		local varData = self.normalizeVariation(item.Variation)
		local totalChance = self.getItemTotalChance(item)

		for _, existing in ipairs(self.inventory) do
			local existingVarName = existing.Variation and existing.Variation.Name or "Normal"
			if existing.Name == item.Name and existingVarName == varData.Name then
				existing.Count = (existing.Count or 1) + 1
				self:_fireChanged()
				return
			end
		end
		
		local entry = {
			Name = item.Name,
			Chance = item.Chance,
			BaseChance = item.Chance,
			TotalChance = totalChance,
			Category = item.Category,
			Variation = varData,
			Count = 1
		}
		table.insert(self.inventory, entry)
		self:_fireChanged()
	end
end

-- Tüm kategorilerde envanterdeki en iyi parçayı tak
function InventoryData:equipBest()
	local RunService = game:GetService("RunService")
	if RunService:IsServer() then
		for _, cat in ipairs(self.SLOT_ORDER) do
			local best = nil
			for _, item in ipairs(self.inventory) do
				if item.Category == cat then
					local itemChance = self.getItemTotalChance(item)
					local bestChance = best and self.getItemTotalChance(best) or -1
					if not best or itemChance > bestChance then
						best = item
					end
				end
			end
			if best then
				self.equipped[cat] = best
			end
		end
		self:_fireChanged()
	else
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local equipRemote = ReplicatedStorage:FindFirstChild("EquipEvent")
		if equipRemote then
			equipRemote:FireServer("EquipBest")
		end
	end
end

-- Envanteri tamamen temizle
function InventoryData:wipeInventory()
	local RunService = game:GetService("RunService")
	if RunService:IsServer() then
		self.inventory = {}
		self.equipped = {}
		self:_fireChanged()
	end
end

-- =======================================================
-- AKILLI INCOME SİSTEMİ (Kategori Bazlı Ağırlıklar)
-- GPU en çok gelir verir, RAM/SSD income hızını artırır
-- =======================================================

-- Baz income tick aralığı (saniye) — başlangıçta 5 saniyede 1 tick
InventoryData.BASE_INCOME_INTERVAL = 5

-- Kategori bazlı gelir ağırlıkları
InventoryData.CATEGORY_INCOME_WEIGHT = {
	GPU = 1.0,         -- Ana gelir kaynağı (tam güç)
	CPU = 0.6,         -- İkincil güç kaynağı
	Motherboard = 0.3, -- Destek parçası
	RAM = 0.05,        -- Düşük gelir, ama hız artırır
	SSD = 0.05         -- Düşük gelir, ama hız artırır
}

-- Category role description (for tooltip)
InventoryData.CATEGORY_ROLE = {
	GPU = "Main Income Source",
	CPU = "Secondary Power",
	Motherboard = "Support Part",
	RAM = "Speed Booster",
	SSD = "Speed Booster"
}

-- Tek bir parçanın ağırlıklı gelirini hesapla
function InventoryData:getPartIncome(item)
	if not item then return 0 end
	local varData = self.normalizeVariation(item.Variation)
	local baseChance = self.getItemTotalChance(item)
	local cat = item.Category or "GPU"
	local weight = self.CATEGORY_INCOME_WEIGHT[cat] or 0.3
	local weightedIncome = math.floor(baseChance * weight)
	return math.floor(weightedIncome * (varData.IncomeMult or 1.0))
end

-- Income hız çarpanı (RAM + SSD birlikte hızlandırır)
-- RAM ve SSD'nin chance değeri arttıkça income tick hızı artar
function InventoryData:getIncomeSpeed()
	local ramSpeed = 1.0
	local ssdSpeed = 1.0

	local ram = self.equipped["RAM"]
	if ram then
		local chance = self.getItemTotalChance(ram)
		if chance > 1 then
			ramSpeed = 1 + math.log10(chance) * 0.08
		end
	end

	local ssd = self.equipped["SSD"]
	if ssd then
		local chance = self.getItemTotalChance(ssd)
		if chance > 1 then
			ssdSpeed = 1 + math.log10(chance) * 0.08
		end
	end

	return ramSpeed * ssdSpeed
end

-- Gerçek income tick aralığını hesapla (saniye)
-- 5s baz, RAM+SSD hızlandırdıkça düşer
function InventoryData:getIncomeInterval()
	local speed = self:getIncomeSpeed()
	return self.BASE_INCOME_INTERVAL / speed
end

-- Toplam baz gelir hesapla (ağırlıklı, hız çarpanı HARİÇ)
function InventoryData:getBaseIncome()
	local total = 0
	for _, cat in ipairs(self.SLOT_ORDER) do
		if self.equipped[cat] then
			total = total + self:getPartIncome(self.equipped[cat])
		end
	end
	return total
end

-- Toplam efektif gelir hesapla (ağırlıklı gelir / gerçek interval = saniye başına kazanç)
function InventoryData:getTotalIncome()
	local baseIncome = self:getBaseIncome()
	local interval = self:getIncomeInterval()
	if interval <= 0 then return 0 end
	return math.floor(baseIncome / interval)
end

InventoryData.pcParts = {
	-- CPU
	{Name = "Intel Core 2 Duo", Chance = 2, Category = "CPU"},
	{Name = "Intel Core i3 1st Gen", Chance = 5, Category = "CPU"},
	{Name = "Intel Core i5 4th Gen", Chance = 50, Category = "CPU"},
	{Name = "AMD Ryzen 3 1200", Chance = 200, Category = "CPU"},
	{Name = "AMD Ryzen 5 3600", Chance = 1000, Category = "CPU"},
	{Name = "Intel Core i7-10700K", Chance = 10000, Category = "CPU"},
	{Name = "AMD Ryzen 7 5800X3D", Chance = 100000, Category = "CPU"},
	{Name = "Intel Core i9-13900K", Chance = 1000000, Category = "CPU"},
	{Name = "AMD Ryzen 9 7950X3D", Chance = 10000000, Category = "CPU"},
	{Name = "Intel Core i9-14900KF", Chance = 100000000, Category = "CPU"},

	-- GPU
	{Name = "GT 710 GPU", Chance = 2, Category = "GPU"},
	{Name = "GTX 750 Ti", Chance = 5, Category = "GPU"},
	{Name = "GTX 1050 Ti", Chance = 50, Category = "GPU"},
	{Name = "GTX 1660 Super", Chance = 200, Category = "GPU"},
	{Name = "RTX 3060", Chance = 1000, Category = "GPU"},
	{Name = "RX 6700 XT", Chance = 10000, Category = "GPU"},
	{Name = "RTX 3080", Chance = 100000, Category = "GPU"},
	{Name = "RX 7900 XTX", Chance = 1000000, Category = "GPU"},
	{Name = "RTX 4090", Chance = 10000000, Category = "GPU"},
	{Name = "RTX 5090 Ti", Chance = 100000000, Category = "GPU"},

	-- RAM
	{Name = "2GB DDR2 RAM", Chance = 2, Category = "RAM"},
	{Name = "4GB DDR3 RAM", Chance = 5, Category = "RAM"},
	{Name = "8GB DDR4 RAM", Chance = 50, Category = "RAM"},
	{Name = "16GB DDR4 3200MHz", Chance = 200, Category = "RAM"},
	{Name = "32GB DDR4 3600MHz", Chance = 1000, Category = "RAM"},
	{Name = "32GB DDR5 5200MHz", Chance = 10000, Category = "RAM"},
	{Name = "64GB DDR5 6000MHz", Chance = 100000, Category = "RAM"},
	{Name = "128GB DDR5 6400MHz", Chance = 1000000, Category = "RAM"},
	{Name = "256GB Server RAM", Chance = 10000000, Category = "RAM"},
	{Name = "1TB Quantum RAM", Chance = 100000000, Category = "RAM"},

	-- SSD
	{Name = "80GB HDD 5400RPM", Chance = 2, Category = "SSD"},
	{Name = "250GB HDD 7200RPM", Chance = 5, Category = "SSD"},
	{Name = "120GB SATA SSD", Chance = 50, Category = "SSD"},
	{Name = "500GB SATA SSD", Chance = 200, Category = "SSD"},
	{Name = "1TB M.2 Gen3", Chance = 1000, Category = "SSD"},
	{Name = "2TB M.2 Gen4", Chance = 10000, Category = "SSD"},
	{Name = "4TB M.2 Gen4", Chance = 100000, Category = "SSD"},
	{Name = "8TB M.2 Gen5", Chance = 1000000, Category = "SSD"},
	{Name = "16TB Enterprise SSD", Chance = 10000000, Category = "SSD"},
	{Name = "100TB Quantum SSD", Chance = 100000000, Category = "SSD"},

	-- MOTHERBOARD
	{Name = "Generic H61", Chance = 2, Category = "Motherboard"},
	{Name = "B450M Motherboard", Chance = 5, Category = "Motherboard"},
	{Name = "B550 Motherboard", Chance = 50, Category = "Motherboard"},
	{Name = "Z490 Motherboard", Chance = 200, Category = "Motherboard"},
	{Name = "X570 Motherboard", Chance = 1000, Category = "Motherboard"},
	{Name = "Z690 Motherboard", Chance = 10000, Category = "Motherboard"},
	{Name = "X670E Motherboard", Chance = 100000, Category = "Motherboard"},
	{Name = "Z790 MAX", Chance = 1000000, Category = "Motherboard"},
	{Name = "GODLIKE X870E", Chance = 10000000, Category = "Motherboard"},
	{Name = "OMNI-BOARD 9999", Chance = 100000000, Category = "Motherboard"}
}

local RunService = game:GetService("RunService")
if RunService:IsClient() then
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local syncEvent = ReplicatedStorage:WaitForChild("SyncInventory", 15)

	local function hydrateVariation(variation)
		if InventoryData.normalizeVariation then
			return InventoryData.normalizeVariation(variation)
		end

		if not variation then
			return {
				Name = "Normal",
				RarityMult = 1,
				IncomeMult = 1,
				Color = Color3.fromRGB(255, 255, 255)
			}
		end

		local name = variation.Name or "Normal"
		local upperName = string.upper(name)
		local rarityMult = variation.RarityMult or 1
		local incomeMult = variation.IncomeMult or 1
		local color = variation.Color or Color3.fromRGB(255, 255, 255)
		local highestRarityMult = 0

		for _, definition in ipairs(InventoryData.VARIATIONS) do
			if string.find(upperName, string.upper(definition.Name), 1, true) then
				if variation.RarityMult == nil then
					rarityMult = rarityMult * definition.RarityMult
				end
				if variation.IncomeMult == nil then
					incomeMult = incomeMult * definition.IncomeMult
				end
				if definition.RarityMult > highestRarityMult then
					highestRarityMult = definition.RarityMult
					color = definition.Color
				end
			end
		end

		variation.Name = name
		variation.RarityMult = rarityMult
		variation.IncomeMult = incomeMult
		variation.Color = color
		return variation
	end
	
	local function populateSyncedItem(item)
		local base = nil
		for _, p in ipairs(InventoryData.pcParts) do
			if p.Name == item.Name then
				base = p
				break
			end
		end
		if base then
			item.Category = base.Category
			item.Chance = base.Chance
			item.BaseChance = base.Chance
			local varData = hydrateVariation(item.Variation)
			item.Variation = varData
			item.TotalChance = base.Chance * varData.RarityMult
		end
	end
	
	if syncEvent then
		syncEvent.OnClientEvent:Connect(function(serverInventory, serverEquipped)
			for _, item in ipairs(serverInventory) do
				populateSyncedItem(item)
			end
			
			InventoryData.inventory = serverInventory
			InventoryData.equipped = {}
			
			for cat, eqItemInfo in pairs(serverEquipped) do
				for _, invItem in ipairs(serverInventory) do
					local invVarName = invItem.Variation and invItem.Variation.Name or "Normal"
					local eqVarName = eqItemInfo.VariationName or "Normal"
					if invItem.Name == eqItemInfo.Name and invVarName == eqVarName then
						InventoryData.equipped[cat] = invItem
						break
					end
				end
			end
			
			InventoryData:_fireChanged()
		end)
	end
end

return InventoryData
