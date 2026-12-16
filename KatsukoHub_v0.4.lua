-- KATSKUKO HUB
-- Steal a Brainrot | Delta Android
-- Version 0.4

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- Корректная очистка предыдущего экземпляра и всех соединений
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

-- Управление соединениями, потоками и созданными 3D-индикаторами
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
			if hl and hl.Parent then
				hl:Destroy()
			end
		end)
	end
	table.clear(ActiveHighlights)
end

-- Темы оформления (строгий порядок + палитра для всех элементов интерфейса)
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
	["Purple Neon"]  = { Accent = Color3.fromRGB(145, 75, 255),  Bg = Color3.fromRGB(17, 18, 24), Card = Color3.fromRGB(30, 31, 42) },
	["Liquid Glass"] = { Accent = Color3.fromRGB(100, 180, 220), Bg = Color3.fromRGB(16, 22, 28), Card = Color3.fromRGB(26, 36, 46) },
	["Anime Red"]    = { Accent = Color3.fromRGB(230, 65, 75),   Bg = Color3.fromRGB(22, 16, 19), Card = Color3.fromRGB(38, 26, 30) },
	["Cyber Matrix"] = { Accent = Color3.fromRGB(65, 220, 110),  Bg = Color3.fromRGB(14, 21, 17), Card = Color3.fromRGB(24, 36, 29) },
	["Ice Crystal"]  = { Accent = Color3.fromRGB(90, 210, 255),  Bg = Color3.fromRGB(15, 21, 27), Card = Color3.fromRGB(25, 35, 45) },
	["Kawaii Pink"]  = { Accent = Color3.fromRGB(255, 120, 190), Bg = Color3.fromRGB(24, 17, 23), Card = Color3.fromRGB(40, 28, 38) },
	["Premium Dark"] = { Accent = Color3.fromRGB(160, 160, 175), Bg = Color3.fromRGB(15, 15, 18), Card = Color3.fromRGB(28, 28, 33) },
	["Cyber Violet"] = { Accent = Color3.fromRGB(180, 90, 255),  Bg = Color3.fromRGB(19, 15, 26), Card = Color3.fromRGB(33, 26, 44) },
	["Frosted Blue"] = { Accent = Color3.fromRGB(90, 145, 255),  Bg = Color3.fromRGB(15, 19, 28), Card = Color3.fromRGB(26, 33, 48) }
}

-- Сохранение и загрузка настроек (совместимо с Delta Executor)
local ConfigFile = "KatsukoHub_SAB_Config.json"
local Settings = {
	Theme = "Purple Neon",
	SelectedRarity = "Brainrot God",
	HighlightTargets = false,
	AutoScan = false,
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

-- Реестр элементов для мгновенного обновления темы без перезапуска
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
	local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- Основной GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "KatsukoHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.IgnoreGuiInset = true
Gui.Parent = PlayerGui

-- Адаптивный масштаб под разрешение экрана телефона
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

-- Система встроенных уведомлений
local NotifyContainer = Instance.new("Frame")
NotifyContainer.Name = "Notifications"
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
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	card.Parent = NotifyContainer
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local st = Instance.new("UIStroke")
	st.Color = th.Accent
	st.Thickness = 1.2
	st.Parent = card

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -16, 0, 18)
	tLbl.Position = UDim2.fromOffset(8, 4)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = th.Accent
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 11
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = card

	local mLbl = Instance.new("TextLabel")
	mLbl.Size = UDim2.new(1, -16, 0, 22)
	mLbl.Position = UDim2.fromOffset(8, 21)
	mLbl.BackgroundTransparency = 1
	mLbl.Text = msg
	mLbl.TextColor3 = Color3.fromRGB(235, 235, 245)
	mLbl.Font = Enum.Font.Gotham
	mLbl.TextSize = 10
	mLbl.TextXAlignment = Enum.TextXAlignment.Left
	mLbl.TextTruncate = Enum.TextTruncate.AtEnd
	mLbl.Parent = card

	task.delay(3.2, function()
		if card and card.Parent then
			Tween(card, { BackgroundTransparency = 1 }, 0.25)
			Tween(tLbl, { TextTransparency = 1 }, 0.25)
			Tween(mLbl, { TextTransparency = 1 }, 0.25)
			task.wait(0.26)
			if card and card.Parent then card:Destroy() end
		end
	end)
