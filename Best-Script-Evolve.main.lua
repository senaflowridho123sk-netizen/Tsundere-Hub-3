local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local NetworkEvents = ReplicatedStorage:WaitForChild("NetworkEvents")
local MainRemote = NetworkEvents:WaitForChild("RemoteEvent")
local RarityGradientsFolder = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("RarityGradients")

local SAFE_CF = CFrame.new(66, 36839, 12)
local DEFAULT_TWEEN_SPEED = 140

local RerollState = {
	AutoReroll = false,
	AutoBuy = false,
	RerollDelay = 0.25,
	BuyDelay = 0.25,
}

local FoodState = {
	AutoSteal = false,
	SelectedRarity = "ALL",
	SelectedZone = "Best Zones",
	StealMethod = "Tween Pelan",
	StealDelay = 0.35,
}

local BackgroundDecalId = "rbxassetid://97868742631154"
local CustomIconAssetId = "rbxassetid://135856677243320"
local SettingsIconAssetId = "rbxassetid://7059346373"

local LoaderConfig = {
	BrandTitle = "Tsundere Hub",
	DurationSeconds = 3.4,
	BackdropColor = Color3.fromRGB(0, 0, 0),
	BackdropTransparency = 0.45,
}

local KeyConfig = {
	HeaderBadge = "KEY SYSTEM",
	HeaderIconId = CustomIconAssetId,
	WelcomeTop = "Welcome to The,",
	WelcomeHighlight = "Tsundere Hub",
	RequiredKey = "AlyaHub",
	GetKeyUrl = "https://link-center.net/10819646/HRSndNIHvdj6",
	FooterNote = "Keyless will be enabled every weekend.",
}

local WindowConfig = {
	GuiName = "TsundereMainWindow",
	HubTitle = "Tsundere Hub",
	CreatorTagText = "Made By On tiktok @RyyJlawlliet",
	ConfigSaveFile = "TsundereHub_EvolvePet_Config.json",
	WindowSize = UDim2.new(0.68, 0, 0.72, 0),
	WindowPosition = UDim2.new(0.16, 0, 0.14, 0),
	SidebarWidth = 166,
	HeaderHeight = 40,
	CornerRadius = 12,
	BackgroundImageId = BackgroundDecalId,
	BackgroundDarkness = 0.35,
	IconAssetId = CustomIconAssetId,
	SettingsAssetId = SettingsIconAssetId,
}

local AnimeBackgroundOptions = {
	{ Name = "Anime Decal #1", AssetId = "rbxassetid://97868742631154" },
	{ Name = "Anime Wall #2", AssetId = "rbxassetid://73261225648126" },
}

local ClassicBackgroundOptions = {
	{ Name = "Black", Color = Color3.fromRGB(10, 10, 12) },
	{ Name = "Blue velvet", Color = Color3.fromRGB(18, 28, 68) },
}

local StealMethodOptions = {
	{ Name = "MoveTo" },
	{ Name = "Tween Pelan" },
	{ Name = "Tween Fast (Anti-Cheat)" },
}

local SpeedPalette = {
	PanelBg = Color3.fromRGB(16, 13, 13),
	PanelBorder = Color3.fromRGB(68, 22, 22),
	MaroonFill = Color3.fromRGB(48, 16, 16),
	MaroonBorder = Color3.fromRGB(110, 30, 30),
	BrightRed = Color3.fromRGB(224, 58, 46),
	CloseBg = Color3.fromRGB(65, 18, 18),
	TextWhite = Color3.fromRGB(245, 245, 245),
	TextMuted = Color3.fromRGB(165, 155, 155),
	SuccessGreen = Color3.fromRGB(72, 198, 118),
}

local ThemeColors = {
	WhiteText = Color3.fromRGB(255, 255, 255),
	SubText = Color3.fromRGB(190, 190, 200),
	StrokeWhite = Color3.fromRGB(255, 255, 255),
	ShadowBlack = Color3.fromRGB(0, 0, 0),
	SidebarBlack = Color3.fromRGB(10, 10, 12),
	TabActiveBg = Color3.fromRGB(24, 24, 30),
	CardBlack = Color3.fromRGB(10, 10, 14),
	DividerDark = Color3.fromRGB(42, 42, 50),
	DropdownBg = Color3.fromRGB(18, 18, 22),
	RowBg = Color3.fromRGB(28, 28, 34),
	ToggleOffBg = Color3.fromRGB(58, 58, 68),
	ToggleOnBg = Color3.fromRGB(72, 198, 118),
}

local CleanupRegistry = {}
local ScriptDestroyed = false

local function registerCleanup(fn)
	table.insert(CleanupRegistry, fn)
end

local function flushCleanups()
	ScriptDestroyed = true
	for i = #CleanupRegistry, 1, -1 do
		local ok, err = pcall(CleanupRegistry[i])
		if not ok then
			warn("[TsundereHub Cleanup]:", err)
		end
		CleanupRegistry[i] = nil
	end
end

local function getHumanoid()
	local char = LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChildOfClass("Humanoid")
end

local function getRootPart()
	local char = LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChildWhichIsA("BasePart")
end

local function getCharacterCurrentSpeed()
	local char = LocalPlayer.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local walkSpeed = humanoid and humanoid.WalkSpeed or 16
	if walkSpeed <= 0 then
		walkSpeed = 16
	end

	local root = getRootPart()
	local velSpeed = root and root.AssemblyLinearVelocity.Magnitude or 0

	if walkSpeed > 16 then
		return walkSpeed
	elseif velSpeed > 18 then
		return velSpeed
	end

	return walkSpeed
end

local function getTreadmillBoostSpeed()
	local char = LocalPlayer.Character
	local humanoid = char and char:FindFirstChildOfClass("Humanoid")
	local baseSpeed = (humanoid and humanoid.WalkSpeed and humanoid.WalkSpeed > 0) and humanoid.WalkSpeed or DEFAULT_TWEEN_SPEED

	local multiplier = 1
	local sources = { LocalPlayer, char }
	for _, container in ipairs(sources) do
		if container then
			for attrName, attrVal in pairs(container:GetAttributes()) do
				if type(attrVal) == "number" and attrVal > 0 then
					local lower = string.lower(tostring(attrName))
					if string.find(lower, "speed", 1, true) or string.find(lower, "treadmill", 1, true) or string.find(lower, "boost", 1, true) then
						multiplier = math.max(multiplier, attrVal)
					end
				end
			end

			for _, desc in ipairs(container:GetDescendants()) do
				if desc:IsA("NumberValue") or desc:IsA("IntValue") then
					if desc.Value > 0 then
						local lower = string.lower(desc.Name)
						if string.find(lower, "speed", 1, true) or string.find(lower, "treadmill", 1, true) or string.find(lower, "boost", 1, true) then
							multiplier = math.max(multiplier, desc.Value)
						end
					end
				end
			end
		end
	end

	local effectiveSpeed = baseSpeed * multiplier
	if effectiveSpeed < 16 then
		effectiveSpeed = DEFAULT_TWEEN_SPEED
	end

	return math.clamp(effectiveSpeed, 24, 1500)
end

local function tweenRootTo(targetCFrame, speed, maxDuration)
	local root = getRootPart()
	if not root or not targetCFrame then return false end

	local activeSpeed = speed or getTreadmillBoostSpeed()
	local dist = (root.Position - targetCFrame.Position).Magnitude
	if dist < 2 then
		root.CFrame = targetCFrame
		return true
	end

	local duration = math.clamp(dist / math.max(activeSpeed, 20), 0.04, maxDuration or 5)
	local tween = TweenService:Create(
		root,
		TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ CFrame = targetCFrame }
	)

	local done = false
	tween.Completed:Connect(function()
		done = true
	end)

	tween:Play()
	local deadline = os.clock() + duration + 0.5
	while not done and not ScriptDestroyed and os.clock() < deadline do
		task.wait(0.03)
	end

	if not done then
		pcall(function()
			tween:Cancel()
		end)
		root.CFrame = targetCFrame
	end

	return true
end

local function moveToTargetCFrame(targetCFrame, speed)
	local root = getRootPart()
	local humanoid = getHumanoid()
	if not root or not targetCFrame then return false end

	local dist = (root.Position - targetCFrame.Position).Magnitude
	if dist < 3 then
		root.CFrame = targetCFrame
		return true
	end

	if humanoid and humanoid.Health > 0 then
		local moveSpeed = math.max(humanoid.WalkSpeed, speed or 24, 24)
		local deadline = os.clock() + math.clamp((dist / moveSpeed) + 1.2, 0.4, 5.5)

		while not ScriptDestroyed and os.clock() < deadline do
			root = getRootPart()
			humanoid = getHumanoid()
			if not root or not humanoid or humanoid.Health <= 0 then
				break
			end

			local currentDist = (root.Position - targetCFrame.Position).Magnitude
			if currentDist <= 4.5 then
				return true
			end

			pcall(function()
				humanoid:MoveTo(targetCFrame.Position)
			end)
			task.wait(0.08)
		end
	end

	root = getRootPart()
	if root and (root.Position - targetCFrame.Position).Magnitude > 6 then
		root.CFrame = targetCFrame
	end

	return true
end

local function navigateToCFrame(targetCFrame, baseSpeed)
	local method = FoodState.StealMethod

	if method == "MoveTo" then
		return moveToTargetCFrame(targetCFrame, baseSpeed)
	elseif method == "Tween Fast (Anti-Cheat)" then
		local fastSpeed = math.clamp(baseSpeed * 1.45, 95, 650)
		local ok = tweenRootTo(targetCFrame, fastSpeed, 2.5)
		task.wait(0.03)
		return ok
	else
		-- Default: Tween Pelan
		local slowSpeed = math.clamp(baseSpeed * 0.55, 24, 140)
		return tweenRootTo(targetCFrame, slowSpeed, 5.5)
	end
end

local function getRarityOptions()
	local list = { { Name = "ALL" } }
	local seen = { ALL = true }
	for _, item in ipairs(RarityGradientsFolder:GetChildren()) do
		if not seen[item.Name] then
			seen[item.Name] = true
			table.insert(list, { Name = item.Name })
		end
	end
	return list
end

local function getZonePivotCFrame(zoneObj)
	if not zoneObj then return nil end
	if zoneObj:IsA("BasePart") then
		return zoneObj.CFrame
	elseif zoneObj:IsA("Model") then
		if zoneObj.PrimaryPart then
			return zoneObj.PrimaryPart.CFrame
		end
		local ok, cf = pcall(function()
			return zoneObj:GetPivot()
		end)
		if ok then return cf end
		local part = zoneObj:FindFirstChildWhichIsA("BasePart", true)
		if part then return part.CFrame end
	elseif zoneObj:IsA("Folder") then
		local part = zoneObj:FindFirstChildWhichIsA("BasePart", true)
		if part then return part.CFrame end
	end
	return nil
end

