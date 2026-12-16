-- KATSKUKO HUB
-- Steal a Brainrot | Delta Android
-- Version 0.5 (Premium Glass & Full Workspace/PlayerGui Parser)

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Полная очистка предыдущей версии при перезапуске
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

-- 9 тем с глубокими градиентами и неоновыми акцентами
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
	["Purple Neon"]  = { Accent = Color3.fromRGB(165, 95, 255),  Grad = Color3.fromRGB(95, 45, 210),  Bg = Color3.fromRGB(13, 14, 20), Card = Color3.fromRGB(24, 26, 36), Header = Color3.fromRGB(20, 21, 30) },
	["Liquid Glass"] = { Accent = Color3.fromRGB(110, 210, 245), Grad = Color3.fromRGB(55, 135, 195), Bg = Color3.fromRGB(14, 20, 26), Card = Color3.fromRGB(22, 32, 42), Header = Color3.fromRGB(18, 26, 35) },
	["Anime Red"]    = { Accent = Color3.fromRGB(255, 75, 90),   Grad = Color3.fromRGB(185, 35, 50),  Bg = Color3.fromRGB(18, 13, 16), Card = Color3.fromRGB(32, 22, 26), Header = Color3.fromRGB(26, 18, 22) },
	["Cyber Matrix"] = { Accent = Color3.fromRGB(60, 240, 125),  Grad = Color3.fromRGB(25, 155, 75),  Bg = Color3.fromRGB(11, 18, 14), Card = Color3.fromRGB(19, 31, 24), Header = Color3.fromRGB(15, 25, 19) },
	["Ice Crystal"]  = { Accent = Color3.fromRGB(120, 225, 255), Grad = Color3.fromRGB(65, 165, 230), Bg = Color3.fromRGB(13, 19, 25), Card = Color3.fromRGB(22, 32, 42), Header = Color3.fromRGB(17, 25, 34) },
	["Kawaii Pink"]  = { Accent = Color3.fromRGB(255, 130, 200), Grad = Color3.fromRGB(210, 75, 150), Bg = Color3.fromRGB(20, 14, 19), Card = Color3.fromRGB(34, 23, 32), Header = Color3.fromRGB(28, 19, 26) },
	["Premium Dark"] = { Accent = Color3.fromRGB(210, 215, 230), Grad = Color3.fromRGB(120, 125, 140),Bg = Color3.fromRGB(12, 12, 15), Card = Color3.fromRGB(23, 23, 28), Header = Color3.fromRGB(18, 18, 22) },
	["Cyber Violet"] = { Accent = Color3.fromRGB(200, 105, 255), Grad = Color3.fromRGB(130, 50, 220), Bg = Color3.fromRGB(16, 12, 22), Card = Color3.fromRGB(28, 21, 38), Header = Color3.fromRGB(22, 17, 30) },
	["Frosted Blue"] = { Accent = Color3.fromRGB(95, 165, 255),  Grad = Color3.fromRGB(45, 105, 215), Bg = Color3.fromRGB(12, 16, 25), Card = Color3.fromRGB(21, 28, 42), Header = Color3.fromRGB(17, 23, 35) }
}

local ConfigFile = "KatsukoHub_SAB_v05.json"
local Settings = {
	Theme = "Purple Neon",
	SelectedRarity = "Brainrot God",
	HighlightTargets = true,
	AutoScan = true,
	BaseAlerts = true,
	CompactMode = false,
	Notifications = true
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
			end
		end
	end)
end

LoadSettings()
if not Themes[Settings.Theme] then
	Settings.Theme = "Purple Neon"
end

local ThemeRegistry = {
	Accents = {},
	AccentBgs = {},
	Backgrounds = {},
	Cards = {},
	Headers = {},
	Strokes = {},
	Toggles = {},
	Gradients = {}
}

local function GetTheme()
	return Themes[Settings.Theme] or Themes["Purple Neon"]
end

local function Tween(obj, props, duration)
	local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- Основной экранный контейнер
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
	local baseScale = math.clamp(math.min(vp.X / 840, vp.Y / 440), 0.78, 1.15)
	UIScaleObj.Scale = Settings.CompactMode and (baseScale * 0.88) or baseScale
end
UpdateMobileScale()
if Workspace.CurrentCamera then
	TrackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateMobileScale))
end

-- Всплывающие уведомления
local NotifyContainer = Instance.new("Frame")
NotifyContainer.Name = "Notifications"
NotifyContainer.Size = UDim2.fromOffset(260, 230)
NotifyContainer.Position = UDim2.new(1, -272, 1, -242)
NotifyContainer.BackgroundTransparency = 1
NotifyContainer.Parent = Gui

