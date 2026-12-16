-- KATSKUKO HUB
-- Steal a Brainrot | Delta Android
-- Version 0.6

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

if _G.KATSKUKO_HUB_CLEANUP then
	pcall(_G.KATSKUKO_HUB_CLEANUP)
	_G.KATSKUKO_HUB_CLEANUP = nil
end

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

for _, old in ipairs(PlayerGui:GetChildren()) do
	if old.Name == "KatsukoHub" then
		pcall(function() old:Destroy() end)
	end
end

local Connections = {}
local ActiveHighlights = {}
local IsRunning = true
local ActiveFlightTween = nil
local WaypointMarker = nil
local WaypointBeam = nil
local LastKnownBasePart = nil

local function TrackConn(conn)
	table.insert(Connections, conn)
	return conn
end

local function ClearHighlights()
	for _, hl in ipairs(ActiveHighlights) do
		pcall(function()
			if hl and hl.Parent then hl:Destroy() end
		end)
	end
	table.clear(ActiveHighlights)
end

local function StopFlight()
	if ActiveFlightTween then
		pcall(function() ActiveFlightTween:Cancel() end)
		ActiveFlightTween = nil
	end
	local char = Player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hrp then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
	end
	if hum then
		hum.PlatformStand = false
	end
end

local ThemeOrder = {
	"Purple Neon",
	"Liquid Glass",
	"Anime Red",
	"Cyber Matrix",
	"Ice Crystal",
	"Kawaii Pink",
	"Premium Dark",
	"Cyber Violet",
	"Frosted Blue"
}

local Themes = {
	["Purple Neon"]  = { Accent = Color3.fromRGB(155, 85, 255),  Bg = Color3.fromRGB(14, 15, 22), Card = Color3.fromRGB(25, 27, 38) },
	["Liquid Glass"] = { Accent = Color3.fromRGB(100, 195, 240), Bg = Color3.fromRGB(14, 20, 27), Card = Color3.fromRGB(22, 33, 44) },
	["Anime Red"]    = { Accent = Color3.fromRGB(240, 65, 80),   Bg = Color3.fromRGB(20, 14, 17), Card = Color3.fromRGB(34, 23, 27) },
	["Cyber Matrix"] = { Accent = Color3.fromRGB(60, 230, 115),  Bg = Color3.fromRGB(12, 19, 15), Card = Color3.fromRGB(20, 33, 26) },
	["Ice Crystal"]  = { Accent = Color3.fromRGB(95, 220, 255),  Bg = Color3.fromRGB(13, 19, 26), Card = Color3.fromRGB(22, 32, 43) },
	["Kawaii Pink"]  = { Accent = Color3.fromRGB(255, 115, 190), Bg = Color3.fromRGB(22, 15, 21), Card = Color3.fromRGB(36, 25, 34) },
	["Premium Dark"] = { Accent = Color3.fromRGB(175, 175, 190), Bg = Color3.fromRGB(13, 13, 16), Card = Color3.fromRGB(24, 24, 29) },
	["Cyber Violet"] = { Accent = Color3.fromRGB(190, 95, 255),  Bg = Color3.fromRGB(17, 13, 24), Card = Color3.fromRGB(29, 23, 40) },
	["Frosted Blue"] = { Accent = Color3.fromRGB(90, 150, 255),  Bg = Color3.fromRGB(13, 17, 26), Card = Color3.fromRGB(22, 29, 44) }
}

local ConfigFile = "KatsukoHub_SAB_v06.json"
local Settings = {
	Theme = "Purple Neon",
	SelectedRarity = "Brainrot God",
	HighlightTargets = false,
	AutoScan = false,
	BaseAlerts = true,
	CompactMode = false,
	Notifications = true,
	FlightSpeed = 55,
	Waypoint = nil
}

local function SaveSettings()
	pcall(function()
		if type(writefile) == "function" then
			writefile(ConfigFile, HttpService:JSONEncode(Settings))
		end
	end)
end

local function LoadSettings()
	pcall(function()
		if type(isfile) == "function" and type(readfile) == "function" and isfile(ConfigFile) then
			local decoded = HttpService:JSONDecode(readfile(ConfigFile))
			if type(decoded) == "table" then
				for k, v in pairs(decoded) do
					if Settings[k] ~= nil and type(v) == type(Settings[k]) then
						Settings[k] = v
					end
				end
				if type(decoded.Waypoint) == "table" and decoded.Waypoint.x and decoded.Waypoint.y and decoded.Waypoint.z then
					Settings.Waypoint = decoded.Waypoint
				end
			end
		end
	end)
end

LoadSettings()
if not Themes[Settings.Theme] then Settings.Theme = "Purple Neon" end

local ThemeRegistry = {
	Accents = {},
	Backgrounds = {},
	Cards = {},
	Strokes = {},
	Toggles = {}
}

local function GetTheme()
	return Themes[Settings.Theme] or Themes["Purple Neon"]
end

local function Tween(obj, props, duration)
	local info = TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- ==========================================
-- ИНТЕРФЕЙС (GLASS & NEON)
-- ==========================================
local Gui = Instance.new("ScreenGui")
Gui.Name = "KatsukoHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.IgnoreGuiInset = true
Gui.Parent = PlayerGui

local UIScaleObj = Instance.new("UIScale")
UIScaleObj.Parent = Gui

local function UpdateMobileScale()
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local baseScale = math.clamp(math.min(vp.X / 820, vp.Y / 430), 0.78, 1.15)
	UIScaleObj.Scale = Settings.CompactMode and (baseScale * 0.88) or baseScale
end
UpdateMobileScale()
if Workspace.CurrentCamera then
	TrackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateMobileScale))
end

-- Уведомления
local NotifyContainer = Instance.new("Frame")
NotifyContainer.Size = UDim2.fromOffset(250, 220)
NotifyContainer.Position = UDim2.new(1, -262, 1, -232)
NotifyContainer.BackgroundTransparency = 1
NotifyContainer.Parent = Gui

local NotifyLayout = Instance.new("UIListLayout")
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifyLayout.Padding = UDim.new(0, 6)
NotifyLayout.Parent = NotifyContainer

