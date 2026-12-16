-- KATSKUKO HUB v1.1
-- Steal a Brainrot | Delta Executor (Android)
-- + Noclip + Anti-Stun (защита от дубинок)

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ==========================================
-- НАСТРОЙКИ
-- ==========================================
local ConfigFile = "KatsukoHub_v11.json"
local Settings = {
    Theme = "Default",
    AutoSteal = false,
    StealDelay = 0.2,
    AimAssist = false,
    AimRadius = 150,
    AimSmoothness = 0.35,
    ShowBaseTimers = true,
    AntiKick = true,
    AntiCheatBypass = true,
    Noclip = false,
    AntiStun = false,
    FlightSpeed = 60,
    Waypoints = {},
    TeleportMethod = "Safe"
}

local function SaveSettings()
    pcall(function()
        if writefile then
            writefile(ConfigFile, HttpService:JSONEncode(Settings))
        end
    end)
end

local function LoadSettings()
    pcall(function()
        if isfile and readfile and isfile(ConfigFile) then
            local data = HttpService:JSONDecode(readfile(ConfigFile))
            for k, v in pairs(data) do
                if Settings[k] ~= nil and type(v) == type(Settings[k]) then
                    Settings[k] = v
                end
            end
        end
    end)
end

LoadSettings()

-- ==========================================
-- БАЙПАС АНТИКИКА И АНТИЧИТА
-- ==========================================
local originalNamecall
local antiKickEnabled = Settings.AntiKick
local antiCheatEnabled = Settings.AntiCheatBypass

local function SetupAntiKick()
    local mt = getrawmetatable and getrawmetatable(game)
    if not mt then return end
    if originalNamecall then return end

    setreadonly(mt, false)
    originalNamecall = mt.__namecall
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if antiKickEnabled and method == "Kick" then
            warn("[Katsuko] Попытка кика заблокирована.")
            return wait(9e9)
        end
        if antiCheatEnabled and (method == "FireServer" or method == "InvokeServer") then
            local name = tostring(self):lower()
            if name:find("kick") or name:find("ban") or name:find("anticheat") or name:find("ac") then
                warn("[Katsuko] Подозрительный вызов заблокирован:", name)
                return
            end
        end
        return originalNamecall(self, ...)
    end)
    setreadonly(mt, true)
end

pcall(SetupAntiKick)

-- ==========================================
-- ОКНО
-- ==========================================
local Window = Rayfield:CreateWindow({
    Name = "KATSKUKO HUB v1.1",
    Icon = 0,
    LoadingTitle = "Загрузка Katsuko Hub...",
    LoadingSubtitle = "by Katsuko",
    ShowText = "Katsuko",
    Theme = Settings.Theme,
    ToggleUIKeybind = "K",
    DisableRayfieldPrompts = false,
    DisableBuildWarnings = true,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "KatsukoHub",
        FileName = "Config_v11"
    },
    Discord = { Enabled = false, Invite = "", RememberJoins = true },
    KeySystem = false
})

-- ==========================================
-- ХЕЛПЕРЫ
-- ==========================================
local function GetCharacter()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
        return char
    end
    return nil
end

local function GetHRP()
    local char = GetCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- Безопасный телепорт (не убивает)
local function SafeTeleport(targetCFrame)
    local hrp = GetHRP()
    if not hrp then return false end

    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = targetCFrame

    for i = 1, 4 do
        RunService.Heartbeat:Wait()
        if hrp and hrp.Parent then
            hrp.CFrame = targetCFrame
        end
    end

    hrp.AssemblyLinearVelocity = Vector3.zero
    return true
end

-- ==========================================
-- ВКЛАДКА 1: ГЛАВНАЯ
-- ==========================================
local MainTab = Window:CreateTab("Главная", 4483362458)

MainTab:CreateSection("Статус")
MainTab:CreateParagraph({
    Title = "Katsuko Hub v1.1",
    Content = "Полностью переписанный хаб для Steal a Brainrot. Noclip, Anti-Stun, Fast Steal, ESP, Aim Assist."
})

MainTab:CreateToggle({
    Name = "Байпас антикика",
    CurrentValue = Settings.AntiKick,
    Flag = "AntiKick",
    Callback = function(Value)
        Settings.AntiKick = Value
        antiKickEnabled = Value
        SaveSettings()
    end
})