local NotifyLayout = Instance.new("UIListLayout")
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifyLayout.Padding = UDim.new(0, 7)
NotifyLayout.Parent = NotifyContainer

local function Notify(title, msg)
	if not Settings.Notifications or not IsRunning then return end
	local th = GetTheme()

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 50)
	card.BackgroundColor3 = th.Bg
	card.BackgroundTransparency = 0.06
	card.BorderSizePixel = 0
	card.Parent = NotifyContainer
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local st = Instance.new("UIStroke")
	st.Color = th.Accent
	st.Thickness = 1.2
	st.Parent = card

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, -12)
	bar.Position = UDim2.fromOffset(6, 6)
	bar.BackgroundColor3 = th.Accent
	bar.BorderSizePixel = 0
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -22, 0, 18)
	tLbl.Position = UDim2.fromOffset(15, 5)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = th.Accent
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 11
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = card

	local mLbl = Instance.new("TextLabel")
	mLbl.Size = UDim2.new(1, -22, 0, 22)
	mLbl.Position = UDim2.fromOffset(15, 22)
	mLbl.BackgroundTransparency = 1
	mLbl.Text = msg
	mLbl.TextColor3 = Color3.fromRGB(235, 238, 248)
	mLbl.Font = Enum.Font.Gotham
	mLbl.TextSize = 10
	mLbl.TextXAlignment = Enum.TextXAlignment.Left
	mLbl.TextTruncate = Enum.TextTruncate.AtEnd
	mLbl.Parent = card

	task.delay(3.0, function()
		if card and card.Parent then
			Tween(card, { BackgroundTransparency = 1 }, 0.25)
			Tween(bar, { BackgroundTransparency = 1 }, 0.25)
			Tween(tLbl, { TextTransparency = 1 }, 0.25)
			Tween(mLbl, { TextTransparency = 1 }, 0.25)
			task.wait(0.26)
			if card and card.Parent then card:Destroy() end
		end
	end)
end

-- Плавающая кнопка-пилюля при сворачивании
local TogglePill = Instance.new("TextButton")
TogglePill.Name = "TogglePill"
TogglePill.Size = UDim2.fromOffset(118, 34)
TogglePill.Position = UDim2.new(0, 14, 0.5, -17)
TogglePill.BackgroundColor3 = GetTheme().Header
TogglePill.Text = "✦ KATSKUKO"
TogglePill.TextColor3 = Color3.new(1, 1, 1)
TogglePill.Font = Enum.Font.GothamBold
TogglePill.TextSize = 11
TogglePill.Visible = false
TogglePill.Parent = Gui
Instance.new("UICorner", TogglePill).CornerRadius = UDim.new(1, 0)

local PillStroke = Instance.new("UIStroke")
PillStroke.Color = GetTheme().Accent
PillStroke.Thickness = 1.5
PillStroke.Parent = TogglePill
table.insert(ThemeRegistry.Headers, TogglePill)
table.insert(ThemeRegistry.Strokes, PillStroke)

-- Главное окно (современный Glass/Neon дизайн)
local Main = Instance.new("Frame")
Main.Name = "MainWindow"
Main.Size = UDim2.fromOffset(360, 425)
Main.Position = UDim2.new(0.5, -180, 0.5, -212)
Main.BackgroundColor3 = GetTheme().Bg
Main.BackgroundTransparency = 0.04
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
table.insert(ThemeRegistry.Backgrounds, Main)

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = GetTheme().Accent
MainStroke.Thickness = 1.6
MainStroke.Parent = Main
table.insert(ThemeRegistry.Strokes, MainStroke)

-- Верхняя акцентная полоска свечения
local TopGlow = Instance.new("Frame")
TopGlow.Size = UDim2.new(1, 0, 0, 3)
TopGlow.BackgroundColor3 = Color3.new(1, 1, 1)
TopGlow.BorderSizePixel = 0
TopGlow.ZIndex = 5
TopGlow.Parent = Main

local TopGrad = Instance.new("UIGradient")
TopGrad.Color = ColorSequence.new(GetTheme().Accent, GetTheme().Grad)
TopGrad.Parent = TopGlow
table.insert(ThemeRegistry.Gradients, TopGrad)

-- Шапка окна (зона перетаскивания)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 50)
TopBar.BackgroundColor3 = GetTheme().Header
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.Parent = Main
table.insert(ThemeRegistry.Headers, TopBar)

-- Иконка-бейдж логотипа
local LogoBadge = Instance.new("Frame")
LogoBadge.Size = UDim2.fromOffset(32, 32)
LogoBadge.Position = UDim2.fromOffset(12, 10)
LogoBadge.BackgroundColor3 = GetTheme().Accent
LogoBadge.BorderSizePixel = 0
LogoBadge.Parent = TopBar
Instance.new("UICorner", LogoBadge).CornerRadius = UDim.new(0, 9)
table.insert(ThemeRegistry.AccentBgs, LogoBadge)