local function Notify(title, msg)
	if not Settings.Notifications or not IsRunning then return end
	local th = GetTheme()

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 48)
	card.BackgroundColor3 = th.Bg
	card.BackgroundTransparency = 0.06
	card.BorderSizePixel = 0
	card.Parent = NotifyContainer
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)

	local st = Instance.new("UIStroke")
	st.Color = th.Accent
	st.Thickness = 1.3
	st.Parent = card

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, -10)
	bar.Position = UDim2.fromOffset(5, 5)
	bar.BackgroundColor3 = th.Accent
	bar.BorderSizePixel = 0
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -20, 0, 18)
	tLbl.Position = UDim2.fromOffset(13, 4)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = th.Accent
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 11
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = card

	local mLbl = Instance.new("TextLabel")
	mLbl.Size = UDim2.new(1, -20, 0, 22)
	mLbl.Position = UDim2.fromOffset(13, 21)
	mLbl.BackgroundTransparency = 1
	mLbl.Text = msg
	mLbl.TextColor3 = Color3.fromRGB(235, 238, 248)
	mLbl.Font = Enum.Font.Gotham
	mLbl.TextSize = 10
	mLbl.TextXAlignment = Enum.TextXAlignment.Left
	mLbl.TextTruncate = Enum.TextTruncate.AtEnd
	mLbl.Parent = card

	task.delay(3, function()
		if card and card.Parent then
			Tween(card, { BackgroundTransparency = 1 }, 0.25)
			Tween(tLbl, { TextTransparency = 1 }, 0.25)
			Tween(mLbl, { TextTransparency = 1 }, 0.25)
			task.wait(0.26)
			if card and card.Parent then card:Destroy() end
		end
	end)
end

-- Кнопка сворачивания
local TogglePill = Instance.new("TextButton")
TogglePill.Size = UDim2.fromOffset(112, 34)
TogglePill.Position = UDim2.new(0, 14, 0.5, -17)
TogglePill.BackgroundColor3 = GetTheme().Bg
TogglePill.Text = "◈ KATSKUKO"
TogglePill.TextColor3 = Color3.new(1, 1, 1)
TogglePill.Font = Enum.Font.GothamBold
TogglePill.TextSize = 11
TogglePill.Visible = false
TogglePill.Parent = Gui
Instance.new("UICorner", TogglePill).CornerRadius = UDim.new(1, 0)

local PillStroke = Instance.new("UIStroke")
PillStroke.Color = GetTheme().Accent
PillStroke.Thickness = 1.6
PillStroke.Parent = TogglePill
table.insert(ThemeRegistry.Backgrounds, TogglePill)
table.insert(ThemeRegistry.Strokes, PillStroke)

-- Главное окно
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(365, 425)
Main.Position = UDim2.new(0.5, -182, 0.5, -212)
Main.BackgroundColor3 = GetTheme().Bg
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
table.insert(ThemeRegistry.Backgrounds, Main)
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)

local Stroke = Instance.new("UIStroke")
Stroke.Color = GetTheme().Accent
Stroke.Thickness = 1.6
Stroke.Parent = Main
table.insert(ThemeRegistry.Strokes, Stroke)

-- Верхняя панель (перетаскивание только за неё)
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 48)
TopBar.BackgroundColor3 = GetTheme().Card
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.Parent = Main
table.insert(ThemeRegistry.Cards, TopBar)

local GlowLine = Instance.new("Frame")
GlowLine.Size = UDim2.new(1, 0, 0, 2)
GlowLine.Position = UDim2.new(0, 0, 1, -2)
GlowLine.BackgroundColor3 = GetTheme().Accent
GlowLine.BorderSizePixel = 0
GlowLine.Parent = TopBar
table.insert(ThemeRegistry.Accents, GlowLine)

local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.fromOffset(30, 30)
LogoBadge.Position = UDim2.fromOffset(10, 9)
LogoBadge.BackgroundColor3 = GetTheme().Accent
LogoBadge.BorderSizePixel = 0
LogoBadge.Parent = TopBar
table.insert(ThemeRegistry.Accents, LogoBadge)
Instance.new("UICorner", LogoBadge).CornerRadius = UDim.new(0, 8)

local LogoText = Instance.new("TextLabel")
LogoText.Size = UDim2.fromScale(1, 1)
LogoText.BackgroundTransparency = 1
LogoText.Text = "K"
LogoText.TextColor3 = Color3.fromRGB(15, 15, 22)
LogoText.Font = Enum.Font.GothamBlack
LogoText.TextSize = 16
LogoText.Parent = LogoBadge

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -135, 0, 20)
TitleLbl.Position = UDim2.fromOffset(48, 6)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "KATSKUKO HUB"
TitleLbl.TextColor3 = Color3.new(1, 1, 1)
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = TopBar

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -135, 0, 14)
StatusLbl.Position = UDim2.fromOffset(48, 26)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "v0.6 • STEAL A BRAINROT"
StatusLbl.TextColor3 = GetTheme().Accent
StatusLbl.Font = Enum.Font.GothamBold
StatusLbl.TextSize = 9
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.Parent = TopBar
table.insert(ThemeRegistry.Accents, StatusLbl)

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(30, 30)
Minimize.Position = UDim2.new(1, -70, 0, 9)
Minimize.Text = "—"
Minimize.TextSize = 14
Minimize.Font = Enum.Font.GothamBold
Minimize.TextColor3 = Color3.new(1, 1, 1)
Minimize.BackgroundColor3 = Color3.fromRGB(36, 39, 52)
Minimize.Parent = TopBar
Instance.new("UICorner", Minimize).CornerRadius = UDim.new(0, 8)

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(30, 30)
Close.Position = UDim2.new(1, -36, 0, 9)
Close.Text = "×"
Close.TextSize = 20
Close.Font = Enum.Font.GothamBold
Close.TextColor3 = Color3.new(1, 1, 1)
Close.BackgroundColor3 = Color3.fromRGB(68, 32, 42)
Close.Parent = TopBar
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 8)

Minimize.MouseButton1Click:Connect(function()
	Main.Visible = false
	TogglePill.Visible = true
end)

TogglePill.MouseButton1Click:Connect(function()
	TogglePill.Visible = false
	Main.Visible = true
	Main.Size = UDim2.fromOffset(365, 380)
	Tween(Main, { Size = UDim2.fromOffset(365, 425) }, 0.18)
end)