end

-- Кнопка сворачивания/открытия для мобильного экрана
local TogglePill = Instance.new("TextButton")
TogglePill.Name = "TogglePill"
TogglePill.Size = UDim2.fromOffset(105, 32)
TogglePill.Position = UDim2.new(0, 14, 0.5, -16)
TogglePill.BackgroundColor3 = GetTheme().Bg
TogglePill.Text = "KATSKUKO"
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
table.insert(ThemeRegistry.Backgrounds, TogglePill)
table.insert(ThemeRegistry.Strokes, PillStroke)

-- Главное окно
local Main = Instance.new("Frame")
Main.Name = "MainWindow"
Main.Size = UDim2.fromOffset(345, 410)
Main.Position = UDim2.new(0.5, -172, 0.5, -205)
Main.BackgroundColor3 = GetTheme().Bg
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Gui
table.insert(ThemeRegistry.Backgrounds, Main)

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke")
Stroke.Color = GetTheme().Accent
Stroke.Thickness = 1.5
Stroke.Parent = Main
table.insert(ThemeRegistry.Strokes, Stroke)

-- Выделенная верхняя панель для перетаскивания (не мешает кнопкам и скроллу!)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = GetTheme().Card
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.Parent = Main
table.insert(ThemeRegistry.Cards, TopBar)

Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local TopBarFix = Instance.new("Frame")
TopBarFix.Size = UDim2.new(1, 0, 0, 10)
TopBarFix.Position = UDim2.new(0, 0, 1, -10)
TopBarFix.BackgroundColor3 = GetTheme().Card
TopBarFix.BorderSizePixel = 0
TopBarFix.Parent = TopBar
table.insert(ThemeRegistry.Cards, TopBarFix)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -135, 0, 22)
TitleLbl.Position = UDim2.fromOffset(12, 4)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "KATSKUKO HUB"
TitleLbl.TextColor3 = Color3.new(1, 1, 1)
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = TopBar

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -135, 0, 14)
StatusLbl.Position = UDim2.fromOffset(12, 25)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "● ACTIVE • STEAL A BRAINROT"
StatusLbl.TextColor3 = GetTheme().Accent
StatusLbl.Font = Enum.Font.GothamSemibold
StatusLbl.TextSize = 9
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.Parent = TopBar
table.insert(ThemeRegistry.Accents, StatusLbl)

-- Кнопка сворачивания окна
local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(32, 32)
Minimize.Position = UDim2.new(1, -74, 0, 6)
Minimize.Text = "—"
Minimize.TextSize = 15
Minimize.Font = Enum.Font.GothamBold
Minimize.TextColor3 = Color3.new(1, 1, 1)
Minimize.BackgroundColor3 = Color3.fromRGB(40, 42, 56)
Minimize.Parent = TopBar
Instance.new("UICorner", Minimize).CornerRadius = UDim.new(0, 8)

-- Кнопка закрытия окна
local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(32, 32)
Close.Position = UDim2.new(1, -38, 0, 6)
Close.Text = "×"
Close.TextSize = 21
Close.Font = Enum.Font.GothamBold
Close.TextColor3 = Color3.new(1, 1, 1)
Close.BackgroundColor3 = Color3.fromRGB(65, 34, 44)
Close.Parent = TopBar
Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 8)

Minimize.MouseButton1Click:Connect(function()
	Main.Visible = false
	TogglePill.Visible = true
end)

TogglePill.MouseButton1Click:Connect(function()
	TogglePill.Visible = false
	Main.Visible = true
	Main.Size = UDim2.fromOffset(345, 360)
	Tween(Main, { Size = UDim2.fromOffset(345, 410) }, 0.18)
end)