local LogoIcon = Instance.new("TextLabel")
LogoIcon.Size = UDim2.new(1, 0, 1, 0)
LogoIcon.BackgroundTransparency = 1
LogoIcon.Text = "K"
LogoIcon.TextColor3 = Color3.fromRGB(15, 15, 22)
LogoIcon.Font = Enum.Font.GothamBlack
LogoIcon.TextSize = 16
LogoIcon.Parent = LogoBadge

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -145, 0, 20)
TitleLbl.Position = UDim2.fromOffset(52, 8)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "KATSKUKO HUB"
TitleLbl.TextColor3 = Color3.new(1, 1, 1)
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = TopBar

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -145, 0, 14)
StatusLbl.Position = UDim2.fromOffset(52, 28)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "● STEAL A BRAINROT • v0.5"
StatusLbl.TextColor3 = GetTheme().Accent
StatusLbl.Font = Enum.Font.GothamBold
StatusLbl.TextSize = 9
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.Parent = TopBar
table.insert(ThemeRegistry.Accents, StatusLbl)

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(32, 32)
Minimize.Position = UDim2.new(1, -76, 0, 10)
Minimize.Text = "—"
Minimize.TextSize = 14
Minimize.Font = Enum.Font.GothamBold
Minimize.TextColor3 = Color3.fromRGB(220, 225, 235)
Minimize.BackgroundColor3 = GetTheme().Card
Minimize.Parent = TopBar
Instance.new("UICorner", Minimize).CornerRadius = UDim.new(0, 9)
table.insert(ThemeRegistry.Cards, Minimize)

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(32, 32)
Close.Position = UDim2.new(1, -38, 0, 10)
Close.Text = "×"
Close.TextSize = 20
Close.Font = Enum.Font.GothamBold
Close.TextColor3 = Color3.fromRGB(255, 110, 120)
Close.BackgroundColor3 = Color3.fromRGB(48, 24, 32)
Close.Parent = TopBar
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 9)

Minimize.MouseButton1Click:Connect(function()
	Main.Visible = false
	TogglePill.Visible = true
end)

TogglePill.MouseButton1Click:Connect(function()
	TogglePill.Visible = false
	Main.Visible = true
	Main.Size = UDim2.fromOffset(360, 380)
	Tween(Main, { Size = UDim2.fromOffset(360, 425) }, 0.2)
end)

local function CleanupAll()
	IsRunning = false
	ClearHighlights()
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

-- Контейнер навигации и страниц
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -54)
Content.Position = UDim2.fromOffset(0, 54)
Content.BackgroundTransparency = 1
Content.Parent = Main

-- Сегментированная панель вкладок
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 34)
TabBar.Position = UDim2.fromOffset(10, 2)
TabBar.BackgroundColor3 = GetTheme().Header
TabBar.BorderSizePixel = 0
TabBar.Parent = Content
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 10)
table.insert(ThemeRegistry.Headers, TabBar)

local TabBarLayout = Instance.new("UIListLayout")
TabBarLayout.FillDirection = Enum.FillDirection.Horizontal
TabBarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabBarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabBarLayout.Padding = UDim.new(0, 4)
TabBarLayout.Parent = TabBar

local Tabs = { "MAIN", "BRAINROTS", "BASE", "THEMES" }
local TabButtons = {}
local Pages = {}
local ActiveTab = "MAIN"

local function UpdateTabVisuals()
	local th = GetTheme()
	for name, btn in pairs(TabButtons) do
		local isSelected = (name == ActiveTab)
		Tween(btn, {
			BackgroundColor3 = isSelected and th.Accent or th.Header,
			TextColor3 = isSelected and Color3.fromRGB(15, 16, 22) or Color3.fromRGB(185, 192, 210)
		}, 0.18)
	end
end

for i, name in ipairs(Tabs) do
	local tab = Instance.new("TextButton")
	tab.Size = UDim2.new(0.242, 0, 0, 26)
	tab.Text = name
	tab.TextSize = 10
	tab.Font = Enum.Font.GothamBlack
	tab.TextColor3 = Color3.fromRGB(185, 192, 210)
	tab.BackgroundColor3 = GetTheme().Header
	tab.AutoButtonColor = false
	tab.LayoutOrder = i
	tab.Parent = TabBar
	Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 7)

	TabButtons[name] = tab

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -16, 1, -46)
	page.Position = UDim2.fromOffset(8, 42)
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
	layout.Padding = UDim.new(0, 8)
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

