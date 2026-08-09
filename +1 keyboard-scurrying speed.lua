--[[
    ====================================================================================================
    Project: HitTop 1.0 Pro (No Stages, No AutoFarm, Waypoints Refresh & Config System)
    ====================================================================================================
]]--

-- // 1. SYSTEM SERVICES DECLARATION //
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local localPlayer = Players.LocalPlayer

-- // 2. INSTANCE CLEANUP & SAFETY CHECK //
if _G.HitTopLoaded then
    pcall(function()
        if CoreGui:FindFirstChild("HitTopLoadingGui") then CoreGui.HitTopLoadingGui:Destroy() end
        if CoreGui:FindFirstChild("HitTopToggleGui") then CoreGui.HitTopToggleGui:Destroy() end
        if CoreGui:FindFirstChild("HitTopMainGui") then CoreGui.HitTopMainGui:Destroy() end
    end)
end
_G.HitTopLoaded = true

-- // 3. GLOBAL CONFIGURATION & CONFIG SYSTEM //
local ConfigFileName = "HitTop_Config.json"

local AppConfig = {
    Language = "RU",
    DeviceMode = "PC",
    MenuTheme = "Darker",
    MenuFont = Enum.Font.Gotham,
    
    -- Utilities
    FlyEnabled = false,
    FlySpeed = 75,
    NoClip = false,
    WalkSpeed = 24,
    JumpPower = 70,
    FullBright = false,
    CameraFOV = 70,
    SelectedTargetPlayer = "",
    WaypointsList = {},
    SelectedWaypointName = "Нет точек",
    NewWaypointInput = "Точка 1"
}

local function SaveConfig()
    pcall(function()
        local data = {
            Language = AppConfig.Language,
            DeviceMode = AppConfig.DeviceMode,
            MenuTheme = AppConfig.MenuTheme,
            WalkSpeed = AppConfig.WalkSpeed,
            JumpPower = AppConfig.JumpPower,
            FlySpeed = AppConfig.FlySpeed,
            CameraFOV = AppConfig.CameraFOV
        }
        if writefile then
            writefile(ConfigFileName, HttpService:JSONEncode(data))
        end
    end)
end

local function LoadConfig()
    pcall(function()
        if readfile and isfile and isfile(ConfigFileName) then
            local content = readfile(ConfigFileName)
            local data = HttpService:JSONDecode(content)
            if data then
                if data.Language then AppConfig.Language = data.Language end
                if data.DeviceMode then AppConfig.DeviceMode = data.DeviceMode end
                if data.MenuTheme then AppConfig.MenuTheme = data.MenuTheme end
                if data.WalkSpeed then AppConfig.WalkSpeed = data.WalkSpeed end
                if data.JumpPower then AppConfig.JumpPower = data.JumpPower end
                if data.FlySpeed then AppConfig.FlySpeed = data.FlySpeed end
                if data.CameraFOV then AppConfig.CameraFOV = data.CameraFOV end
            end
        end
    end)
end

LoadConfig()

-- // 4. LOCALIZATION DICTIONARY (RU / EN) //
local LocText = {
    RU = {
        WindowTitle = "HitTop 1.0 Pro [Конфиги & Точки]",
        SubTitle = "Управление, Телепорт и Настройка",
        Home = "Главная",
        Players = "Игроки",
        Movement = "Движение",
        World = "Мир",
        Visuals = "Визуал",
        Waypoints = "Точки",
        Settings = "Настройки",
        ToggleMenu = "HitTop Меню",
        LaunchBtn = "ЗАПУСТИТЬ ХАБ",
        Running = "ЗАГРУЗКА...",
        Ready = "Все системы успешно запущены!"
    },
    EN = {
        WindowTitle = "HitTop 1.0 Pro [Configs & Waypoints]",
        SubTitle = "Control, Teleport & Customization",
        Home = "Home",
        Players = "Players",
        Movement = "Movement",
        World = "World",
        Visuals = "Visuals",
        Waypoints = "Waypoints",
        Settings = "Settings",
        ToggleMenu = "HitTop Menu",
        LaunchBtn = "LAUNCH HUB",
        Running = "LOADING...",
        Ready = "All systems successfully launched!"
    }
}