MainTab:CreateToggle({
    Name = "Обход античита",
    CurrentValue = Settings.AntiCheatBypass,
    Flag = "AntiCheatBypass",
    Callback = function(Value)
        Settings.AntiCheatBypass = Value
        antiCheatEnabled = Value
        SaveSettings()
    end
})

MainTab:CreateButton({
    Name = "Применить защиту сейчас",
    Callback = function()
        pcall(SetupAntiKick)
        Rayfield:Notify({ Title = "Защита", Content = "Хук __namecall активирован.", Duration = 3 })
    end
})

-- ==========================================
-- NOCLIP
-- ==========================================
local noclipActive = Settings.Noclip or false
local noclipConn

local function StartNoclip()
    noclipActive = true
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if not noclipActive then return end
        local char = LocalPlayer.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end)
end

local function StopNoclip()
    noclipActive = false
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    local char = LocalPlayer.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                part.CanCollide = true
            end
        end
    end
end

-- ==========================================
-- ANTI-STUN (ЗАЩИТА ОТ ДУБИНОК)
-- ==========================================
local antiStunActive = Settings.AntiStun or false
local antiStunConn

local BannedConstraints = {
    "BallSocketConstraint",
    "HingeConstraint",
    "RopeConstraint"
}

local function CleanCharacter(char)
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if hum.PlatformStand then hum.PlatformStand = false end
    if hum.Sit then hum.Sit = false end

    local state = hum:GetState()
    if state == Enum.HumanoidStateType.Physics
        or state == Enum.HumanoidStateType.Ragdoll
        or state == Enum.HumanoidStateType.FallingDown then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end

    if hum.WalkSpeed < 16 then
        hum.WalkSpeed = 16
    end
    if hum.JumpPower and hum.JumpPower < 50 then
        hum.JumpPower = 50
    end

    for _, v in ipairs(char:GetDescendants()) do
        if table.find(BannedConstraints, v.ClassName) then
            pcall(function() v:Destroy() end)
        elseif v:IsA("Motor6D") and not v.Enabled then
            v.Enabled = true
        elseif v:IsA("Weld") and not v.Enabled then
            v.Enabled = true
        end
    end
end

local function DisableBadStates()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
    end)
end

local function StartAntiStun()
    antiStunActive = true
    DisableBadStates()
    if antiStunConn then return end
    antiStunConn = RunService:BindToRenderStep("KatsukoAntiStun", Enum.RenderPriority.Last.Value + 1, function()
        if not antiStunActive then return end
        if LocalPlayer.Character then
            CleanCharacter(LocalPlayer.Character)
        end
    end)
end

local function StopAntiStun()
    antiStunActive = false
    if antiStunConn then
        RunService:UnbindFromRenderStep("KatsukoAntiStun")
        antiStunConn = nil
    end
end

-- Автопереприменение при респавне
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(1)
    if antiStunActive then
        DisableBadStates()
    end
    if noclipActive then
        -- цикл сам подхватит новый персонаж
    end
end)

-- ==========================================
-- ВКЛАДКА 2: ЗАЩИТА (NOCLIP + ANTI-STUN)
-- ==========================================
local ProtectTab = Window:CreateTab("Защита", 4483362458)

ProtectTab:CreateSection("Noclip")
ProtectTab:CreateToggle({
    Name = "Ноуклип (проход сквозь стены)",
    CurrentValue = Settings.Noclip,
    Flag = "Noclip",
    Callback = function(Value)
        Settings.Noclip = Value
        if Value then StartNoclip() else StopNoclip() end
        SaveSettings()
    end
})

ProtectTab:CreateSection("Защита от дубинок")
ProtectTab:CreateToggle({
    Name = "Anti-Stun (не падать от ударов)",
    CurrentValue = Settings.AntiStun,
    Flag = "AntiStun",
    Callback = function(Value)
        Settings.AntiStun = Value
        if Value then StartAntiStun() else StopAntiStun() end
        SaveSettings()
    end
})

ProtectTab:CreateButton({
    Name = "Применить Anti-Stun сейчас",
    Callback = function()
        DisableBadStates()
        CleanCharacter(LocalPlayer.Character)
        Rayfield:Notify({ Title = "Anti-Stun", Content = "Состояния сброшены.", Duration = 3 })
    end
})

-- ==========================================
-- ВКЛАДКА 3: КРАЖА
-- ==========================================
local StealTab = Window:CreateTab("Кража", 4483362458)

local StealKeywords = {"steal", "grab", "pick", "take", "украсть", "взять"}