-- Конструкторы элементов интерфейса
local function CreateSectionLabel(parent, text, order)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 20)
	l.BackgroundTransparency = 1
	l.Text = "  " .. text
	l.TextColor3 = GetTheme().Accent
	l.Font = Enum.Font.GothamBlack
	l.TextSize = 10
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.LayoutOrder = order or 0
	l.Parent = parent
	table.insert(ThemeRegistry.Accents, l)
	return l
end

local function CreateInfoCard(parent, titleText, valueText, order)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 48)
	card.BackgroundColor3 = GetTheme().Card
	card.BorderSizePixel = 0
	card.LayoutOrder = order or 0
	card.Parent = parent
	table.insert(ThemeRegistry.Cards, card)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local st = Instance.new("UIStroke")
	st.Color = GetTheme().Accent
	st.Transparency = 0.78
	st.Thickness = 1
	st.Parent = card
	table.insert(ThemeRegistry.Strokes, st)

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.new(0, 3, 0, 26)
	accentBar.Position = UDim2.fromOffset(8, 11)
	accentBar.BackgroundColor3 = GetTheme().Accent
	accentBar.BorderSizePixel = 0
	accentBar.Parent = card
	Instance.new("UICorner", accentBar).CornerRadius = UDim.new(1, 0)
	table.insert(ThemeRegistry.AccentBgs, accentBar)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -26, 0, 16)
	t.Position = UDim2.fromOffset(18, 6)
	t.BackgroundTransparency = 1
	t.Text = titleText
	t.TextColor3 = Color3.fromRGB(165, 175, 195)
	t.Font = Enum.Font.GothamSemibold
	t.TextSize = 10
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = card

	local v = Instance.new("TextLabel")
	v.Size = UDim2.new(1, -26, 0, 20)
	v.Position = UDim2.fromOffset(18, 22)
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
	b.Size = UDim2.new(1, 0, 0, 38)
	b.BackgroundColor3 = GetTheme().Card
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = text
	b.TextSize = 12
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = false
	b.LayoutOrder = order or 0
	b.Parent = parent
	table.insert(ThemeRegistry.Cards, b)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = GetTheme().Accent
	bStroke.Transparency = 0.6
	bStroke.Thickness = 1
	bStroke.Parent = b
	table.insert(ThemeRegistry.Strokes, bStroke)

	b.MouseButton1Click:Connect(function()
		Tween(b, { BackgroundColor3 = GetTheme().Accent, TextColor3 = Color3.fromRGB(15, 16, 22) }, 0.08)
		task.delay(0.14, function()
			if b and b.Parent then
				Tween(b, { BackgroundColor3 = GetTheme().Card, TextColor3 = Color3.new(1, 1, 1) }, 0.16)
			end
		end)
		if callback then callback(b) end
	end)
	return b
end

local function CreateToggle(parent, text, defaultState, order, callback)
	local state = defaultState

	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, 40)
	row.BackgroundColor3 = GetTheme().Card
	row.Text = ""
	row.AutoButtonColor = false
	row.LayoutOrder = order or 0
	row.Parent = parent
	table.insert(ThemeRegistry.Cards, row)
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

	local st = Instance.new("UIStroke")
	st.Color = GetTheme().Accent
	st.Transparency = 0.8
	st.Thickness = 1
	st.Parent = row
	table.insert(ThemeRegistry.Strokes, st)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -72, 1, 0)
	lbl.Position = UDim2.fromOffset(12, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(240, 242, 250)
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local pill = Instance.new("Frame")
	pill.Size = UDim2.fromOffset(46, 24)
	pill.Position = UDim2.new(1, -56, 0.5, -12)
	pill.BackgroundColor3 = state and GetTheme().Accent or Color3.fromRGB(48, 52, 66)
	pill.BorderSizePixel = 0
	pill.Parent = row
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function Render(instant)
		local targetColor = state and GetTheme().Accent or Color3.fromRGB(48, 52, 66)
		local targetPos = state and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3)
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

	return row, function(newState)
		state = newState
		Render(false)
	end
end

-- ==========================================
-- УНИВЕРСАЛЬНЫЙ ПАРСЕР ИГРЫ (Workspace + PlayerGui)
-- ==========================================
local function StripRichText(str)
	return tostring(str or ""):gsub("<[^>]+>", " "):gsub("%s+", " "):lower()
end

local function GetWorldPart(inst)
	local curr = inst
	while curr and curr ~= Workspace do
		if curr:IsA("BasePart") then return curr end
		if curr:IsA("Model") then
			return curr.PrimaryPart or curr:FindFirstChildWhichIsA("BasePart", true)
		end
		if curr:IsA("BillboardGui") or curr:IsA("SurfaceGui") then
			if curr.Adornee then
				if curr.Adornee:IsA("BasePart") then return curr.Adornee end
				if curr.Adornee:IsA("Model") then
					return curr.Adornee.PrimaryPart or curr.Adornee:FindFirstChildWhichIsA("BasePart", true)
				end
			end
		end
		curr = curr.Parent
	end
	return nil