local function ClearWaypointVisuals()
	pcall(function() if WaypointMarker then WaypointMarker:Destroy() WaypointMarker = nil end end)
	pcall(function() if WaypointBeam then WaypointBeam:Destroy() WaypointBeam = nil end end)
end

local function CleanupAll()
	IsRunning = false
	StopFlight()
	ClearHighlights()
	ClearWaypointVisuals()
	for _, conn in ipairs(Connections) do
		pcall(function()
			if conn and conn.Connected then conn:Disconnect() end
		end)
	end
	table.clear(Connections)
	pcall(function()
		if Gui and Gui.Parent then Gui:Destroy() end
	end)
end

_G.KATSKUKO_HUB_CLEANUP = CleanupAll

Close.MouseButton1Click:Connect(function()
	CleanupAll()
	_G.KATSKUKO_HUB_CLEANUP = nil
end)

-- Контейнер вкладок (5 вкладок)
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -52)
Content.Position = UDim2.fromOffset(0, 52)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Tabs = { "MAIN", "BRAINROTS", "TELEPORT", "BASE", "THEMES" }
local TabButtons = {}
local Pages = {}
local ActiveTab = "MAIN"

local function UpdateTabVisuals()
	local th = GetTheme()
	for name, btn in pairs(TabButtons) do
		local isSelected = (name == ActiveTab)
		Tween(btn, {
			BackgroundColor3 = isSelected and th.Accent or th.Card,
			TextColor3 = isSelected and Color3.fromRGB(14, 15, 20) or Color3.new(1, 1, 1)
		}, 0.15)
	end
end

for i, name in ipairs(Tabs) do
	local tab = Instance.new("TextButton")
	tab.Size = UDim2.fromOffset(66, 26)
	tab.Position = UDim2.fromOffset(10 + (i - 1) * 70, 2)
	tab.Text = name
	tab.TextSize = 9
	tab.Font = Enum.Font.GothamBold
	tab.TextColor3 = Color3.new(1, 1, 1)
	tab.BackgroundColor3 = GetTheme().Card
	tab.AutoButtonColor = false
	tab.Parent = Content
	Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 7)

	TabButtons[name] = tab

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -16, 1, -38)
	page.Position = UDim2.fromOffset(8, 34)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = GetTheme().Accent
	page.Visible = (i == 1)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.fromOffset(0, 0)
	page.Parent = Content
	table.insert(ThemeRegistry.Accents, page)

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 7)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.PaddingLeft = UDim.new(0, 4)
	pad.PaddingRight = UDim.new(0, 4)
	pad.Parent = page

	Pages[name] = page

	tab.MouseButton1Click:Connect(function()
		if ActiveTab == name then return end
		ActiveTab = name
		for pName, p in pairs(Pages) do
			p.Visible = (pName == name)
		end
		page.CanvasPosition = Vector2.new(0, 0)
		UpdateTabVisuals()
	end)
end

-- ==========================================
-- UI КОНСТРУКТОРЫ
-- ==========================================
local function CreateSectionLabel(parent, text, order)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 20)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = GetTheme().Accent
	l.Font = Enum.Font.GothamBold
	l.TextSize = 10
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.LayoutOrder = order or 0
	l.Parent = parent
	table.insert(ThemeRegistry.Accents, l)
	return l
end

local function CreateInfoCard(parent, titleText, valueText, order)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 44)
	card.BackgroundColor3 = GetTheme().Card
	card.BorderSizePixel = 0
	card.LayoutOrder = order or 0
	card.Parent = parent
	table.insert(ThemeRegistry.Cards, card)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local strip = Instance.new("Frame")
	strip.Size = UDim2.new(0, 3, 1, -12)
	strip.Position = UDim2.fromOffset(5, 6)
	strip.BackgroundColor3 = GetTheme().Accent
	strip.BorderSizePixel = 0
	strip.Parent = card
	table.insert(ThemeRegistry.Accents, strip)
	Instance.new("UICorner", strip).CornerRadius = UDim.new(1, 0)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -22, 0, 16)
	t.Position = UDim2.fromOffset(14, 5)
	t.BackgroundTransparency = 1
	t.Text = titleText
	t.TextColor3 = Color3.fromRGB(165, 172, 190)
	t.Font = Enum.Font.GothamSemibold
	t.TextSize = 10
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = card

	local v = Instance.new("TextLabel")
	v.Size = UDim2.new(1, -22, 0, 19)
	v.Position = UDim2.fromOffset(14, 21)
	v.BackgroundTransparency = 1
	v.Text = valueText
	v.TextColor3 = Color3.new(1, 1, 1)
	v.Font = Enum.Font.GothamBold
	v.TextSize = 12
	v.TextXAlignment = Enum.TextXAlignment.Left
	v.TextTruncate = Enum.TextTruncate.AtEnd
	v.Parent = card

	return card, v, t
end

local function CreateButton(parent, text, order, callback)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 35)
	b.BackgroundColor3 = GetTheme().Card
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = text
	b.TextSize = 11
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = false
	b.LayoutOrder = order or 0
	b.Parent = parent
	table.insert(ThemeRegistry.Cards, b)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = GetTheme().Accent
	bStroke.Transparency = 0.65
	bStroke.Thickness = 1
	bStroke.Parent = b
	table.insert(ThemeRegistry.Strokes, bStroke)

	b.MouseButton1Click:Connect(function()
		Tween(b, { BackgroundColor3 = GetTheme().Accent }, 0.08)
		task.delay(0.12, function()
			if b and b.Parent then
				Tween(b, { BackgroundColor3 = GetTheme().Card }, 0.15)
			end
		end)
		if callback then callback(b) end
	end)
	return b
end