-- Функция полной остановки скрипта
local function CleanupAll()
	IsRunning = false
	ClearHighlights()
	for _, conn in ipairs(Connections) do
		pcall(function()
			if conn and conn.Connected then
				conn:Disconnect()
			end
		end)
	end
	table.clear(Connections)
	pcall(function()
		if Gui and Gui.Parent then
			Gui:Destroy()
		end
	end)
end

_G.KATSKUKO_HUB_CLEANUP = CleanupAll

Close.MouseButton1Click:Connect(function()
	CleanupAll()
	_G.KATSKUKO_HUB_CLEANUP = nil
end)

-- Контейнер вкладок
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -48)
Content.Position = UDim2.fromOffset(0, 48)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Tabs = { "MAIN", "BRAINROTS", "BASE", "THEMES" }
local TabButtons = {}
local Pages = {}
local ActiveTab = "MAIN"

local function UpdateTabVisuals()
	local th = GetTheme()
	for name, btn in pairs(TabButtons) do
		local isSelected = (name == ActiveTab)
		Tween(btn, {
			BackgroundColor3 = isSelected and th.Accent or th.Card,
			TextColor3 = isSelected and Color3.fromRGB(15, 15, 20) or Color3.new(1, 1, 1)
		}, 0.16)
	end
end

for i, name in ipairs(Tabs) do
	local tab = Instance.new("TextButton")
	tab.Size = UDim2.fromOffset(78, 28)
	tab.Position = UDim2.fromOffset(10 + (i - 1) * 82, 2)
	tab.Text = name
	tab.TextSize = 10
	tab.Font = Enum.Font.GothamBold
	tab.TextColor3 = Color3.new(1, 1, 1)
	tab.BackgroundColor3 = GetTheme().Card
	tab.AutoButtonColor = false
	tab.Parent = Content
	Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 7)

	TabButtons[name] = tab

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -16, 1, -42)
	page.Position = UDim2.fromOffset(8, 36)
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
	pad.PaddingBottom = UDim.new(0, 10)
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

-- Вспомогательные UI-конструкторы
local function CreateSectionLabel(parent, text, order)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 22)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = GetTheme().Accent
	l.Font = Enum.Font.GothamBold
	l.TextSize = 11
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

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -16, 0, 18)
	t.Position = UDim2.fromOffset(10, 4)
	t.BackgroundTransparency = 1
	t.Text = titleText
	t.TextColor3 = Color3.fromRGB(175, 180, 195)
	t.Font = Enum.Font.GothamSemibold
	t.TextSize = 10
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = card

	local v = Instance.new("TextLabel")
	v.Size = UDim2.new(1, -16, 0, 20)
	v.Position = UDim2.fromOffset(10, 21)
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
	b.TextSize = 12
	b.Font = Enum.Font.GothamSemibold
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
	pill.BackgroundColor3 = state and GetTheme().Accent or Color3.fromRGB(55, 58, 72)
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
		local targetColor = state and GetTheme().Accent or Color3.fromRGB(55, 58, 72)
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

	return row, function(newState)
		state = newState
		Render(false)
	end
end

-- Функция применения выбранной темы ко всем компонентам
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
			end
		end
	end
	for _, refreshToggle in ipairs(ThemeRegistry.Toggles) do
		pcall(refreshToggle)
	end

	UpdateTabVisuals()
	SaveSettings()
end

-- ==========================================
-- 1. ВКЛАДКА MAIN (Управление и настройки)
-- ==========================================
CreateSectionLabel(Pages.MAIN, "СТАТУС И НАВИГАЦИЯ", 1)
local _, PlayerInfoVal = CreateInfoCard(Pages.MAIN, "Игрок / Текущая тема", Player.DisplayName .. " • " .. Settings.Theme, 2)

CreateSectionLabel(Pages.MAIN, "НАСТРОЙКИ ИНТЕРФЕЙСА", 3)