local function extractZoneReqSpeed(zoneObj)
	local attrs = zoneObj:GetAttributes()
	for k, v in pairs(attrs) do
		if type(v) == "number" and v > 0 then
			local kl = string.lower(tostring(k))
			if string.find(kl, "speed", 1, true) or string.find(kl, "req", 1, true) or string.find(kl, "min", 1, true) or string.find(kl, "zone", 1, true) then
				return v
			end
		end
	end

	for _, desc in ipairs(zoneObj:GetDescendants()) do
		if desc:IsA("NumberValue") or desc:IsA("IntValue") then
			if desc.Value > 0 then
				local dl = string.lower(desc.Name)
				if string.find(dl, "speed", 1, true) or string.find(dl, "req", 1, true) or string.find(dl, "min", 1, true) then
					return desc.Value
				end
			end
		end
	end

	local numMatch = string.match(zoneObj.Name, "%d+")
	if numMatch then
		return tonumber(numMatch)
	end

	return nil
end

local function getSortedMapZones()
	local mapFolder = workspace:FindFirstChild("Map")
	local zones = {}
	if not mapFolder then return zones end

	for idx, child in ipairs(mapFolder:GetChildren()) do
		local cf = getZonePivotCFrame(child)
		local reqSpeed = extractZoneReqSpeed(child)
		table.insert(zones, {
			Instance = child,
			Name = child.Name,
			Index = idx,
			CFrame = cf,
			ReqSpeed = reqSpeed,
		})
	end

	table.sort(zones, function(a, b)
		if a.ReqSpeed and b.ReqSpeed and a.ReqSpeed ~= b.ReqSpeed then
			return a.ReqSpeed < b.ReqSpeed
		end
		if a.CFrame and b.CFrame and math.abs(a.CFrame.Position.Magnitude - b.CFrame.Position.Magnitude) > 4 then
			return a.CFrame.Position.Magnitude < b.CFrame.Position.Magnitude
		end
		return a.Index < b.Index
	end)

	return zones
end

local function getZoneOptions()
	local list = { { Name = "Best Zones" } }
	local seen = { ["Best Zones"] = true }
	local zones = getSortedMapZones()
	for _, z in ipairs(zones) do
		if not seen[z.Name] then
			seen[z.Name] = true
			table.insert(list, { Name = z.Name })
		end
	end
	return list
end

