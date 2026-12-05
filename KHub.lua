-- KHub - Universal Script Hub (Verified Scripts page added)
-- Fixed grid alignment + startup/click/close sounds
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local PlaceId, JobId = game.PlaceId, game.JobId

if _G.KHubCleanup then pcall(_G.KHubCleanup) end

local connections = {}
local function connect(sig, cb)
	local c = sig:Connect(cb)
	table.insert(connections, c)
	return c
end

-- ==================== SAVE ====================
local SAVE_DIR = "Kitz/KHub"
local SAVE_FILE = SAVE_DIR .. "/KHub_Save.json"

local function ensureSaveDir()
	if makefolder then
		pcall(makefolder, "Kitz")
		pcall(makefolder, SAVE_DIR)
	end
end
local defaultSave = {
	keybinds = {},
	toggles = {},
	maxZoom = 100,
	minZoom = 1,
	spinSpeed = 20,
	animSpeed = 1,
	clickSound = "rbxassetid://12221976",
	circlePos = "TopRight",
	window = {w = 440, h = 560},
	colors = {
		mainBg = {25, 25, 30},
		boxBg = {35, 35, 42},
		button = {70, 90, 160},
		toggleOn = {50, 140, 80},
		toggleOff = {60, 60, 70},
		accent = {80, 80, 95}
	}
}

local function loadSave()
	if not (isfile and readfile) then return defaultSave end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(SAVE_FILE)) end)
	if ok and type(data) == "table" then
		for k, v in pairs(defaultSave) do if data[k] == nil then data[k] = v end end
		return data
	end
	return defaultSave
end

local saveData = loadSave()
-- force new default click sound if old one was saved
if saveData.clickSound == "rbxassetid://97972687450528" then
	saveData.clickSound = "rbxassetid://12221976"
end

local function writeSave()
	if writefile then
		ensureSaveDir()
		pcall(function() writefile(SAVE_FILE, HttpService:JSONEncode(saveData)) end)
	end
end

local function rgb(t) return Color3.fromRGB(t[1] or 255, t[2] or 255, t[3] or 255) end
local col = saveData.colors

-- ==================== SOUND ====================
local function playSound(id, vol)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol or 0.7
	s.Parent = SoundService
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
end

local function playClick()
	playSound(saveData.clickSound or "rbxassetid://12221976", 0.7)
end

local function playStartup()
	playSound("rbxassetid://134881862056957", 0.8)
end

local function playClose()
	playSound("rbxassetid://131592082231258", 0.8)
end

-- ==================== NOTIFY ====================
local NotifyGui = Instance.new("ScreenGui")
NotifyGui.Name = "KHubNotifications"
NotifyGui.ResetOnSpawn = false
NotifyGui.Parent = PlayerGui

local stackCount = 0
local function notify(titleText, bodyText, length)
	playClick()
	stackCount += 1
	local slot = stackCount
	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.fromRGB(36, 36, 37)
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromOffset(260, 90)
	frame.Position = UDim2.new(1, -280, 1, 20)
	frame.Parent = NotifyGui
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

	local title = Instance.new("TextLabel")
	title.BackgroundColor3 = Color3.fromRGB(46, 46, 47)
	title.Size = UDim2.new(1, 0, 0, 22)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.Text = titleText or "KHub"
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Parent = frame

	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromOffset(8, 26)
	text.Size = UDim2.new(1, -16, 1, -32)
	text.Font = Enum.Font.Gotham
	text.TextSize = 13
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextWrapped = true
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.Text = bodyText or ""
	text.Parent = frame

	TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -280, 1, -110 - ((slot-1)*100))
	}):Play()

	task.delay(length or 4.5, function()
		TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Position = UDim2.new(1, -280, 1, 20)
		}):Play()
		task.wait(0.4)
		if frame then frame:Destroy() end
		stackCount = math.max(stackCount-1, 0)
	end)
end

-- ==================== MAIN GUI ====================
local gui = Instance.new("ScreenGui")
gui.Name = "KHub"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(saveData.window.w or 440, saveData.window.h or 560)
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.BackgroundColor3 = rgb(col.mainBg)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = rgb(col.accent)

local expandedSize = Vector2.new(saveData.window.w or 440, saveData.window.h or 560)

-- Splash inside GUI
local splashFrame = Instance.new("Frame")
splashFrame.Size = UDim2.fromScale(1, 1)
splashFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
splashFrame.BorderSizePixel = 0
splashFrame.ZIndex = 50
splashFrame.Parent = main

local stitle = Instance.new("TextLabel")
stitle.Size = UDim2.new(1, 0, 0, 50)
stitle.Position = UDim2.new(0, 0, 0.35, 0)
stitle.BackgroundTransparency = 1
stitle.Text = "KHub"
stitle.TextColor3 = Color3.new(1, 1, 1)
stitle.TextSize = 42
stitle.Font = Enum.Font.GothamBold
stitle.TextTransparency = 1
stitle.ZIndex = 51
stitle.Parent = splashFrame

local ssub = Instance.new("TextLabel")
ssub.Size = UDim2.new(1, 0, 0, 30)
ssub.Position = UDim2.new(0, 0, 0.48, 0)
ssub.BackgroundTransparency = 1
ssub.Text = "wow kiti universtal script hub lol"
ssub.TextColor3 = Color3.fromRGB(180, 180, 190)
ssub.TextSize = 16
ssub.Font = Enum.Font.Gotham
ssub.TextTransparency = 1
ssub.ZIndex = 51
ssub.Parent = splashFrame