local function CreateToggle(parent, text, defaultState, order, callback)
	local state = defaultState
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundColor3 = GetTheme().Card
	row.Text = ""
	row.AutoButtonColor = false
	row.LayoutOrder = order or 0
	row.Parent = parent
	table.insert(ThemeRegistry.Cards, row)
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -68, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local pill = Instance.new("Frame")
	pill.Size = UDim2.fromOffset(44, 22)
	pill.Position = UDim2.new(1, -54, 0.5, -11)
	pill.BackgroundColor3 = state and GetTheme().Accent or Color3.fromRGB(52, 55, 70)
	pill.BorderSizePixel = 0
	pill.Parent = row
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(16, 16)
	knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function Render(instant)
		local targetColor = state and GetTheme().Accent or Color3.fromRGB(52, 55, 70)
		local targetPos = state and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3)
		if instant then
			pill.BackgroundColor3 = targetColor
			knob.Position = targetPos
		else
			Tween(pill, { BackgroundColor3 = targetColor }, 0.16)
			Tween(knob, { Position = targetPos }, 0.16)
		end
	end

	table.insert(ThemeRegistry.Toggles, function() Render(true) end)

	row.MouseButton1Click:Connect(function()
		state = not state
		Render(false)
		if callback then callback(state) end
	end)
	return row
end

local function ApplyTheme(themeName)
	if not Themes[themeName] then return end
	Settings.Theme = themeName
	local th = GetTheme()

	for _, obj in ipairs(ThemeRegistry.Backgrounds) do
		if obj and obj.Parent then obj.BackgroundColor3 = th.Bg end
	end
	for _, obj in ipairs(ThemeRegistry.Cards) do
		if obj and obj.Parent then obj.BackgroundColor3 = th.Card end
	end
	for _, st in ipairs(ThemeRegistry.Strokes) do
		if st and st.Parent then st.Color = th.Accent end
	end
	for _, acc in ipairs(ThemeRegistry.Accents) do
		if acc and acc.Parent then
			if acc:IsA("ScrollingFrame") then
				acc.ScrollBarImageColor3 = th.Accent
			elseif acc:IsA("TextLabel") then
				acc.TextColor3 = th.Accent
			elseif acc:IsA("Frame") then
				acc.BackgroundColor3 = th.Accent
			end
		end
	end
	for _, refreshToggle in ipairs(ThemeRegistry.Toggles) do
		pcall(refreshToggle)
	end
	if WaypointMarker then WaypointMarker.Color = th.Accent end
	if WaypointBeam then WaypointBeam.Color = ColorSequence.new(th.Accent) end

	UpdateTabVisuals()
	SaveSettings()
end

-- ==========================================
-- ПЛАВНЫЙ ТЕЛЕПОРТ (GLIDE БЕЗ РЕЗКИХ РЫВКОВ)
-- ==========================================
local function GlideToPosition(targetVec3, labelName)
	local char = Player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if not hrp or not hum then
		Notify("Ошибка", "Персонаж не найден")
		return
	end

	StopFlight()

	local startPos = hrp.Position
	local distance = (targetVec3 - startPos).Magnitude
	if distance < 3 then
		Notify("На месте", "Вы уже рядом с целью")
		return
	end

	local speed = math.clamp(Settings.FlightSpeed or 55, 25, 110)
	local duration = math.clamp(distance / speed, 0.25, 18)

	local elevatedTarget = Vector3.new(targetVec3.X, targetVec3.Y + 3, targetVec3.Z)
	local targetCFrame = CFrame.new(elevatedTarget) * (hrp.CFrame - hrp.CFrame.Position)

	hum.PlatformStand = true
	hrp.AssemblyLinearVelocity = Vector3.zero

	Notify("Перемещение", string.format("Полёт к «%s» (%d studs, ~%.1f сек.)", labelName or "точке", math.floor(distance), duration))

	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
	ActiveFlightTween = TweenService:Create(hrp, tweenInfo, { CFrame = targetCFrame })
	ActiveFlightTween:Play()

	ActiveFlightTween.Completed:Connect(function(playbackState)
		ActiveFlightTween = nil
		if hum and hum.Parent then hum.PlatformStand = false end
		if hrp and hrp.Parent then hrp.AssemblyLinearVelocity = Vector3.zero end
		if playbackState == Enum.PlaybackState.Completed then
			Notify("Готово", "Прибытие: " .. (labelName or "точка"))
		end
	end)
end

-- ==========================================
-- ВКЛАДКА 1: MAIN
-- ==========================================
CreateSectionLabel(Pages.MAIN, "СТАТУС СИСТЕМЫ", 1)
local _, PlayerInfoVal = CreateInfoCard(Pages.MAIN, "Игрок / Текущая тема", Player.DisplayName .. " • " .. Settings.Theme, 2)

CreateSectionLabel(Pages.MAIN, "НАСТРОЙКИ", 3)

CreateToggle(Pages.MAIN, "Уведомления о событиях", Settings.Notifications, 4, function(val)
	Settings.Notifications = val
	SaveSettings()
end)

CreateToggle(Pages.MAIN, "Компактный режим (для малых экранов)", Settings.CompactMode, 5, function(val)
	Settings.CompactMode = val
	UpdateMobileScale()
	SaveSettings()
end)

CreateSectionLabel(Pages.MAIN, "БЫСТРЫЕ ДЕЙСТВИЯ", 6)

CreateButton(Pages.MAIN, "Переродить персонажа (Respawn)", 7, function()
	local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		hum.Health = 0
		Notify("Персонаж", "Выполнен респавн персонажа")
	end
end)

CreateButton(Pages.MAIN, "Вернуть окно в центр экрана", 8, function()
	Tween(Main, { Position = UDim2.new(0.5, -182, 0.5, -212) }, 0.2)
end)

-- ==========================================
-- ВКЛАДКА 2: BRAINROT FINDER (3-УРОВНЕВЫЙ ПОИСК)
-- ==========================================
local RarityCategories = {
	"Brainrot God",
	"Secret",
	"Mythic",
	"Legendary",
	"Epic",
	"Diamond",
	"Rainbow",
	"Lucky Blocks"
}

local RarityKeywords = {
	["Brainrot God"] = { "brainrot god", "бог брейнрот", "бог брейнрота" },
	["Secret"]       = { "secret", "секрет", "секретный" },
	["Mythic"]       = { "mythic", "мифический", "мифик" },
	["Legendary"]    = { "legendary", "легендарный", "легендарка" },
	["Epic"]         = { "epic", "эпический", "эпик" },
	["Diamond"]      = { "diamond", "бриллиант", "алмазный" },
	["Rainbow"]      = { "rainbow", "радужный", "радуга" },
	["Lucky Blocks"] = { "lucky block", "лаки блок", "удачный блок" }
}

local function CleanStr(str)
	return tostring(str or ""):gsub("<[^>]+>", ""):gsub("%s+", " "):lower()
