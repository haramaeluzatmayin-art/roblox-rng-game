-- ================================================================
-- TAHA - GOLD ROLL SYSTEM (CLIENT SCRIPT)
-- Her 7 roll'de bir altın roll atar. (Server-side 5x Luck Çarpanlı)
-- GOLD1: 7'den geriye sayar, 0 olunca gizlenir. (Roll/Menü sırasında gizlenir)
-- RollButton: 0 olunca rbxassetid://131738083517630 resmi yüklenir.
-- GOLDROLL1: Sayacı dondurur, kırmızı çizgi çeker. (Roll/Menü sırasında gizlenir)
-- ================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TS = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local togglePauseEvent = ReplicatedStorage:WaitForChild("ToggleGoldRollPause", 15)

local currentMainUI = nil
local rollBtn = nil
local gold1Text = nil
local goldRoll1Btn = nil
local defaultRollButtonImage = nil
local goldRollButtonImage = "rbxassetid://131738083517630"
local testRNG_GUI = nil
local wasGoldRollActive = false

-- Helper to check if a GuiObject and all its ancestors are visible
local function isGuiActuallyVisible(guiObject)
	if not guiObject then return false end
	local current = guiObject
	while current do
		if current:IsA("ScreenGui") then
			if not current.Enabled then
				return false
			end
			break
		elseif current:IsA("GuiObject") then
			if not current.Visible then
				return false
			end
		end
		current = current.Parent
	end
	return true
end

-- Helper to check if the roll cinematic is active and visible on the screen
local function isCinematicVisible()
	if testRNG_GUI then
		local cinematicBg = testRNG_GUI:FindFirstChild("RollCinematicV2")
		if cinematicBg and cinematicBg.Visible then
			if cinematicBg:IsA("CanvasGroup") then
				return cinematicBg.GroupTransparency < 1
			elseif cinematicBg:IsA("Frame") then
				return cinematicBg.BackgroundTransparency < 1
			end
		end
	end
	return false
end

-- Helper to check if any menu ScreenGui is open and showing its main frame
local function isAnyMenuOpen()
	-- 1. PC Menu pages (Backpack, Items, PC Case)
	local backpackGui = playerGui:FindFirstChild("Backpack")
	local backpackUI = backpackGui and backpackGui:FindFirstChild("BackpackUI")
	if backpackUI and backpackUI.Visible then
		return true
	end
	
	local itemsGui = playerGui:FindFirstChild("Items")
	local itemsUI = itemsGui and itemsGui:FindFirstChild("ItemsUI")
	if itemsUI and itemsUI.Visible then
		return true
	end
	
	local mainBackpackGui = playerGui:FindFirstChild("MainBackpack")
	local mainBackpackBG = mainBackpackGui and mainBackpackGui:FindFirstChild("MainBackpackBG")
	if mainBackpackBG and mainBackpackBG.Visible then
		return true
	end
	
	-- 2. Rebirth Menu
	local rebirthUI = playerGui:FindFirstChild("REBIRTUI")
	local rebirthBG = rebirthUI and rebirthUI:FindFirstChild("REBIRTBG")
	if rebirthBG and rebirthBG.Visible then
		return true
	end
	
	return false
end

local function updateGoldRollUI()
	if not currentMainUI then return end
	
	local goldCounter = player:GetAttribute("GoldCounter") or 7
	local goldRollPaused = player:GetAttribute("GoldRollPaused") == true
	
	-- Latch for gold roll detection (so we know the roll starting is indeed a Gold Roll)
	if goldCounter <= 0 and not goldRollPaused then
		wasGoldRollActive = true
	elseif goldRollPaused then
		wasGoldRollActive = false
	end
	
	-- Base HUD visibility logic (hide if cinematic active, rollBtn hidden, or menu open)
	local isHUDVisible = true
	if isCinematicVisible() then
		isHUDVisible = false
	elseif rollBtn and not isGuiActuallyVisible(rollBtn) then
		isHUDVisible = false
	elseif isAnyMenuOpen() then
		isHUDVisible = false
	end
	
	if gold1Text and gold1Text:IsA("TextLabel") then
		gold1Text.Text = tostring(goldCounter)
		
		-- Red line (crossout) management
		local redLine = gold1Text:FindFirstChild("RedLine")
		if goldRollPaused then
			if not redLine then
				redLine = Instance.new("Frame")
				redLine.Name = "RedLine"
				redLine.Size = UDim2.new(1.1, 0, 0, 3) -- 3 pixels thick, slightly wider than text
				redLine.Position = UDim2.new(-0.05, 0, 0.5, -1)
				redLine.AnchorPoint = Vector2.new(0, 0.5)
				redLine.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
				redLine.BorderSizePixel = 0
				redLine.ZIndex = gold1Text.ZIndex + 1
				redLine.Parent = gold1Text
			else
				redLine.Visible = true
			end
		else
			if redLine then
				redLine.Visible = false
			end
		end
		
		-- Visible logic for counter text (hide also if counter is 0)
		local shouldBeVisible = isHUDVisible and (goldCounter > 0)
		gold1Text.Visible = shouldBeVisible
	end

	if goldRoll1Btn then
		goldRoll1Btn.Visible = isHUDVisible
	end

	-- Update rollBtn image based on goldCounter
	if rollBtn and rollBtn:IsA("ImageButton") then
		if defaultRollButtonImage == nil then
			defaultRollButtonImage = rollBtn.Image
		end
		if goldCounter <= 0 then
			rollBtn.Image = goldRollButtonImage
		else
			rollBtn.Image = defaultRollButtonImage
		end
	end