local function resolveBestZoneByCharSpeed(zones)
	if #zones == 0 then return nil end

	local charSpeed = getCharacterCurrentSpeed()
	local hasExplicitSpeed = false
	for _, z in ipairs(zones) do
		if z.ReqSpeed then
			hasExplicitSpeed = true
			break
		end
	end

	if hasExplicitSpeed then
		local best = zones[1]
		for _, z in ipairs(zones) do
			if z.ReqSpeed and z.ReqSpeed <= charSpeed then
				best = z
			end
		end
		return best
	end

	local scaled = math.clamp((charSpeed - 16) / 14, 0, 1)
	local targetIdx = math.clamp(math.floor(scaled * (#zones - 1) + 0.5) + 1, 1, #zones)
	return zones[targetIdx]
end

local function resolveSelectedZoneTarget()
	local zones = getSortedMapZones()
	if #zones == 0 then return nil end

	if FoodState.SelectedZone == "Best Zones" then
		return resolveBestZoneByCharSpeed(zones)
	end

	for _, z in ipairs(zones) do
		if z.Name == FoodState.SelectedZone then
			return z
		end
	end

	return resolveBestZoneByCharSpeed(zones)
end

local function getFruitPivotCFrame(fruit)
	if not fruit then return nil end
	if fruit:IsA("BasePart") then
		return fruit.CFrame
	elseif fruit:IsA("Model") then
		if fruit.PrimaryPart then
			return fruit.PrimaryPart.CFrame
		end
		local ok, cf = pcall(function()
			return fruit:GetPivot()
		end)
		if ok then return cf end
		local part = fruit:FindFirstChildWhichIsA("BasePart", true)
		if part then return part.CFrame end
	elseif fruit:IsA("Folder") then
		local part = fruit:FindFirstChildWhichIsA("BasePart", true)
		if part then return part.CFrame end
	end
	return nil
end

local function extractFruitRarity(fruit)
	local attrs = fruit:GetAttributes()
	for k, v in pairs(attrs) do
		local kl = string.lower(tostring(k))
		if string.find(kl, "rarity", 1, true) or string.find(kl, "tier", 1, true) or string.find(kl, "grade", 1, true) then
			return tostring(v)
		end
	end

	for _, desc in ipairs(fruit:GetDescendants()) do
		if desc:IsA("StringValue") then
			local nl = string.lower(desc.Name)
			if string.find(nl, "rarity", 1, true) or string.find(nl, "tier", 1, true) then
				return tostring(desc.Value)
			end
		elseif desc:IsA("UIGradient") then
			for _, rarityObj in ipairs(RarityGradientsFolder:GetChildren()) do
				if rarityObj:IsA("UIGradient") and rarityObj.Color == desc.Color then
					return rarityObj.Name
				end
			end
		end
	end

	return nil
end

local function matchesSelectedRarity(fruit)
	if FoodState.SelectedRarity == "ALL" then
		return true
	end

	local target = string.lower(FoodState.SelectedRarity)
	local detected = extractFruitRarity(fruit)
	if detected and string.lower(detected) == target then
		return true
	end

	if string.find(string.lower(fruit.Name), target, 1, true) then
		return true
	end

	for _, desc in ipairs(fruit:GetDescendants()) do
		if desc:IsA("TextLabel") or desc:IsA("TextButton") then
			if string.find(string.lower(desc.Text), target, 1, true) then
				return true
			end
		end
	end

	return false
end

local function findTargetFruit(zoneTarget)
	local fruitsFolder = workspace:FindFirstChild("Fruits")
	if not fruitsFolder then return nil end

	local bestFruit, bestCf, bestScore = nil, nil, math.huge
	local zonePos = zoneTarget and zoneTarget.CFrame and zoneTarget.CFrame.Position or nil

	for _, fruit in ipairs(fruitsFolder:GetChildren()) do
		local cf = getFruitPivotCFrame(fruit)
		if cf and matchesSelectedRarity(fruit) then
			if zonePos then
				local dist = (cf.Position - zonePos).Magnitude
				if dist < bestScore then
					bestScore = dist
					bestFruit = fruit
					bestCf = cf
				end
			else
				return fruit, cf
			end
		end
	end

	return bestFruit, bestCf
end

local function triggerFruitInteraction(fruit, root)
	if not fruit or not root then return end

	for _, desc in ipairs(fruit:GetDescendants()) do
		if desc:IsA("ProximityPrompt") then
			pcall(function()
				fireproximityprompt(desc)
			end)
		elseif desc:IsA("ClickDetector") then
			pcall(function()
				fireclickdetector(desc)
			end)
		elseif desc:IsA("BasePart") and firetouchinterest then
			pcall(firetouchinterest, root, desc, 0)
			task.wait(0.03)
			pcall(firetouchinterest, root, desc, 1)
		end
	end

	pcall(function()
		MainRemote:FireServer("StealFruit", fruit)
	end)
	pcall(function()
		MainRemote:FireServer("PickUp", fruit)
	end)
end

local function executeAutoStealCycle()
	local zoneTarget = resolveSelectedZoneTarget()
	local fruit, fruitCf = findTargetFruit(zoneTarget)
	if not fruit or not fruitCf then
		return
	end

	local speed = getTreadmillBoostSpeed()

	navigateToCFrame(SAFE_CF, speed)
	task.wait(0.05)

	if zoneTarget and zoneTarget.CFrame then
		navigateToCFrame(zoneTarget.CFrame + Vector3.new(0, 2, 0), speed)
		task.wait(0.04)
	end

	navigateToCFrame(fruitCf + Vector3.new(0, 2, 0), speed)
	task.wait(0.06)

	local root = getRootPart()
	triggerFruitInteraction(fruit, root)
	task.wait(0.1)

	navigateToCFrame(SAFE_CF, speed)
end

task.spawn(function()
	while not ScriptDestroyed do
		if RerollState.AutoReroll then
			pcall(function()
				MainRemote:FireServer("BabyButtonPress")
			end)
			task.wait(RerollState.RerollDelay)
		else
			task.wait(0.2)
		end
	end
end)

task.spawn(function()
	while not ScriptDestroyed do
		if RerollState.AutoBuy then
			pcall(function()
				MainRemote:FireServer("BuyBaby")
			end)
			task.wait(RerollState.BuyDelay)
		else
			task.wait(0.2)
		end
	end
end)

task.spawn(function()
	while not ScriptDestroyed do
		if FoodState.AutoSteal then
			pcall(executeAutoStealCycle)
			task.wait(FoodState.StealDelay)
		else
			task.wait(0.2)
		end
	end
end)

local function getCurrentMapName()
	local mapName = "Evolve A Pet"
	task.spawn(function()
		pcall(function()
			local info = MarketplaceService:GetProductInfoAsync(game.PlaceId)
			if info and type(info.Name) == "string" and info.Name ~= "" then
				mapName = info.Name
			end
		end)
	end)
	return mapName
end

local function applyBackgroundDecal(imageLabel, assetOrDecalId)
	if not imageLabel then
		return
	end
	local raw = tostring(assetOrDecalId or "")
	if raw ~= "" then
		imageLabel.Image = raw
	end
end

local function writeConfigFile(fileName, payloadTable)
	if type(writefile) ~= "function" then
		return false
	end
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode(payloadTable)
	end)
	if not ok or not encoded then
		return false
	end
	return pcall(writefile, fileName, encoded)
end

local function readConfigFile(fileName)
	if type(isfile) == "function" then
		local okExists, exists = pcall(isfile, fileName)
		if not okExists or not exists then
			return nil
		end
	end
	if type(readfile) ~= "function" then
		return nil
	end
	local okRead, raw = pcall(readfile, fileName)
	if not okRead or type(raw) ~= "string" or raw == "" then
		return nil
	end
	local okDecode, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if okDecode and type(decoded) == "table" then
		return decoded
	end
	return nil
end

local function deleteConfigFile(fileName)
	if type(delfile) ~= "function" then
		return false
	end
	if type(isfile) == "function" then
		local okExists, exists = pcall(isfile, fileName)
		if not okExists or not exists then
			return true
		end
	end
	return pcall(delfile, fileName)
end

local UiHelpers = {}

function UiHelpers.Corner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = parent
	return corner
end

function UiHelpers.Stroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or ThemeColors.StrokeWhite
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.55
	stroke.Parent = parent
	return stroke
end

function UiHelpers.TextShadow(label, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = ThemeColors.ShadowBlack
	stroke.Thickness = 1.4
	stroke.Transparency = transparency or 0.15
	stroke.Parent = label
	return stroke
end

local function trimText(str)
	if type(str) ~= "string" then
		return ""
	end
	return (str:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function copyToClipboard(text)
	local candidates = {
		setclipboard,
		toclipboard,
		set_clipboard,
		Clipboard and Clipboard.set,
	}
	for _, fn in ipairs(candidates) do
		if type(fn) == "function" then
			local ok = pcall(fn, text)
			if ok then
				return true
			end
		end
	end
	return false
end

local function readFromClipboard()
	local candidates = {
		getclipboard,
		fromclipboard,
		get_clipboard,
		Clipboard and Clipboard.get,
	}
	for _, fn in ipairs(candidates) do
		if type(fn) == "function" then
			local ok, val = pcall(fn)
			if ok and type(val) == "string" and val ~= "" then
				return val
			end
		end
	end
	return nil
end

local DragController = {}

function DragController.Attach(handle, target, onMoved)
	local dragging = false
	local activeInput = nil
	local dragStart = Vector2.zero
	local startPos = UDim2.new()
	local distanceMoved = 0

	local beganConn = handle.InputBegan:Connect(function(input)
		if dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			activeInput = input
			distanceMoved = 0
			dragStart = input.Position
			startPos = target.Position
		end
	end)

	local changedConn = UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input == activeInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			distanceMoved = delta.Magnitude
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
			if onMoved then
				onMoved()
			end
		end
	end)

	local endedConn = UserInputService.InputEnded:Connect(function(input)
		if input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging then
				dragging = false
				activeInput = nil
			end
		end
	end)

	registerCleanup(function()
		if beganConn then beganConn:Disconnect() end
		if changedConn then changedConn:Disconnect() end
		if endedConn then endedConn:Disconnect() end
	end)

	return function()
		return distanceMoved > 6
	end
end

local SettingsMenu = {}

local function createToggleRow(parent, name, labelText, order, defaultState, onToggle)
	local row = Instance.new("Frame")
	row.Name = name
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, 32)
	row.BackgroundColor3 = ThemeColors.RowBg
	row.BackgroundTransparency = 0.25
	row.BorderSizePixel = 0
	row.ZIndex = 32
	row.Parent = parent
	UiHelpers.Corner(row, 7)

	local label = Instance.new("TextLabel")
	label.Name = "OptionLabel"
	label.Size = UDim2.new(1, -56, 1, 0)
	label.Position = UDim2.fromOffset(10, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = ThemeColors.WhiteText
	label.TextSize = 11
	label.Font = Enum.Font.GothamBold
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 33
	label.Parent = row

	local pill = Instance.new("TextButton")
	pill.Name = "TogglePill"
	pill.Size = UDim2.fromOffset(36, 18)
	pill.Position = UDim2.new(1, -44, 0.5, -9)
	pill.BackgroundColor3 = defaultState and ThemeColors.ToggleOnBg or ThemeColors.ToggleOffBg
	pill.BackgroundTransparency = 0.1
	pill.BorderSizePixel = 0
	pill.Text = ""
	pill.ZIndex = 33
	pill.Parent = row
	UiHelpers.Corner(pill, 999)

	local knob = Instance.new("Frame")
	knob.Name = "ToggleKnob"
	knob.Size = UDim2.fromOffset(14, 14)
	knob.Position = defaultState and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = ThemeColors.WhiteText
	knob.BorderSizePixel = 0
	knob.ZIndex = 34
	knob.Parent = pill
	UiHelpers.Corner(knob, 999)

	local state = defaultState == true

	local function refreshVisual()
		pill.BackgroundColor3 = state and ThemeColors.ToggleOnBg or ThemeColors.ToggleOffBg
		knob.Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
	end

	pill.MouseButton1Click:Connect(function()
		state = not state
		refreshVisual()
		if onToggle then
			onToggle(state)
		end
	end)

	return {
		Row = row,
		Pill = pill,
		Knob = knob,
		GetState = function()
			return state
		end,
	}
end

local function createAboveMenuTagBanner(parentGui, mainWindow, tagText)
	local badgeHeight = 20
	local gapAboveMenu = 2

	local tagBadge = Instance.new("TextLabel")
	tagBadge.Name = "AboveMainMenuTagName"
	tagBadge.Size = UDim2.new(0, 220, 0, badgeHeight)
	tagBadge.Position = UDim2.fromOffset(10, 10)
	tagBadge.BackgroundColor3 = ThemeColors.SidebarBlack
	tagBadge.BackgroundTransparency = 0.15
	tagBadge.BorderSizePixel = 0
	tagBadge.Text = tagText or "Made By On tiktok @RyyJlawlliet"
	tagBadge.TextColor3 = ThemeColors.WhiteText
	tagBadge.TextSize = 10
	tagBadge.Font = Enum.Font.GothamBold
	tagBadge.TextXAlignment = Enum.TextXAlignment.Center
	tagBadge.TextTruncate = Enum.TextTruncate.AtEnd
	tagBadge.Visible = false
	tagBadge.ZIndex = 26
	tagBadge.Parent = parentGui
	UiHelpers.Corner(tagBadge, 6)
	UiHelpers.Stroke(tagBadge, ThemeColors.DividerDark, 1, 0.35)
	UiHelpers.TextShadow(tagBadge)

	local function syncTagPosition()
		if not tagBadge.Visible or not mainWindow.Parent then
			return
		end
		local winPos = mainWindow.AbsolutePosition
		local winSize = mainWindow.AbsoluteSize
		local badgeWidth = math.clamp(winSize.X * 0.42, 185, 290)
		tagBadge.Size = UDim2.fromOffset(badgeWidth, badgeHeight)
		tagBadge.Position = UDim2.fromOffset(
			winPos.X + (winSize.X - badgeWidth) * 0.5,
			math.max(2, winPos.Y - badgeHeight - gapAboveMenu)
		)
	end

	return tagBadge, syncTagPosition
end

function SettingsMenu.Attach(parentGui, mainWindow, settingsButton, config)
	local transparencyOverlay = Instance.new("Frame")
	transparencyOverlay.Name = "UiTransparencyOverlay"
	transparencyOverlay.Size = UDim2.fromScale(1, 1)
	transparencyOverlay.Position = UDim2.fromScale(0, 0)
	transparencyOverlay.BackgroundColor3 = ThemeColors.ShadowBlack
	transparencyOverlay.BackgroundTransparency = 1
	transparencyOverlay.BorderSizePixel = 0
	transparencyOverlay.ZIndex = 1
	transparencyOverlay.Parent = mainWindow

	local dropdown = Instance.new("Frame")
	dropdown.Name = "SettingsDropdownMenu"
	dropdown.Size = UDim2.fromOffset(196, 86)
	dropdown.Position = UDim2.fromOffset(10, 10)
	dropdown.BackgroundColor3 = ThemeColors.DropdownBg
	dropdown.BackgroundTransparency = 0.14
	dropdown.BorderSizePixel = 0
	dropdown.Visible = false
	dropdown.ZIndex = 31
	dropdown.Parent = parentGui
	UiHelpers.Corner(dropdown, 10)

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 6)
	listLayout.Parent = dropdown

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = dropdown

	local tagNameBanner, syncTagPosition = createAboveMenuTagBanner(parentGui, mainWindow, config and config.CreatorTagText)

	local function syncDropdownPosition()
		if not dropdown.Visible then
			return
		end
		local btnPos = settingsButton.AbsolutePosition
		local btnSize = settingsButton.AbsoluteSize
		dropdown.Position = UDim2.fromOffset(
			btnPos.X + btnSize.X - dropdown.AbsoluteSize.X,
			btnPos.Y + btnSize.Y + 6
		)
	end

	local function syncPositions()
		syncDropdownPosition()
		syncTagPosition()
	end

	createToggleRow(dropdown, "UiTransparencyOption", "UI Transparency", 1, false, function(enabled)
		transparencyOverlay.BackgroundTransparency = enabled and 0.55 or 1
	end)

	local showTagNameRow = createToggleRow(dropdown, "ShowTagNameOption", "Show Tag Name", 2, false, function(enabled)
		tagNameBanner.Visible = enabled and mainWindow.Visible
		if tagNameBanner.Visible then
			syncTagPosition()
		end
	end)

	settingsButton.MouseButton1Click:Connect(function()
		dropdown.Visible = not dropdown.Visible
		if dropdown.Visible then
			syncDropdownPosition()
		end
	end)

	local visConn = mainWindow:GetPropertyChangedSignal("Visible"):Connect(function()
		if not mainWindow.Visible then
			dropdown.Visible = false
			tagNameBanner.Visible = false
		elseif showTagNameRow.GetState() then
			tagNameBanner.Visible = true
			syncTagPosition()
		end
	end)

	local posConn = mainWindow:GetPropertyChangedSignal("Position"):Connect(function()
		syncPositions()
	end)

	local sizeConn = mainWindow:GetPropertyChangedSignal("Size"):Connect(function()
		syncPositions()
	end)

	registerCleanup(function()
		if visConn then visConn:Disconnect() end
		if posConn then posConn:Disconnect() end
		if sizeConn then sizeConn:Disconnect() end
		if tagNameBanner and tagNameBanner.Parent then
			tagNameBanner:Destroy()
		end
	end)

	return {
		Dropdown = dropdown,
		TagNameBanner = tagNameBanner,
		SyncPosition = syncPositions,
	}
end

local BlackLoadingScreen = {}

local function createLoadingOverlay(parentGui, config)
	local overlay = Instance.new("Frame")
	overlay.Name = "BlackLoadingOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.Position = UDim2.fromScale(0, 0)
	overlay.BackgroundColor3 = config.BackdropColor or Color3.fromRGB(0, 0, 0)
	overlay.BackgroundTransparency = config.BackdropTransparency or 0.45
	overlay.BorderSizePixel = 0
	overlay.Active = true
	overlay.ZIndex = 100
	overlay.Parent = parentGui

	return overlay
end

local function createLoadingCenterBox(parentOverlay, brandTitle)
	local centerBox = Instance.new("Frame")
	centerBox.Name = "LoadingCenterBox"
	centerBox.Size = UDim2.new(0, 280, 0, 102)
	centerBox.Position = UDim2.new(0.5, -140, 0.5, -51)
	centerBox.BackgroundTransparency = 1
	centerBox.BorderSizePixel = 0
	centerBox.ZIndex = 101
	centerBox.Parent = parentOverlay

	local brandLabel = Instance.new("TextLabel")
	brandLabel.Name = "LoadingBrandTitle"
	brandLabel.Size = UDim2.new(1, 0, 0, 30)
	brandLabel.Position = UDim2.fromOffset(0, 0)
	brandLabel.BackgroundTransparency = 1
	brandLabel.Text = brandTitle or "Tsundere Hub"
	brandLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	brandLabel.TextSize = 21
	brandLabel.Font = Enum.Font.GothamBold
	brandLabel.ZIndex = 102
	brandLabel.Parent = centerBox
	UiHelpers.TextShadow(brandLabel, 0.2)

	local percentLabel = Instance.new("TextLabel")
	percentLabel.Name = "LoadingPercentLabel"
	percentLabel.Size = UDim2.new(1, 0, 0, 36)
	percentLabel.Position = UDim2.fromOffset(0, 32)
	percentLabel.BackgroundTransparency = 1
	percentLabel.Text = "0%"
	percentLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
	percentLabel.TextSize = 28
	percentLabel.Font = Enum.Font.GothamBold
	percentLabel.ZIndex = 102
	percentLabel.Parent = centerBox
	UiHelpers.TextShadow(percentLabel, 0.2)

	local barTrack = Instance.new("Frame")
	barTrack.Name = "LoadingBarTrack"
	barTrack.Size = UDim2.new(0.84, 0, 0, 4)
	barTrack.Position = UDim2.new(0.08, 0, 0, 78)
	barTrack.BackgroundColor3 = Color3.fromRGB(25, 25, 28)
	barTrack.BackgroundTransparency = 0.25
	barTrack.BorderSizePixel = 0
	barTrack.ZIndex = 102
	barTrack.Parent = centerBox
	UiHelpers.Corner(barTrack, 999)

	local barFill = Instance.new("Frame")
	barFill.Name = "LoadingBarFill"
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.Position = UDim2.fromScale(0, 0)
	barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 103
	barFill.Parent = barTrack
	UiHelpers.Corner(barFill, 999)

	return {
		BrandLabel = brandLabel,
		PercentLabel = percentLabel,
		BarTrack = barTrack,
		BarFill = barFill,
	}
end

local function animateLoadingProgress(overlay, uiRefs, duration, isCancelled, onComplete)
	local totalTime = math.max(duration or 3.4, 0.2)
	local elapsed = 0
	local stepConn

	stepConn = RunService.RenderStepped:Connect(function(dt)
		if isCancelled() or not overlay.Parent then
			if stepConn then
				stepConn:Disconnect()
			end
			return
		end

		elapsed += dt
		local progress = math.clamp(elapsed / totalTime, 0, 1)
		local percent = math.floor(progress * 100 + 0.5)

		uiRefs.PercentLabel.Text = tostring(percent) .. "%"
		uiRefs.BarFill.Size = UDim2.new(progress, 0, 1, 0)

		if progress >= 1 then
			if stepConn then
				stepConn:Disconnect()
			end
			uiRefs.PercentLabel.Text = "100%"
			uiRefs.BarFill.Size = UDim2.fromScale(1, 1)

			local fadeOut = TweenService:Create(
				overlay,
				TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundTransparency = 1 }
			)
			uiRefs.BrandLabel.TextTransparency = 1
			uiRefs.PercentLabel.TextTransparency = 1
			uiRefs.BarTrack.BackgroundTransparency = 1
			uiRefs.BarFill.BackgroundTransparency = 1

			fadeOut:Play()
			fadeOut.Completed:Once(function()
				if overlay and overlay.Parent then
					overlay:Destroy()
				end
				if not isCancelled() and onComplete then
					onComplete()
				end
			end)
		end
	end)

	registerCleanup(function()
		if stepConn then
			stepConn:Disconnect()
		end
		if overlay and overlay.Parent then
			overlay:Destroy()
		end
	end)
end

function BlackLoadingScreen.Play(parentGui, config, onComplete)
	local cancelled = false
	registerCleanup(function()
		cancelled = true
	end)

	local overlay = createLoadingOverlay(parentGui, config)
	local uiRefs = createLoadingCenterBox(overlay, config.BrandTitle)

	animateLoadingProgress(overlay, uiRefs, config.DurationSeconds, function()
		return cancelled or not parentGui.Parent
	end, onComplete)

	return overlay
end

local KeySystem = {}

function KeySystem.Mount(parentGui, config, onSuccess)
	local container = Instance.new("Frame")
	container.Name = "KeySystemFrame"
	container.Size = UDim2.new(0, 368, 0, 276)
	container.Position = UDim2.new(0.5, -184, 0.5, -138)
	container.BackgroundColor3 = SpeedPalette.PanelBg
	container.BackgroundTransparency = 0.08
	container.BorderSizePixel = 0
	container.ClipsDescendants = true
	container.Active = true
	container.ZIndex = 40
	container.Parent = parentGui
	UiHelpers.Corner(container, 12)
	UiHelpers.Stroke(container, SpeedPalette.PanelBorder, 1.2, 0.15)

	local header = Instance.new("Frame")
	header.Name = "KeyHeader"
	header.Size = UDim2.new(1, 0, 0, 34)
	header.BackgroundTransparency = 1
	header.Active = true
	header.ZIndex = 43
	header.Parent = container

	local iconImg = Instance.new("ImageLabel")
	iconImg.Name = "HeaderBadgeIcon"
	iconImg.Size = UDim2.fromOffset(20, 20)
	iconImg.Position = UDim2.fromOffset(14, 8)
	iconImg.BackgroundColor3 = SpeedPalette.MaroonFill
	iconImg.BackgroundTransparency = 0.25
	iconImg.BorderSizePixel = 0
	iconImg.Image = config.HeaderIconId or CustomIconAssetId
	iconImg.ScaleType = Enum.ScaleType.Crop
	iconImg.ZIndex = 44
	iconImg.Parent = header
	UiHelpers.Corner(iconImg, 5)
	UiHelpers.Stroke(iconImg, SpeedPalette.BrightRed, 1, 0.25)

	local title = Instance.new("TextLabel")
	title.Name = "HeaderTitle"
	title.Size = UDim2.new(1, -82, 1, 0)
	title.Position = UDim2.fromOffset(40, 2)
	title.BackgroundTransparency = 1
	title.Text = config.HeaderBadge or "KEY SYSTEM"
	title.TextColor3 = SpeedPalette.BrightRed
	title.TextSize = 11
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 44
	title.Parent = header

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "KeyCloseButton"
	closeBtn.Size = UDim2.fromOffset(24, 24)
	closeBtn.Position = UDim2.new(1, -36, 0, 6)
	closeBtn.BackgroundColor3 = SpeedPalette.CloseBg
	closeBtn.BackgroundTransparency = 0.25
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = "X"
	closeBtn.TextColor3 = SpeedPalette.TextMuted
	closeBtn.TextSize = 12
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.ZIndex = 45
	closeBtn.Parent = header
	UiHelpers.Corner(closeBtn, 6)
	UiHelpers.Stroke(closeBtn, SpeedPalette.MaroonBorder, 1, 0.35)

	local welcomeBlock = Instance.new("Frame")
	welcomeBlock.Name = "WelcomeBlock"
	welcomeBlock.Size = UDim2.new(1, -28, 0, 48)
	welcomeBlock.Position = UDim2.fromOffset(14, 42)
	welcomeBlock.BackgroundTransparency = 1
	welcomeBlock.ZIndex = 44
	welcomeBlock.Parent = container

	local line1 = Instance.new("TextLabel")
	line1.Size = UDim2.new(1, 0, 0, 22)
	line1.Position = UDim2.fromOffset(0, 0)
	line1.BackgroundTransparency = 1
	line1.Text = config.WelcomeTop or "Welcome to The,"
	line1.TextColor3 = SpeedPalette.TextWhite
	line1.TextSize = 17
	line1.Font = Enum.Font.GothamBold
	line1.TextXAlignment = Enum.TextXAlignment.Left
	line1.ZIndex = 44
	line1.Parent = welcomeBlock

	local line2 = Instance.new("TextLabel")
	line2.Size = UDim2.new(1, 0, 0, 24)
	line2.Position = UDim2.fromOffset(0, 22)
	line2.BackgroundTransparency = 1
	line2.Text = config.WelcomeHighlight or "Tsundere Hub"
	line2.TextColor3 = SpeedPalette.BrightRed
	line2.TextSize = 18
	line2.Font = Enum.Font.GothamBold
	line2.TextXAlignment = Enum.TextXAlignment.Left
	line2.ZIndex = 44
	line2.Parent = welcomeBlock

	local pasteBtn = Instance.new("TextButton")
	pasteBtn.Name = "PasteKeyButton"
	pasteBtn.Size = UDim2.fromOffset(62, 34)
	pasteBtn.Position = UDim2.fromOffset(14, 98)
	pasteBtn.BackgroundColor3 = SpeedPalette.MaroonFill
	pasteBtn.BackgroundTransparency = 0.35
	pasteBtn.BorderSizePixel = 0
	pasteBtn.Text = "Paste"
	pasteBtn.TextColor3 = SpeedPalette.TextWhite
	pasteBtn.TextSize = 12
	pasteBtn.Font = Enum.Font.GothamBold
	pasteBtn.ZIndex = 44
	pasteBtn.Parent = container
	UiHelpers.Corner(pasteBtn, 7)
	UiHelpers.Stroke(pasteBtn, SpeedPalette.MaroonBorder, 1, 0.35)

	local keyInput = Instance.new("TextBox")
	keyInput.Name = "KeyInputBox"
	keyInput.Size = UDim2.new(1, -96, 0, 34)
	keyInput.Position = UDim2.fromOffset(82, 98)
	keyInput.BackgroundColor3 = SpeedPalette.MaroonFill
	keyInput.BackgroundTransparency = 0.55
	keyInput.BorderSizePixel = 0
	keyInput.Text = ""
	keyInput.PlaceholderText = "Enter your key..."
	keyInput.PlaceholderColor3 = SpeedPalette.TextMuted
	keyInput.TextColor3 = SpeedPalette.TextWhite
	keyInput.TextSize = 12
	keyInput.Font = Enum.Font.GothamMedium
	keyInput.ClearTextOnFocus = false
	keyInput.ZIndex = 44
	keyInput.Parent = container
	UiHelpers.Corner(keyInput, 7)
	UiHelpers.Stroke(keyInput, SpeedPalette.MaroonBorder, 1, 0.35)

	local submitBtn = Instance.new("TextButton")
	submitBtn.Name = "SubmitKeyButton"
	submitBtn.Size = UDim2.new(1, -28, 0, 36)
	submitBtn.Position = UDim2.fromOffset(14, 140)
	submitBtn.BackgroundColor3 = SpeedPalette.MaroonFill
	submitBtn.BackgroundTransparency = 0.25
	submitBtn.BorderSizePixel = 0
	submitBtn.Text = "Submit Key  >"
	submitBtn.TextColor3 = SpeedPalette.TextWhite
	submitBtn.TextSize = 12
	submitBtn.Font = Enum.Font.GothamBold
	submitBtn.ZIndex = 44
	submitBtn.Parent = container
	UiHelpers.Corner(submitBtn, 7)
	UiHelpers.Stroke(submitBtn, SpeedPalette.MaroonBorder, 1, 0.3)

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "KeyStatusLabel"
	statusLabel.Size = UDim2.new(1, -28, 0, 16)
	statusLabel.Position = UDim2.fromOffset(14, 180)
	statusLabel.BackgroundTransparency = 1
	statusLabel.Text = "Select a provider below to get your key"
	statusLabel.TextColor3 = SpeedPalette.TextMuted
	statusLabel.TextSize = 10
	statusLabel.Font = Enum.Font.Gotham
	statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
	statusLabel.TextXAlignment = Enum.TextXAlignment.Left
	statusLabel.ZIndex = 44
	statusLabel.Parent = container

	local providers = { "LootLabs", "Linkvertise", "Work.ink" }
	for idx, name in ipairs(providers) do
		local btn = Instance.new("TextButton")
		btn.Name = name:gsub("%W+", "") .. "ProviderBtn"
		btn.Size = UDim2.new(1 / 3, -12, 0, 32)
		btn.Position = UDim2.new((idx - 1) / 3, (idx == 1 and 14) or (idx == 2 and 8) or 2, 0, 198)
		btn.BackgroundColor3 = SpeedPalette.MaroonFill
		btn.BackgroundTransparency = 0.35
		btn.BorderSizePixel = 0
		btn.Text = name
		btn.TextColor3 = SpeedPalette.TextWhite
		btn.TextSize = 11
		btn.Font = Enum.Font.GothamBold
		btn.ZIndex = 44
		btn.Parent = container
		UiHelpers.Corner(btn, 7)
		UiHelpers.Stroke(btn, SpeedPalette.MaroonBorder, 1, 0.35)

		btn.MouseButton1Click:Connect(function()
			local copied = copyToClipboard(config.GetKeyUrl)
			if copied then
				statusLabel.TextColor3 = SpeedPalette.SuccessGreen
				statusLabel.Text = "Copied " .. name .. " key link to clipboard!"
			else
				statusLabel.TextColor3 = SpeedPalette.TextWhite
				statusLabel.Text = config.GetKeyUrl
			end
		end)
	end

	local divider = Instance.new("Frame")
	divider.Name = "FooterDivider"
	divider.Size = UDim2.new(1, -28, 0, 1)
	divider.Position = UDim2.fromOffset(14, 238)
	divider.BackgroundColor3 = SpeedPalette.PanelBorder
	divider.BackgroundTransparency = 0.25
	divider.BorderSizePixel = 0
	divider.ZIndex = 44
	divider.Parent = container

	local footerLabel = Instance.new("TextLabel")
	footerLabel.Name = "KeyFooterNote"
	footerLabel.Size = UDim2.new(1, -28, 0, 26)
	footerLabel.Position = UDim2.fromOffset(14, 243)
	footerLabel.BackgroundTransparency = 1
	footerLabel.Text = config.FooterNote or ""
	footerLabel.TextColor3 = SpeedPalette.TextMuted
	footerLabel.TextSize = 10
	footerLabel.Font = Enum.Font.Gotham
	footerLabel.TextWrapped = true
	footerLabel.TextXAlignment = Enum.TextXAlignment.Left
	footerLabel.ZIndex = 44
	footerLabel.Parent = container

	DragController.Attach(header, container)

	pasteBtn.MouseButton1Click:Connect(function()
		local clip = readFromClipboard()
		if clip then
			keyInput.Text = trimText(clip)
			statusLabel.TextColor3 = SpeedPalette.SuccessGreen
			statusLabel.Text = "Pasted key from clipboard."
		else
			statusLabel.TextColor3 = SpeedPalette.TextMuted
			statusLabel.Text = "Clipboard unavailable, type or paste manually."
		end
	end)

	local function handleSubmit()
		if trimText(keyInput.Text) == config.RequiredKey then
			statusLabel.TextColor3 = SpeedPalette.SuccessGreen
			statusLabel.Text = "Key accepted! Unlocking Tsundere Hub..."
			task.delay(0.15, function()
				if container and container.Parent then
					container:Destroy()
				end
				if onSuccess then
					onSuccess()
				end
			end)
		else
			statusLabel.TextColor3 = SpeedPalette.BrightRed
			statusLabel.Text = "Invalid key! Use LootLabs, Linkvertise, or Work.ink."
		end
	end

	submitBtn.MouseButton1Click:Connect(handleSubmit)
	keyInput.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			handleSubmit()
		end
	end)

	closeBtn.MouseButton1Click:Connect(function()
		flushCleanups()
	end)

	return container