TweenService:Create(stitle, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
task.wait(0.45)
TweenService:Create(ssub, TweenInfo.new(0.5), {TextTransparency = 0}):Play()
task.wait(1.3)
TweenService:Create(stitle, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
TweenService:Create(ssub, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
TweenService:Create(splashFrame, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
task.wait(0.45)
splashFrame:Destroy()
playStartup()

-- Title bar
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundTransparency = 1
titleBar.Active = true
titleBar.Parent = main

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(0.25, 0, 1, 0)
titleLabel.Position = UDim2.fromOffset(12, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "KHub"
titleLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local clockLabel = Instance.new("TextLabel")
clockLabel.Size = UDim2.new(0.3, 0, 1, 0)
clockLabel.Position = UDim2.new(0.35, 0, 0, 0)
clockLabel.BackgroundTransparency = 1
clockLabel.Font = Enum.Font.Gotham
clockLabel.Text = "00:00:00"
clockLabel.TextColor3 = Color3.fromRGB(160, 160, 170)
clockLabel.TextSize = 14
clockLabel.TextXAlignment = Enum.TextXAlignment.Center
clockLabel.Parent = titleBar

local function makeTopBtn(text, color, offset)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(26, 26)
	btn.Position = UDim2.new(1, offset, 0, 5)
	btn.BackgroundColor3 = color
	btn.Text = text
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.TextSize = 14
	btn.Font = Enum.Font.GothamBold
	btn.AutoButtonColor = false
	btn.Parent = main
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
	return btn
end

local verifiedBtn = makeTopBtn("✓", Color3.fromRGB(50, 110, 80), -130)
local settingsBtn = makeTopBtn("⚙", Color3.fromRGB(60, 70, 90), -100)
local minimizeBtn = makeTopBtn("-", Color3.fromRGB(70, 70, 80), -70)
local closeBtn = makeTopBtn("X", Color3.fromRGB(140, 55, 60), -38)

-- Minimize circle
local minCircle = Instance.new("TextButton")
minCircle.Size = UDim2.fromOffset(48, 48)
minCircle.BackgroundColor3 = rgb(col.mainBg)
minCircle.Text = "KH"
minCircle.TextColor3 = Color3.new(1, 1, 1)
minCircle.TextSize = 16
minCircle.Font = Enum.Font.GothamBold
minCircle.Visible = false
minCircle.AutoButtonColor = false
minCircle.Parent = gui
Instance.new("UICorner", minCircle).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", minCircle).Color = rgb(col.accent)

local minTime = Instance.new("TextLabel")
minTime.Size = UDim2.fromOffset(80, 24)
minTime.BackgroundTransparency = 1
minTime.Font = Enum.Font.Gotham
minTime.Text = "00:00:00"
minTime.TextColor3 = Color3.fromRGB(220, 220, 230)
minTime.TextSize = 14
minTime.Visible = false
minTime.Parent = gui

local function getCirclePosition(posName)
	local positions = {
		TopRight = UDim2.new(1, -60, 0, 12),
		MidRight = UDim2.new(1, -60, 0.5, -24),
		BottomRight = UDim2.new(1, -60, 1, -60),
		BottomMiddle = UDim2.new(0.5, -24, 1, -60),
		BottomLeft = UDim2.new(0, 12, 1, -60),
		MiddleLeft = UDim2.new(0, 12, 0.5, -24),
		TopMiddle = UDim2.new(0.5, -24, 0, 12),
		TopLeft = UDim2.new(0, 12, 0, 12),
	}
	return positions[posName] or positions.TopRight
end

local function updateMinCirclePos()
	local pos = saveData.circlePos or "TopRight"
	minCircle.Position = getCirclePosition(pos)
	if pos == "TopMiddle" then
		minTime.Position = UDim2.new(0.5, -90, 0, 20)
		minCircle.Position = UDim2.new(0.5, 10, 0, 12)
	else
		minTime.Position = UDim2.new(0.5, -40, 0, 12)
	end
end
updateMinCirclePos()

-- Pages
local content = Instance.new("ScrollingFrame")
content.Name = "MainPage"
content.Size = UDim2.new(1, -16, 1, -48)
content.Position = UDim2.fromOffset(8, 40)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.Parent = main

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(195, 80)
grid.CellPadding = UDim2.fromOffset(8, 8)
grid.FillDirectionMaxCells = 2
grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
grid.VerticalAlignment = Enum.VerticalAlignment.Top
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = content

local verifiedPage = Instance.new("ScrollingFrame")
verifiedPage.Name = "VerifiedPage"
verifiedPage.Size = content.Size
verifiedPage.Position = content.Position
verifiedPage.BackgroundTransparency = 1
verifiedPage.BorderSizePixel = 0
verifiedPage.ScrollBarThickness = 4
verifiedPage.Visible = false
verifiedPage.Parent = main

local verifiedList = Instance.new("UIListLayout")
verifiedList.Padding = UDim.new(0, 8)
verifiedList.HorizontalAlignment = Enum.HorizontalAlignment.Center
verifiedList.SortOrder = Enum.SortOrder.LayoutOrder
verifiedList.Parent = verifiedPage

local settingsPage = Instance.new("ScrollingFrame")
settingsPage.Name = "SettingsPage"
settingsPage.Size = content.Size
settingsPage.Position = content.Position
settingsPage.BackgroundTransparency = 1
settingsPage.BorderSizePixel = 0
settingsPage.ScrollBarThickness = 4
settingsPage.Visible = false
settingsPage.Parent = main

local settingsList = Instance.new("UIListLayout")
settingsList.Padding = UDim.new(0, 8)
settingsList.HorizontalAlignment = Enum.HorizontalAlignment.Center
settingsList.SortOrder = Enum.SortOrder.LayoutOrder
settingsList.Parent = settingsPage

local resizeHandle = Instance.new("TextLabel")
resizeHandle.Size = UDim2.fromOffset(18, 18)
resizeHandle.Position = UDim2.new(1, -18, 1, -18)
resizeHandle.BackgroundTransparency = 1
resizeHandle.Font = Enum.Font.GothamBold
resizeHandle.Text = "///"
resizeHandle.TextColor3 = Color3.fromRGB(140, 140, 150)
resizeHandle.TextSize = 11
resizeHandle.Parent = main

local function updateGridLayout()
	local w = main.AbsoluteSize.X
	if w < 50 then w = expandedSize.X end

	local columns = 2
	if w > 640 then columns = 3 end
	if w > 860 then columns = 4 end

	grid.FillDirectionMaxCells = columns
	local cellW = math.floor((w - 30 - (columns - 1) * 8) / columns)
	grid.CellSize = UDim2.fromOffset(math.clamp(cellW, 165, 220), 80)
end

-- ==================== STATE ====================
local features = {
	Fly = {enabled = false, keybind = nil},
	ESP = {enabled = false, keybind = nil, highlights = {}},
	Outlines = {enabled = false, keybind = nil, highlights = {}},
	AntiFling = {enabled = false, keybind = nil, conn = nil},
	WalkFling = {enabled = false, keybind = nil},
	PlayerGlow = {enabled = false, keybind = nil, lights = {}},
	Spin = {enabled = false, keybind = nil, conn = nil},
}

for name, keyName in pairs(saveData.keybinds or {}) do
	features[name] = features[name] or {}
	local key = Enum.KeyCode[keyName]
	if key then features[name].keybind = key end
end

local iyLoaded = false
local viewingPlayer = nil
local viewConns = {}
local settingKeybind = nil
local keybindButtons = {}
local featureBoxes = {}
local currentPage = "main"
local minimized = false
local draggingBox = nil

-- ==================== HELPERS ====================
local function getRoot(char)
	return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char.PrimaryPart)
end

local function findPlayer(name)
	if not name or name == "" then return nil end
	name = name:lower()
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower():find(name, 1, true) or p.DisplayName:lower():find(name, 1, true) then return p end
	end
end

-- ==================== FEATURES ====================
local flyBV, flyBG, flyConn
local function setFly(state)
	features.Fly.enabled = state
	saveData.toggles.Fly = state
	writeSave()
	local char = LocalPlayer.Character
	local hrp = getRoot(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end
	if state then
		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		flyBV.Parent = hrp
		flyBG = Instance.new("BodyGyro")
		flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		flyBG.P = 9e4
		flyBG.Parent = hrp
		hum.PlatformStand = true
		flyConn = RunService.RenderStepped:Connect(function()
			if not features.Fly.enabled or not hrp.Parent then return end
			local cam = workspace.CurrentCamera
			local dir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
			flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.zero
			flyBG.CFrame = cam.CFrame
		end)
	else
		if flyConn then flyConn:Disconnect() flyConn = nil end
		if flyBV then flyBV:Destroy() flyBV = nil end
		if flyBG then flyBG:Destroy() flyBG = nil end
		if hum then hum.PlatformStand = false end
	end
end

local function clearHL(tbl)
	for _, h in pairs(tbl) do if h and h.Parent then h:Destroy() end end
	table.clear(tbl)
end

local function updateESP()
	clearHL(features.ESP.highlights)
	if not features.ESP.enabled then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local h = Instance.new("Highlight")
			h.Adornee = plr.Character
			h.FillColor = Color3.fromRGB(100, 200, 255)
			h.OutlineColor = Color3.fromRGB(100, 200, 255)
			h.FillTransparency = 0.65
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.Parent = plr.Character
			features.ESP.highlights[plr] = h
		end
	end
end

local function setESP(s)
	features.ESP.enabled = s
	saveData.toggles.ESP = s
	writeSave()
	if s then updateESP() else clearHL(features.ESP.highlights) end
end

local function updateOutlines()
	clearHL(features.Outlines.highlights)
	if not features.Outlines.enabled then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local h = Instance.new("Highlight")
			h.Adornee = plr.Character
			h.FillTransparency = 1
			h.OutlineColor = Color3.new(1, 1, 1)
			h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Parent = plr.Character
			features.Outlines.highlights[plr] = h
		end
	end
end

local function setOutlines(s)
	features.Outlines.enabled = s
	saveData.toggles.Outlines = s
	writeSave()
	if s then updateOutlines() else clearHL(features.Outlines.highlights) end
end

local GLOW_BRIGHTNESS = 1.4
local GLOW_RANGE = 9
local GLOW_DIST = 55

local function updateGlow()
	for _, l in pairs(features.PlayerGlow.lights) do if l and l.Parent then l:Destroy() end end
	table.clear(features.PlayerGlow.lights)
	if not features.PlayerGlow.enabled then return end
	local myRoot = getRoot(LocalPlayer.Character)
	if not myRoot then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local root = getRoot(plr.Character)
			if root and (root.Position - myRoot.Position).Magnitude <= GLOW_DIST then
				local light = Instance.new("PointLight")
				light.Color = Color3.fromRGB(160, 210, 255)
				light.Brightness = GLOW_BRIGHTNESS
				light.Range = GLOW_RANGE
				light.Parent = root
				features.PlayerGlow.lights[plr] = light
			end
		end
	end
end

local function setPlayerGlow(s)
	features.PlayerGlow.enabled = s
	saveData.toggles.PlayerGlow = s
	writeSave()
	if s then updateGlow() else
		for _, l in pairs(features.PlayerGlow.lights) do if l then l:Destroy() end end
		table.clear(features.PlayerGlow.lights)
	end
end

task.spawn(function()
	while true do
		if features.PlayerGlow.enabled then updateGlow() end
		task.wait(0.7)
	end
end)

local function setAntiFling(s)
	features.AntiFling.enabled = s
	saveData.toggles.AntiFling = s
	writeSave()
	if features.AntiFling.conn then features.AntiFling.conn:Disconnect() features.AntiFling.conn = nil end
	if s then
		features.AntiFling.conn = RunService.Stepped:Connect(function()
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer and plr.Character then
					for _, part in ipairs(plr.Character:GetDescendants()) do
						if part:IsA("BasePart") then part.CanCollide = false end
					end
				end
			end
		end)
	end
end

local walkFlingConn
local function setWalkFling(s)
	features.WalkFling.enabled = s
	saveData.toggles.WalkFling = s
	writeSave()
	if walkFlingConn then walkFlingConn:Disconnect() walkFlingConn = nil end
	if s then
		walkFlingConn = RunService.Heartbeat:Connect(function()
			local root = getRoot(LocalPlayer.Character)
			if root then root.Velocity = root.CFrame.LookVector * 150 end
		end)
	end
end

local function setSpin(state, speed)
	features.Spin.enabled = state
	saveData.toggles.Spin = state
	writeSave()
	if features.Spin.conn then features.Spin.conn:Disconnect() features.Spin.conn = nil end
	if state then
		local spd = tonumber(speed) or saveData.spinSpeed or 20
		features.Spin.conn = RunService.RenderStepped:Connect(function(dt)
			local root = getRoot(LocalPlayer.Character)
			if root then root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(spd * 10 * dt), 0) end
		end)
	end
end

local function doReset()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
	if hum then hum:ChangeState(Enum.HumanoidStateType.Dead)
	elseif LocalPlayer.Character then LocalPlayer.Character:BreakJoints() end
end

local function doFixCam()
	for _, c in pairs(viewConns) do pcall(function() c:Disconnect() end) end
	viewConns = {}
	viewingPlayer = nil
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
	if hum then workspace.CurrentCamera.CameraSubject = hum end
	LocalPlayer.CameraMinZoomDistance = 0.5
	LocalPlayer.CameraMaxZoomDistance = 400
	LocalPlayer.CameraMode = Enum.CameraMode.Classic
	notify("FixCam", "Camera restored")
end

local function doNoFog()
	Lighting.FogEnd = 100000
	for _, v in ipairs(Lighting:GetDescendants()) do if v:IsA("Atmosphere") then v:Destroy() end end
	notify("NoFog", "Fog removed")
end

local function doDay() Lighting.ClockTime = 14 notify("Day", "Time set to day") end
local function doNight() Lighting.ClockTime = 0 notify("Night", "Time set to night") end
local function doSit()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
	if hum then hum.Sit = true end
end
local function doLay()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildWhichIsA("Humanoid")
	local root = getRoot(char)
	if hum and root then
		hum.Sit = true
		task.wait(0.1)
		root.CFrame = root.CFrame * CFrame.Angles(math.pi * 0.5, 0, 0)
		for _, t in ipairs(hum:GetPlayingAnimationTracks()) do t:Stop() end
	end
end

local function doGoto(name)
	local target = findPlayer(name)
	if not target then notify("Goto", "Player not found") return end
	local root = getRoot(LocalPlayer.Character)
	local tRoot = getRoot(target.Character)
	if root and tRoot then
		local hum = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
		if hum and hum.SeatPart then hum.Sit = false task.wait(0.1) end
		root.CFrame = tRoot.CFrame + Vector3.new(0, 3, 0)
		notify("Goto", "Teleported to " .. target.DisplayName)
	end
end

local function doView(name)
	local target = findPlayer(name)
	if not target then notify("View", "Player not found") return false end
	for _, c in pairs(viewConns) do pcall(function() c:Disconnect() end) end
	viewConns = {}
	viewingPlayer = target
	workspace.CurrentCamera.CameraSubject = target.Character
	table.insert(viewConns, target.CharacterAdded:Connect(function()
		task.wait(0.3)
		if viewingPlayer == target then workspace.CurrentCamera.CameraSubject = target.Character end
	end))
	notify("View", "Now viewing " .. target.DisplayName)
	return true
end

local function doUnview()
	for _, c in pairs(viewConns) do pcall(function() c:Disconnect() end) end
	viewConns = {}
	viewingPlayer = nil
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
	if hum then workspace.CurrentCamera.CameraSubject = hum end
	notify("View", "Stopped viewing")
end

local function doServerHop()
	notify("Serverhop", "Finding server...")
	local ok, req = pcall(function()
		return game:HttpGet("https://games.roblox.com/v1/games/" .. PlaceId .. "/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true")
	end)
	if not ok then notify("Serverhop", "Failed") return end
	local body = HttpService:JSONDecode(req)
	local servers = {}
	if body and body.data then
		for _, v in ipairs(body.data) do
			if v.playing and v.maxPlayers and v.playing < v.maxPlayers and v.id ~= JobId then
				table.insert(servers, v.id)
			end
		end
	end
	if #servers > 0 then
		TeleportService:TeleportToPlaceInstance(PlaceId, servers[math.random(1, #servers)], LocalPlayer)
	else
		notify("Serverhop", "No available servers")
	end
end

local function doAnimSpeed(speed)
	local char = LocalPlayer.Character
	local hum = char and (char:FindFirstChildOfClass("Humanoid") or char:FindFirstChildOfClass("AnimationController"))
	if not hum then return end
	local spd = tonumber(speed) or 1
	for _, track in ipairs(hum:GetPlayingAnimationTracks()) do track:AdjustSpeed(spd) end
	saveData.animSpeed = spd
	writeSave()
	notify("AnimSpeed", "Set to " .. spd)
end

local function loadIY()
	if iyLoaded then return false end
	loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
	iyLoaded = true
	return true
end
local function loadAudioLogger() loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/audiologger.lua"))() end
local function loadDex() loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua"))() end
local function loadF3X() loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/f3x.lua"))() end

local function refreshVisuals()
	task.wait(0.4)
	if features.ESP.enabled then updateESP() end
	if features.Outlines.enabled then updateOutlines() end
end
connect(Players.PlayerAdded, function(p) p.CharacterAdded:Connect(refreshVisuals) end)
for _, p in ipairs(Players:GetPlayers()) do p.CharacterAdded:Connect(refreshVisuals) end

-- ==================== MAIN PAGE BOXES ====================
local nextOrder = 1
local function createBox(name, opts)
	opts = opts or {}
	local isToggle = opts.toggle
	local hasInput = opts.input
	local placeholder = opts.placeholder or ""
	local defaultNum = opts.default or ""

	local box = Instance.new("Frame")
	box.LayoutOrder = nextOrder
	nextOrder += 1
	box.BackgroundColor3 = rgb(col.boxBg)
	box.BorderSizePixel = 0
	box.Parent = content
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -70, 0, 18)
	nameLabel.Position = UDim2.fromOffset(8, 4)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = name
	nameLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
	nameLabel.TextSize = 12
	nameLabel.Font = Enum.Font.GothamSemibold
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = box

	local keyBtn = Instance.new("TextButton")
	keyBtn.Size = UDim2.fromOffset(48, 18)
	keyBtn.Position = UDim2.new(1, -56, 0, 4)
	keyBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
	keyBtn.Text = (features[name] and features[name].keybind) and features[name].keybind.Name or "None"
	keyBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
	keyBtn.TextSize = 10
	keyBtn.Font = Enum.Font.Gotham
	keyBtn.AutoButtonColor = false
	keyBtn.Parent = box
	Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 4)

	local inputBox
	if hasInput then
		inputBox = Instance.new("TextBox")
		inputBox.Size = UDim2.new(1, -16, 0, 20)
		inputBox.Position = UDim2.fromOffset(8, 26)
		inputBox.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
		inputBox.BorderSizePixel = 0
		inputBox.PlaceholderText = placeholder
		inputBox.Text = tostring(defaultNum)
		inputBox.TextColor3 = Color3.new(1, 1, 1)
		inputBox.PlaceholderColor3 = Color3.fromRGB(140, 140, 150)
		inputBox.TextSize = 12
		inputBox.Font = Enum.Font.Gotham
		inputBox.ClearTextOnFocus = false
		inputBox.Parent = box
		Instance.new("UICorner", inputBox).CornerRadius = UDim.new(0, 4)
	end

	local actionBtn = Instance.new("TextButton")
	actionBtn.Size = UDim2.new(1, -16, 0, 22)
	actionBtn.Position = UDim2.fromOffset(8, hasInput and 50 or 28)
	actionBtn.BackgroundColor3 = isToggle and rgb(col.toggleOff) or rgb(col.button)
	actionBtn.Text = isToggle and "OFF" or (opts.buttonText or "Run")
	actionBtn.TextColor3 = Color3.new(1, 1, 1)
	actionBtn.TextSize = 12
	actionBtn.Font = Enum.Font.GothamBold
	actionBtn.AutoButtonColor = false
	actionBtn.Parent = box
	Instance.new("UICorner", actionBtn).CornerRadius = UDim.new(0, 4)

	local dragHandle = Instance.new("TextButton")
	dragHandle.Size = UDim2.fromOffset(20, 16)
	dragHandle.Position = UDim2.new(1, -22, 1, -18)
	dragHandle.BackgroundTransparency = 1
	dragHandle.Text = "///"
	dragHandle.TextColor3 = Color3.fromRGB(130, 130, 140)
	dragHandle.TextSize = 11
	dragHandle.Font = Enum.Font.GothamBold
	dragHandle.AutoButtonColor = false
	dragHandle.Parent = box

	keybindButtons[name] = keyBtn
	featureBoxes[name] = {box = box, actionBtn = actionBtn, inputBox = inputBox, isToggle = isToggle, dragHandle = dragHandle, name = name}

	keyBtn.MouseButton1Click:Connect(function()
		if settingKeybind then return end
		settingKeybind = name
		keyBtn.Text = "..."
		keyBtn.BackgroundColor3 = Color3.fromRGB(140, 100, 50)
	end)

	dragHandle.MouseButton1Down:Connect(function()
		draggingBox = box
		box.ZIndex = 10
	end)

	return box, actionBtn, inputBox
end

local _, flyBtn = createBox("Fly", {toggle = true})
local _, espBtn = createBox("ESP", {toggle = true})
local _, outlinesBtn = createBox("Outlines", {toggle = true})
local _, glowBtn = createBox("Player Glow", {toggle = true})
local _, antiFlingBtn = createBox("AntiFling", {toggle = true})
local _, walkFlingBtn = createBox("WalkFling", {toggle = true})
local _, spinBtn, spinInput = createBox("Spin", {toggle = true, input = true, default = saveData.spinSpeed or 20, placeholder = "speed"})

local _, iyBtn = createBox("Load IY")
local _, audioBtn = createBox("AudioLogger")
local _, dexBtn = createBox("Dex")
local _, f3xBtn = createBox("F3X")
local _, resetBtn = createBox("Re/Reset")
local _, fixCamBtn = createBox("FixCam")
local _, noFogBtn = createBox("NoFog")
local _, dayBtn = createBox("Day")
local _, nightBtn = createBox("Night")
local _, sitBtn = createBox("Sit")
local _, layBtn = createBox("Lay")
local _, shopBtn = createBox("Serverhop")
local _, maxZoomBtn, maxZoomInput = createBox("MaxZoom", {input = true, default = saveData.maxZoom or 100, placeholder = "distance"})
local _, minZoomBtn, minZoomInput = createBox("MinZoom", {input = true, default = saveData.minZoom or 1, placeholder = "distance"})
local _, animSpeedBtn, animSpeedInput = createBox("AnimSpeed", {input = true, default = saveData.animSpeed or 1, placeholder = "speed"})
local _, viewBtn, viewInput = createBox("View", {input = true, placeholder = "username", buttonText = "View"})
local _, gotoBtn, gotoInput = createBox("Goto", {input = true, placeholder = "username"})

local function applyToggleVisual(btn, state)
	btn.Text = state and "ON" or "OFF"
	btn.BackgroundColor3 = state and rgb(col.toggleOn) or rgb(col.toggleOff)
end

if saveData.toggles.Fly then setFly(true) applyToggleVisual(flyBtn, true) end
if saveData.toggles.ESP then setESP(true) applyToggleVisual(espBtn, true) end
if saveData.toggles.Outlines then setOutlines(true) applyToggleVisual(outlinesBtn, true) end
if saveData.toggles.PlayerGlow then setPlayerGlow(true) applyToggleVisual(glowBtn, true) end
if saveData.toggles.AntiFling then setAntiFling(true) applyToggleVisual(antiFlingBtn, true) end
if saveData.toggles.WalkFling then setWalkFling(true) applyToggleVisual(walkFlingBtn, true) end
if saveData.toggles.Spin then setSpin(true, saveData.spinSpeed) applyToggleVisual(spinBtn, true) end

local function wireToggle(btn, name, setter)
	btn.MouseButton1Click:Connect(function()
		playClick()
		local newState = not features[name].enabled
		if name == "Spin" then setter(newState, spinInput.Text) else setter(newState) end
		applyToggleVisual(btn, newState)
	end)
end
wireToggle(flyBtn, "Fly", setFly)
wireToggle(espBtn, "ESP", setESP)
wireToggle(outlinesBtn, "Outlines", setOutlines)
wireToggle(glowBtn, "PlayerGlow", setPlayerGlow)
wireToggle(antiFlingBtn, "AntiFling", setAntiFling)
wireToggle(walkFlingBtn, "WalkFling", setWalkFling)
wireToggle(spinBtn, "Spin", setSpin)

iyBtn.MouseButton1Click:Connect(function()
	playClick()
	if iyLoaded then iyBtn.Text = "Already loaded" task.delay(1.3, function() iyBtn.Text = "Run" end) return end
	loadIY() iyBtn.Text = "Loaded!" task.delay(1.3, function() iyBtn.Text = "Run" end)
end)
audioBtn.MouseButton1Click:Connect(function() playClick() loadAudioLogger() audioBtn.Text = "Loaded!" task.delay(1.1, function() audioBtn.Text = "Run" end) end)
dexBtn.MouseButton1Click:Connect(function() playClick() loadDex() dexBtn.Text = "Loaded!" task.delay(1.1, function() dexBtn.Text = "Run" end) end)
f3xBtn.MouseButton1Click:Connect(function() playClick() loadF3X() f3xBtn.Text = "Loaded!" task.delay(1.1, function() f3xBtn.Text = "Run" end) end)
resetBtn.MouseButton1Click:Connect(function() playClick() doReset() end)
fixCamBtn.MouseButton1Click:Connect(function() playClick() doFixCam() end)
noFogBtn.MouseButton1Click:Connect(function() playClick() doNoFog() end)
dayBtn.MouseButton1Click:Connect(function() playClick() doDay() end)
nightBtn.MouseButton1Click:Connect(function() playClick() doNight() end)
sitBtn.MouseButton1Click:Connect(function() playClick() doSit() end)
layBtn.MouseButton1Click:Connect(function() playClick() doLay() end)
shopBtn.MouseButton1Click:Connect(function() playClick() doServerHop() end)

maxZoomBtn.MouseButton1Click:Connect(function()
	playClick()
	local n = tonumber(maxZoomInput.Text) or 100
	LocalPlayer.CameraMaxZoomDistance = n
	saveData.maxZoom = n
	writeSave()
	maxZoomBtn.Text = "Set!" task.delay(0.7, function() maxZoomBtn.Text = "Run" end)
end)
minZoomBtn.MouseButton1Click:Connect(function()
	playClick()
	local n = tonumber(minZoomInput.Text) or 1
	LocalPlayer.CameraMinZoomDistance = n
	saveData.minZoom = n
	writeSave()
	minZoomBtn.Text = "Set!" task.delay(0.7, function() minZoomBtn.Text = "Run" end)
end)
animSpeedBtn.MouseButton1Click:Connect(function() playClick() doAnimSpeed(animSpeedInput.Text) end)

local viewing = false
viewBtn.MouseButton1Click:Connect(function()
	playClick()
	if viewing then
		doUnview() viewing = false
		viewBtn.Text = "View" viewBtn.BackgroundColor3 = rgb(col.button)
	else
		if doView(viewInput.Text) then
			viewing = true
			viewBtn.Text = "Unview" viewBtn.BackgroundColor3 = rgb(col.toggleOn)
		end
	end
end)
gotoBtn.MouseButton1Click:Connect(function() playClick() doGoto(gotoInput.Text) end)

connect(UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and draggingBox then
		local closest, closestDist = nil, math.huge
		for _, data in pairs(featureBoxes) do
			if data.box ~= draggingBox then
				local dist = (data.box.AbsolutePosition - draggingBox.AbsolutePosition).Magnitude
				if dist < closestDist then
					closestDist = dist
					closest = data.box
				end
			end
		end
		if closest and closestDist < 140 then
			local temp = draggingBox.LayoutOrder
			draggingBox.LayoutOrder = closest.LayoutOrder
			closest.LayoutOrder = temp
		end
		draggingBox.ZIndex = 1
		draggingBox = nil
	end
end)

local function updateCanvas()
	content.CanvasSize = UDim2.new(0, 0, 0, grid.AbsoluteContentSize.Y + 12)
end
grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)

task.defer(function()
	updateGridLayout()
	updateCanvas()
end)

-- ==================== VERIFIED SCRIPTS PAGE ====================
local verifiedScripts = {
    {name = "LSSR Staff Watch", url = "https://raw.githubusercontent.com/Kttyz/Scripts/refs/heads/main/LSSR%20Staff%20Watch.lua"},
    {name = "Invis Player Search", url = "https://raw.githubusercontent.com/Kttyz/Scripts/refs/heads/main/InvisPlayers.lua"},
    {name = "Freecam", url = "https://raw.githubusercontent.com/Kttyz/Scripts/refs/heads/main/freecam.lua"},
    {name = "Animation Changer", url = "https://raw.githubusercontent.com/Kttyz/Scripts/refs/heads/main/animations.lua"},
    {name = "Client-Sided Make Player's Invisible", url = "https://raw.githubusercontent.com/Kttyz/Scripts/refs/heads/main/ClientSided-MakePlayerInvis.lua"},
}

for i, scriptData in ipairs(verifiedScripts) do
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, -16, 0, 56)
	box.BackgroundColor3 = rgb(col.boxBg)
	box.BorderSizePixel = 0
	box.LayoutOrder = i
	box.Parent = verifiedPage
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -100, 1, 0)
	nameLabel.Position = UDim2.fromOffset(12, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = scriptData.name
	nameLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
	nameLabel.TextSize = 14
	nameLabel.Font = Enum.Font.GothamSemibold
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = box

	local runBtn = Instance.new("TextButton")
	runBtn.Size = UDim2.fromOffset(70, 28)
	runBtn.Position = UDim2.new(1, -82, 0.5, -14)
	runBtn.BackgroundColor3 = rgb(col.button)
	runBtn.Text = "Run"
	runBtn.TextColor3 = Color3.new(1, 1, 1)
	runBtn.TextSize = 13
	runBtn.Font = Enum.Font.GothamBold
	runBtn.AutoButtonColor = false
	runBtn.Parent = box
	Instance.new("UICorner", runBtn).CornerRadius = UDim.new(0, 5)

	runBtn.MouseButton1Click:Connect(function()
		playClick()
		local ok, err = pcall(function()
			loadstring(game:HttpGet(scriptData.url))()
		end)
		if ok then
			runBtn.Text = "Loaded!"
			runBtn.BackgroundColor3 = rgb(col.toggleOn)
			notify("Verified", scriptData.name .. " loaded")
			task.delay(1.4, function()
				runBtn.Text = "Run"
				runBtn.BackgroundColor3 = rgb(col.button)
			end)
		else
			notify("Error", "Failed to load " .. scriptData.name)
		end
	end)
end

task.defer(function()
	verifiedPage.CanvasSize = UDim2.new(0, 0, 0, verifiedList.AbsoluteContentSize.Y + 16)
end)
verifiedList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	verifiedPage.CanvasSize = UDim2.new(0, 0, 0, verifiedList.AbsoluteContentSize.Y + 16)
end)

-- ==================== KEYBINDS ====================
connect(UserInputService.InputBegan, function(input, gp)
	if gp or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local key = input.KeyCode
	if settingKeybind then
		local btn = keybindButtons[settingKeybind]
		if key == Enum.KeyCode.Escape then
			if features[settingKeybind] then features[settingKeybind].keybind = nil end
			saveData.keybinds[settingKeybind] = nil
			btn.Text = "None"
		else
			features[settingKeybind] = features[settingKeybind] or {}
			features[settingKeybind].keybind = key
			saveData.keybinds[settingKeybind] = key.Name
			btn.Text = key.Name
		end
		writeSave()
		btn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
		settingKeybind = nil
		return
	end
	local function check(name, fn)
		if features[name] and features[name].keybind == key then fn() end
	end
	check("Fly", function() setFly(not features.Fly.enabled) applyToggleVisual(flyBtn, features.Fly.enabled) end)
	check("ESP", function() setESP(not features.ESP.enabled) applyToggleVisual(espBtn, features.ESP.enabled) end)
	check("Outlines", function() setOutlines(not features.Outlines.enabled) applyToggleVisual(outlinesBtn, features.Outlines.enabled) end)
	check("PlayerGlow", function() setPlayerGlow(not features.PlayerGlow.enabled) applyToggleVisual(glowBtn, features.PlayerGlow.enabled) end)
	check("AntiFling", function() setAntiFling(not features.AntiFling.enabled) applyToggleVisual(antiFlingBtn, features.AntiFling.enabled) end)
	check("WalkFling", function() setWalkFling(not features.WalkFling.enabled) applyToggleVisual(walkFlingBtn, features.WalkFling.enabled) end)
	check("Spin", function() setSpin(not features.Spin.enabled, spinInput.Text) applyToggleVisual(spinBtn, features.Spin.enabled) end)
end)

-- ==================== SETTINGS PAGE ====================
local function addSettingsLabel(text)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -16, 0, 22)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = Color3.fromRGB(220, 220, 230)
	l.TextSize = 14
	l.Font = Enum.Font.GothamBold
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = settingsPage
end

local function addSettingsButton(text, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 32)
	b.BackgroundColor3 = rgb(col.button)
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 13
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = false
	b.Parent = settingsPage
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	b.MouseButton1Click:Connect(function() playClick() callback() end)
	return b
end

local function addColorPicker(name, colorKey)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -16, 0, 70)
	frame.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
	frame.BorderSizePixel = 0
	frame.Parent = settingsPage
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 5)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 0, 20)
	label.Position = UDim2.fromOffset(10, 4)
	label.BackgroundTransparency = 1
	label.Text = name
	label.TextColor3 = Color3.fromRGB(230, 230, 240)
	label.TextSize = 13
	label.Font = Enum.Font.Gotham
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = frame

	local preview = Instance.new("Frame")
	preview.Size = UDim2.fromOffset(30, 22)
	preview.Position = UDim2.new(1, -40, 0, 6)
	preview.BackgroundColor3 = rgb(col[colorKey])
	preview.BorderSizePixel = 0
	preview.Parent = frame
	Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 4)

	local function makeRGBBox(axis, xPos)
		local box = Instance.new("TextBox")
		box.Size = UDim2.fromOffset(50, 22)
		box.Position = UDim2.fromOffset(xPos, 36)
		box.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
		box.BorderSizePixel = 0
		box.Text = tostring(col[colorKey][axis])
		box.TextColor3 = Color3.new(1, 1, 1)
		box.TextSize = 12
		box.Font = Enum.Font.Gotham
		box.ClearTextOnFocus = false
		box.Parent = frame
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
		box.FocusLost:Connect(function()
			local n = math.clamp(tonumber(box.Text) or 0, 0, 255)
			box.Text = tostring(n)
			col[colorKey][axis] = n
			saveData.colors[colorKey] = col[colorKey]
			writeSave()
			preview.BackgroundColor3 = rgb(col[colorKey])
			if colorKey == "mainBg" then main.BackgroundColor3 = rgb(col.mainBg)
			elseif colorKey == "accent" then mainStroke.Color = rgb(col.accent) minCircle:FindFirstChildOfClass("UIStroke").Color = rgb(col.accent)
			elseif colorKey == "boxBg" then for _, d in pairs(featureBoxes) do d.box.BackgroundColor3 = rgb(col.boxBg) end
			elseif colorKey == "button" then for _, d in pairs(featureBoxes) do if not d.isToggle then d.actionBtn.BackgroundColor3 = rgb(col.button) end end
			elseif colorKey == "toggleOn" or colorKey == "toggleOff" then
				for n, d in pairs(featureBoxes) do
					if d.isToggle then
						local st = features[n] and features[n].enabled
						d.actionBtn.BackgroundColor3 = st and rgb(col.toggleOn) or rgb(col.toggleOff)
					end
				end
			end
		end)
	end
	makeRGBBox(1, 10)
	makeRGBBox(2, 70)
	makeRGBBox(3, 130)