end

local function ResolveWorldPart(inst)
	local curr = inst
	while curr and curr ~= Workspace and curr ~= game do
		if curr:IsA("BasePart") then return curr end
		if curr:IsA("Attachment") and curr.Parent and curr.Parent:IsA("BasePart") then
			return curr.Parent
		end
		if curr:IsA("Model") then
			return curr.PrimaryPart or curr:FindFirstChildWhichIsA("BasePart", true)
		end
		if (curr:IsA("BillboardGui") or curr:IsA("SurfaceGui")) and curr.Adornee then
			if curr.Adornee:IsA("BasePart") then return curr.Adornee end
			if curr.Adornee:IsA("Attachment") and curr.Adornee.Parent:IsA("BasePart") then
				return curr.Adornee.Parent
			end
			if curr.Adornee:IsA("Model") then
				return curr.Adornee.PrimaryPart or curr.Adornee:FindFirstChildWhichIsA("BasePart", true)
			end
		end
		curr = curr.Parent
	end
	return nil
end

local function ResolveModel(part)
	if not part then return nil end
	local model = part:FindFirstAncestorOfClass("Model")
	if model and model ~= Workspace and not Players:GetPlayerFromCharacter(model) then
		return model
	end
	return part
end

CreateSectionLabel(Pages.BRAINROTS, "КАТЕГОРИЯ РЕДКОСТИ", 1)
local _, SelectedCatVal = CreateInfoCard(Pages.BRAINROTS, "Активный фильтр", Settings.SelectedRarity, 2)

local CatGrid = Instance.new("Frame")
CatGrid.Size = UDim2.new(1, 0, 0, 126)
CatGrid.BackgroundTransparency = 1
CatGrid.LayoutOrder = 3
CatGrid.Parent = Pages.BRAINROTS

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.485, 0, 0, 27)
GridLayout.CellPadding = UDim2.fromOffset(6, 5)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = CatGrid

local CatButtons = {}
local ScanBrainrots

local function RefreshCategoryButtons()
	local th = GetTheme()
	for rName, btn in pairs(CatButtons) do
		local active = (rName == Settings.SelectedRarity)
		btn.BackgroundColor3 = active and th.Accent or th.Card
		btn.TextColor3 = active and Color3.fromRGB(14, 15, 20) or Color3.new(1, 1, 1)
	end
end

for idx, rarity in ipairs(RarityCategories) do
	local cBtn = Instance.new("TextButton")
	cBtn.Text = rarity
	cBtn.Font = Enum.Font.GothamBold
	cBtn.TextSize = 10
	cBtn.BackgroundColor3 = GetTheme().Card
	cBtn.TextColor3 = Color3.new(1, 1, 1)
	cBtn.AutoButtonColor = false
	cBtn.LayoutOrder = idx
	cBtn.Parent = CatGrid
	Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 6)
	CatButtons[rarity] = cBtn

	cBtn.MouseButton1Click:Connect(function()
		Settings.SelectedRarity = rarity
		SelectedCatVal.Text = rarity
		RefreshCategoryButtons()
		SaveSettings()
		if ScanBrainrots then ScanBrainrots(false) end
	end)
end

CreateToggle(Pages.BRAINROTS, "Подсветка найденных (Highlight)", Settings.HighlightTargets, 4, function(val)
	Settings.HighlightTargets = val
	SaveSettings()
	if not val then ClearHighlights() elseif ScanBrainrots then ScanBrainrots(false) end
end)

CreateToggle(Pages.BRAINROTS, "Автообновление каждые 3 сек.", Settings.AutoScan, 5, function(val)
	Settings.AutoScan = val
	SaveSettings()
end)

CreateButton(Pages.BRAINROTS, "Сканировать карту сейчас", 6, function()
	if ScanBrainrots then ScanBrainrots(true) end
end)

CreateSectionLabel(Pages.BRAINROTS, "СПИСОК НАЙДЕННЫХ", 7)

local ResultsContainer = Instance.new("Frame")
ResultsContainer.Size = UDim2.new(1, 0, 0, 40)
ResultsContainer.AutomaticSize = Enum.AutomaticSize.Y
ResultsContainer.BackgroundTransparency = 1
ResultsContainer.LayoutOrder = 8
ResultsContainer.Parent = Pages.BRAINROTS

local ResLayout = Instance.new("UIListLayout")
ResLayout.Padding = UDim.new(0, 5)
ResLayout.SortOrder = Enum.SortOrder.LayoutOrder
ResLayout.Parent = ResultsContainer

local function RenderResultItem(title, subtitle, targetPart, order)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 46)
	row.BackgroundColor3 = GetTheme().Card
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = ResultsContainer
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -132, 0, 18)
	t.Position = UDim2.fromOffset(10, 5)
	t.BackgroundTransparency = 1
	t.Text = title
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 11
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = row

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -132, 0, 16)
	sub.Position = UDim2.fromOffset(10, 24)
	sub.BackgroundTransparency = 1
	sub.Text = subtitle
	sub.TextColor3 = Color3.fromRGB(165, 172, 190)
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 10
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextTruncate = Enum.TextTruncate.AtEnd
	sub.Parent = row

	if targetPart then
		local markBtn = Instance.new("TextButton")
		markBtn.Size = UDim2.fromOffset(54, 26)
		markBtn.Position = UDim2.new(1, -118, 0.5, -13)
		markBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 64)
		markBtn.Text = "Метка"
		markBtn.TextColor3 = Color3.new(1, 1, 1)
		markBtn.Font = Enum.Font.GothamBold
		markBtn.TextSize = 10
		markBtn.Parent = row
		Instance.new("UICorner", markBtn).CornerRadius = UDim.new(0, 6)

		markBtn.MouseButton1Click:Connect(function()
			local model = ResolveModel(targetPart)
			if model and model.Parent then
				ClearHighlights()
				local hl = Instance.new("Highlight")
				hl.FillColor = GetTheme().Accent
				hl.OutlineColor = Color3.new(1, 1, 1)
				hl.FillTransparency = 0.4
				hl.Adornee = model
				hl.Parent = Gui
				table.insert(ActiveHighlights, hl)
				Notify("Метка", "Цель подсвечена на карте")
			else
				Notify("Недоступно", "Объект больше не существует")
			end
		end)

		local goBtn = Instance.new("TextButton")
		goBtn.Size = UDim2.fromOffset(54, 26)
		goBtn.Position = UDim2.new(1, -60, 0.5, -13)
		goBtn.BackgroundColor3 = GetTheme().Accent
		goBtn.Text = "К цели"
		goBtn.TextColor3 = Color3.fromRGB(14, 15, 20)
		goBtn.Font = Enum.Font.GothamBold
		goBtn.TextSize = 10
		goBtn.Parent = row
		Instance.new("UICorner", goBtn).CornerRadius = UDim.new(0, 6)

		goBtn.MouseButton1Click:Connect(function()
			if targetPart and targetPart.Parent then
				GlideToPosition(targetPart.Position, title)
			else
				Notify("Недоступно", "Объект уже исчез")
			end
		end)
	end