end

local function setupGoldRollConnections(mainUI)
	currentMainUI = mainUI
	rollBtn = mainUI:WaitForChild("RollButton", 15)
	gold1Text = mainUI:WaitForChild("GOLD1", 15)
	goldRoll1Btn = mainUI:WaitForChild("GOLDROLL1", 15)
	
	if rollBtn and rollBtn:IsA("ImageButton") then
		defaultRollButtonImage = rollBtn.Image
		
		-- Listen to RollButton visibility to hide/show GOLD1 in sync with cinematic/lobby transition
		rollBtn:GetPropertyChangedSignal("Visible"):Connect(updateGoldRollUI)
	end
	
	if goldRoll1Btn then
		if goldRoll1Btn:IsA("GuiButton") then
			goldRoll1Btn.MouseButton1Click:Connect(function()
				if togglePauseEvent then
					local currentPaused = player:GetAttribute("GoldRollPaused") == true
					togglePauseEvent:FireServer(not currentPaused)
				end
			end)
		else
			goldRoll1Btn.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if togglePauseEvent then
						local currentPaused = player:GetAttribute("GoldRollPaused") == true
						togglePauseEvent:FireServer(not currentPaused)
					end
				end
			end)
		end
	end
	
	updateGoldRollUI()
end

-- Create the golden vignette edge effect on the cinematic background
local function createGoldVignette(cinematicBg)
	local vignette = Instance.new("ImageLabel")
	vignette.Name = "GoldVignette"
	vignette.Size = UDim2.fromScale(1.15, 1.15) -- Cover screen edges fully
	vignette.AnchorPoint = Vector2.new(0.5, 0.5)
	vignette.Position = UDim2.fromScale(0.5, 0.5)
	vignette.BackgroundTransparency = 1
	vignette.Image = "rbxassetid://4576475446"
	vignette.ImageColor3 = Color3.fromRGB(255, 195, 0) -- Rich gold color
	vignette.ImageTransparency = 1
	vignette.ZIndex = 10 -- Above background but below item content
	vignette.Parent = cinematicBg

	-- Fade in vignette
	TS:Create(vignette, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {ImageTransparency = 0.3}):Play()

	-- Subtle premium pulse effect
	local pulseTween = TS:Create(vignette, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		ImageTransparency = 0.45
	})
	pulseTween:Play()
end

player:GetAttributeChangedSignal("GoldCounter"):Connect(updateGoldRollUI)
player:GetAttributeChangedSignal("GoldRollPaused"):Connect(updateGoldRollUI)

playerGui.ChildAdded:Connect(function(child)
	if child.Name == "MainUI" then
		setupGoldRollConnections(child)
	end
end)

local startMainUI = playerGui:FindFirstChild("MainUI")
if startMainUI then
	setupGoldRollConnections(startMainUI)
end

-- Cinematic GUI listeners to sync visibility during rolling
local function setupCinematicListeners(gui)
	testRNG_GUI = gui
	gui.ChildAdded:Connect(function(child)
		if child.Name == "RollCinematicV2" then
			if wasGoldRollActive then
				wasGoldRollActive = false
				createGoldVignette(child)
			end
			updateGoldRollUI()
			child:GetPropertyChangedSignal("GroupTransparency"):Connect(updateGoldRollUI)
			child:GetPropertyChangedSignal("BackgroundTransparency"):Connect(updateGoldRollUI)
		end
	end)
	gui.ChildRemoved:Connect(function(child)
		if child.Name == "RollCinematicV2" then
			updateGoldRollUI()
		end
	end)
	
	local existingCinematic = gui:FindFirstChild("RollCinematicV2")
	if existingCinematic then
		if wasGoldRollActive then
			wasGoldRollActive = false
			createGoldVignette(existingCinematic)
		end
		updateGoldRollUI()
		existingCinematic:GetPropertyChangedSignal("GroupTransparency"):Connect(updateGoldRollUI)
		existingCinematic:GetPropertyChangedSignal("BackgroundTransparency"):Connect(updateGoldRollUI)
	end
end

local existingGUI = playerGui:FindFirstChild("TestRNG_GUI")
if existingGUI then
	setupCinematicListeners(existingGUI)
else
	playerGui.ChildAdded:Connect(function(child)
		if child.Name == "TestRNG_GUI" then
			setupCinematicListeners(child)
		end
	end)
end

-- Connect listeners to menu frames to update Gold Roll UI visibility when menus open or close
local function connectMenuListeners()
	local function connectToUI(guiName, childName)
		local function onChildSetup(child)
			child:GetPropertyChangedSignal("Visible"):Connect(updateGoldRollUI)
			updateGoldRollUI()
		end

		local gui = playerGui:FindFirstChild(guiName)
		if gui then
			local child = gui:FindFirstChild(childName)
			if child then
				onChildSetup(child)
			else
				gui.ChildAdded:Connect(function(c)
					if c.Name == childName then
						onChildSetup(c)
					end
				end)
			end
		else
			playerGui.ChildAdded:Connect(function(g)
				if g.Name == guiName then
					local child = g:FindFirstChild(childName)
					if child then
						onChildSetup(child)
					else
						g.ChildAdded:Connect(function(c)
							if c.Name == childName then
								onChildSetup(c)
							end
						end)
					end
				end
			end)
		end
	end

	connectToUI("Backpack", "BackpackUI")
	connectToUI("Items", "ItemsUI")
	connectToUI("MainBackpack", "MainBackpackBG")
	connectToUI("REBIRTUI", "REBIRTBG")
end

connectMenuListeners()