end

local MainMenuShell = {}

local function mountRootGui(name)
	local oldCore = CoreGui:FindFirstChild(name)
	if oldCore then
		oldCore:Destroy()
	end

	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local oldPlayer = playerGui and playerGui:FindFirstChild(name)
	if oldPlayer then
		oldPlayer:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 100
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local placed = false
	pcall(function()
		if gethui then
			local hui = gethui()
			if hui then
				gui.Parent = hui
				placed = true
			end
		end
	end)
	if not placed then
		local ok = pcall(function()
			gui.Parent = CoreGui
		end)
		if ok and gui.Parent == CoreGui then
			placed = true
		end
	end
	if not placed and playerGui then
		gui.Parent = playerGui
	end

	registerCleanup(function()
		if gui and gui.Parent then
			gui:Destroy()
		end
	end)

	return gui
end

local function buildLeftSidebar(parent, config)
	local sidebar = Instance.new("Frame")
	sidebar.Name = "LeftMenuSidebar"
	sidebar.Size = UDim2.new(0, config.SidebarWidth, 1, 0)
	sidebar.Position = UDim2.fromOffset(0, 0)
	sidebar.BackgroundColor3 = ThemeColors.SidebarBlack
	sidebar.BackgroundTransparency = 0
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 6
	sidebar.Parent = parent

	local brandBox = Instance.new("Frame")
	brandBox.Name = "SidebarBrandHeader"
	brandBox.Size = UDim2.new(1, 0, 0, 52)
	brandBox.Position = UDim2.fromOffset(0, 4)
	brandBox.BackgroundTransparency = 1
	brandBox.BorderSizePixel = 0
	brandBox.ZIndex = 7
	brandBox.Parent = sidebar

	local brandIcon = Instance.new("ImageLabel")
	brandIcon.Name = "BrandIcon"
	brandIcon.Size = UDim2.fromOffset(30, 30)
	brandIcon.Position = UDim2.fromOffset(12, 11)
	brandIcon.BackgroundTransparency = 1
	brandIcon.BorderSizePixel = 0
	brandIcon.Image = config.IconAssetId
	brandIcon.ScaleType = Enum.ScaleType.Crop
	brandIcon.ZIndex = 8
	brandIcon.Parent = brandBox
	UiHelpers.Corner(brandIcon, 7)

	local brandTitle = Instance.new("TextLabel")
	brandTitle.Name = "BrandTitle"
	brandTitle.Size = UDim2.new(1, -50, 0, 18)
	brandTitle.Position = UDim2.fromOffset(48, 8)
	brandTitle.BackgroundTransparency = 1
	brandTitle.Text = config.HubTitle
	brandTitle.TextColor3 = ThemeColors.WhiteText
	brandTitle.TextSize = 13
	brandTitle.Font = Enum.Font.GothamBold
	brandTitle.TextXAlignment = Enum.TextXAlignment.Left
	brandTitle.TextTruncate = Enum.TextTruncate.AtEnd
	brandTitle.ZIndex = 8
	brandTitle.Parent = brandBox
	UiHelpers.TextShadow(brandTitle)

	local mapSub = Instance.new("TextLabel")
	mapSub.Name = "BrandSubtitle"
	mapSub.Size = UDim2.new(1, -50, 0, 16)
	mapSub.Position = UDim2.fromOffset(48, 26)
	mapSub.BackgroundTransparency = 1
	mapSub.Text = getCurrentMapName()
	mapSub.TextColor3 = ThemeColors.SubText
	mapSub.TextSize = 11
	mapSub.Font = Enum.Font.GothamMedium
	mapSub.TextXAlignment = Enum.TextXAlignment.Left
	mapSub.TextTruncate = Enum.TextTruncate.AtEnd
	mapSub.ZIndex = 8
	mapSub.Parent = brandBox

	local navContainer = Instance.new("ScrollingFrame")
	navContainer.Name = "SidebarNavContainer"
	navContainer.Size = UDim2.new(1, 0, 1, -112)
	navContainer.Position = UDim2.fromOffset(0, 60)
	navContainer.BackgroundColor3 = ThemeColors.SidebarBlack
	navContainer.BackgroundTransparency = 0
	navContainer.BorderSizePixel = 0
	navContainer.ScrollBarThickness = 0
	navContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
	navContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
	navContainer.ZIndex = 7
	navContainer.Parent = sidebar

	local navLayout = Instance.new("UIListLayout")
	navLayout.FillDirection = Enum.FillDirection.Vertical
	navLayout.SortOrder = Enum.SortOrder.LayoutOrder
	navLayout.Padding = UDim.new(0, 4)
	navLayout.Parent = navContainer

	local navPad = Instance.new("UIPadding")
	navPad.PaddingTop = UDim.new(0, 4)
	navPad.PaddingBottom = UDim.new(0, 4)
	navPad.PaddingLeft = UDim.new(0, 10)
	navPad.PaddingRight = UDim.new(0, 10)
	navPad.Parent = navContainer

	local footerBar = Instance.new("Frame")
	footerBar.Name = "SidebarUserFooter"
	footerBar.Size = UDim2.new(1, 0, 0, 48)
	footerBar.Position = UDim2.new(0, 0, 1, -50)
	footerBar.BackgroundColor3 = ThemeColors.SidebarBlack
	footerBar.BackgroundTransparency = 0
	footerBar.BorderSizePixel = 0
	footerBar.ZIndex = 7
	footerBar.Parent = sidebar

	local avatarImg = Instance.new("ImageLabel")
	avatarImg.Name = "UserAvatar"
	avatarImg.Size = UDim2.fromOffset(28, 28)
	avatarImg.Position = UDim2.fromOffset(12, 10)
	avatarImg.BackgroundColor3 = ThemeColors.RowBg
	avatarImg.BackgroundTransparency = 0
	avatarImg.BorderSizePixel = 0
	avatarImg.ScaleType = Enum.ScaleType.Crop
	avatarImg.ZIndex = 8
	avatarImg.Parent = footerBar
	UiHelpers.Corner(avatarImg, 999)

	local userNameLbl = Instance.new("TextLabel")
	userNameLbl.Name = "UserNameLabel"
	userNameLbl.Size = UDim2.new(1, -48, 0, 16)
	userNameLbl.Position = UDim2.fromOffset(44, 8)
	userNameLbl.BackgroundTransparency = 1
	userNameLbl.Text = LocalPlayer.Name
	userNameLbl.TextColor3 = ThemeColors.WhiteText
	userNameLbl.TextSize = 11
	userNameLbl.Font = Enum.Font.GothamBold
	userNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	userNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	userNameLbl.ZIndex = 8
	userNameLbl.Parent = footerBar

	local fpsLbl = Instance.new("TextLabel")
	fpsLbl.Name = "UserStatusLabel"
	fpsLbl.Size = UDim2.new(1, -48, 0, 14)
	fpsLbl.Position = UDim2.fromOffset(44, 24)
	fpsLbl.BackgroundTransparency = 1
	fpsLbl.Text = "Free  •  60 FPS"
	fpsLbl.TextColor3 = ThemeColors.SubText
	fpsLbl.TextSize = 10
	fpsLbl.Font = Enum.Font.GothamMedium
	fpsLbl.TextXAlignment = Enum.TextXAlignment.Left
	fpsLbl.ZIndex = 8
	fpsLbl.Parent = footerBar

	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(
				LocalPlayer.UserId,
				Enum.ThumbnailType.AvatarBust,
				Enum.ThumbnailSize.Size100x100
			)
		end)
		if ok and content and avatarImg and avatarImg.Parent then
			avatarImg.Image = content
		end
	end)

	local frames = 0
	local accum = 0
	local fpsConn = RunService.RenderStepped:Connect(function(dt)
		if not sidebar.Parent or not fpsLbl.Parent then
			return
		end
		frames += 1
		accum += dt
		if accum >= 0.5 then
			local fps = math.clamp(math.floor((frames / accum) + 0.5), 1, 240)
			fpsLbl.Text = "Free  •  " .. tostring(fps) .. " FPS"
			frames = 0
			accum = 0
		end
	end)

	registerCleanup(function()
		if fpsConn then
			fpsConn:Disconnect()
		end
	end)

	return {
		Sidebar = sidebar,
		BrandHeader = brandBox,
		NavContainer = navContainer,
		Footer = footerBar,
	}
