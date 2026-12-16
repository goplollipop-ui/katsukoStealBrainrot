-- KATSKUKO HUB v1.2
-- Steal a Brainrot | Delta Executor (Android)
-- Исправления багов + Сайлент-аим + Уведомления о брейнротах

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- КОНФИГ
-- ==========================================
local ConfigFile = "KatsukoHub_v12.json"
local Settings = {
    Theme = "Default",
    AutoSteal = false,
    StealDelay = 0.25,
    AimAssist = false,
    AimRadius = 150,
    AimSmoothness = 0.35,
    AuraEnabled = false,
    AuraRadius = 25,
    AuraDelay = 0.4,
    ShowBaseTimers = true,
    AntiKick = true,
    AntiCheatBypass = true,
    Noclip = false,
    AntiStun = false,
    Waypoints = {},
    BrainrotAlerts = false,
    AlertRarity = "Brainrot God"
}

local function SaveSettings()
    pcall(function() if writefile then writefile(ConfigFile, HttpService:JSONEncode(Settings)) end end)
end

local function LoadSettings()
    pcall(function()
        if isfile and readfile and isfile(ConfigFile) then
            local d = HttpService:JSONDecode(readfile(ConfigFile))
            for k, v in pairs(d) do
                if Settings[k] ~= nil and type(v) == type(Settings[k]) then Settings[k] = v end
            end
        end
    end)
end
LoadSettings()

-- ==========================================
-- БАЙПАС АНТИКИКА / АНТИЧИТА
-- ==========================================
local originalNamecall
local antiKickEnabled = Settings.AntiKick
local antiCheatEnabled = Settings.AntiCheatBypass

local function SetupBypass()
    local mt = getrawmetatable and getrawmetatable(game)
    if not mt then return end
    if originalNamecall then return end
    setreadonly(mt, false)
    originalNamecall = mt.__namecall
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if antiKickEnabled and method == "Kick" then
            warn("[Katsuko] Kick заблокирован")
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
pcall(SetupBypass)

-- ==========================================
-- ОКНО
-- ==========================================
local Window = Rayfield:CreateWindow({
    Name = "KATSKUKO HUB v1.2",
    LoadingTitle = "Загрузка...",
    LoadingSubtitle = "by Katsuko",
    Theme = Settings.Theme,
    ToggleUIKeybind = "K",
    ConfigurationSaving = { Enabled = true, FolderName = "KatsukoHub", FileName = "Config_v12" },
    KeySystem = false
})

-- ==========================================
-- ХЕЛПЕРЫ
-- ==========================================
local function GetChar()
    local c = LocalPlayer.Character
    if c and c:FindFirstChild("Humanoid") and c.Humanoid.Health > 0 then return c end
    return nil
end

local function GetHRP()
    local c = GetChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- Безопасный телепорт (не убивает и не откидывает)
local function SafeTeleport(cf)
    local hrp = GetHRP()
    if not hrp then return false end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    for i = 1, 4 do
        hrp.CFrame = cf
        RunService.Heartbeat:Wait()
    end
    hrp.AssemblyLinearVelocity = Vector3.zero
    return true
end

-- ==========================================
-- ВКЛАДКА 1: ГЛАВНАЯ
-- ==========================================
local MainTab = Window:CreateTab("Главная", 4483362458)
MainTab:CreateSection("Статус")
MainTab:CreateParagraph({ Title = "Katsuko Hub v1.2", Content = "Исправлены: авто-кража, ноуклип, темы, метки, ESP-таймеры. Добавлены: Aura, уведомления о брейнротах." })

MainTab:CreateToggle({
    Name = "Байпас антикика",
    CurrentValue = Settings.AntiKick,
    Flag = "AntiKick",
    Callback = function(v) Settings.AntiKick = v; antiKickEnabled = v; SaveSettings() end
})
MainTab:CreateToggle({
    Name = "Обход античита",
    CurrentValue = Settings.AntiCheatBypass,
    Flag = "AntiCheatBypass",
    Callback = function(v) Settings.AntiCheatBypass = v; antiCheatEnabled = v; SaveSettings() end
})
MainTab:CreateButton({
    Name = "Применить защиту",
    Callback = function() pcall(SetupBypass); Rayfield:Notify({ Title = "Защита", Content = "Активирована", Duration = 3 }) end
})

-- ==========================================
-- ВКЛАДКА 2: КРАЖА
-- ==========================================
local StealTab = Window:CreateTab("Кража", 4483362458)
local StealKeywords = {"steal", "grab", "pick", "take", "украсть", "взять", "collect", "собрать"}