CreateToggle(Pages.MAIN, "Уведомления о событиях", Settings.Notifications, 4, function(val)
	Settings.Notifications = val
	SaveSettings()
end)

CreateToggle(Pages.MAIN, "Компактный масштаб (для малых экранов)", Settings.CompactMode, 5, function(val)
	Settings.CompactMode = val
	UpdateMobileScale()
	SaveSettings()
end)

CreateSectionLabel(Pages.MAIN, "ДЕЙСТВИЯ С ПЕРСОНАЖЕМ", 6)

CreateButton(Pages.MAIN, "Переродить персонажа (Respawn)", 7, function()
	local char = Player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then
		hum.Health = 0
		Notify("Персонаж", "Запрошено возрождение персонажа")
	else
		Notify("Ошибка", "Персонаж сейчас недоступен")
	end
end)

CreateButton(Pages.MAIN, "Сбросить позицию окна по центру", 8, function()
	Tween(Main, { Position = UDim2.new(0.5, -172, 0.5, -205) }, 0.2)
	Notify("Интерфейс", "Окно возвращено в центр экрана")
end)

-- ==========================================
-- 2. ВКЛАДКА BRAINROT FINDER (Поиск по редкости)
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

-- Двуязычные паттерны (EN/RU), соответствующие реальным табличкам в Steal a Brainrot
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

local function StripRichText(str)
	return tostring(str or ""):gsub("<[^>]+>", ""):lower()
end

local function GetWorldPart(inst)
	local curr = inst
	while curr and curr ~= Workspace do
		if curr:IsA("BasePart") then return curr end
		if curr:IsA("Model") then
			return curr.PrimaryPart or curr:FindFirstChildWhichIsA("BasePart", true)
		end
		if curr:IsA("BillboardGui") or curr:IsA("SurfaceGui") then
			if curr.Adornee and curr.Adornee:IsA("BasePart") then
				return curr.Adornee
			elseif curr.Adornee and curr.Adornee:IsA("Model") then
				return curr.Adornee.PrimaryPart or curr.Adornee:FindFirstChildWhichIsA("BasePart", true)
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

CreateSectionLabel(Pages.BRAINROTS, "КАТЕГОРИЯ РЕДКОСТИ", 1)
local _, SelectedCatVal = CreateInfoCard(Pages.BRAINROTS, "Выбранная редкость", Settings.SelectedRarity, 2)

-- Выпадающий список / селектор категорий
local CatGrid = Instance.new("Frame")
CatGrid.Size = UDim2.new(1, 0, 0, 128)
CatGrid.BackgroundTransparency = 1
CatGrid.LayoutOrder = 3
CatGrid.Parent = Pages.BRAINROTS

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.485, 0, 0, 28)
GridLayout.CellPadding = UDim2.fromOffset(6, 5)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = CatGrid

local CatButtons = {}
local ScanBrainrots -- forward declaration

local function RefreshCategoryButtons()
	local th = GetTheme()
	for rName, btn in pairs(CatButtons) do
		local active = (rName == Settings.SelectedRarity)
		btn.BackgroundColor3 = active and th.Accent or th.Card
		btn.TextColor3 = active and Color3.fromRGB(15, 15, 20) or Color3.new(1, 1, 1)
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
	if not val then
		ClearHighlights()
	elseif ScanBrainrots then
		ScanBrainrots(false)
	end
end)

CreateToggle(Pages.BRAINROTS, "Автообновление списка (раз в 3 сек)", Settings.AutoScan, 5, function(val)
	Settings.AutoScan = val
	SaveSettings()
end)

CreateButton(Pages.BRAINROTS, "Обновить поиск сейчас", 6, function()
	if ScanBrainrots then ScanBrainrots(true) end
end)