local function FindNearestStealPrompt()
    local hrp = GetHRP()
    if not hrp then return nil, nil, math.huge end

    local bestPrompt, bestPart, bestDist = nil, nil, math.huge

    for _, desc in ipairs(Workspace:GetDescendants()) do
        if desc:IsA("ProximityPrompt") then
            local name = (desc.Name .. " " .. (desc.ActionText or "")):lower()
            local match = false
            for _, kw in ipairs(StealKeywords) do
                if name:find(kw, 1, true) then match = true break end
            end
            if match then
                local part = desc.Parent
                if part and part:IsA("BasePart") then
                    local dist = (hrp.Position - part.Position).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        bestPrompt = desc
                        bestPart = part
                    end
                end
            end
        end
    end

    return bestPrompt, bestPart, bestDist
end

local function FirePrompt(prompt)
    if not prompt or not prompt.Parent then return false end
    pcall(function()
        prompt.HoldDuration = 0
        prompt.RequiresLineOfSight = false
        if prompt.MaxActivationDistance < 60 then
            prompt.MaxActivationDistance = 60
        end
    end)

    local ok = false
    if type(fireproximityprompt) == "function" then
        ok = pcall(fireproximityprompt, prompt)
    end
    if not ok then
        pcall(function()
            prompt:InputHoldBegin()
            task.wait(0.05)
            prompt:InputHoldEnd()
        end)
    end
    return ok
end

local function FastSteal(prompt, part)
    if not prompt then return false end
    if part then
        local hrp = GetHRP()
        if hrp and (hrp.Position - part.Position).Magnitude > 12 then
            local targetCF = CFrame.new(part.Position + Vector3.new(0, 3, 0))
            SafeTeleport(targetCF)
            task.wait(0.15)
        end
    end
    return FirePrompt(prompt)
end

StealTab:CreateSection("Кража брейнротов")
StealTab:CreateButton({
    Name = "🥷 Украсть ближайший брейнрот",
    Callback = function()
        local prompt, part, dist = FindNearestStealPrompt()
        if not prompt then
            Rayfield:Notify({ Title = "Не найдено", Content = "Рядом нет брейнротов.", Duration = 3 })
            return
        end
        FastSteal(prompt, part)
        Rayfield:Notify({
            Title = "Кража",
            Content = string.format("Брейнрот украден (%d studs)", math.floor(dist)),
            Duration = 3
        })
    end
})

StealTab:CreateToggle({
    Name = "Авто-кража",
    CurrentValue = Settings.AutoSteal,
    Flag = "AutoSteal",
    Callback = function(Value)
        Settings.AutoSteal = Value
        SaveSettings()
        if Value then
            task.spawn(function()
                while Settings.AutoSteal do
                    local prompt, part = FindNearestStealPrompt()
                    if prompt then FastSteal(prompt, part) end
                    task.wait(Settings.StealDelay)
                end
            end)
        end
    end
})

StealTab:CreateSlider({
    Name = "Задержка авто-кражи",
    Range = {0.1, 2},
    Increment = 0.1,
    Suffix = " сек.",
    CurrentValue = Settings.StealDelay,
    Flag = "StealDelay",
    Callback = function(Value)
        Settings.StealDelay = Value
        SaveSettings()
    end
})

-- ==========================================
-- ВКЛАДКА 4: МЕТКИ
-- ==========================================
local WaypointTab = Window:CreateTab("Метки", 4483362458)

local function RefreshWaypointList()
    local options = {}
    for name, _ in pairs(Settings.Waypoints) do
        table.insert(options, name)
    end
    return options
end

local function CreateWaypoint(name)
    local hrp = GetHRP()
    if not hrp then
        Rayfield:Notify({ Title = "Ошибка", Content = "Персонаж не загружен.", Duration = 3 })
        return
    end
    Settings.Waypoints[name] = { x = hrp.Position.X, y = hrp.Position.Y, z = hrp.Position.Z }
    SaveSettings()
    Rayfield:Notify({ Title = "Метка создана", Content = name .. " сохранена.", Duration = 3 })
end

local function TeleportToWaypoint(name)
    local wp = Settings.Waypoints[name]
    if not wp then return end
    SafeTeleport(CFrame.new(Vector3.new(wp.x, wp.y + 3, wp.z)))
    Rayfield:Notify({ Title = "Телепорт", Content = "К метке: " .. name, Duration = 3 })
end

WaypointTab:CreateSection("Создание и телепорт")