local function FindNearestStealPrompt()
    local hrp = GetHRP()
    if not hrp then return nil, nil, math.huge end
    local bestPrompt, bestPart, bestDist = nil, nil, math.huge
    local bases = Workspace:FindFirstChild("Bases") or Workspace
    for _, desc in ipairs(bases:GetDescendants()) do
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
                        bestDist = dist; bestPrompt = desc; bestPart = part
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
        if prompt.MaxActivationDistance < 60 then prompt.MaxActivationDistance = 60 end
    end)
    local ok = false
    if type(fireproximityprompt) == "function" then ok = pcall(fireproximityprompt, prompt) end
    if not ok then
        pcall(function() prompt:InputHoldBegin(); task.wait(0.05); prompt:InputHoldEnd() end)
    end
    return ok
end

local function FastSteal(prompt, part)
    if not prompt then return false end
    if part then
        local hrp = GetHRP()
        if hrp and (hrp.Position - part.Position).Magnitude > 12 then
            SafeTeleport(CFrame.new(part.Position + Vector3.new(0, 3, 0)))
            task.wait(0.15)
        end
    end
    return FirePrompt(prompt)
end

StealTab:CreateSection("Кража брейнротов")
StealTab:CreateButton({
    Name = "🥷 Украсть ближайший брейнрот",
    Callback = function()
        local p, part, dist = FindNearestStealPrompt()
        if not p then Rayfield:Notify({ Title = "Не найдено", Content = "Рядом нет брейнротов", Duration = 3 }) return end
        FastSteal(p, part)
        Rayfield:Notify({ Title = "Кража", Content = string.format("Украден (%d studs)", math.floor(dist)), Duration = 3 })
    end
})
StealTab:CreateToggle({
    Name = "Авто-кража",
    CurrentValue = Settings.AutoSteal,
    Flag = "AutoSteal",
    Callback = function(v)
        Settings.AutoSteal = v; SaveSettings()
        if v then
            task.spawn(function()
                while Settings.AutoSteal do
                    local p, part = FindNearestStealPrompt()
                    if p then FastSteal(p, part) end
                    task.wait(Settings.StealDelay)
                end
            end)
        end
    end
})
StealTab:CreateSlider({
    Name = "Задержка авто-кражи",
    Range = {0.1, 2}, Increment = 0.1, Suffix = " сек.", CurrentValue = Settings.StealDelay,
    Flag = "StealDelay",
    Callback = function(v) Settings.StealDelay = v; SaveSettings() end
})

-- ==========================================
-- ВКЛАДКА 3: МЕТКИ (ИСПРАВЛЕНО)
-- ==========================================
local WaypointTab = Window:CreateTab("Метки", 4483362458)

local function RefreshWaypointList()
    local opts = {}
    for name, _ in pairs(Settings.Waypoints) do table.insert(opts, name) end
    return opts
end

local waypointInput = WaypointTab:CreateInput({
    Name = "Название новой метки",
    PlaceholderText = "База, Магазин, Спавн...",
    RemoveTextAfterFocusLost = false,
    Flag = "WaypointName"
})

WaypointTab:CreateButton({
    Name = "📍 Создать метку здесь",
    Callback = function()
        local name = waypointInput and waypointInput.CurrentValue or ""
        if type(name) ~= "string" then name = tostring(name) end
        name = name:gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then
            Rayfield:Notify({ Title = "Ошибка", Content = "Введите название (не пустое)", Duration = 3 })
            return
        end
        local hrp = GetHRP()
        if not hrp then Rayfield:Notify({ Title = "Ошибка", Content = "Персонаж не загружен", Duration = 3 }) return end
        Settings.Waypoints[name] = { x = hrp.Position.X, y = hrp.Position.Y, z = hrp.Position.Z }
        SaveSettings()
        Rayfield:Notify({ Title = "Метка создана", Content = name .. " сохранена", Duration = 3 })
    end
})

WaypointTab:CreateDropdown({
    Name = "Список меток",
    Options = RefreshWaypointList(),
    CurrentOption = "",
    Flag = "WaypointSelect",
    Callback = function(opt) _G.SelectedWaypoint = opt end
})

WaypointTab:CreateButton({
    Name = "🚀 Телепорт к выбранной метке",
    Callback = function()
        if _G.SelectedWaypoint and Settings.Waypoints[_G.SelectedWaypoint] then
            local wp = Settings.Waypoints[_G.SelectedWaypoint]
            SafeTeleport(CFrame.new(Vector3.new(wp.x, wp.y + 3, wp.z)))
            Rayfield:Notify({ Title = "Телепорт", Content = "К метке: " .. _G.SelectedWaypoint, Duration = 3 })
        else
            Rayfield:Notify({ Title = "Ошибка", Content = "Выберите метку из списка", Duration = 3 })
        end
    end
})