local function L(key)
    local lang = AppConfig.Language or "RU"
    if LocText[lang] and LocText[lang][key] then
        return LocText[lang][key]
    end
    return LocText["RU"][key] or key
end

local function GetCharacter() return localPlayer.Character end
local function GetHumanoid() local c = GetCharacter() return c and c:FindFirstChildOfClass("Humanoid") end
local function GetRootPart() local c = GetCharacter() return c and c:FindFirstChild("HumanoidRootPart") end
local function ZeroVelocity() 
    local hrp = GetRootPart() 
    local hum = GetHumanoid()
    if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end 
    if hum then hum:MoveTo(hrp and hrp.Position or Vector3.new(0,0,0)) end
end

-- // 5. LOADING SCREEN WITH DEVICE & LANGUAGE SELECTION //
local loadingGui = Instance.new("ScreenGui")
loadingGui.Name = "HitTopLoadingGui"
loadingGui.Parent = CoreGui
loadingGui.IgnoreGuiInset = true

local cosmicBg = Instance.new("Frame")
cosmicBg.Size = UDim2.new(1, 0, 1, 0)
cosmicBg.BackgroundColor3 = Color3.fromRGB(5, 5, 10)
cosmicBg.BorderSizePixel = 0
cosmicBg.Parent = loadingGui

local loadingCard = Instance.new("Frame")
loadingCard.Size = UDim2.new(0, 520, 0, 400)
loadingCard.Position = UDim2.new(0.5, -260, 0.5, -200)
loadingCard.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
loadingCard.Parent = loadingGui
Instance.new("UICorner", loadingCard).CornerRadius = UDim.new(0, 16)

local loadingTitle = Instance.new("TextLabel")
loadingTitle.Size = UDim2.new(1, 0, 0, 40)
loadingTitle.Position = UDim2.new(0, 0, 0, 20)
loadingTitle.BackgroundTransparency = 1
loadingTitle.Text = "HITTOP 1.0 PRO SETUP"
loadingTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
loadingTitle.TextSize = 20
loadingTitle.Font = Enum.Font.GothamBold
loadingTitle.Parent = loadingCard

-- Device selector
local deviceLabel = Instance.new("TextLabel")
deviceLabel.Size = UDim2.new(1, -40, 0, 25)
deviceLabel.Position = UDim2.new(0, 20, 0, 70)
deviceLabel.BackgroundTransparency = 1
deviceLabel.Text = "Выбор устройства / Device:"
deviceLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
deviceLabel.TextSize = 13
deviceLabel.Font = Enum.Font.Gotham
deviceLabel.TextXAlignment = Enum.TextXAlignment.Left
deviceLabel.Parent = loadingCard

local pcBtn = Instance.new("TextButton")
pcBtn.Size = UDim2.new(0.5, -25, 0, 35)
pcBtn.Position = UDim2.new(0, 20, 0, 100)
pcBtn.BackgroundColor3 = AppConfig.DeviceMode == "PC" and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(25, 25, 38)
pcBtn.Text = "ПК (PC)"
pcBtn.TextColor3 = AppConfig.DeviceMode == "PC" and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 175)
pcBtn.Font = Enum.Font.GothamBold
pcBtn.TextSize = 14
pcBtn.Parent = loadingCard
Instance.new("UICorner", pcBtn).CornerRadius = UDim.new(0, 8)

local mobileBtn = Instance.new("TextButton")
mobileBtn.Size = UDim2.new(0.5, -25, 0, 35)
mobileBtn.Position = UDim2.new(0.5, 5, 0, 100)
mobileBtn.BackgroundColor3 = AppConfig.DeviceMode == "Mobile" and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(25, 25, 38)
mobileBtn.Text = "Телефон (Mobile)"
mobileBtn.TextColor3 = AppConfig.DeviceMode == "Mobile" and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 175)
mobileBtn.Font = Enum.Font.GothamBold
mobileBtn.TextSize = 14
mobileBtn.Parent = loadingCard
Instance.new("UICorner", mobileBtn).CornerRadius = UDim.new(0, 8)

pcBtn.MouseButton1Click:Connect(function()
    AppConfig.DeviceMode = "PC"
    pcBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    pcBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    mobileBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
    mobileBtn.TextColor3 = Color3.fromRGB(150, 150, 175)
    SaveConfig()
end)