end

local function GetEntityModel(part)
	if not part then return nil end
	local model = part:FindFirstAncestorOfClass("Model")
	if model and model ~= Workspace and not Players:GetPlayerFromCharacter(model) then
		return model
	end
	return part
end

-- ==========================================
-- 1. ВКЛАДКА MAIN
-- ==========================================
CreateSectionLabel(Pages.MAIN, "ИНФОРМАЦИЯ И СОСТОЯНИЕ", 1)
local _, PlayerInfoVal = CreateInfoCard(Pages.MAIN, "Аккаунт • Текущая тема", Player.DisplayName .. " • " .. Settings.Theme, 2)
local _, StreamInfoVal = CreateInfoCard(Pages.MAIN, "Загружено объектов в мире", "Сканирование...", 3)

CreateSectionLabel(Pages.MAIN, "НАСТРОЙКИ ИНТЕРФЕЙСА", 4)

CreateToggle(Pages.MAIN, "Всплывающие уведомления", Settings.Notifications, 5, function(val)
	Settings.Notifications = val
	SaveSettings()
end)

CreateToggle(Pages.MAIN, "Компактный размер окна", Settings.CompactMode, 6, function(val)
	Settings.CompactMode = val
	UpdateMobileScale()
	SaveSettings()
end)

CreateSectionLabel(Pages.MAIN, "БЫСТРЫЕ ДЕЙСТВИЯ", 7)

CreateButton(Pages.MAIN, "Возродить персонажа (Respawn)", 8, function()
	local char = Player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		hum.Health = 0
		Notify("Персонаж", "Выполнено возрождение")
	else
		Notify("Ошибка", "Персонаж сейчас недоступен")
	end
end)

CreateButton(Pages.MAIN, "Центрировать окно хаба", 9, function()
	Tween(Main, { Position = UDim2.new(0.5, -180, 0.5, -212) }, 0.22)
	Notify("Интерфейс", "Окно перемещено в центр")
end)

-- ==========================================
-- 2. ВКЛАДКА BRAINROT FINDER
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

CreateSectionLabel(Pages.BRAINROTS, "ВЫБОР КАТЕГОРИИ ПО РЕДКОСТИ", 1)
local _, SelectedCatVal = CreateInfoCard(Pages.BRAINROTS, "Активный фильтр редкости", Settings.SelectedRarity, 2)

local CatGrid = Instance.new("Frame")
CatGrid.Size = UDim2.new(1, 0, 0, 132)
CatGrid.BackgroundTransparency = 1
CatGrid.LayoutOrder = 3
CatGrid.Parent = Pages.BRAINROTS

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.485, 0, 0, 29)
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
		btn.TextColor3 = active and Color3.fromRGB(15, 16, 22) or Color3.new(1, 1, 1)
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
	Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 8)
	CatButtons[rarity] = cBtn

	cBtn.MouseButton1Click:Connect(function()
		Settings.SelectedRarity = rarity
		SelectedCatVal.Text = rarity
		RefreshCategoryButtons()
		SaveSettings()
		if ScanBrainrots then ScanBrainrots(false) end
	end)
end

CreateToggle(Pages.BRAINROTS, "3D-подсветка найденных (Highlight)", Settings.HighlightTargets, 4, function(val)
	Settings.HighlightTargets = val
	SaveSettings()
	if not val then
		ClearHighlights()
	elseif ScanBrainrots then
		ScanBrainrots(false)
	end
end)

CreateToggle(Pages.BRAINROTS, "Автообновление каждые 2 сек.", Settings.AutoScan, 5, function(val)
	Settings.AutoScan = val
	SaveSettings()
end)

CreateButton(Pages.BRAINROTS, "Сканировать карту сейчас", 6, function()
	if ScanBrainrots then ScanBrainrots(true) end
end)

CreateSectionLabel(Pages.BRAINROTS, "НАЙДЕННЫЕ ОБЪЕКТЫ", 7)

local ResultsContainer = Instance.new("Frame")
ResultsContainer.Size = UDim2.new(1, 0, 0, 44)
ResultsContainer.AutomaticSize = Enum.AutomaticSize.Y
ResultsContainer.BackgroundTransparency = 1
ResultsContainer.LayoutOrder = 8
ResultsContainer.Parent = Pages.BRAINROTS