WaypointTab:CreateButton({
    Name = "🗑️ Удалить все метки",
    Callback = function() Settings.Waypoints = {}; SaveSettings(); Rayfield:Notify({ Title = "Готово", Content = "Метки очищены", Duration = 3 }) end
})

-- ==========================================
-- ВКЛАДКА 4: ЗАЩИТА (NOCLIP + ANTI-STUN)
-- ==========================================
local ProtectTab = Window:CreateTab("Защита", 4483362458)

local noclipActive = Settings.Noclip
local noclipConn

local function StartNoclip()
    noclipActive = true
    if noclipConn then return end
    noclipConn = RunService.Stepped:Connect(function()
        if not noclipActive then return end
        local char = LocalPlayer.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end)
end

local function StopNoclip()
    noclipActive = false
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    local char = LocalPlayer.Character
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then part.CanCollide = true end
        end
    end
end

local antiStunActive = Settings.AntiStun
local antiStunConn

local function CleanCharacter(char)
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if hum.PlatformStand then hum.PlatformStand = false end
    if hum.Sit then hum.Sit = false end
    local state = hum:GetState()
    if state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.FallingDown then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end
    if hum.WalkSpeed < 16 then hum.WalkSpeed = 16 end
    if hum.JumpPower and hum.JumpPower < 50 then hum.JumpPower = 50 end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BallSocketConstraint") or v:IsA("HingeConstraint") or v:IsA("RopeConstraint") then
            pcall(function() v:Destroy() end)
        elseif v:IsA("Motor6D") and not v.Enabled then v.Enabled = true end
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
        if LocalPlayer.Character then CleanCharacter(LocalPlayer.Character) end
    end)
end

local function StopAntiStun()
    antiStunActive = false
    if antiStunConn then RunService:UnbindFromRenderStep("KatsukoAntiStun"); antiStunConn = nil end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if antiStunActive then DisableBadStates() end
end)

ProtectTab:CreateSection("Noclip")
ProtectTab:CreateToggle({
    Name = "Ноуклип (сквозь стены)",
    CurrentValue = Settings.Noclip,
    Flag = "Noclip",
    Callback = function(v) Settings.Noclip = v; if v then StartNoclip() else StopNoclip() end; SaveSettings() end
})
ProtectTab:CreateSection("Anti-Stun")
ProtectTab:CreateToggle({
    Name = "Anti-Stun (не падать от дубинок)",
    CurrentValue = Settings.AntiStun,
    Flag = "AntiStun",
    Callback = function(v) Settings.AntiStun = v; if v then StartAntiStun() else StopAntiStun() end; SaveSettings() end
})
ProtectTab:CreateButton({
    Name = "Применить Anti-Stun сейчас",
    Callback = function() DisableBadStates(); CleanCharacter(LocalPlayer.Character); Rayfield:Notify({ Title = "Anti-Stun", Content = "Состояния сброшены", Duration = 3 }) end
})

-- ==========================================
-- ВКЛАДКА 5: САЙЛЕНТ-АИМ (AURA)
-- ==========================================
local AuraTab = Window:CreateTab("Сайлент-Аим", 4483362458)

local function FindNearestPlayer()
    local hrp = GetHRP()
    if not hrp then return nil end
    local nearest, nearestDist = nil, Settings.AuraRadius
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local ehrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if ehrp then
                local dist = (hrp.Position - ehrp.Position).Magnitude
                if dist < nearestDist then nearestDist = dist; nearest = ehrp end
            end
        end
    end
    return nearest
end

task.spawn(function()
    while true do
        if Settings.AuraEnabled then
            local target = FindNearestPlayer()
            if target then
                -- Сайлент-аим: активируем промпты атаки/удара рядом с целью
                for _, desc in ipairs(Workspace:GetDescendants()) do
                    if desc:IsA("ProximityPrompt") then
                        local name = (desc.Name .. " " .. (desc.ActionText or "")):lower()
                        if name:find("hit") or name:find("attack") or name:find("punch") or name:find("удар") then
                            local part = desc.Parent
                            if part and part:IsA("BasePart") and (part.Position - target.Position).Magnitude < Settings.AuraRadius then
                                pcall(function() desc.HoldDuration = 0; fireproximityprompt(desc) end)
                            end
                        end
                    end
                end
            end
        end
        task.wait(Settings.AuraDelay)
    end
end)