end

addSettingsLabel("Appearance")
addColorPicker("Main Background", "mainBg")
addColorPicker("Box Background", "boxBg")
addColorPicker("Button Color", "button")
addColorPicker("Toggle ON", "toggleOn")
addColorPicker("Toggle OFF", "toggleOff")
addColorPicker("Accent / Stroke", "accent")

addSettingsLabel("Minimize Circle Position")
for _, pos in ipairs({"TopRight", "MidRight", "BottomRight", "BottomMiddle", "BottomLeft", "MiddleLeft", "TopMiddle", "TopLeft"}) do
	addSettingsButton(pos, function()
		saveData.circlePos = pos
		writeSave()
		updateMinCirclePos()
		notify("Settings", "Circle position: " .. pos)
	end)
end

addSettingsLabel("Click Sound")
local soundBox = Instance.new("TextBox")
soundBox.Size = UDim2.new(1, -16, 0, 30)
soundBox.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
soundBox.BorderSizePixel = 0
soundBox.PlaceholderText = "Sound ID (rbxassetid://...)"
soundBox.Text = saveData.clickSound or ""
soundBox.TextColor3 = Color3.new(1, 1, 1)
soundBox.TextSize = 13
soundBox.Font = Enum.Font.Gotham
soundBox.ClearTextOnFocus = false
soundBox.Parent = settingsPage
Instance.new("UICorner", soundBox).CornerRadius = UDim.new(0, 5)
soundBox.FocusLost:Connect(function()
	saveData.clickSound = soundBox.Text
	writeSave()
	notify("Settings", "Click sound updated")
end)