end

ScanBrainrots = function(manualClick)
	if not IsRunning then return end
	for _, child in ipairs(ResultsContainer:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
	ClearHighlights()

	local keywords = RarityKeywords[Settings.SelectedRarity] or {}
	local found = {}
	local seenEntities = {}
	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	local function MatchKeywords(rawStr)
		local clean = CleanStr(rawStr)
		if clean == "" then return false end
		for _, kw in ipairs(keywords) do
			if clean:find(kw, 1, true) then
				return true
			end
		end
		return false
	end

	local containers = { Workspace, PlayerGui }
	for _, root in ipairs(containers) do
		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsDescendantOf(Gui) then continue end

			local isMatch = false
			local extraText = ""

			if desc:IsA("TextLabel") or desc:IsA("TextButton") then
				if MatchKeywords(desc.Text) then
					isMatch = true
					local guiParent = desc:FindFirstAncestorWhichIsA("LayerCollector")
					if guiParent then
						local parts = {}
						for _, sib in ipairs(guiParent:GetDescendants()) do
							if sib:IsA("TextLabel") and sib ~= desc and sib.Text ~= "" then
								local s = sib.Text:gsub("<[^>]+>", "")
								if #s > 0 and #s < 35 and not MatchKeywords(s) then
									table.insert(parts, s)
								end
							end
						end
						extraText = table.concat(parts, " • ")
					end
				end
			elseif desc:IsA("Model") or desc:IsA("BasePart") then
				local rAttr = desc:GetAttribute("Rarity") or desc:GetAttribute("Tier") or desc:GetAttribute("Mutation")
				if rAttr and MatchKeywords(tostring(rAttr)) then
					isMatch = true
				elseif MatchKeywords(desc.Name) then
					isMatch = true
				end
			end

			if isMatch then
				local part = ResolveWorldPart(desc)
				if part then
					local entity = ResolveModel(part)
					local key = entity or part
					if not seenEntities[key] then
						seenEntities[key] = true
						local dist = hrp and math.floor((hrp.Position - part.Position).Magnitude) or 99999
						table.insert(found, {
							rarity = Settings.SelectedRarity,
							details = extraText,
							part = part,
							entity = entity,
							dist = dist
						})
					end
				end
			end
		end
	end

	table.sort(found, function(a, b) return a.dist < b.dist end)

	if #found == 0 then
		RenderResultItem(
			"Ничего не найдено",
			"В зоне загрузки нет объектов «" .. Settings.SelectedRarity .. "»",
			nil,
			1
		)
		if manualClick then
			Notify("Поиск", "По категории " .. Settings.SelectedRarity .. " совпадений нет")
		end
		return
	end

	for idx, item in ipairs(found) do
		local distStr = (item.dist < 99999) and (item.dist .. " studs") or ""
		local subStr = (item.details ~= "" and (item.details .. " | ") or "") .. distStr
		RenderResultItem(item.rarity .. " #" .. idx, subStr, item.part, idx)

		if Settings.HighlightTargets and item.entity then
			local hl = Instance.new("Highlight")
			hl.FillColor = GetTheme().Accent
			hl.OutlineColor = Color3.new(1, 1, 1)
			hl.FillTransparency = 0.5
			hl.Adornee = item.entity
			hl.Parent = Gui
			table.insert(ActiveHighlights, hl)
		end
	end

	if manualClick then
		Notify("Найдено целей: " .. tostring(#found), "Категория: " .. Settings.SelectedRarity)
	end
end

-- ==========================================
-- ВКЛАДКА 3: TELEPORT (ТОЧКИ И ПЛАВНЫЙ ПОЛЁТ)
-- ==========================================
CreateSectionLabel(Pages.TELEPORT, "СОХРАНЁННАЯ ТОЧКА (WAYPOINT)", 1)

local function FormatWaypointText()
	if Settings.Waypoint then
		return string.format("X: %d | Y: %d | Z: %d", math.floor(Settings.Waypoint.x), math.floor(Settings.Waypoint.y), math.floor(Settings.Waypoint.z))
	end
	return "Точка не установлена"
end

local _, WaypointInfoVal = CreateInfoCard(Pages.TELEPORT, "Координаты точки", FormatWaypointText(), 2)
local _, SpeedInfoVal = CreateInfoCard(Pages.TELEPORT, "Скорость плавного полёта", tostring(Settings.FlightSpeed) .. " studs/sec", 3)

local function RefreshWaypointMarker()
	ClearWaypointVisuals()
	if not Settings.Waypoint or not IsRunning then return end

	local pos = Vector3.new(Settings.Waypoint.x, Settings.Waypoint.y, Settings.Waypoint.z)

	local part = Instance.new("Part")
	part.Name = "KatsukoWaypointMarker"
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(0.4, 5, 5)
	part.CFrame = CFrame.new(pos - Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, 0, math.rad(90))
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.Neon
	part.Color = GetTheme().Accent
	part.Transparency = 0.35
	part.Parent = Workspace
	WaypointMarker = part
end

RefreshWaypointMarker()

CreateButton(Pages.TELEPORT, "Создать точку здесь (Save Waypoint)", 4, function()
	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		Notify("Ошибка", "Персонаж не загружен")
		return
	end
	local p = hrp.Position
	Settings.Waypoint = { x = p.X, y = p.Y, z = p.Z }
	SaveSettings()
	WaypointInfoVal.Text = FormatWaypointText()
	RefreshWaypointMarker()
	Notify("Точка сохранена", FormatWaypointText())
end)

CreateButton(Pages.TELEPORT, "Плавно ТП на точку (Без рывка)", 5, function()
	if not Settings.Waypoint then
		Notify("Нет точки", "Сначала нажми «Создать точку здесь»")
		return
	end
	local target = Vector3.new(Settings.Waypoint.x, Settings.Waypoint.y, Settings.Waypoint.z)
	GlideToPosition(target, "Сохранённая точка")
end)

CreateButton(Pages.TELEPORT, "Плавно ТП к своей базе", 6, function()
	if LastKnownBasePart and LastKnownBasePart.Parent then
		GlideToPosition(LastKnownBasePart.Position, "Ваша база")
	else
		Notify("Недоступно", "Координаты вашей базы пока не найдены")
	end
end)

CreateButton(Pages.TELEPORT, "Остановить перемещение (Стоп)", 7, function()
	StopFlight()
	Notify("Стоп", "Перемещение остановлено")
end)

local SpeedRow = Instance.new("Frame")
SpeedRow.Size = UDim2.new(1, 0, 0, 34)
SpeedRow.BackgroundTransparency = 1
SpeedRow.LayoutOrder = 8
SpeedRow.Parent = Pages.TELEPORT

local SlowerBtn = Instance.new("TextButton")
SlowerBtn.Size = UDim2.new(0.485, 0, 1, 0)
SlowerBtn.BackgroundColor3 = GetTheme().Card
SlowerBtn.Text = "- Скорость (безопаснее)"
SlowerBtn.TextColor3 = Color3.new(1, 1, 1)
SlowerBtn.Font = Enum.Font.GothamBold
SlowerBtn.TextSize = 10
SlowerBtn.Parent = SpeedRow
Instance.new("UICorner", SlowerBtn).CornerRadius = UDim.new(0, 8)
table.insert(ThemeRegistry.Cards, SlowerBtn)

local FasterBtn = Instance.new("TextButton")
FasterBtn.Size = UDim2.new(0.485, 0, 1, 0)
FasterBtn.Position = UDim2.new(0.515, 0, 0, 0)
FasterBtn.BackgroundColor3 = GetTheme().Card
FasterBtn.Text = "+ Скорость (быстрее)"
FasterBtn.TextColor3 = Color3.new(1, 1, 1)
FasterBtn.Font = Enum.Font.GothamBold
FasterBtn.TextSize = 10
FasterBtn.Parent = SpeedRow
Instance.new("UICorner", FasterBtn).CornerRadius = UDim.new(0, 8)
table.insert(ThemeRegistry.Cards, FasterBtn)

SlowerBtn.MouseButton1Click:Connect(function()
	Settings.FlightSpeed = math.clamp((Settings.FlightSpeed or 55) - 10, 25, 110)
	SpeedInfoVal.Text = tostring(Settings.FlightSpeed) .. " studs/sec"
	SaveSettings()
end)

FasterBtn.MouseButton1Click:Connect(function()
	Settings.FlightSpeed = math.clamp((Settings.FlightSpeed or 55) + 10, 25, 110)
	SpeedInfoVal.Text = tostring(Settings.FlightSpeed) .. " studs/sec"
	SaveSettings()
end)

-- ==========================================
-- ВКЛАДКА 4: BASE ASSISTANT
-- ==========================================
CreateSectionLabel(Pages.BASE, "СОСТОЯНИЕ ВАШЕЙ БАЗЫ", 1)

local _, BaseStatusVal = CreateInfoCard(Pages.BASE, "Статус блокировки", "Недоступно", 2)
local _, BaseTimerVal  = CreateInfoCard(Pages.BASE, "Таймер до открытия (реальный)", "Недоступно", 3)
local _, BaseDistVal   = CreateInfoCard(Pages.BASE, "Дистанция до базы", "Недоступно", 4)

local LastTimerSeconds = nil
local AlertedUnlock = false

local function ReadRealBaseData()
	local myName = Player.Name:lower()
	local myDisplay = Player.DisplayName:lower()
	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	local candidateRoots = {}
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj:IsA("Model") or obj:IsA("Folder") then
			local ownerAttr = tostring(obj:GetAttribute("Owner") or obj:GetAttribute("Player") or ""):lower()
			local objName = obj.Name:lower()
			if ownerAttr == myName or ownerAttr == myDisplay or objName:find(myName, 1, true) then
				table.insert(candidateRoots, obj)
			end
		end
	end

	if #candidateRoots == 0 then
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("TextLabel") then
				local txt = CleanStr(desc.Text)
				if txt:find(myName, 1, true) or txt:find(myDisplay, 1, true) then
					local rootModel = desc:FindFirstAncestorOfClass("Model")
					if rootModel and rootModel ~= Workspace and not Players:GetPlayerFromCharacter(rootModel) then
						table.insert(candidateRoots, rootModel)
						break
					end
				end
			end
		end
	end

	for _, root in ipairs(candidateRoots) do
		local basePart = ResolveWorldPart(root)
		if basePart then LastKnownBasePart = basePart end

		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsA("TextLabel") then
				local txt = CleanStr(desc.Text)
				local secs = txt:match("locked:%s*(%d+)s")
					or txt:match("заблокировано:%s*(%d+)s")
					or txt:match("заблокировано:%s*(%d+)%s*сек")

				if secs then
					return { found = true, locked = true, seconds = tonumber(secs), part = basePart }
				elseif txt:find("unlocked", 1, true) or txt:find("открыто", 1, true) or txt:find("разблокировано", 1, true) then
					return { found = true, locked = false, seconds = 0, part = basePart }
				end
			end
		end

		if basePart then
			return { found = true, locked = nil, seconds = nil, part = basePart }
		end
	end

	if hrp then
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("TextLabel") then
				local txt = CleanStr(desc.Text)
				local secs = txt:match("locked:%s*(%d+)s") or txt:match("заблокировано:%s*(%d+)s")
				if secs then
					local p = ResolveWorldPart(desc)
					if p and (p.Position - hrp.Position).Magnitude <= 95 then
						LastKnownBasePart = p
						return { found = true, locked = true, seconds = tonumber(secs), part = p }
					end
				end
			end
		end
	end

	return { found = false }
end

local function UpdateBaseUI()
	if not IsRunning then return end
	local info = ReadRealBaseData()
	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	if not info.found then
		BaseStatusVal.Text = "Недоступно (подойдите ближе к базе)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(200, 200, 210)
		BaseTimerVal.Text = "Недоступно"
		BaseDistVal.Text = "Недоступно"
		return
	end

	if info.part and hrp then
		BaseDistVal.Text = tostring(math.floor((hrp.Position - info.part.Position).Magnitude)) .. " studs"
	else
		BaseDistVal.Text = "Недоступно"
	end

	if info.locked == true and info.seconds then
		BaseStatusVal.Text = "ЗАБЛОКИРОВАНО"
		BaseStatusVal.TextColor3 = Color3.fromRGB(255, 95, 105)
		BaseTimerVal.Text = tostring(info.seconds) .. " сек."

		if Settings.BaseAlerts and info.seconds <= 10 and info.seconds > 0 and not AlertedUnlock then
			AlertedUnlock = true
			Notify("База скоро откроется", "Осталось " .. tostring(info.seconds) .. " сек.!")
		elseif info.seconds > 15 then
			AlertedUnlock = false
		end
		LastTimerSeconds = info.seconds
	elseif info.locked == false then
		BaseStatusVal.Text = "ОТКРЫТО"
		BaseStatusVal.TextColor3 = Color3.fromRGB(85, 235, 130)
		BaseTimerVal.Text = "0 сек."
		if Settings.BaseAlerts and LastTimerSeconds and LastTimerSeconds > 0 and not AlertedUnlock then
			AlertedUnlock = true
			Notify("База открыта", "Защита базы закончилась!")
		end
		LastTimerSeconds = 0
	else
		BaseStatusVal.Text = "База найдена (таймер не виден)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(240, 200, 90)
		BaseTimerVal.Text = "Недоступно"
	end
end

CreateToggle(Pages.BASE, "Уведомлять за 10 сек. до открытия", Settings.BaseAlerts, 5, function(val)
	Settings.BaseAlerts = val
	SaveSettings()
end)

CreateButton(Pages.BASE, "Показать луч к своей базе (Beam)", 6, function()
	local part = LastKnownBasePart
	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	if not part or not part.Parent or not hrp then
		Notify("Недоступно", "Сначала подойдите к своей базе для привязки")
		return
	end

	for _, old in ipairs(hrp:GetChildren()) do
		if old.Name == "KatsukoBaseBeam" or old.Name == "KatsukoBaseAtt0" then old:Destroy() end
	end
	for _, old in ipairs(part:GetChildren()) do
		if old.Name == "KatsukoBaseAtt1" then old:Destroy() end
	end

	local a0 = Instance.new("Attachment")
	a0.Name = "KatsukoBaseAtt0"
	a0.Parent = hrp

	local a1 = Instance.new("Attachment")
	a1.Name = "KatsukoBaseAtt1"
	a1.Parent = part

	local beam = Instance.new("Beam")
	beam.Name = "KatsukoBaseBeam"
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Width0 = 0.65
	beam.Width1 = 0.65
	beam.FaceCamera = true
	beam.Color = ColorSequence.new(GetTheme().Accent)
	beam.Parent = hrp

	Notify("Навигация", "Луч к базе включён на 15 сек.")
	task.delay(15, function()
		pcall(function() if beam then beam:Destroy() end end)
		pcall(function() if a0 then a0:Destroy() end end)
		pcall(function() if a1 then a1:Destroy() end end)
	end)
end)

-- ==========================================
-- ВКЛАДКА 5: THEMES (9 ТЕМ)
-- ==========================================
CreateSectionLabel(Pages.THEMES, "ОФОРМЛЕНИЕ ИНТЕРФЕЙСА", 1)

for idx, tName in ipairs(ThemeOrder) do
	local tData = Themes[tName]
	local btn = CreateButton(Pages.THEMES, tName, idx + 1, function()
		ApplyTheme(tName)
		PlayerInfoVal.Text = Player.DisplayName .. " • " .. tName
		Notify("Тема", "Выбрана: " .. tName)
	end)

	local previewDot = Instance.new("Frame")
	previewDot.Size = UDim2.fromOffset(14, 14)
	previewDot.Position = UDim2.new(1, -24, 0.5, -7)
	previewDot.BackgroundColor3 = tData.Accent
	previewDot.BorderSizePixel = 0
	previewDot.Parent = btn
	Instance.new("UICorner", previewDot).CornerRadius = UDim.new(1, 0)
end

-- ==========================================
-- ПЕРЕТАСКИВАНИЕ ОКНА (ТОЛЬКО ЗА TOPBAR)
-- ==========================================
local dragging = false
local dragInput = nil
local dragStart = nil
local startPos = nil

TrackConn(TopBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragInput = input
		dragStart = input.Position
		startPos = Main.Position
	end
end))

TrackConn(UIS.InputChanged:Connect(function(input)
	if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local delta = input.Position - dragStart
		local scale = UIScaleObj.Scale > 0 and UIScaleObj.Scale or 1
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)

		local newX = startPos.X.Offset + (delta.X / scale)
		local newY = startPos.Y.Offset + (delta.Y / scale)

		Main.Position = UDim2.new(
			startPos.X.Scale,
			math.clamp(newX, -vp.X * 0.45, vp.X * 0.45),
			startPos.Y.Scale,
			math.clamp(newY, -vp.Y * 0.45, vp.Y * 0.45)
		)
	end
end))

TrackConn(UIS.InputEnded:Connect(function(input)
	if input == dragInput or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
		dragInput = nil
	end
end))

-- ==========================================
-- ФОНОВЫЙ ЦИКЛ
-- ==========================================
task.spawn(function()
	local tickCount = 0
	while IsRunning and Gui and Gui.Parent do
		tickCount += 1
		pcall(UpdateBaseUI)
		if Settings.AutoScan and (tickCount % 3 == 0) then
			pcall(function() ScanBrainrots(false) end)
		end
		task.wait(1)
	end
end)

ApplyTheme(Settings.Theme)
RefreshCategoryButtons()
UpdateBaseUI()
ScanBrainrots(false)
Notify("KATSKUKO HUB v0.6", "Загружен: Waypoint TP + 3D-поиск")