AuraTab:CreateSection("Сайлент-аим (Aura)")
AuraTab:CreateToggle({
    Name = "Включить Aura",
    CurrentValue = Settings.AuraEnabled,
    Flag = "AuraEnabled",
    Callback = function(v) Settings.AuraEnabled = v; SaveSettings() end
})
AuraTab:CreateSlider({
    Name = "Радиус Aura",
    Range = {10, 80}, Increment = 5, Suffix = " studs", CurrentValue = Settings.AuraRadius,
    Flag = "AuraRadius",
    Callback = function(v) Settings.AuraRadius = v; SaveSettings() end
})
AuraTab:CreateSlider({
    Name = "Задержка Aura",
    Range = {0.1, 1.5}, Increment = 0.1, Suffix = " сек.", CurrentValue = Settings.AuraDelay,
    Flag = "AuraDelay",
    Callback = function(v) Settings.AuraDelay = v; SaveSettings() end
})

-- ==========================================
-- ВКЛАДКА 6: АИМ-АССИСТ (ПЛАВНЫЙ)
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
            local ehrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if ehrp then
                local dist = (hrp.Position - ehrp.Position).Magnitude
                if dist < nearestDist then nearestDist = dist; nearest = ehrp end
            end
        end
    end
    return nearest
end

task.spawn(function()
    while true do
        if aimEnabled then
            local target = FindNearestEnemy()
            if target then
                local cam = Workspace.CurrentCamera
                local currentCF = cam.CFrame
                local targetCF = CFrame.new(currentCF.Position, target.Position + Vector3.new(0, 1, 0))
                cam.CFrame = currentCF:Lerp(targetCF, math.clamp(aimSmoothness * 0.1, 0, 1))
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
    Callback = function(v) Settings.AimAssist = v; aimEnabled = v; SaveSettings() end
})
AimTab:CreateSlider({
    Name = "Радиус",
    Range = {50, 400}, Increment = 10, Suffix = " studs", CurrentValue = Settings.AimRadius,
    Flag = "AimRadius",
    Callback = function(v) Settings.AimRadius = v; aimRadius = v; SaveSettings() end
})
AimTab:CreateSlider({
    Name = "Плавность",
    Range = {0.1, 0.9}, Increment = 0.05, Suffix = "", CurrentValue = Settings.AimSmoothness,
    Flag = "AimSmoothness",
    Callback = function(v) Settings.AimSmoothness = v; aimSmoothness = v; SaveSettings() end
})

-- ==========================================
-- ВКЛАДКА 7: ESP / ТАЙМЕРЫ БАЗ (ИСПРАВЛЕНО)
-- ==========================================
local EspTab = Window:CreateTab("ESP / Таймеры", 4483362458)
local baseESP = {}

local function ClearBaseESP()
    for _, obj in ipairs(baseESP) do pcall(function() if obj and obj.Parent then obj:Destroy() end end) end
    table.clear(baseESP)
end

local function CreateBaseESP(player)
    local bases = Workspace:FindFirstChild("Bases") or Workspace:FindFirstChild("Base")
    if not bases then return end
    for _, model in ipairs(bases:GetChildren()) do
        if model:IsA("Model") and model.Name:lower():find(player.Name:lower(), 1, true) then
            local part = model:FindFirstChildWhichIsA("BasePart", true)
            if not part then continue end
            local bb = Instance.new("BillboardGui")
            bb.Name = "KatsukoBaseTimer"
            bb.Adornee = part
            bb.Size = UDim2.new(0, 160, 0, 50)
            bb.StudsOffset = Vector3.new(0, 6, 0)
            bb.AlwaysOnTop = true
            bb.Parent = part
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 12
            lbl.Text = player.DisplayName .. "\nЗагрузка..."
            lbl.Parent = bb
            table.insert(baseESP, bb)
            task.spawn(function()
                while Settings.ShowBaseTimers and bb.Parent do
                    local status, color = "Неизвестно", Color3.fromRGB(200,200,200)
                    for _, desc in ipairs(model:GetDescendants()) do
                        if desc:IsA("TextLabel") then
                            local txt = desc.Text:lower()
                            if txt:find("locked") or txt:find("заблокировано") then
                                local secs = txt:match("(%d+)")
                                status = secs and ("🔒 " .. secs .. " сек.") or "🔒 Locked"
                                color = Color3.fromRGB(255,100,100)
                                break
                            elseif txt:find("unlocked") or txt:find("открыто") then
                                status = "🔓 Открыто"; color = Color3.fromRGB(100,255,100); break
                            end
                        end
                    end
                    lbl.Text = player.DisplayName .. "\n" .. status
                    lbl.TextColor3 = color
                    task.wait(0.5)
                end
            end)
        end
    end