mobileBtn.MouseButton1Click:Connect(function()
    AppConfig.DeviceMode = "Mobile"
    mobileBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    mobileBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    pcBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
    pcBtn.TextColor3 = Color3.fromRGB(150, 150, 175)
    SaveConfig()
end)

-- Language selector
local langLabel = Instance.new("TextLabel")
langLabel.Size = UDim2.new(1, -40, 0, 25)
langLabel.Position = UDim2.new(0, 20, 0, 145)
langLabel.BackgroundTransparency = 1
langLabel.Text = "Выбор языка / Language:"
langLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
langLabel.TextSize = 13
langLabel.Font = Enum.Font.Gotham
langLabel.TextXAlignment = Enum.TextXAlignment.Left
langLabel.Parent = loadingCard

local ruBtn = Instance.new("TextButton")
ruBtn.Size = UDim2.new(0.5, -25, 0, 35)
ruBtn.Position = UDim2.new(0, 20, 0, 175)
ruBtn.BackgroundColor3 = AppConfig.Language == "RU" and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(25, 25, 38)
ruBtn.Text = "Русский"
ruBtn.TextColor3 = AppConfig.Language == "RU" and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 175)
ruBtn.Font = Enum.Font.GothamBold
ruBtn.TextSize = 14
ruBtn.Parent = loadingCard
Instance.new("UICorner", ruBtn).CornerRadius = UDim.new(0, 8)

local enBtn = Instance.new("TextButton")
enBtn.Size = UDim2.new(0.5, -25, 0, 35)
enBtn.Position = UDim2.new(0.5, 5, 0, 175)
enBtn.BackgroundColor3 = AppConfig.Language == "EN" and Color3.fromRGB(88, 101, 242) or Color3.fromRGB(25, 25, 38)
enBtn.Text = "English"
enBtn.TextColor3 = AppConfig.Language == "EN" and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 175)
enBtn.Font = Enum.Font.GothamBold
enBtn.TextSize = 14
enBtn.Parent = loadingCard
Instance.new("UICorner", enBtn).CornerRadius = UDim.new(0, 8)

ruBtn.MouseButton1Click:Connect(function()
    AppConfig.Language = "RU"
    ruBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    ruBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    enBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
    enBtn.TextColor3 = Color3.fromRGB(150, 150, 175)
    SaveConfig()
end)

enBtn.MouseButton1Click:Connect(function()
    AppConfig.Language = "EN"
    enBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    enBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ruBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
    ruBtn.TextColor3 = Color3.fromRGB(150, 150, 175)
    SaveConfig()
end)

-- Launch Button
local launchBtn = Instance.new("TextButton")
launchBtn.Size = UDim2.new(1, -40, 0, 42)
launchBtn.Position = UDim2.new(0, 20, 0, 230)
launchBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
launchBtn.Text = "ЗАПУСТИТЬ ХАБ"
launchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
launchBtn.TextSize = 15
launchBtn.Font = Enum.Font.GothamBold
launchBtn.Parent = loadingCard
Instance.new("UICorner", launchBtn).CornerRadius = UDim.new(0, 10)

local loadBarBg = Instance.new("Frame")
loadBarBg.Size = UDim2.new(1, -40, 0, 8)
loadBarBg.Position = UDim2.new(0, 20, 0, 290)
loadBarBg.BackgroundColor3 = Color3.fromRGB(20, 20, 32)
loadBarBg.Parent = loadingCard
Instance.new("UICorner", loadBarBg).CornerRadius = UDim.new(1, 0)

local loadBarFill = Instance.new("Frame")
loadBarFill.Size = UDim2.new(0, 0, 1, 0)
loadBarFill.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
loadBarFill.Parent = loadBarBg
Instance.new("UICorner", loadBarFill).CornerRadius = UDim.new(1, 0)