end

local function buildTopActionBar(parent, config)
	local topBar = Instance.new("Frame")
	topBar.Name = "TopActionBar"
	topBar.Size = UDim2.new(1, -config.SidebarWidth, 0, config.HeaderHeight)
	topBar.Position = UDim2.fromOffset(config.SidebarWidth, 0)
	topBar.BackgroundTransparency = 1
	topBar.BorderSizePixel = 0
	topBar.Active = true
	topBar.ZIndex = 10
	topBar.Parent = parent

	local activeTabTitle = Instance.new("TextLabel")
	activeTabTitle.Name = "ActiveTabHeaderLabel"
	activeTabTitle.Size = UDim2.new(1, -102, 1, 0)
	activeTabTitle.Position = UDim2.fromOffset(14, 0)
	activeTabTitle.BackgroundTransparency = 1
	activeTabTitle.Text = "Reroll"
	activeTabTitle.TextColor3 = ThemeColors.WhiteText
	activeTabTitle.TextSize = 13
	activeTabTitle.Font = Enum.Font.GothamBold
	activeTabTitle.TextXAlignment = Enum.TextXAlignment.Left
	activeTabTitle.ZIndex = 12
	activeTabTitle.Parent = topBar
	UiHelpers.TextShadow(activeTabTitle)

	local controls = Instance.new("Frame")
	controls.Name = "WindowControls"
	controls.Size = UDim2.fromOffset(82, 24)
	controls.Position = UDim2.new(1, -92, 0.5, -12)
	controls.BackgroundTransparency = 1
	controls.BorderSizePixel = 0
	controls.ZIndex = 12
	controls.Parent = topBar

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = controls

	local gearBtn = Instance.new("ImageButton")
	gearBtn.Name = "SettingsButton"
	gearBtn.LayoutOrder = 1
	gearBtn.Size = UDim2.fromOffset(18, 18)
	gearBtn.BackgroundTransparency = 1
	gearBtn.BorderSizePixel = 0
	gearBtn.Image = config.SettingsAssetId
	gearBtn.ImageColor3 = ThemeColors.WhiteText
	gearBtn.ScaleType = Enum.ScaleType.Fit
	gearBtn.ZIndex = 13
	gearBtn.Parent = controls

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "MinimizeButton"
	minBtn.LayoutOrder = 2
	minBtn.Size = UDim2.fromOffset(20, 20)
	minBtn.BackgroundTransparency = 1
	minBtn.BorderSizePixel = 0
	minBtn.Text = "-"
	minBtn.TextColor3 = ThemeColors.WhiteText
	minBtn.TextSize = 15
	minBtn.Font = Enum.Font.GothamBold
	minBtn.ZIndex = 13
	minBtn.Parent = controls
	UiHelpers.TextShadow(minBtn)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "CloseButton"
	closeBtn.LayoutOrder = 3
	closeBtn.Size = UDim2.fromOffset(20, 20)
	closeBtn.BackgroundTransparency = 1
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = "X"
	closeBtn.TextColor3 = ThemeColors.WhiteText
	closeBtn.TextSize = 13
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.ZIndex = 13
	closeBtn.Parent = controls
	UiHelpers.TextShadow(closeBtn)

	return topBar, gearBtn, minBtn, closeBtn, activeTabTitle