CreateSectionLabel(Pages.BRAINROTS, "НАЙДЕННЫЕ ОБЪЕКТЫ", 7)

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
	row.Size = UDim2.new(1, 0, 0, 44)
	row.BackgroundColor3 = GetTheme().Card
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = ResultsContainer
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(8, 8)
	dot.Position = UDim2.fromOffset(10, 18)
	dot.BackgroundColor3 = GetTheme().Accent
	dot.BorderSizePixel = 0
	dot.Parent = row
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -95, 0, 18)
	t.Position = UDim2.fromOffset(25, 4)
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
	sub.Position = UDim2.fromOffset(25, 23)
	sub.BackgroundTransparency = 1
	sub.Text = subtitle
	sub.TextColor3 = Color3.fromRGB(175, 180, 195)
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 10
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextTruncate = Enum.TextTruncate.AtEnd
	sub.Parent = row

	if targetPart then
		local focusBtn = Instance.new("TextButton")
		focusBtn.Size = UDim2.fromOffset(62, 26)
		focusBtn.Position = UDim2.new(1, -70, 0.5, -13)
		focusBtn.BackgroundColor3 = GetTheme().Accent
		focusBtn.Text = "Метка"
		focusBtn.TextColor3 = Color3.fromRGB(15, 15, 20)
		focusBtn.Font = Enum.Font.GothamBold
		focusBtn.TextSize = 10
		focusBtn.Parent = row
		Instance.new("UICorner", focusBtn).CornerRadius = UDim.new(0, 6)

		focusBtn.MouseButton1Click:Connect(function()
			local model = GetEntityModel(targetPart)
			if model and model.Parent then
				ClearHighlights()
				local hl = Instance.new("Highlight")
				hl.FillColor = GetTheme().Accent
				hl.OutlineColor = Color3.new(1, 1, 1)
				hl.FillTransparency = 0.45
				hl.Adornee = model
				hl.Parent = Gui
				table.insert(ActiveHighlights, hl)
				Notify("Метка", "Объект подсвечен на карте")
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
	local seenModels = {}

	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	-- Сканируем только BillboardGui (таблички над Brainrot), не затрагивая UI игрока
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("TextLabel") and desc.Visible then
			local bb = desc:FindFirstAncestorOfClass("BillboardGui")
			if bb and bb.Enabled then
				local cleanText = StripRichText(desc.Text)
				local matched = false
				for _, kw in ipairs(keywords) do
					if cleanText:find(kw, 1, true) then
						matched = true
						break
					end
				end

				if matched then
					local part = GetWorldPart(bb)
					local entity = GetEntityModel(part)
					local key = entity or bb

					if not seenModels[key] then
						seenModels[key] = true

						-- Собираем остальные строки из этой же таблички (например, доход $/s)
						local extraInfo = {}
						for _, sibling in ipairs(bb:GetDescendants()) do
							if sibling:IsA("TextLabel") and sibling ~= desc and sibling.Text ~= "" then
								local sText = sibling.Text:gsub("<[^>]+>", "")
								if #sText > 0 and #sText < 40 then
									table.insert(extraInfo, sText)
								end
							end
						end

						local dist = nil
						if hrp and part then
							dist = math.floor((hrp.Position - part.Position).Magnitude)
						end

						table.insert(found, {
							rarity = Settings.SelectedRarity,
							details = table.concat(extraInfo, " • "),
							part = part,
							entity = entity,
							dist = dist or 99999
						})
					end
				end
			end
		end
	end

	table.sort(found, function(a, b)
		return a.dist < b.dist
	end)

	if #found == 0 then
		RenderResultItem(
			"Совпадений не найдено",
			"В зоне загрузки нет объектов категории «" .. Settings.SelectedRarity .. "»",
			nil,
			1
		)
		if manualClick then
			Notify("Поиск", "По категории " .. Settings.SelectedRarity .. " ничего не найдено")
		end
		return
	end

	for idx, item in ipairs(found) do
		local distStr = (item.dist < 99999) and (item.dist .. " studs") or "дистанция неизвестна"
		local subStr = (item.details ~= "" and (item.details .. " | ") or "") .. distStr
		RenderResultItem(item.rarity .. " #" .. idx, subStr, item.part, idx)

		if Settings.HighlightTargets and item.entity then
			local hl = Instance.new("Highlight")
			hl.FillColor = GetTheme().Accent
			hl.OutlineColor = Color3.new(1, 1, 1)
			hl.FillTransparency = 0.55
			hl.Adornee = item.entity
			hl.Parent = Gui
			table.insert(ActiveHighlights, hl)
		end
	end

	if manualClick then
		Notify("Поиск завершён", "Найдено объектов: " .. tostring(#found))
	end
end

-- ==========================================
-- 3. ВКЛАДКА BASE ASSISTANT (Реальный статус базы)
-- ==========================================
CreateSectionLabel(Pages.BASE, "СОСТОЯНИЕ ВАШЕЙ БАЗЫ", 1)

local _, BaseStatusVal = CreateInfoCard(Pages.BASE, "Статус блокировки", "Недоступно", 2)
local _, BaseTimerVal  = CreateInfoCard(Pages.BASE, "Таймер до открытия (реальный)", "Недоступно", 3)
local _, BaseDistVal   = CreateInfoCard(Pages.BASE, "Дистанция до базы", "Недоступно", 4)

local LastKnownBasePart = nil
local LastTimerSeconds = nil
local AlertedUnlock = false

-- Поиск реального таймера базы в Workspace (без подделки значений)
local function ReadRealBaseData()
	local myName = Player.Name:lower()
	local myDisplay = Player.DisplayName:lower()
	local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")

	-- 1. Ищем модель или участок в Workspace, принадлежащий игроку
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

	-- Если прямой привязки по имени папки нет, проверяем текстовые таблички владельца в Workspace
	if #candidateRoots == 0 then
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Visible then
				local txt = StripRichText(desc.Text)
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

	-- 2. Внутри найденной базы ищем реальный TextLabel с таймером ("Locked: 56s" / "Заблокировано: 145s")
	for _, root in ipairs(candidateRoots) do
		local basePart = GetWorldPart(root)
		if basePart then
			LastKnownBasePart = basePart
		end

		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Visible then
				local txt = StripRichText(desc.Text)
				-- Проверяем реальные форматы таймера из игры
				local secs = txt:match("locked:%s*(%d+)s")
					or txt:match("заблокировано:%s*(%d+)s")
					or txt:match("заблокировано:%s*(%d+)%s*сек")

				if secs then
					return {
						found = true,
						locked = true,
						seconds = tonumber(secs),
						rawText = desc.Text:gsub("<[^>]+>", ""),
						part = basePart
					}
				elseif txt:find("unlocked", 1, true) or txt:find("открыто", 1, true) or txt:find("разблокировано", 1, true) then
					return {
						found = true,
						locked = false,
						seconds = 0,
						rawText = desc.Text:gsub("<[^>]+>", ""),
						part = basePart
					}
				end
			end
		end

		if basePart then
			return {
				found = true,
				locked = nil,
				seconds = nil,
				part = basePart
			}
		end
	end

	-- 3. Резервная проверка: если игрок стоит внутри своей закрытой базы и рядом есть SurfaceGui/BillboardGui с таймером
	if hrp then
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Visible then
				local txt = StripRichText(desc.Text)
				local secs = txt:match("locked:%s*(%d+)s") or txt:match("заблокировано:%s*(%d+)s")
				if secs then
					local p = GetWorldPart(desc)
					if p and (p.Position - hrp.Position).Magnitude <= 95 then
						LastKnownBasePart = p
						return {
							found = true,
							locked = true,
							seconds = tonumber(secs),
							rawText = desc.Text:gsub("<[^>]+>", ""),
							part = p
						}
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
		BaseStatusVal.Text = "Недоступно (база не обнаружена рядом)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(200, 200, 210)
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

	if info.locked == true and info.seconds then
		BaseStatusVal.Text = "ЗАБЛОКИРОВАНО (щит активен)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(255, 95, 105)
		BaseTimerVal.Text = tostring(info.seconds) .. " сек. (игровое значение)"

		if Settings.BaseAlerts and info.seconds <= 10 and info.seconds > 0 and not AlertedUnlock then
			AlertedUnlock = true
			Notify("Внимание: База", "До открытия базы осталось " .. tostring(info.seconds) .. " сек.!")
		elseif info.seconds > 15 then
			AlertedUnlock = false
		end
		LastTimerSeconds = info.seconds
	elseif info.locked == false then
		BaseStatusVal.Text = "ОТКРЫТО (защита снята)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(85, 235, 130)
		BaseTimerVal.Text = "0 сек. (открыта)"
		if Settings.BaseAlerts and LastTimerSeconds and LastTimerSeconds > 0 and not AlertedUnlock then
			AlertedUnlock = true
			Notify("База открыта", "Защита вашей базы закончилась!")
		end
		LastTimerSeconds = 0
	else
		BaseStatusVal.Text = "База найдена (таймер не отображается)"
		BaseStatusVal.TextColor3 = Color3.fromRGB(240, 200, 90)
		BaseTimerVal.Text = "Недоступно"
	end
end

CreateToggle(Pages.BASE, "Уведомлять за 10 сек. до открытия базы", Settings.BaseAlerts, 5, function(val)
	Settings.BaseAlerts = val
	SaveSettings()
end)

CreateButton(Pages.BASE, "Показать маяк своей базы (Beam)", 6, function()
	local part = LastKnownBasePart
	local char = Player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if not part or not part.Parent then
		Notify("Недоступно", "Координаты вашей базы сейчас не найдены")
		return
	end
	if not hrp then
		Notify("Ошибка", "Персонаж не загружен")
		return
	end

	-- Очищаем старый луч, если был
	for _, old in ipairs(hrp:GetChildren()) do
		if old.Name == "KatsukoBaseBeam" or old.Name == "KatsukoBaseAtt0" then
			old:Destroy()
		end
	end
	for _, old in ipairs(part:GetChildren()) do
		if old.Name == "KatsukoBaseAtt1" then
			old:Destroy()
		end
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
	beam.Width0 = 0.6
	beam.Width1 = 0.6
	beam.FaceCamera = true
	beam.Color = ColorSequence.new(GetTheme().Accent)
	beam.Parent = hrp

	Notify("Навигация", "Луч к вашей базе активен на 15 секунд")
	task.delay(15, function()
		pcall(function() if beam then beam:Destroy() end end)
		pcall(function() if a0 then a0:Destroy() end end)
		pcall(function() if a1 then a1:Destroy() end end)
	end)
end)

CreateButton(Pages.BASE, "Обновить данные базы вручную", 7, function()
	UpdateBaseUI()
	Notify("База", "Статус базы проверен")
end)

-- ==========================================
-- 4. ВКЛАДКА THEMES (9 тем оформления)
-- ==========================================
CreateSectionLabel(Pages.THEMES, "ВЫБОР ТЕМЫ (9 ДОСТУПНЫХ)", 1)

for idx, tName in ipairs(ThemeOrder) do
	local tData = Themes[tName]
	local btn = CreateButton(Pages.THEMES, tName, idx + 1, function()
		ApplyTheme(tName)
		PlayerInfoVal.Text = Player.DisplayName .. " • " .. tName
		Notify("Тема изменена", "Активна тема: " .. tName)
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
-- ФОНОВЫЙ ЦИКЛ ОБНОВЛЕНИЯ С ОГРАНИЧЕНИЕМ ЧАСТОТЫ
-- ==========================================
task.spawn(function()
	local tickCount = 0
	while IsRunning and Gui and Gui.Parent do
		tickCount += 1
		pcall(UpdateBaseUI)
		if Settings.AutoScan and (tickCount % 3 == 0) then
			pcall(function()
				ScanBrainrots(false)
			end)
		end
		task.wait(1)
	end
end)

-- Первичная инициализация
ApplyTheme(Settings.Theme)
RefreshCategoryButtons()
UpdateBaseUI()
ScanBrainrots(false)
Notify("KATSKUKO HUB v0.4", "Интерфейс успешно загружен")