local loadStatusLabel = Instance.new("TextLabel")
loadStatusLabel.Size = UDim2.new(1, 0, 0, 30)
loadStatusLabel.Position = UDim2.new(0, 0, 0, 315)
loadStatusLabel.BackgroundTransparency = 1
loadStatusLabel.Text = "Выберите устройство и язык..."
loadStatusLabel.TextColor3 = Color3.fromRGB(150, 150, 175)
loadStatusLabel.TextSize = 13
loadStatusLabel.Font = Enum.Font.Gotham
loadStatusLabel.Parent = loadingCard

local loadingComplete = false
launchBtn.MouseButton1Click:Connect(function()
    launchBtn.Active = false
    launchBtn.Text = L("Running")
    task.spawn(function()
        for i = 1, 100 do
            task.wait(0.01)
            loadBarFill.Size = UDim2.new(i / 100, 0, 1, 0)
            if i == 50 then loadStatusLabel.Text = "Инициализация интерфейса..." end
        end
        task.wait(0.2)
        loadingGui:Destroy()
        loadingComplete = true
    end)
end)

while not loadingComplete do task.wait(0.1) end

-- Anti-walk bug fix on start
task.spawn(function()
    task.wait(0.3)
    local hum = GetHumanoid()
    local hrp = GetRootPart()
    if hum and hrp then
        hum:MoveTo(hrp.Position)
    end
end)

-- // 6. TOP-CENTER TOGGLE BUTTON //
local toggleGui = Instance.new("ScreenGui")
toggleGui.Name = "HitTopToggleGui"
toggleGui.Parent = CoreGui

local toggleBtn = Instance.new("TextButton")
if AppConfig.DeviceMode == "Mobile" then
    toggleBtn.Size = UDim2.new(0, 170, 0, 48)
    toggleBtn.Position = UDim2.new(0.5, -85, 0, 10)
    toggleBtn.TextSize = 15
else
    toggleBtn.Size = UDim2.new(0, 150, 0, 40)
    toggleBtn.Position = UDim2.new(0.5, -75, 0, 12)
    toggleBtn.TextSize = 14
end

toggleBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 24)
toggleBtn.Text = L("ToggleMenu")
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = toggleGui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)

-- // 7. FLUENT UI LIBRARY //
local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Window = Fluent:CreateWindow({
    Title = L("WindowTitle"),
    SubTitle = L("SubTitle"),
    TabWidth = 160,
    Size = UDim2.fromOffset(680, 540),
    Acrylic = true,
    Theme = AppConfig.MenuTheme,
    MinimizeKey = Enum.KeyCode.LeftControl
})

local windowMinimized = false
toggleBtn.MouseButton1Click:Connect(function()
    windowMinimized = not windowMinimized
    pcall(function() Window:Minimize() end)
    toggleBtn.BackgroundColor3 = not windowMinimized and Color3.fromRGB(15, 15, 24) or Color3.fromRGB(88, 101, 242)
end)

local Tabs = {
    Home = Window:AddTab({ Title = L("Home"), Icon = "home" }),
    Players = Window:AddTab({ Title = L("Players"), Icon = "users" }),
    Movement = Window:AddTab({ Title = L("Movement"), Icon = "navigation" }),
    World = Window:AddTab({ Title = L("World"), Icon = "sun" }),
    Visuals = Window:AddTab({ Title = L("Visuals"), Icon = "eye" }),
    Waypoints = Window:AddTab({ Title = L("Waypoints"), Icon = "map-pin" }),
    Settings = Window:AddTab({ Title = L("Settings"), Icon = "settings" })
}

-- // 8. HOME TAB //
Tabs.Home:AddParagraph({
    Title = "HitTop 1.0 Pro",
    Content = string.format("Устройство: %s | Язык: %s\nКонфигурации сохраняются автоматически при изменении настроек.", AppConfig.DeviceMode, AppConfig.Language)
})

-- // 9. PLAYERS //
local function GetPlayerNamesList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= localPlayer then table.insert(list, p.Name) end
    end
    if #list == 0 then table.insert(list, "Нет игроков") end
    return list
end

local playerDropdown = Tabs.Players:AddDropdown("SelectPlayerDropdown", {
    Title = "Выбрать игрока",
    Values = GetPlayerNamesList(),
    Default = 1,
    Callback = function(v) AppConfig.SelectedTargetPlayer = v end
})

Tabs.Players:AddButton({
    Title = "Обновить список игроков",
    Callback = function() playerDropdown:SetValues(GetPlayerNamesList()) end
})

