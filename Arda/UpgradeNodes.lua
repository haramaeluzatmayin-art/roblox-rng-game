-- UpgradeNodes: Tüm yetenek ağacı düğümlerinin verileri
-- Bu dosya ModuleScript olarak Rojo tarafından yüklenecek

local UpgradeNodes = {
	{ Id = "autoRoll", Name = "Auto Roll", Requires = "", X = 0.000000, Y = 0.000000 , Icon = "rbxassetid://113068625198416", Price = 500 },
	{ Id = "rollSpeed", Name = "Roll Speed", Description = "+20% Roll Speed", Requires = "autoRoll", X = 0.400000, Y = 0.450000 , Icon = "rbxassetid://96688469947009", Price = 1000 },
	{ Id = "goldenRolls", Name = "Roll Multiplier I", Requires = "autoRoll", X = -0.400000, Y = 0.450000 , Icon = "rbxassetid://70552367482504", Price = 1500 },
	{ Id = "rollSpeed1", Name = "Faster Rolls", Description = "+30% Roll Speed", Requires = "rollSpeed", X = 0.800000, Y = 0.900000 , Icon = "rbxassetid://96688469947009", Price = 3000 },
	{ Id = "goldenRolls2", Name = "Roll Multiplier II", Requires = "goldenRolls", X = -0.800000, Y = 0.900000 , Icon = "rbxassetid://70552367482504", Price = 4500 },
	
	-- 1. Çift (ID: 76899560881400)
	{ Id = "luck1", Name = "Luck I", Description = "+50% Luck", Requires = "goldenRolls", X = -0.800000, Y = 0.000000 , Icon = "rbxassetid://76899560881400", Price = 5000 },
	{ Id = "luck2", Name = "Luck II", Description = "+50% Luck", Requires = "luck1", X = -1.200000, Y = -0.450000 , Icon = "rbxassetid://76899560881400", Price = 20000 },
	
	{ Id = "cloverRolls", Name = "More Clovers", Requires = "rollSpeed1", X = 1.200000, Y = 0.450000 , Icon = "rbxassetid://70552367482504", Price = 7500 },
	{ Id = "bonusRolls", Name = "Bonus Chance", Requires = "rollSpeed1", X = 0.800000, Y = 1.800000 , Icon = "rbxassetid://70552367482504", Price = 10000 },
	{ Id = "rollSpeed2", Name = "Rapid Rolls", Description = "+30% Roll Speed", Requires = "rollSpeed1", X = 1.200000, Y = 1.350000 , Icon = "rbxassetid://96688469947009", Price = 12000 },
	{ Id = "fortune1", Name = "Fortune I", Requires = "goldenRolls2", X = -1.200000, Y = 1.350000 , Icon = "rbxassetid://70552367482504", Price = 15000 },
	{ Id = "goldenRolls3", Name = "Roll Multiplier III", Requires = "goldenRolls2", X = -0.800000, Y = 1.800000 , Icon = "rbxassetid://70552367482504", Price = 18000 },
	
	-- 2. Çift (ID: 140561020321338)
	{ Id = "luck3", Name = "Luck III", Description = "+100% Luck", Requires = "luck2", X = -1.600000, Y = -0.900000 , Icon = "rbxassetid://140561020321338", Price = 45000 },
	{ Id = "luck4", Name = "Super Luck I", Description = "+100% Luck", Requires = "luck3", X = -2.000000, Y = -0.450000 , Icon = "rbxassetid://140561020321338", Price = 60000 },
	
	{ Id = "cloverRolls1", Name = "More Clovers II", Requires = "cloverRolls", X = 1.600000, Y = 0.000000 , Icon = "rbxassetid://70552367482504", Price = 25000 },
	{ Id = "cloverRolls2", Name = "More Clovers III", Requires = "cloverRolls1", X = 2.000000, Y = 0.450000 , Icon = "rbxassetid://70552367482504", Price = 35000 },
	{ Id = "cloverRolls3", Name = "More Clovers IV", Requires = "cloverRolls2", X = 2.400000, Y = 0.900000 , Icon = "rbxassetid://70552367482504", Price = 50000 },
	{ Id = "cloverRolls4", Name = "More Clovers V", Requires = "cloverRolls3", X = 2.400000, Y = 1.800000 , Icon = "rbxassetid://70552367482504", Price = 75000 },
	{ Id = "rollSpeed3", Name = "Quick Rolls", Description = "+40% Roll Speed", Requires = "rollSpeed2", X = 1.200000, Y = 2.250000 , Icon = "rbxassetid://96688469947009", Price = 25000 },
	{ Id = "bonusRolls1", Name = "Bonus Chains", Requires = "bonusRolls", X = 0.800000, Y = 2.700000 , Icon = "rbxassetid://70552367482504", Price = 30000 },
	{ Id = "fortune2", Name = "Fortune II", Requires = "fortune1", X = -1.600000, Y = 1.800000 , Icon = "rbxassetid://70552367482504", Price = 35000 },
	{ Id = "goldenRolls4", Name = "Roll Multiplier IV", Requires = "goldenRolls3", X = -0.800000, Y = 2.700000 , Icon = "rbxassetid://70552367482504", Price = 40000 },
	
	-- 3. Çift (ID: 70684159281569)
	{ Id = "luck5", Name = "Super Luck II", Description = "+150% Luck", Requires = "luck4", X = -2.400000, Y = 0.000000 , Icon = "rbxassetid://70684159281569", Price = 80000 },
	{ Id = "luck6", Name = "Super Luck III", Description = "+150% Luck", Requires = "luck5", X = -2.800000, Y = 0.450000 , Icon = "rbxassetid://70684159281569", Price = 100000 },
	
	-- 4. Çift (ID: 95943935762876)
	{ Id = "luck7", Name = "Ultra Luck I", Description = "+200% Luck", Requires = "luck6", X = -3.200000, Y = 0.900000 , Icon = "rbxassetid://95943935762876", Price = 150000 },
	{ Id = "luck8", Name = "Ultra Luck II", Description = "+250% Luck", Requires = "luck7", X = -3.600000, Y = 0.450000 , Icon = "rbxassetid://95943935762876", Price = 200000 },
	
	-- 5. Çift (ID: 104111201940091)
	{ Id = "luck9", Name = "Ultra Luck III", Description = "+300% Luck", Requires = "luck8", X = -4.000000, Y = 0.000000 , Icon = "rbxassetid://104111201940091", Price = 300000 },
	{ Id = "luck10", Name = "Supreme Luck I", Description = "+300% Luck", Requires = "luck9", X = -4.400000, Y = -0.450000 , Icon = "rbxassetid://104111201940091", Price = 500000 },
	
	-- 6. Çift (ID: 121028129738970)
	{ Id = "luck11", Name = "Supreme Luck II", Description = "+350% Luck", Requires = "luck10", X = -4.800000, Y = 0.000000 , Icon = "rbxassetid://121028129738970", Price = 750000 },
	{ Id = "luck12", Name = "Supreme Luck III", Description = "+400% Luck", Requires = "luck11", X = -4.800000, Y = 0.900000 , Icon = "rbxassetid://121028129738970", Price = 1000000 },
	
	{ Id = "rollSpeed4", Name = "Speed Rolls", Description = "+50% Roll Speed", Requires = "rollSpeed3", X = 1.200000, Y = 3.150000 , Icon = "rbxassetid://96688469947009", Price = 50000 },
	{ Id = "bonusRolls2", Name = "Bonus Frenzy", Requires = "bonusRolls1", X = 0.400000, Y = 3.150000 , Icon = "rbxassetid://70552367482504", Price = 75000 },
	{ Id = "fortune3", Name = "Fortune III", Requires = "fortune2", X = -1.600000, Y = 2.700000 , Icon = "rbxassetid://70552367482504", Price = 100000 },
	{ Id = "goldenRolls5", Name = "Roll Multiplier V", Requires = "goldenRolls4", X = -0.800000, Y = 3.600000 , Icon = "rbxassetid://70552367482504", Price = 125000 },
	
	{ Id = "extraRollChance", Name = "Double Roll I", Description = "3% Double Roll Chance", Requires = "rollSpeed4", X = 1.600000, Y = 3.600000 , Icon = "rbxassetid://140561020321338", Price = 150000 },
	
	{ Id = "rollSpeed5", Name = "Lightning Rolls", Description = "+70% Roll Speed", Requires = "rollSpeed4", X = 1.200000, Y = 4.050000 , Icon = "rbxassetid://96688469947009", Price = 200000 },
	{ Id = "fortune4", Name = "Fortune IV", Requires = "fortune3", X = -1.600000, Y = 3.600000 , Icon = "rbxassetid://70552367482504", Price = 250000 },
	{ Id = "goldenRolls6", Name = "Roll Multiplier VI", Requires = "goldenRolls5", X = -0.800000, Y = 4.500000 , Icon = "rbxassetid://70552367482504", Price = 300000 },
	{ Id = "fortune5", Name = "Fortune V", Requires = "fortune4", X = -2.000000, Y = 4.050000 , Icon = "rbxassetid://70552367482504", Price = 500000 },
	{ Id = "goldenRolls7", Name = "Roll Multiplier VII", Requires = "goldenRolls6", X = -0.800000, Y = 5.400000 , Icon = "rbxassetid://70552367482504", Price = 750000 },
	
	-- DOUBLE ROLL 2
	{ Id = "extraRollChance1", Name = "Double Roll II", Description = "6% Double Roll Chance", Requires = "extraRollChance", X = 2.000000, Y = 4.050000 , Icon = "rbxassetid://140561020321338", Price = 1000000 },
	
	{ Id = "fortune6", Name = "Fortune VI", Requires = "fortune5", X = -2.400000, Y = 4.500000 , Icon = "rbxassetid://70552367482504", Price = 1500000 },
	{ Id = "goldenRolls8", Name = "Roll Multiplier VIII", Requires = "goldenRolls7", X = -0.800000, Y = 6.300000 , Icon = "rbxassetid://70552367482504", Price = 2000000 },
	{ Id = "fortune7", Name = "Fortune VII", Requires = "fortune6", X = -2.400000, Y = 5.400000 , Icon = "rbxassetid://70552367482504", Price = 5000000 },
	
	-- DOUBLE ROLL 3
	{ Id = "extraRollChance2", Name = "Double Roll MAX", Description = "10% Double Roll Chance", Requires = "extraRollChance1", X = 2.000000, Y = 4.950000 , Icon = "rbxassetid://140561020321338", Price = 10000000 },
	
	{ Id = "fortune8", Name = "Fortune VIII", Requires = "fortune7", X = -2.400000, Y = 6.300000 , Icon = "rbxassetid://70552367482504", Price = 25000000 },
}

return UpgradeNodes