local waypointInput = WaypointTab:CreateInput({
    Name = "Название новой метки",
    PlaceholderText = "База, Магазин, Спавн...",
    RemoveTextAfterFocusLost = true,
    Flag = "WaypointName"
})

WaypointTab:CreateButton({
    Name = "📍 Создать метку здесь",
    Callback = function()
        local name = waypointInput and waypointInput.CurrentValue or ""
        if name == "" then
            Rayfield:Notify({ Title = "Ошибка", Content = "Введите название.", Duration = 3 })
            return
        end
        CreateWaypoint(name)
    end
})

WaypointTab:CreateDropdown({
    Name = "Список меток",
    Options = RefreshWaypointList(),
    CurrentOption = "",
    Flag = "WaypointSelect",
    Callback = function(Option)
        _G.SelectedWaypoint = Option
    end
})

WaypointTab:CreateButton({
    Name = "🚀 Телепорт к выбранной метке",
    Callback = function()
        if _G.SelectedWaypoint and Settings.Waypoints[_G.SelectedWaypoint] then
            TeleportToWaypoint(_G.SelectedWaypoint)
        else
            Rayfield:Notify({ Title = "Ошибка", Content = "Выберите метку.", Duration = 3 })
        end
    end
})

WaypointTab:CreateButton({
    Name = "🗑️ Удалить все метки",
    Callback = function()
        Settings.Waypoints = {}
        SaveSettings()
        Rayfield:Notify({ Title = "Готово", Content = "Метки очищены.", Duration = 3 })
    end
})

-- ==========================================
-- ВКЛАДКА 5: ESP / ТАЙМЕРЫ БАЗ
-- ==========================================
local EspTab = Window:CreateTab("ESP / Таймеры", 4483362458)

local espEnabled = Settings.ShowBaseTimers
local baseESP = {}

local function ClearBaseESP()
    for _, obj in ipairs(baseESP) do
        pcall(function()
            if obj and obj.Parent then obj:Destroy() end
        end)
    end
    table.clear(baseESP)
end

local function CreateBaseESP(player)
    local basesFolder = Workspace:FindFirstChild("Bases") or Workspace:FindFirstChild("Base")
    if not basesFolder then return end
    for _, model in ipairs(basesFolder:GetChildren()) do
        if model:IsA("Model") and model.Name:lower():find(player.Name:lower(), 1, true) then
            local part = model:FindFirstChildWhichIsA("BasePart", true)
            if not part then continue end

            local billboard = Instance.new("BillboardGui")
            billboard.Name = "KatsukoBaseTimer"
            billboard.Adornee = part
            billboard.Size = UDim2.new(0, 140, 0, 45)
            billboard.StudsOffset = Vector3.new(0, 5, 0)
            billboard.AlwaysOnTop = true
            billboard.Parent = part

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.TextColor3 = Color3.fromRGB(255, 255, 255)
            label.Font = Enum.Font.GothamBold
            label.TextSize = 12
            label.Text = player.DisplayName .. "\nЗагрузка..."
            label.Parent = billboard

            table.insert(baseESP, billboard)

            task.spawn(function()
                while espEnabled and billboard.Parent do
                    local status = "Неизвестно"
                    local color = Color3.fromRGB(200, 200, 200)

                    for _, desc in ipairs(model:GetDescendants()) do
                        if desc:IsA("TextLabel") then
                            local txt = desc.Text:lower()
                            if txt:find("locked") or txt:find("заблокировано") then
                                local secs = txt:match("(%d+)")
                                status = secs and ("🔒 " .. secs .. " сек.") or "🔒 Locked"
                                color = Color3.fromRGB(255, 100, 100)
                                break
                            elseif txt:find("unlocked") or txt:find("открыто") then
                                status = "🔓 Открыто"
                                color = Color3.fromRGB(100, 255, 100)
                                break
                            end
                        end
                    end

                    label.Text = player.DisplayName .. "\n" .. status
                    label.TextColor3 = color
                    task.wait(0.5)
                end
            end)
        end
    end
end

EspTab:CreateSection("ESP баз и таймеры")
EspTab:CreateToggle({
    Name = "Показывать таймеры баз игроков",
    CurrentValue = Settings.ShowBaseTimers,
    Flag = "ShowBaseTimers",
    Callback = function(Value)
        Settings.ShowBaseTimers = Value
        espEnabled = Value
        if not Value then ClearBaseESP()
        else
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then pcall(CreateBaseESP, plr) end
            end
        end
        SaveSettings()
    end
})