Tabs.Players:AddButton({
    Title = "Телепортироваться к игроку",
    Callback = function()
        local tpP = Players:FindFirstChild(AppConfig.SelectedTargetPlayer)
        if tpP and tpP.Character and tpP.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = GetRootPart()
            if hrp then
                hrp.CFrame = tpP.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
                ZeroVelocity()
                Fluent:Notify({Title = "HitTop TP", Content = "Телепорт к: " .. tpP.Name, Duration = 2})
            end
        end
    end
})

-- // 10. MOVEMENT //
Tabs.Movement:AddSlider("WalkSpeedSlider", {
    Title = "Скорость ходьбы",
    Default = AppConfig.WalkSpeed,
    Min = 16,
    Max = 250,
    Rounding = 0,
    Callback = function(v) 
        AppConfig.WalkSpeed = v 
        SaveConfig()
    end
})

Tabs.Movement:AddSlider("JumpPowerSlider", {
    Title = "Сила прыжка",
    Default = AppConfig.JumpPower,
    Min = 50,
    Max = 350,
    Rounding = 0,
    Callback = function(v) 
        AppConfig.JumpPower = v 
        SaveConfig()
    end
})

RunService.Heartbeat:Connect(function()
    local hum = GetHumanoid()
    if hum then
        if hum.WalkSpeed ~= AppConfig.WalkSpeed then hum.WalkSpeed = AppConfig.WalkSpeed end
        if hum.JumpPower ~= AppConfig.JumpPower then
            hum.UseJumpPower = true
            hum.JumpPower = AppConfig.JumpPower
        end
    end
end)

Tabs.Movement:AddToggle("FlyToggle", {
    Title = "Свободный полет",
    Default = false
}):OnChanged(function(v)
    AppConfig.FlyEnabled = v
    local hum = GetHumanoid()
    if hum then hum.PlatformStand = v end
end)

Tabs.Movement:AddSlider("FlySpeedSlider", {
    Title = "Скорость полета",
    Default = AppConfig.FlySpeed,
    Min = 10,
    Max = 250,
    Rounding = 0,
    Callback = function(v) 
        AppConfig.FlySpeed = v 
        SaveConfig()
    end
})

RunService.RenderStepped:Connect(function()
    if AppConfig.FlyEnabled then
        local hrp = GetRootPart()
        local cam = Workspace.CurrentCamera
        if hrp and cam then
            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            local moveVector = Vector3.new()
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVector = moveVector + cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVector = moveVector - cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVector = moveVector - cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVector = moveVector + cam.CFrame.RightVector end
            hrp.CFrame = hrp.CFrame + (moveVector * (AppConfig.FlySpeed / 30))
        end
    end
end)

Tabs.Movement:AddToggle("NoClipToggle", {
    Title = "NoClip (Сквозь стены)",
    Default = false
}):OnChanged(function(v) AppConfig.NoClip = v end)

RunService.Stepped:Connect(function()
    if AppConfig.NoClip then
        local char = GetCharacter()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end
end)

-- // 11. WORLD & VISUALS //
Tabs.World:AddToggle("FullBrightToggle", {
    Title = "Полное освещение",
    Default = false
}):OnChanged(function(v)
    if v then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
    else
        Lighting.GlobalShadows = true
    end
end)

Tabs.Visuals:AddSlider("FOVSlider", {
    Title = "Угол обзора камеры (FOV)",
    Default = AppConfig.CameraFOV,
    Min = 50,
    Max = 120,
    Rounding = 0,
    Callback = function(v) 
        AppConfig.CameraFOV = v
        SaveConfig()
        pcall(function() Workspace.CurrentCamera.FieldOfView = v end) 
    end
})

-- // 12. WAYPOINTS WITH REFRESH BUTTON //
Tabs.Waypoints:AddInput("WaypointNameInput", {
    Title = "Имя точки",
    Default = "Моя точка 1",
    Placeholder = "Введите имя...",
    Callback = function(v) AppConfig.NewWaypointInput = v end
})