local ResLayout = Instance.new("UIListLayout")
ResLayout.Padding = UDim.new(0, 6)
ResLayout.SortOrder = Enum.SortOrder.LayoutOrder
ResLayout.Parent = ResultsContainer

local function RenderResultItem(title, subtitle, targetPart, order)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 48)
	row.BackgroundColor3 = GetTheme().Card
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = ResultsContainer
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(8, 8)
	dot.Position = UDim2.fromOffset(10, 20)
	dot.BackgroundColor3 = GetTheme().Accent
	dot.BorderSizePixel = 0
	dot.Parent = row
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -95, 0, 18)
	t.Position = UDim2.fromOffset(25, 6)
	t.BackgroundTransparency = 1
	t.Text = title
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 11
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = row

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(1, -95, 0, 16)
	sub.Position = UDim2.fromOffset(25, 25)
	sub.BackgroundTransparency = 1
	sub.Text = subtitle
	sub.TextColor3 = Color3.fromRGB(165, 175, 195)
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 10
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextTruncate = Enum.TextTruncate.AtEnd
	sub.Parent = row

	if targetPart then
		local focusBtn = Instance.new("TextButton")
		focusBtn.Size = UDim2.fromOffset(64, 28)
		focusBtn.Position = UDim2.new(1, -72, 0.5, -14)
		focusBtn.BackgroundColor3 = GetTheme().Accent
		focusBtn.Text = "Метка"
		focusBtn.TextColor3 = Color3.fromRGB(15, 16, 22)
		focusBtn.Font = Enum.Font.GothamBold
		focusBtn.TextSize = 10
		focusBtn.Parent = row
		Instance.new("UICorner", focusBtn).CornerRadius = UDim.new(0, 7)

		focusBtn.MouseButton1Click:Connect(function()
			local model = GetEntityModel(targetPart)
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
				Notify("Недоступно", "Объект уже пропал")
			end
		end)
	end
end