EspTab:CreateButton({
    Name = "🔄 Обновить ESP баз",
    Callback = function()
        ClearBaseESP()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then pcall(CreateBaseESP, plr) end
        end
        Rayfield:Notify({ Title = "ESP обновлён", Content = "Таймеры загружены.", Duration = 3 })
    end
})

-- ==========================================
-- ВКЛАДКА 6: АИМ-АССИСТ
-- ==========================================
local AimTab = Window:CreateTab("Аим-ассист", 4483362458)

local aimEnabled = Settings.AimAssist
local aimRadius = Settings.AimRadius
local aimSmoothness = Settings.AimSmoothness

local function FindNearestEnemy()
    local hrp = GetHRP()
    if not hrp then return nil end
    local nearest, nearestDist = nil, aimRadius
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local enemyHRP = plr.Character:FindFirstChild("HumanoidRootPart")
            if enemyHRP then
                local dist = (hrp.Position - enemyHRP.Position).Magnitude
                if dist < nearestDist then
                    nearestDist = dist
                    nearest = enemyHRP
                end
            end
        end
    end
    return nearest
end

task.spawn(function()
    while true do
        if aimEnabled then
            local enemyHRP = FindNearestEnemy()
            if enemyHRP then
                local cam = Workspace.CurrentCamera
                local enemyPos = enemyHRP.Position + Vector3.new(0, 1, 0)
                local currentCF = cam.CFrame
                local targetCF = CFrame.new(currentCF.Position, enemyPos)
                local alpha = math.clamp(aimSmoothness * 0.1, 0, 1)
                cam.CFrame = currentCF:Lerp(targetCF, alpha)
            end
        end
        RunService.RenderStepped:Wait()
    end
end)

AimTab:CreateSection("Плавный аим-ассист")
AimTab:CreateToggle({
    Name = "Включить аим-ассист",
    CurrentValue = Settings.AimAssist,
    Flag = "AimAssist",
    Callback = function(Value)
        Settings.AimAssist = Value
        aimEnabled = Value
        SaveSettings()
    end
})

AimTab:CreateSlider({
    Name = "Радиус действия",
    Range = {50, 400},
    Increment = 10,
    Suffix = " studs",
    CurrentValue = Settings.AimRadius,
    Flag = "AimRadius",
    Callback = function(Value)
        Settings.AimRadius = Value
        aimRadius = Value
        SaveSettings()
    end
})

AimTab:CreateSlider({
    Name = "Плавность",
    Range = {0.1, 0.9},
    Increment = 0.05,
    Suffix = "",
    CurrentValue = Settings.AimSmoothness,
    Flag = "AimSmoothness",
    Callback = function(Value)
        Settings.AimSmoothness = Value
        aimSmoothness = Value
        SaveSettings()
    end
})

-- ==========================================
-- ВКЛАДКА 7: ТЕМЫ
-- ==========================================
local ThemeTab = Window:CreateTab("Темы", 4483362458)

local themeList = {"Default", "Dark", "Light", "Aqua", "AMOLED", "Mint", "Crimson", "Ocean", "Sunset"}

ThemeTab:CreateSection("Оформление")
ThemeTab:CreateDropdown({
    Name = "Тема интерфейса",
    Options = themeList,
    CurrentOption = Settings.Theme,
    Flag = "Theme",
    Callback = function(Option)
        Settings.Theme = Option
        pcall(function() Rayfield:SetTheme(Option) end)
        SaveSettings()
    end
})

-- ==========================================
-- ФОНОВЫЕ ЗАДАЧИ
-- ==========================================
task.spawn(function()
    while true do
        if Settings.ShowBaseTimers then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then
                    local already = false
                    for _, obj in ipairs(baseESP) do
                        local lbl = obj and obj:FindFirstChildWhichIsA("TextLabel")
                        if lbl and lbl.Text:find(plr.DisplayName, 1, true) then
                            already = true
                            break
                        end
                    end
                    if not already then pcall(CreateBaseESP, plr) end
                end
            end
        end
        task.wait(5)
    end
end)

-- Применяем сохранённые состояния
if Settings.Noclip then StartNoclip() end
if Settings.AntiStun then StartAntiStun() end
if Settings.AimAssist then aimEnabled = true end

Rayfield:Notify({
    Title = "Katsuko Hub v1.1",
    Content = "Загружено. Noclip + Anti-Stun + Fast Steal + ESP.",
    Duration = 5
})