end

EspTab:CreateSection("ESP баз и таймеры")
EspTab:CreateToggle({
    Name = "Показывать таймеры баз",
    CurrentValue = Settings.ShowBaseTimers,
    Flag = "ShowBaseTimers",
    Callback = function(v)
        Settings.ShowBaseTimers = v
        if not v then ClearBaseESP()
        else
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then pcall(CreateBaseESP, plr) end
            end
        end
        SaveSettings()
    end
})
EspTab:CreateButton({
    Name = "🔄 Обновить ESP",
    Callback = function()
        ClearBaseESP()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then pcall(CreateBaseESP, plr) end
        end
        Rayfield:Notify({ Title = "ESP обновлён", Content = "Таймеры загружены", Duration = 3 })
    end
})

-- ==========================================
-- ВКЛАДКА 8: BRAINROTS (УВЕДОМЛЕНИЯ)
-- ==========================================
local BrainrotTab = Window:CreateTab("Brainrots", 4483362458)
local RarityList = {"Brainrot God", "Secret", "Mythic", "Legendary", "Epic", "Diamond", "Rainbow", "Lucky Blocks"}

BrainrotTab:CreateSection("Уведомления о появлении")
local rarityDropdown = BrainrotTab:CreateDropdown({
    Name = "Отслеживаемая редкость",
    Options = RarityList,
    CurrentOption = Settings.AlertRarity,
    Flag = "AlertRarity",
    Callback = function(opt) Settings.AlertRarity = opt; SaveSettings() end
})

BrainrotTab:CreateToggle({
    Name = "Включить уведомления",
    CurrentValue = Settings.BrainrotAlerts,
    Flag = "BrainrotAlerts",
    Callback = function(v) Settings.BrainrotAlerts = v; SaveSettings() end
})

BrainrotTab:CreateButton({
    Name = "🔊 Проверить звук",
    Callback = function()
        local sound = Instance.new("Sound", LocalPlayer:WaitForChild("PlayerGui"))
        sound.SoundId = "rbxassetid://9120386436" -- громкий сигнал
        sound.Volume = 3
        sound:Play()
        Rayfield:Notify({ Title = "Звук", Content = "Проверка уведомления", Duration = 3 })
    end
})

-- Отслеживание появления на Red Carpet
task.spawn(function()
    local redCarpet = Workspace:FindFirstChild("RedCarpet") or Workspace:FindFirstChild("Red Carpet")
    if not redCarpet then return end
    redCarpet.DescendantAdded:Connect(function(desc)
        if not Settings.BrainrotAlerts then return end
        if desc:IsA("Model") or desc:IsA("BasePart") then
            local rarity = desc:GetAttribute("Rarity") or desc:GetAttribute("Tier") or desc.Name
            if rarity and tostring(rarity):lower():find(Settings.AlertRarity:lower(), 1, true) then
                local sound = Instance.new("Sound", LocalPlayer:WaitForChild("PlayerGui"))
                sound.SoundId = "rbxassetid://9120386436"
                sound.Volume = 3
                sound:Play()
                Rayfield:Notify({
                    Title = "🚨 РЕДКИЙ БРЕЙНРОТ!",
                    Content = Settings.AlertRarity .. " появился на дорожке!",
                    Duration = 10
                })
                task.wait(5)
                sound:Destroy()
            end
        end
    end)
end)

-- ==========================================
-- ВКЛАДКА 9: ТЕМЫ (ИСПРАВЛЕНО)
-- ==========================================
local ThemeTab = Window:CreateTab("Темы", 4483362458)
local themeList = {"Default", "AmberGlow", "Amethyst", "Bloom", "DarkBlue", "Green", "Light", "Ocean", "Serenity"}

ThemeTab:CreateSection("Оформление")
ThemeTab:CreateDropdown({
    Name = "Тема интерфейса",
    Options = themeList,
    CurrentOption = Settings.Theme,
    Flag = "Theme",
    Callback = function(opt)
        Settings.Theme = opt
        pcall(function() Window:ModifyTheme(opt) end) -- ИСПРАВЛЕНО: ModifyTheme вместо SetTheme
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
                        if lbl and lbl.Text:find(plr.DisplayName, 1, true) then already = true; break end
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
    Title = "Katsuko Hub v1.2",
    Content = "Загружено. Авто-кража, ноуклип, темы, ESP и Aura исправлены!",
    Duration = 5
})