-- Улучшенный поиск: проверяет BillboardGui и в Workspace, и в PlayerGui (Adornee)
ScanBrainrots = function(manualClick)
	if not IsRunning then return end
	for _, child in ipairs(ResultsContainer:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
	ClearHighlights()

	local keywords = RarityKeywords[Settings.SelectedRarity] or {}
	local found = {}
	local seenKeys = {}
	local totalBillboards = 0

	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	local function CheckContainer(rootContainer)
		for _, desc in ipairs(rootContainer:GetDescendants()) do
			if desc:IsA("BillboardGui") and desc.Enabled then
				totalBillboards += 1
				local part = GetWorldPart(desc)
				local entity = GetEntityModel(part)
				local key = entity or desc

				if not seenKeys[key] then
					local matchedRarity = false
					local lines = {}

					for _, lbl in ipairs(desc:GetDescendants()) do
						if lbl:IsA("TextLabel") and lbl.Visible and lbl.Text ~= "" then
							local clean = StripRichText(lbl.Text)
							local rawClean = lbl.Text:gsub("<[^>]+>", ""):gsub("%s+", " ")
							if #rawClean > 0 and #rawClean < 45 then
								table.insert(lines, rawClean)
							end
							for _, kw in ipairs(keywords) do
								if clean:find(kw, 1, true) then
									matchedRarity = true
								end
							end
						end
					end

					if matchedRarity then
						seenKeys[key] = true
						local dist = (hrp and part) and math.floor((hrp.Position - part.Position).Magnitude) or 99999
						table.insert(found, {
							rarity = Settings.SelectedRarity,
							details = table.concat(lines, " • "),
							part = part,
							entity = entity,
							dist = dist
						})
					end
				end
			end
		end
	end

	CheckContainer(Workspace)
	CheckContainer(PlayerGui)

	StreamInfoVal.Text = tostring(totalBillboards) .. " табличек в зоне видимости"

	table.sort(found, function(a, b)
		return a.dist < b.dist
	end)

	if #found == 0 then
		RenderResultItem(
			"Ничего не найдено",
			"В зоне загрузки нет «" .. Settings.SelectedRarity .. "»",
			nil,
			1
		)
		if manualClick then
			Notify("Поиск", "По категории " .. Settings.SelectedRarity .. " целей нет")
		end
		return
	end

	for idx, item in ipairs(found) do
		local distStr = (item.dist < 99999) and (item.dist .. " studs") or "далеко"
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
		Notify("Поиск завершён", "Найдено целей: " .. tostring(#found))
	end
end

-- ==========================================
-- 3. ВКЛАДКА BASE ASSISTANT (Исправленный поиск таймера)
-- ==========================================
CreateSectionLabel(Pages.BASE, "СОСТОЯНИЕ ВАШЕЙ БАЗЫ", 1)

local _, BaseStatusVal = CreateInfoCard(Pages.BASE, "Статус щита базы", "Недоступно", 2)
local _, BaseTimerVal  = CreateInfoCard(Pages.BASE, "Реальный таймер до открытия", "Недоступно", 3)
local _, BaseDistVal   = CreateInfoCard(Pages.BASE, "Дистанция до базы", "Недоступно", 4)

local LastKnownBasePart = nil
local LastTimerSeconds = nil
local AlertedUnlock = false

-- Поиск таймера и в Workspace (SurfaceGui/BillboardGui), и в PlayerGui (Adornee на дверь/базу)
local function ReadRealBaseData()
	local myName = Player.Name:lower()
	local myDisplay = Player.DisplayName:lower()
	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	local allTimerLabels = {}

	local function CollectTimers(container)
		for _, desc in ipairs(container:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Visible and desc.Text ~= "" then
				-- Игнорируем наш собственный GUI
				if not desc:IsDescendantOf(Gui) then
					local txt = StripRichText(desc.Text)
					-- Поддержка любых форматов: "Locked: 56s", "Заблокировано: 145s", "Заблокировано: 145 с"
					local secs = txt:match("locked%s*:?%s*(%d+)%s*s")
						or txt:match("заблокировано%s*:?%s*(%d+)%s*s")
						or txt:match("заблокировано%s*:?%s*(%d+)%s*с")

					if secs then
						local p = GetWorldPart(desc)
						table.insert(allTimerLabels, {
							seconds = tonumber(secs),
							part = p,
							text = txt
						})
					end
				end
			end
		end
	end

	CollectTimers(Workspace)
	CollectTimers(PlayerGui)

	-- 1. Ищем базу игрока по владельцу/имени
	local myBaseRoot = nil
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("TextLabel") and obj.Visible and not obj:IsDescendantOf(Gui) then
			local txt = StripRichText(obj.Text)
			if txt:find(myName, 1, true) or txt:find(myDisplay, 1, true) then
				local p = GetWorldPart(obj)
				if p then
					LastKnownBasePart = p
					myBaseRoot = GetEntityModel(p)
					break
				end
			end
		end
	end

	-- 2. Если нашли свою базу, берём таймер, который ближе всего к ней
	if LastKnownBasePart and #allTimerLabels > 0 then
		local bestTimer = nil
		local bestDist = 140
		for _, tInfo in ipairs(allTimerLabels) do
			if tInfo.part then
				local d = (tInfo.part.Position - LastKnownBasePart.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestTimer = tInfo
				end
			end
		end
		if bestTimer then
			return {
				found = true,
				locked = true,
				seconds = bestTimer.seconds,
				part = LastKnownBasePart
			}
		end
	end

	-- 3. Если табличка имени владельца не загрузилась, но игрок стоит внутри/рядом с закрытой базой
	if hrp and #allTimerLabels > 0 then
		local nearest = nil
		local minD = 90
		for _, tInfo in ipairs(allTimerLabels) do
			if tInfo.part then
				local d = (tInfo.part.Position - hrp.Position).Magnitude
				if d < minD then
					minD = d
					nearest = tInfo
				end
			end
		end
		if nearest then
			LastKnownBasePart = nearest.part
			return {
				found = true,
				locked = true,
				seconds = nearest.seconds,
				part = nearest.part
			}
		end
	end

	if LastKnownBasePart and LastKnownBasePart.Parent then
		return {
			found = true,
			locked = false,
			seconds = 0,
			part = LastKnownBasePart
		}
	end

	return { found = false }
end

local function UpdateBaseUI()
	if not IsRunning then return end
	local info = ReadRealBaseData()
	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	if not info.found then
		BaseStatusVal.Text = "Недоступно (база не найдена)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(190, 195, 210)
		BaseTimerVal.Text = "Недоступно"
		BaseDistVal.Text = "Недоступно"
		return
	end

	if info.part and hrp then
		local d = math.floor((hrp.Position - info.part.Position).Magnitude)
		BaseDistVal.Text = tostring(d) .. " studs"
	else
		BaseDistVal.Text = "Недоступно"
	end

	if info.locked and info.seconds and info.seconds > 0 then
		BaseStatusVal.Text = "ЗАБЛОКИРОВАНО (щит активен)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(255, 95, 110)
		BaseTimerVal.Text = tostring(info.seconds) .. " сек."

		if Settings.BaseAlerts and info.seconds <= 10 and not AlertedUnlock then
			AlertedUnlock = true
			Notify("База скоро откроется!", "Осталось " .. tostring(info.seconds) .. " сек.")
		elseif info.seconds > 15 then
			AlertedUnlock = false
		end
		LastTimerSeconds = info.seconds
	else
		BaseStatusVal.Text = "ОТКРЫТО (либо таймер вне зоны)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(75, 235, 135)
		BaseTimerVal.Text = "0 сек. / Недоступно"
		if Settings.BaseAlerts and LastTimerSeconds and LastTimerSeconds > 0 and not AlertedUnlock then
			AlertedUnlock = true
			Notify("База открыта!", "Защита вашей базы закончилась")
		end
		LastTimerSeconds = 0
	end
end

CreateToggle(Pages.BASE, "Уведомлять за 10 сек. до открытия", Settings.BaseAlerts, 5, function(val)
	Settings.BaseAlerts = val
	SaveSettings()
end)

CreateButton(Pages.BASE, "Включить луч-маяк к своей базе", 6, function()
	local part = LastKnownBasePart
	local char = Player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if not part or not part.Parent then
		Notify("Недоступно", "Подойдите ближе к своей базе, чтобы запомнить её")
		return
	end
	if not hrp then return end

	for _, old in ipairs(hrp:GetChildren()) do
		if old.Name == "KatsukoBaseBeam" or old.Name == "KatsukoBaseAtt0" then old:Destroy() end
	end
	for _, old in ipairs(part:GetChildren()) do
		if old.Name == "KatsukoBaseAtt1" then old:Destroy() end
	end

	local a0 = Instance.new("Attachment", hrp)
	a0.Name = "KatsukoBaseAtt0"
	local a1 = Instance.new("Attachment", part)
	a1.Name = "KatsukoBaseAtt1"

	local beam = Instance.new("Beam", hrp)
	beam.Name = "KatsukoBaseBeam"
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Width0 = 0.7
	beam.Width1 = 0.7
	beam.FaceCamera = true
	beam.Color = ColorSequence.new(GetTheme().Accent)

	Notify("Навигация", "Маяк к базе включён на 15 сек.")
	task.delay(15, function()
		pcall(function() if beam then beam:Destroy() end end)
		pcall(function() if a0 then a0:Destroy() end end)
		pcall(function() if a1 then a1:Destroy() end end)
	end)
end)

CreateButton(Pages.BASE, "Обновить статус базы", 7, function()
	UpdateBaseUI()
	Notify("База", "Данные обновлены")
end)

-- ==========================================
-- 4. ВКЛАДКА THEMES (9 тем)
-- ==========================================
CreateSectionLabel(Pages.THEMES, "ТЕМЫ ОФОРМЛЕНИЯ (9 ШТУК)", 1)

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
	for _, obj in ipairs(ThemeRegistry.Headers) do
		if obj and obj.Parent then obj.BackgroundColor3 = th.Header end
	end
	for _, obj in ipairs(ThemeRegistry.AccentBgs) do
		if obj and obj.Parent then obj.BackgroundColor3 = th.Accent end
	end
	for _, st in ipairs(ThemeRegistry.Strokes) do
		if st and st.Parent then st.Color = th.Accent end
	end
	for _, gr in ipairs(ThemeRegistry.Gradients) do
		if gr and gr.Parent then gr.Color = ColorSequence.new(th.Accent, th.Grad) end
	end
	for _, acc in ipairs(ThemeRegistry.Accents) do
		if acc and acc.Parent then
			if acc:IsA("ScrollingFrame") then
				acc.ScrollBarImageColor3 = th.Accent
			elseif acc:IsA("TextLabel") then
				acc.TextColor3 = th.Accent
			end
		end
	end
	for _, refreshToggle in ipairs(ThemeRegistry.Toggles) do
		pcall(refreshToggle)
	end

	UpdateTabVisuals()
	RefreshCategoryButtons()
	SaveSettings()
end

for idx, tName in ipairs(ThemeOrder) do
	local tData = Themes[tName]
	local btn = CreateButton(Pages.THEMES, tName, idx + 1, function()
		ApplyTheme(tName)
		PlayerInfoVal.Text = Player.DisplayName .. " • " .. tName
		Notify("Тема", "Установлена: " .. tName)
	end)

	local previewDot = Instance.new("Frame")
	previewDot.Size = UDim2.fromOffset(16, 16)
	previewDot.Position = UDim2.new(1, -26, 0.5, -8)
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

-- Фоновый цикл обновления
task.spawn(function()
	local tickCount = 0
	while IsRunning and Gui and Gui.Parent do
		tickCount += 1
		pcall(UpdateBaseUI)
		if Settings.AutoScan and (tickCount % 2 == 0) then
			pcall(function()
				ScanBrainrots(false)
			end)
		end
		task.wait(1)
	end
end)

ApplyTheme(Settings.Theme)
UpdateBaseUI()
ScanBrainrots(false)
Notify("KATSKUKO HUB v0.5", "Дизайн и парсер обновлены")