addSettingsLabel("Data")
addSettingsButton("Reset All Keybinds", function()
	for name, btn in pairs(keybindButtons) do
		if features[name] then features[name].keybind = nil end
		btn.Text = "None"
	end
	saveData.keybinds = {}
	writeSave()
	notify("Settings", "All keybinds reset")
end)
addSettingsButton("Clear Save Data", function()
	if isfile and isfile(SAVE_FILE) then pcall(function() delfile(SAVE_FILE) end) end
	notify("Settings", "Save cleared — re-execute to fully reset")
end)
addSettingsButton("Back to Main", function()
	settingsPage.Visible = false
	content.Visible = true
	currentPage = "main"
end)

task.defer(function()
	settingsPage.CanvasSize = UDim2.new(0, 0, 0, settingsList.AbsoluteContentSize.Y + 20)
end)
settingsList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	settingsPage.CanvasSize = UDim2.new(0, 0, 0, settingsList.AbsoluteContentSize.Y + 20)
end)

-- ==================== WINDOW CONTROLS ====================
task.spawn(function()
	while gui.Parent do
		local t = os.date("%H:%M:%S")
		clockLabel.Text = t
		minTime.Text = t
		task.wait(1)
	end
end)

local function showPage(page)
	content.Visible = page == "main"
	verifiedPage.Visible = page == "verified"
	settingsPage.Visible = page == "settings"
	currentPage = page