Tabs.Waypoints:AddButton({
    Title = "💾 Сохранить позицию",
    Callback = function()
        local hrp = GetRootPart()
        if hrp then
            AppConfig.WaypointsList[AppConfig.NewWaypointInput] = hrp.CFrame
            Fluent:Notify({Title = "Waypoints", Content = "Точка сохранена!", Duration = 2})
        end
    end
})

local function GetWaypointNamesList()
    local list = {}
    for name, _ in pairs(AppConfig.WaypointsList) do table.insert(list, name) end
    if #list == 0 then table.insert(list, "Нет точек") end
    return list
end

local wpDropdown = Tabs.Waypoints:AddDropdown("SelectWaypointDropdown", {
    Title = "Выбрать точку",
    Values = GetWaypointNamesList(),
    Default = 1,
    Callback = function(v) AppConfig.SelectedWaypointName = v end
})

Tabs.Waypoints:AddButton({
    Title = "🔄 Обновить список точек",
    Callback = function()
        wpDropdown:SetValues(GetWaypointNamesList())
        Fluent:Notify({Title = "Waypoints", Content = "Список точек обновлен!", Duration = 2})
    end
})

Tabs.Waypoints:AddButton({
    Title = "📍 Телепортироваться к точке",
    Callback = function()
        local cf = AppConfig.WaypointsList[AppConfig.SelectedWaypointName]
        if cf then
            local hrp = GetRootPart()
            if hrp then
                hrp.CFrame = cf + Vector3.new(0, 3, 0)
                ZeroVelocity()
                Fluent:Notify({Title = "HitTop TP", Content = "Телепорт к точке выполнен", Duration = 2})
            end
        end
    end
})

-- // 13. SETTINGS (THEME, FONT, CONFIGS & RESTART) //
local themeList = {"Darker", "Dark", "Light", "Rose", "Aqua"}
Tabs.Settings:AddDropdown("ThemeDropdown", {
    Title = "Тема (Цвет) меню",
    Values = themeList,
    Default = 1,
    Callback = function(v)
        AppConfig.MenuTheme = v
        SaveConfig()
        pcall(function()
            Fluent:SetTheme(v)
            Fluent:Notify({Title = "Настройки", Content = "Тема изменена на: " .. v, Duration = 2})
        end)
    end
})

local fontList = {"Gotham", "SourceSans", "Ubuntu", "Highway", "Code"}
local fontMapping = {
    ["Gotham"] = Enum.Font.Gotham,
    ["SourceSans"] = Enum.Font.SourceSans,
    ["Ubuntu"] = Enum.Font.Ubuntu,
    ["Highway"] = Enum.Font.Highway,
    ["Code"] = Enum.Font.Code
}

Tabs.Settings:AddDropdown("FontDropdown", {
    Title = "Шрифт меню",
    Values = fontList,
    Default = 1,
    Callback = function(v)
        AppConfig.MenuFont = fontMapping[v] or Enum.Font.Gotham
        SaveConfig()
        local selectedFont = AppConfig.MenuFont
        pcall(function()
            for _, guiObj in ipairs(CoreGui:GetDescendants()) do
                if guiObj:IsA("TextLabel") or guiObj:IsA("TextButton") or guiObj:IsA("TextBox") then
                    if guiObj.Font ~= Enum.Font.Code then
                        guiObj.Font = selectedFont
                    end
                end
            end
            Fluent:Notify({Title = "Настройки", Content = "Шрифт изменен на: " .. v, Duration = 2})
        end)
    end
})

Tabs.Settings:AddButton({
    Title = "💾 Сохранить конфиг вручную",
    Callback = function()
        SaveConfig()
        Fluent:Notify({Title = "Конфиг", Content = "Настройки успешно сохранены!", Duration = 2})
    end
})

Tabs.Settings:AddButton({
    Title = "🔄 Перезапустить скрипт",
    Callback = function()
        pcall(function()
            if CoreGui:FindFirstChild("HitTopToggleGui") then CoreGui.HitTopToggleGui:Destroy() end
            if Window and Window.Destroy then Window:Destroy() end
        end)
        _G.HitTopLoaded = nil
        TeleportService:Teleport(game.PlaceId, localPlayer)
    end
})

Fluent:Notify({
    Title = "HitTop 1.0 Pro",
    Content = L("Ready"),
    Duration = 4
})