end

local function createTabEntry(sidebarRefs, rightContentArea, activeTabTitle, tabName, order, defaultActive, switchRegistry)
	local btn = Instance.new("TextButton")
	btn.Name = tabName .. "TabButton"
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = defaultActive and ThemeColors.TabActiveBg or ThemeColors.SidebarBlack
	btn.BackgroundTransparency = 0
	btn.BorderSizePixel = 0
	btn.Text = tabName
	btn.TextColor3 = defaultActive and ThemeColors.WhiteText or ThemeColors.SubText
	btn.TextSize = 12
	btn.Font = Enum.Font.GothamBold
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.ZIndex = 8
	btn.Parent = sidebarRefs.NavContainer
	UiHelpers.Corner(btn, 7)

	local btnPad = Instance.new("UIPadding")
	btnPad.PaddingLeft = UDim.new(0, 10)
	btnPad.PaddingRight = UDim.new(0, 10)
	btnPad.Parent = btn

	local page = Instance.new("ScrollingFrame")
	page.Name = tabName .. "TabPage"
	page.Size = UDim2.fromScale(1, 1)
	page.Position = UDim2.fromScale(0, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 0
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = defaultActive == true
	page.ZIndex = 7
	page.Parent = rightContentArea

	local pageLayout = Instance.new("UIListLayout")
	pageLayout.FillDirection = Enum.FillDirection.Vertical
	pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
	pageLayout.Padding = UDim.new(0, 8)
	pageLayout.Parent = page

	local pagePad = Instance.new("UIPadding")
	pagePad.PaddingTop = UDim.new(0, 10)
	pagePad.PaddingBottom = UDim.new(0, 10)
	pagePad.PaddingLeft = UDim.new(0, 12)
	pagePad.PaddingRight = UDim.new(0, 12)
	pagePad.Parent = page

	local entry = {
		Name = tabName,
		Button = btn,
		Page = page,
	}
	table.insert(switchRegistry, entry)

	local function activate()
		for _, item in ipairs(switchRegistry) do
			local isSelected = item == entry
			item.Page.Visible = isSelected
			item.Button.BackgroundColor3 = isSelected and ThemeColors.TabActiveBg or ThemeColors.SidebarBlack
			item.Button.TextColor3 = isSelected and ThemeColors.WhiteText or ThemeColors.SubText
		end
		if activeTabTitle then
			activeTabTitle.Text = tabName
		end
	end

	if defaultActive then
		activate()
	end

	btn.MouseButton1Click:Connect(activate)
	return page, btn
end

local function createCollapsibleSection(parentPage, name, titleText, order, defaultOpen)
	local isOpen = defaultOpen == true

	local section = Instance.new("Frame")
	section.Name = name
	section.LayoutOrder = order
	section.Size = UDim2.new(1, 0, 0, 38)
	section.BackgroundColor3 = ThemeColors.CardBlack
	section.BackgroundTransparency = 0.72
	section.BorderSizePixel = 0
	section.ClipsDescendants = false
	section.ZIndex = 8
	section.Parent = parentPage
	UiHelpers.Corner(section, 9)
	UiHelpers.Stroke(section, ThemeColors.DividerDark, 1, 0.45)

	local headerBtn = Instance.new("TextButton")
	headerBtn.Name = "SectionToggleHeader"
	headerBtn.Size = UDim2.new(1, 0, 0, 38)
	headerBtn.Position = UDim2.fromOffset(0, 0)
	headerBtn.BackgroundTransparency = 1
	headerBtn.BorderSizePixel = 0
	headerBtn.Text = ""
	headerBtn.ZIndex = 9
	headerBtn.Parent = section

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Name = "SectionTitleLabel"
	titleLbl.Size = UDim2.new(1, -40, 1, 0)
	titleLbl.Position = UDim2.fromOffset(12, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = titleText
	titleLbl.TextColor3 = ThemeColors.WhiteText
	titleLbl.TextSize = 13
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 10
	titleLbl.Parent = headerBtn
	UiHelpers.TextShadow(titleLbl)

	local arrowLbl = Instance.new("TextLabel")
	arrowLbl.Name = "SectionArrowLabel"
	arrowLbl.Size = UDim2.fromOffset(24, 24)
	arrowLbl.Position = UDim2.new(1, -30, 0.5, -12)
	arrowLbl.BackgroundTransparency = 1
	arrowLbl.Text = isOpen and "v" or ">"
	arrowLbl.TextColor3 = ThemeColors.WhiteText
	arrowLbl.TextSize = 13
	arrowLbl.Font = Enum.Font.GothamBold
	arrowLbl.ZIndex = 10
	arrowLbl.Parent = headerBtn
	UiHelpers.TextShadow(arrowLbl)

	local body = Instance.new("Frame")
	body.Name = "SectionBody"
	body.Size = UDim2.new(1, -24, 0, 0)
	body.Position = UDim2.fromOffset(12, 42)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.Visible = isOpen
	body.ZIndex = 9
	body.Parent = section

	local bodyLayout = Instance.new("UIListLayout")
	bodyLayout.FillDirection = Enum.FillDirection.Vertical
	bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bodyLayout.Padding = UDim.new(0, 8)
	bodyLayout.Parent = body

	local function computeBodyHeight()
		local total = 0
		local count = 0
		for _, child in ipairs(body:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible then
				total += child.Size.Y.Offset
				count += 1
			end
		end
		if count > 1 then
			total += (count - 1) * 8
		end
		return total
	end

	local function refreshLayout()
		body.Visible = isOpen
		arrowLbl.Text = isOpen and "v" or ">"
		if isOpen then
			local h = computeBodyHeight()
			body.Size = UDim2.new(1, -24, 0, h)
			section.Size = UDim2.new(1, 0, 0, 52 + h)
		else
			body.Size = UDim2.new(1, -24, 0, 0)
			section.Size = UDim2.new(1, 0, 0, 38)
		end
	end

	body.ChildAdded:Connect(function(child)
		if child:IsA("GuiObject") then
			child:GetPropertyChangedSignal("Size"):Connect(function()
				if isOpen then
					refreshLayout()
				end
			end)
		end
		task.defer(refreshLayout)
	end)

	headerBtn.MouseButton1Click:Connect(function()
		isOpen = not isOpen
		refreshLayout()
	end)

	task.defer(refreshLayout)

	return {
		Section = section,
		Body = body,
		SetOpen = function(state)
			isOpen = state == true
			refreshLayout()
		end,
		IsOpen = function()
			return isOpen
		end,
		Refresh = refreshLayout,
	}
end

local function createFeatureToggleRow(parent, name, labelText, order, defaultState, onToggle)
	local row = Instance.new("Frame")
	row.Name = name
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = ThemeColors.RowBg
	row.BackgroundTransparency = 0.65
	row.BorderSizePixel = 0
	row.ZIndex = 10
	row.Parent = parent
	UiHelpers.Corner(row, 7)
	UiHelpers.Stroke(row, ThemeColors.DividerDark, 1, 0.45)

	local lbl = Instance.new("TextLabel")
	lbl.Name = "FeatureLabel"
	lbl.Size = UDim2.new(1, -60, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = ThemeColors.WhiteText
	lbl.TextSize = 11
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 11
	lbl.Parent = row
	UiHelpers.TextShadow(lbl)

	local pill = Instance.new("TextButton")
	pill.Name = "FeatureTogglePill"
	pill.Size = UDim2.fromOffset(38, 20)
	pill.Position = UDim2.new(1, -48, 0.5, -10)
	pill.BackgroundColor3 = defaultState and ThemeColors.ToggleOnBg or ThemeColors.ToggleOffBg
	pill.BackgroundTransparency = 0.1
	pill.BorderSizePixel = 0
	pill.Text = ""
	pill.ZIndex = 11
	pill.Parent = row
	UiHelpers.Corner(pill, 999)

	local knob = Instance.new("Frame")
	knob.Name = "FeatureToggleKnob"
	knob.Size = UDim2.fromOffset(16, 16)
	knob.Position = defaultState and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = ThemeColors.WhiteText
	knob.BorderSizePixel = 0
	knob.ZIndex = 12
	knob.Parent = pill
	UiHelpers.Corner(knob, 999)

	local state = defaultState == true

	local function refreshVisual()
		pill.BackgroundColor3 = state and ThemeColors.ToggleOnBg or ThemeColors.ToggleOffBg
		knob.Position = state and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
	end

	pill.MouseButton1Click:Connect(function()
		state = not state
		refreshVisual()
		if onToggle then
			onToggle(state)
		end
	end)

	return {
		Row = row,
		GetState = function()
			return state
		end,
	}
end

local function createDropdownRow(parent, name, labelText, items, order, onSelect, onSizeChanged)
	local expanded = false
	local selectedValue = items[1] and items[1].Name or ""

	local wrapper = Instance.new("Frame")
	wrapper.Name = name
	wrapper.LayoutOrder = order
	wrapper.Size = UDim2.new(1, 0, 0, 34)
	wrapper.BackgroundTransparency = 1
	wrapper.BorderSizePixel = 0
	wrapper.ZIndex = 10
	wrapper.Parent = parent

	local row = Instance.new("Frame")
	row.Name = "DropdownHeaderRow"
	row.Size = UDim2.new(1, 0, 0, 34)
	row.Position = UDim2.fromOffset(0, 0)
	row.BackgroundColor3 = ThemeColors.RowBg
	row.BackgroundTransparency = 0.65
	row.BorderSizePixel = 0
	row.ZIndex = 10
	row.Parent = wrapper
	UiHelpers.Corner(row, 7)
	UiHelpers.Stroke(row, ThemeColors.DividerDark, 1, 0.45)

	local lbl = Instance.new("TextLabel")
	lbl.Name = "DropdownLabel"
	lbl.Size = UDim2.new(0.54, -10, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = ThemeColors.WhiteText
	lbl.TextSize = 11
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.ZIndex = 11
	lbl.Parent = row
	UiHelpers.TextShadow(lbl)

	local pickBtn = Instance.new("TextButton")
	pickBtn.Name = "DropdownPickerButton"
	pickBtn.Size = UDim2.new(0.44, -6, 0, 24)
	pickBtn.Position = UDim2.new(0.56, 0, 0.5, -12)
	pickBtn.BackgroundColor3 = ThemeColors.DropdownBg
	pickBtn.BackgroundTransparency = 0.25
	pickBtn.BorderSizePixel = 0
	pickBtn.Text = (selectedValue ~= "" and selectedValue or "Select") .. "  v"
	pickBtn.TextColor3 = ThemeColors.WhiteText
	pickBtn.TextSize = 11
	pickBtn.Font = Enum.Font.GothamBold
	pickBtn.TextTruncate = Enum.TextTruncate.AtEnd
	pickBtn.ZIndex = 12
	pickBtn.Parent = row
	UiHelpers.Corner(pickBtn, 6)
	UiHelpers.Stroke(pickBtn, ThemeColors.DividerDark, 1, 0.4)

	local listHeight = math.clamp(#items * 28 + 8, 36, 176)
	local menuList = Instance.new("ScrollingFrame")
	menuList.Name = "DropdownOptionsList"
	menuList.Size = UDim2.new(1, 0, 0, listHeight)
	menuList.Position = UDim2.fromOffset(0, 38)
	menuList.BackgroundColor3 = ThemeColors.DropdownBg
	menuList.BackgroundTransparency = 0.12
	menuList.BorderSizePixel = 0
	menuList.ScrollBarThickness = 2
	menuList.CanvasSize = UDim2.new(0, 0, 0, 0)
	menuList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	menuList.Visible = false
	menuList.ZIndex = 20
	menuList.Parent = wrapper
	UiHelpers.Corner(menuList, 7)
	UiHelpers.Stroke(menuList, ThemeColors.DividerDark, 1, 0.35)

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Vertical
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 4)
	listLayout.Parent = menuList

	local listPad = Instance.new("UIPadding")
	listPad.PaddingTop = UDim.new(0, 4)
	listPad.PaddingBottom = UDim.new(0, 4)
	listPad.PaddingLeft = UDim.new(0, 4)
	listPad.PaddingRight = UDim.new(0, 4)
	listPad.Parent = menuList

	local function refreshState(silent)
		menuList.Visible = expanded
		pickBtn.Text = (selectedValue ~= "" and selectedValue or "Select") .. (expanded and "  ^" or "  v")
		if expanded then
			wrapper.Size = UDim2.new(1, 0, 0, 42 + listHeight)
		else
			wrapper.Size = UDim2.new(1, 0, 0, 34)
		end
		if onSizeChanged then
			onSizeChanged()
		end
		if not silent and onSelect then
			for _, item in ipairs(items) do
				if item.Name == selectedValue then
					onSelect(item)
					break
				end
			end
		end
	end

	for idx, item in ipairs(items) do
		local optBtn = Instance.new("TextButton")
		optBtn.Name = "Option_" .. tostring(idx)
		optBtn.LayoutOrder = idx
		optBtn.Size = UDim2.new(1, 0, 0, 24)
		optBtn.BackgroundColor3 = ThemeColors.RowBg
		optBtn.BackgroundTransparency = 0.25
		optBtn.BorderSizePixel = 0
		optBtn.Text = item.Name
		optBtn.TextColor3 = ThemeColors.WhiteText
		optBtn.TextSize = 11
		optBtn.Font = Enum.Font.GothamBold
		optBtn.ZIndex = 21
		optBtn.Parent = menuList
		UiHelpers.Corner(optBtn, 5)

		optBtn.MouseButton1Click:Connect(function()
			selectedValue = item.Name
			expanded = false
			refreshState(false)
			if onSelect then
				onSelect(item)
			end
		end)
	end

	pickBtn.MouseButton1Click:Connect(function()
		expanded = not expanded
		refreshState(true)
	end)

	return {
		Wrapper = wrapper,
		SetSelectedByName = function(targetName, fireCallback)
			if not targetName then
				return
			end
			for _, item in ipairs(items) do
				if item.Name == targetName then
					selectedValue = item.Name
					pickBtn.Text = selectedValue .. (expanded and "  ^" or "  v")
					if fireCallback and onSelect then
						onSelect(item)
					end
					return
				end
			end
		end,
		GetSelectedName = function()
			return selectedValue
		end,
	}
end

local function attachRerollContent(rerollPage)
	local rerollSection = createCollapsibleSection(rerollPage, "RerollMainSection", "Reroll", 1, true)

	createFeatureToggleRow(rerollSection.Body, "AutoRerollRow", "Auto Reroll", 1, false, function(enabled)
		RerollState.AutoReroll = enabled
	end)

	createFeatureToggleRow(rerollSection.Body, "AutoBuyRow", "Auto Buy", 2, false, function(enabled)
		RerollState.AutoBuy = enabled
	end)

	rerollSection.Refresh()
end

local function attachFoodContent(foodPage)
	local foodSection = createCollapsibleSection(foodPage, "FoodMainSection", "Food", 1, true)

	createFeatureToggleRow(foodSection.Body, "AutoStealRow", "Auto Steal", 1, false, function(enabled)
		FoodState.AutoSteal = enabled
	end)

	local rarityItems = getRarityOptions()
	createDropdownRow(
		foodSection.Body,
		"FoodRarityDropdown",
		"Rarity",
		rarityItems,
		2,
		function(chosen)
			FoodState.SelectedRarity = chosen.Name
		end,
		function()
			foodSection.Refresh()
		end
	)

	local zoneItems = getZoneOptions()
	createDropdownRow(
		foodSection.Body,
		"FoodZonesDropdown",
		"Zones",
		zoneItems,
		3,
		function(chosen)
			FoodState.SelectedZone = chosen.Name
		end,
		function()
			foodSection.Refresh()
		end
	)

	createDropdownRow(
		foodSection.Body,
		"FoodMethodStealDropdown",
		"Method Steal",
		StealMethodOptions,
		4,
		function(chosen)
			FoodState.StealMethod = chosen.Name
		end,
		function()
			foodSection.Refresh()
		end
	)

	foodSection.Refresh()
end

local function attachConfigContent(parentPage, config, rightStage, bgArtwork, bgDimmer)
	local currentMode = "Anime"
	local currentAnimeName = AnimeBackgroundOptions[1] and AnimeBackgroundOptions[1].Name or "Anime Decal #1"
	local currentAnimeId = AnimeBackgroundOptions[1] and AnimeBackgroundOptions[1].AssetId or config.BackgroundImageId
	local currentClassicName = ClassicBackgroundOptions[1] and ClassicBackgroundOptions[1].Name or "Black"
	local currentClassicColor = ClassicBackgroundOptions[1] and ClassicBackgroundOptions[1].Color or ThemeColors.SidebarBlack

	local animeDropdown = nil
	local classicDropdown = nil

	local function applyVisualState()
		if currentMode == "Anime" then
			rightStage.BackgroundTransparency = 1
			bgArtwork.Visible = true
			bgDimmer.Visible = true
			applyBackgroundDecal(bgArtwork, currentAnimeId)
		else
			bgArtwork.Visible = false
			bgDimmer.Visible = false
			rightStage.BackgroundColor3 = currentClassicColor
			rightStage.BackgroundTransparency = 0
		end
	end

	local bgSection = createCollapsibleSection(parentPage, "BackgroundConfigSection", "Background", 1, true)

	animeDropdown = createDropdownRow(
		bgSection.Body,
		"AnimeBackgroundDropdown",
		"Theme background Anime",
		AnimeBackgroundOptions,
		1,
		function(chosen)
			currentMode = "Anime"
			currentAnimeName = chosen.Name
			currentAnimeId = chosen.AssetId
			applyVisualState()
		end,
		function()
			bgSection.Refresh()
		end
	)

	classicDropdown = createDropdownRow(
		bgSection.Body,
		"ClassicBackgroundDropdown",
		"Theme background classic",
		ClassicBackgroundOptions,
		2,
		function(chosen)
			currentMode = "Classic"
			currentClassicName = chosen.Name
			currentClassicColor = chosen.Color
			applyVisualState()
		end,
		function()
			bgSection.Refresh()
		end
	)

	local saveSection = createCollapsibleSection(parentPage, "ConfigSaveSection", "Config Save", 2, true)

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Name = "ConfigStatusLabel"
	statusLbl.LayoutOrder = 1
	statusLbl.Size = UDim2.new(1, 0, 0, 18)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Text = "Ready"
	statusLbl.TextColor3 = ThemeColors.SubText
	statusLbl.TextSize = 11
	statusLbl.Font = Enum.Font.GothamMedium
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
	statusLbl.ZIndex = 10
	statusLbl.Parent = saveSection.Body
	UiHelpers.TextShadow(statusLbl)

	local function buildPayload()
		return {
			Mode = currentMode,
			AnimeName = currentAnimeName,
			AnimeId = currentAnimeId,
			ClassicName = currentClassicName,
			ClassicColor = {
				math.floor(currentClassicColor.R * 255 + 0.5),
				math.floor(currentClassicColor.G * 255 + 0.5),
				math.floor(currentClassicColor.B * 255 + 0.5),
			},
		}
	end

	local function applyPayload(data)
		if type(data) ~= "table" then
			return
		end
		if type(data.AnimeName) == "string" then
			currentAnimeName = data.AnimeName
			if animeDropdown then
				animeDropdown.SetSelectedByName(data.AnimeName, false)
			end
		end
		if type(data.AnimeId) == "string" and data.AnimeId ~= "" then
			currentAnimeId = data.AnimeId
		end
		if type(data.ClassicName) == "string" then
			currentClassicName = data.ClassicName
			if classicDropdown then
				classicDropdown.SetSelectedByName(data.ClassicName, false)
			end
		end
		if type(data.ClassicColor) == "table" and #data.ClassicColor >= 3 then
			currentClassicColor = Color3.fromRGB(
				data.ClassicColor[1] or 10,
				data.ClassicColor[2] or 10,
				data.ClassicColor[3] or 12
			)
		end
		if data.Mode == "Classic" or data.Mode == "Anime" then
			currentMode = data.Mode
		end
		applyVisualState()
	end

	local configButtons = {
		{
			Name = "SaveConfigBtn",
			Text = "Save Config",
			Order = 2,
			Action = function()
				local ok = writeConfigFile(config.ConfigSaveFile, buildPayload())
				if ok then
					statusLbl.TextColor3 = SpeedPalette.SuccessGreen
					statusLbl.Text = "Saved config (" .. currentMode .. ")."
				else
					statusLbl.TextColor3 = SpeedPalette.BrightRed
					statusLbl.Text = "File save API unavailable in this executor."
				end
			end,
		},
		{
			Name = "UnSaveConfigBtn",
			Text = "UnSave Config",
			Order = 3,
			Action = function()
				local ok = deleteConfigFile(config.ConfigSaveFile)
				if ok then
					statusLbl.TextColor3 = SpeedPalette.SuccessGreen
					statusLbl.Text = "Removed saved config."
				else
					statusLbl.TextColor3 = SpeedPalette.BrightRed
					statusLbl.Text = "File delete API unavailable in this executor."
				end
			end,
		},
		{
			Name = "LoadConfigBtn",
			Text = "Load Config",
			Order = 4,
			Action = function()
				local loaded = readConfigFile(config.ConfigSaveFile)
				if loaded then
					applyPayload(loaded)
					statusLbl.TextColor3 = SpeedPalette.SuccessGreen
					statusLbl.Text = "Loaded saved config (" .. currentMode .. ")."
				else
					statusLbl.TextColor3 = ThemeColors.SubText
					statusLbl.Text = "No saved config found."
				end
			end,
		},
		{
			Name = "ResetConfigBtn",
			Text = "Reset Config",
			Order = 5,
			Action = function()
				currentMode = "Anime"
				currentAnimeName = AnimeBackgroundOptions[1] and AnimeBackgroundOptions[1].Name or "Anime Decal #1"
				currentAnimeId = AnimeBackgroundOptions[1] and AnimeBackgroundOptions[1].AssetId or config.BackgroundImageId
				currentClassicName = ClassicBackgroundOptions[1] and ClassicBackgroundOptions[1].Name or "Black"
				currentClassicColor = ClassicBackgroundOptions[1] and ClassicBackgroundOptions[1].Color or ThemeColors.SidebarBlack
				if animeDropdown then
					animeDropdown.SetSelectedByName(currentAnimeName, false)
				end
				if classicDropdown then
					classicDropdown.SetSelectedByName(currentClassicName, false)
				end
				applyVisualState()
				statusLbl.TextColor3 = ThemeColors.WhiteText
				statusLbl.Text = "Reset config to default."
			end,
		},
	}

	for _, btnCfg in ipairs(configButtons) do
		local actionBtn = Instance.new("TextButton")
		actionBtn.Name = btnCfg.Name
		actionBtn.LayoutOrder = btnCfg.Order
		actionBtn.Size = UDim2.new(1, 0, 0, 32)
		actionBtn.BackgroundColor3 = ThemeColors.RowBg
		actionBtn.BackgroundTransparency = 0.55
		actionBtn.BorderSizePixel = 0
		actionBtn.Text = btnCfg.Text
		actionBtn.TextColor3 = ThemeColors.WhiteText
		actionBtn.TextSize = 11
		actionBtn.Font = Enum.Font.GothamBold
		actionBtn.ZIndex = 10
		actionBtn.Parent = saveSection.Body
		UiHelpers.Corner(actionBtn, 7)
		UiHelpers.Stroke(actionBtn, ThemeColors.DividerDark, 1, 0.45)

		actionBtn.MouseButton1Click:Connect(btnCfg.Action)
	end

	applyVisualState()
	bgSection.Refresh()
	saveSection.Refresh()

	return {
		BackgroundSection = bgSection,
		ConfigSaveSection = saveSection,
		AnimeDropdown = animeDropdown,
		ClassicDropdown = classicDropdown,
	}
end

local MainMenuShell = {}

function MainMenuShell.Create(gui, config)
	local mainWindow = Instance.new("Frame")
	mainWindow.Name = "MainWindow"
	mainWindow.Size = config.WindowSize
	mainWindow.Position = config.WindowPosition
	mainWindow.BackgroundColor3 = ThemeColors.SidebarBlack
	mainWindow.BackgroundTransparency = 0
	mainWindow.BorderSizePixel = 0
	mainWindow.ClipsDescendants = true
	mainWindow.Active = true
	mainWindow.Visible = false
	mainWindow.ZIndex = 2
	mainWindow.Parent = gui
	UiHelpers.Corner(mainWindow, config.CornerRadius)

	local rightStage = Instance.new("Frame")
	rightStage.Name = "RightTransparentStage"
	rightStage.Size = UDim2.new(1, -config.SidebarWidth, 1, 0)
	rightStage.Position = UDim2.fromOffset(config.SidebarWidth, 0)
	rightStage.BackgroundTransparency = 1
	rightStage.BorderSizePixel = 0
	rightStage.ClipsDescendants = true
	rightStage.ZIndex = 3
	rightStage.Parent = mainWindow

	local bgArtwork = Instance.new("ImageLabel")
	bgArtwork.Name = "MainBackgroundArtwork"
	bgArtwork.Size = UDim2.fromScale(1, 1)
	bgArtwork.Position = UDim2.fromScale(0, 0)
	bgArtwork.BackgroundTransparency = 1
	bgArtwork.BorderSizePixel = 0
	bgArtwork.ImageTransparency = 0
	bgArtwork.ScaleType = Enum.ScaleType.Crop
	bgArtwork.ZIndex = 3
	bgArtwork.Parent = rightStage
	applyBackgroundDecal(bgArtwork, config.BackgroundImageId)

	local bgDimmer = Instance.new("Frame")
	bgDimmer.Name = "BackgroundDarknessOverlay"
	bgDimmer.Size = UDim2.fromScale(1, 1)
	bgDimmer.Position = UDim2.fromScale(0, 0)
	bgDimmer.BackgroundColor3 = ThemeColors.ShadowBlack
	bgDimmer.BackgroundTransparency = math.clamp(1 - (config.BackgroundDarkness or 0.35), 0, 1)
	bgDimmer.BorderSizePixel = 0
	bgDimmer.ZIndex = 4
	bgDimmer.Parent = rightStage

	local sidebarRefs = buildLeftSidebar(mainWindow, config)
	local topBar, gearBtn, minBtn, closeBtn, activeTabTitle = buildTopActionBar(mainWindow, config)

	local rightContentArea = Instance.new("Frame")
	rightContentArea.Name = "RightContentArea"
	rightContentArea.Size = UDim2.new(1, -config.SidebarWidth, 1, -config.HeaderHeight)
	rightContentArea.Position = UDim2.fromOffset(config.SidebarWidth, config.HeaderHeight)
	rightContentArea.BackgroundTransparency = 1
	rightContentArea.BorderSizePixel = 0
	rightContentArea.ZIndex = 5
	rightContentArea.Parent = mainWindow

	local switchRegistry = {}
	local rerollPage = createTabEntry(sidebarRefs, rightContentArea, activeTabTitle, "Reroll", 1, true, switchRegistry)
	local foodPage = createTabEntry(sidebarRefs, rightContentArea, activeTabTitle, "Food", 2, false, switchRegistry)
	local configPage = createTabEntry(sidebarRefs, rightContentArea, activeTabTitle, "Config", 3, false, switchRegistry)

	attachRerollContent(rerollPage)
	attachFoodContent(foodPage)
	local configControls = attachConfigContent(configPage, config, rightStage, bgArtwork, bgDimmer)

	local settingsRefs = SettingsMenu.Attach(gui, mainWindow, gearBtn, config)

	local miniIconButton = Instance.new("ImageButton")
	miniIconButton.Name = "MinimizedRbxIconButton"
	miniIconButton.Size = UDim2.fromOffset(46, 46)
	miniIconButton.Position = UDim2.new(0.08, 0, 0.14, 0)
	miniIconButton.BackgroundTransparency = 1
	miniIconButton.BorderSizePixel = 0
	miniIconButton.Image = config.IconAssetId
	miniIconButton.ScaleType = Enum.ScaleType.Crop
	miniIconButton.Visible = false
	miniIconButton.Active = true
	miniIconButton.ZIndex = 20
	miniIconButton.Parent = gui
	UiHelpers.Corner(miniIconButton, 999)

	DragController.Attach(topBar, mainWindow, function()
		settingsRefs.SyncPosition()
	end)
	DragController.Attach(sidebarRefs.BrandHeader or sidebarRefs.Sidebar, mainWindow, function()
		settingsRefs.SyncPosition()
	end)
	local wasIconDragged = DragController.Attach(miniIconButton, miniIconButton)

	minBtn.MouseButton1Click:Connect(function()
		miniIconButton.Position = mainWindow.Position
		mainWindow.Visible = false
		miniIconButton.Visible = true
	end)

	miniIconButton.MouseButton1Click:Connect(function()
		if wasIconDragged() then
			return
		end
		mainWindow.Position = miniIconButton.Position
		miniIconButton.Visible = false
		mainWindow.Visible = true
	end)

	closeBtn.MouseButton1Click:Connect(function()
		flushCleanups()
	end)

	return {
		Gui = gui,
		MainWindow = mainWindow,
		Sidebar = sidebarRefs,
		TopBar = topBar,
		RightContentArea = rightContentArea,
		RerollPage = rerollPage,
		FoodPage = foodPage,
		ConfigPage = configPage,
		ConfigControls = configControls,
		BackgroundArtwork = bgArtwork,
		BackgroundDarknessOverlay = bgDimmer,
		MiniIconButton = miniIconButton,
		Settings = settingsRefs,
	}
end

local rootGui = mountRootGui(WindowConfig.GuiName)
local menuRefs = MainMenuShell.Create(rootGui, WindowConfig)

BlackLoadingScreen.Play(rootGui, LoaderConfig, function()
	KeySystem.Mount(rootGui, KeyConfig, function()
		menuRefs.MainWindow.Visible = true
		if menuRefs.Settings and menuRefs.Settings.SyncPosition then
			menuRefs.Settings.SyncPosition()
		end
	end)
end)
 