end

connect(verifiedBtn.MouseButton1Click, function()
	playClick()
	if currentPage == "verified" then
		showPage("main")
	else
		showPage("verified")
	end
end)

connect(settingsBtn.MouseButton1Click, function()
	playClick()
	if currentPage == "settings" then
		showPage("main")
	else
		showPage("settings")
	end
end)

local function setMinimized(state)
	minimized = state
	main.Visible = not state
	minCircle.Visible = state
	minTime.Visible = state
	if state then updateMinCirclePos() end
end

connect(minimizeBtn.MouseButton1Click, function()
	playClick()
	setMinimized(true)
end)

connect(minCircle.MouseButton1Click, function()
	playClick()
	setMinimized(false)
end)

local function cleanup()
	playClose()
	task.wait(0.15)
	setFly(false) setESP(false) setOutlines(false)
	setAntiFling(false) setWalkFling(false) setPlayerGlow(false) setSpin(false)
	doUnview()
	saveData.window = {w = expandedSize.X, h = expandedSize.Y}
	writeSave()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	if gui then gui:Destroy() end
	if NotifyGui then NotifyGui:Destroy() end
end
_G.KHubCleanup = cleanup
connect(closeBtn.MouseButton1Click, function() playClick() cleanup() end)

-- Drag main
local dragging, dragStart, startPos
connect(titleBar.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
	end
end)
connect(UserInputService.InputChanged, function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local d = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
connect(UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- Resize
local resizing, rStart, rSize
connect(resizeHandle.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		resizing = true
		rStart = input.Position
		rSize = main.AbsoluteSize
	end
end)
connect(UserInputService.InputChanged, function(input)
	if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
		local d = input.Position - rStart
		local w = math.clamp(rSize.X + d.X, 380, 950)
		local h = math.clamp(rSize.Y + d.Y, 340, 980)
		expandedSize = Vector2.new(w, h)
		main.Size = UDim2.fromOffset(w, h)
		updateGridLayout()
	end
end)
connect(UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
end)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	if features.Fly.enabled then setFly(false) setFly(true) end
	if features.Spin.enabled then setSpin(false) setSpin(true, spinInput.Text) end
end)

-- ==================== CHAT COMMANDS ====================
-- k!ping   → wait 0.3 → Pong! xxms
-- k!hop    → wait 0.1 → 👋 → server hop
-- k!status → wait 0.5 → checking → wait 5.3 → Status & Ver
-- Fully isolated so failures never break the hub

task.spawn(function()
	local okAll, errAll = pcall(function()
		local TextChatService = game:GetService("TextChatService")
		local STATUS_URL = "https://raw.githubusercontent.com/Kttyz/Scripts/refs/heads/main/status.txt"
		local CMD_PREFIX = "k!"
		local lastCmdAt = 0

		local function say(msg)
			msg = tostring(msg or "")
			if msg == "" then return end
			local sent = false
			pcall(function()
				local channels = TextChatService:FindFirstChild("TextChannels")
				if not channels then
					channels = TextChatService:WaitForChild("TextChannels", 3)
				end
				if not channels then return end
				local general = channels:FindFirstChild("RBXGeneral")
					or channels:FindFirstChild("General")
					or channels:FindFirstChild("RBXSystem")
				if general and general:IsA("TextChannel") then
					general:SendAsync(msg)
					sent = true
					return
				end
				for _, ch in ipairs(channels:GetChildren()) do
					if ch:IsA("TextChannel") then
						ch:SendAsync(msg)
						sent = true
						return
					end
				end
			end)
			if not sent then
				pcall(function()
					local chat = game:GetService("Chat")
					if chat and chat.SubmitMessage then
						chat:SubmitMessage(msg, "All")
					end
				end)
			end
		end

		local function getPingMs()
			local ok, ping = pcall(function()
				return math.floor((LocalPlayer:GetNetworkPing() or 0) * 1000 + 0.5)
			end)
			if ok and type(ping) == "number" and ping >= 0 and ping < 100000 then
				return ping
			end
			local ok2, val = pcall(function()
				local stats = game:GetService("Stats")
				local network = stats:FindFirstChild("Network")
				if not network then return nil end
				local dataPing = network.ServerStatsItem and network.ServerStatsItem["Data Ping"]
				if not dataPing then return nil end
				local s = dataPing:GetValueString()
				return tonumber((tostring(s)):match("(%d+)"))
			end)
			if ok2 and type(val) == "number" then
				return val
			end
			return nil
		end

		local function cmdPing()
			task.wait(0.3)
			local ms = getPingMs()
			if ms then
				say(("Pong! %dms"):format(ms))
			else
				say("Pong! (ping unavailable)")
			end
		end

		local function cmdHop()
			task.wait(0.1)
			say("👋")
			task.defer(function()
				pcall(doServerHop)
			end)
		end

		local function cmdStatus()
			task.wait(0.5)
			say("Checking khub status")
			task.wait(5.3)
			local ok, body = pcall(function()
				return game:HttpGet(STATUS_URL)
			end)
			if ok and body and tostring(body) ~= "" then
				local text = tostring(body):gsub("^%s+", ""):gsub("%s+$", "")
				say("Status & Ver: " .. text)
			else
				say("Status & Ver: (failed to fetch)")
			end
		end

		local commands = {
			ping = cmdPing,
			hop = cmdHop,
			status = cmdStatus,
		}

		local function handleCommandMessage(raw)
			if type(raw) ~= "string" then return end
			local now = os.clock()
			if now - lastCmdAt < 0.35 then return end

			local msg = raw:gsub("^%s+", ""):gsub("%s+$", "")
			local lower = string.lower(msg)
			if string.sub(lower, 1, #CMD_PREFIX) ~= CMD_PREFIX then return end

			local rest = string.sub(lower, #CMD_PREFIX + 1):gsub("^%s+", "")
			local name = string.match(rest, "^(%S+)")
			if not name then return end

			local fn = commands[name]
			if not fn then return end

			lastCmdAt = now
			task.spawn(function()
				local ok, err = pcall(fn)
				if not ok then
					warn("[KHub] command error:", err)
				end
			end)
		end

		local hooked = false
		pcall(function()
			if TextChatService.SendingMessage then
				connect(TextChatService.SendingMessage, function(props)
					if props and props.Text then
						handleCommandMessage(props.Text)
					end
				end)
				hooked = true
			end
		end)

		pcall(function()
			connect(TextChatService.MessageReceived, function(message)
				if not message then return end
				local source = message.TextSource
				if not source or source.UserId ~= LocalPlayer.UserId then return end
				handleCommandMessage(message.Text)
			end)
			hooked = true
		end)

		pcall(function()
			connect(LocalPlayer.Chatted, function(msg)
				handleCommandMessage(msg)
			end)
			hooked = true
		end)

		if hooked then
			print("[KHub] Commands ready: k!ping | k!hop | k!status")
		else
			warn("[KHub] Chat command hooks failed (hub still works)")
		end
	end)

	if not okAll then
		warn("[KHub] Chat commands failed to init:", errAll)
	end
end)

-- ==================== KEEP KHUB ON TELEPORT (always on) ====================
-- Same pattern as Infinite Yield keepiy
task.spawn(function()
	local ok, err = pcall(function()
		local queueteleport = (type(queue_on_teleport) == "function" and queue_on_teleport)
			or (syn and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
			or (fluxus and type(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
			or nil

		if not queueteleport then
			warn("[KHub] queue_on_teleport missing — will not auto-load after hop")
			return
		end

		local KHUB_URL = "https://raw.githubusercontent.com/Kttyz/Scripts/refs/heads/main/KHub.lua"
		local queued = false

		connect(LocalPlayer.OnTeleport, function()
			if queued then return end
			queued = true
			pcall(function()
				queueteleport('loadstring(game:HttpGet("https://raw.githubusercontent.com/Kttyz/Scripts/refs/heads/main/KHub.lua"))()')
			end)
		end)

		print("[KHub] Keep-on-teleport enabled")
	end)
	if not ok then
		warn("[KHub] Keep-on-teleport init failed:", err)
	end
end)

notify("KHub", "Loaded successfully")
print("[KHub] Commands: k!ping | k!hop | k!status | keep-on-teleport on")
