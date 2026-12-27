-- SERVICES
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- VARIABLES
local LocalPlayer = Players.LocalPlayer
local state = {
    mapDeleted = false, autoHidePlayers = false, guiHidden = false, antiAfk = false,
    lowBoost = false, medBoost = false, highBoost = false, ultraBoost = false,
    renderDisabled = false, graySky = false, running = true
}

local backups = {
    objects = {}, lighting = {}, materials = {}, players = {},
    skybox = {}, sounds = {}, graySky = {}, shadows = Lighting.GlobalShadows
}
local customGraySky = nil
local customGrayAtmo = nil

for _, eff in ipairs(Lighting:GetChildren()) do
    table.insert(backups.lighting, eff:Clone())
end

-- UI HELPERS
local function addCorner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = p
end

local function makeBtn(text, pos, size, color, parent, radius)
    local b = Instance.new("TextButton")
    b.Size, b.Position, b.BackgroundColor3 = size, pos, color
    b.Text, b.TextColor3 = text, Color3.fromRGB(255, 255, 255)
    b.Font, b.TextSize, b.Parent = Enum.Font.SourceSansBold, radius == 4 and 11 or 13, parent
    addCorner(b, radius or 5)
    return b
end

local function toggleStyle(btn, active, onText, offText, offColor, onTextCol, offTextCol)
    btn.Text = active and onText or offText
    btn.BackgroundColor3 = active and Color3.fromRGB(45, 140, 45) or offColor
    if onTextCol then btn.TextColor3 = active and onTextCol or offTextCol end
end

-- MAIN GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name, screenGui.ResetOnSpawn, screenGui.Parent = "FPS_Optimizer_Gui_Final", false, LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size, mainFrame.Position = UDim2.new(0, 260, 0, 350), UDim2.new(0.05, 0, 0.4, 0)
mainFrame.BackgroundColor3, mainFrame.BorderSizePixel = Color3.fromRGB(25, 25, 25), 0
mainFrame.Active, mainFrame.Draggable, mainFrame.Parent = true, true, screenGui
addCorner(mainFrame, 8)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size, titleLabel.Position, titleLabel.BackgroundTransparency = UDim2.new(1, 0, 0, 30), UDim2.new(0, 0, 0, 5), 1
titleLabel.Text, titleLabel.TextColor3 = "⚡ FPS BOOSTER ⚡", Color3.fromRGB(255, 255, 255)
titleLabel.Font, titleLabel.TextSize, titleLabel.Parent = Enum.Font.SourceSansBold, 16, mainFrame

local blackFrame = Instance.new("Frame")
blackFrame.Name, blackFrame.Size, blackFrame.BackgroundColor3 = "AntiRenderBlackFrame", UDim2.new(1, 0, 1, 0), Color3.fromRGB(0, 0, 0)
blackFrame.ZIndex, blackFrame.Visible, blackFrame.Parent = 999999, false, screenGui

-- TABS SETUP
local tabBtns, tabFrames = {}, {}
local tabConfigs = {{"General", 6, 75}, {"FPS Presets", 85, 85}, {"Rendering", 174, 80}}

for i, cfg in ipairs(tabConfigs) do
    local active = (i == 1)
    local btn = makeBtn(cfg[1], UDim2.new(0, cfg[2], 0, 35), UDim2.new(0, cfg[3], 0, 30), active and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(15, 15, 15), mainFrame, 4)
    btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 160)
    
    local frame = Instance.new("Frame")
    frame.Size, frame.Position, frame.BackgroundTransparency, frame.Visible, frame.Parent = UDim2.new(1, 0, 1, -75), UDim2.new(0, 0, 0, 75), 1, active, mainFrame
    
    tabBtns[i], tabFrames[i] = btn, frame
    btn.MouseButton1Click:Connect(function()
        for j = 1, 3 do
            tabFrames[j].Visible = (i == j)
            tabBtns[j].BackgroundColor3 = (i == j) and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(15, 15, 15)
            tabBtns[j].TextColor3 = (i == j) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 160)
        end
    end)
end

-- GENERAL ELEMENTS
local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size, fpsLabel.Position, fpsLabel.BackgroundTransparency = UDim2.new(0, 230, 0, 25), UDim2.new(0, 15, 0, 0), 1
fpsLabel.Text, fpsLabel.TextColor3 = "FPS: Calculating...", Color3.fromRGB(0, 255, 100)
fpsLabel.Font, fpsLabel.TextSize, fpsLabel.Parent = Enum.Font.SourceSansBold, 14, tabFrames[1]

local mapBtn = makeBtn("Delete Map (x2)", UDim2.new(0, 15, 0, 30), UDim2.new(0, 230, 0, 35), Color3.fromRGB(163, 162, 165), tabFrames[1])
mapBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
local playersBtn = makeBtn("Auto-Hide Players: OFF", UDim2.new(0, 15, 0, 75), UDim2.new(0, 230, 0, 35), Color3.fromRGB(200, 50, 50), tabFrames[1])
local guiBtn = makeBtn("Game GUI: VISIBLE", UDim2.new(0, 15, 0, 120), UDim2.new(0, 230, 0, 35), Color3.fromRGB(200, 120, 30), tabFrames[1])
local afkBtn = makeBtn("Anti-AFK: OFF", UDim2.new(0, 15, 0, 165), UDim2.new(0, 230, 0, 35), Color3.fromRGB(100, 50, 150), tabFrames[1])
local unloadBtn = makeBtn("Unload Script", UDim2.new(0, 15, 0, 210), UDim2.new(0, 230, 0, 35), Color3.fromRGB(120, 30, 30), tabFrames[1])

-- PRESETS & RENDERING ELEMENTS
local lowBtn = makeBtn("Low FPS Boost", UDim2.new(0, 15, 0, 15), UDim2.new(0, 230, 0, 35), Color3.fromRGB(60, 120, 60), tabFrames[2])
local medBtn = makeBtn("Medium FPS Boost", UDim2.new(0, 15, 0, 60), UDim2.new(0, 230, 0, 35), Color3.fromRGB(140, 110, 40), tabFrames[2])
local highBtn = makeBtn("High FPS Boost", UDim2.new(0, 15, 0, 105), UDim2.new(0, 230, 0, 35), Color3.fromRGB(150, 40, 40), tabFrames[2])
local ultraBtn = makeBtn("Ultra FPS Boost", UDim2.new(0, 15, 0, 150), UDim2.new(0, 230, 0, 35), Color3.fromRGB(90, 20, 120), tabFrames[2])

local freezeBtn = makeBtn("Black Screen Farm: OFF", UDim2.new(0, 15, 0, 10), UDim2.new(0, 230, 0, 35), Color3.fromRGB(70, 70, 150), tabFrames[3])
local graySkyBtn = makeBtn("Toggle Gray Sky: OFF", UDim2.new(0, 15, 0, 55), UDim2.new(0, 230, 0, 35), Color3.fromRGB(100, 100, 105), tabFrames[3])

-- RESTORE & OPTIMIZE HELPERS
local function resetLighting()
    Lighting.GlobalShadows = backups.shadows
    for _, e in ipairs(Lighting:GetChildren()) do pcall(function() e:Destroy() end) end
    for _, e in ipairs(backups.lighting) do pcall(function() e:Clone().Parent = Lighting end) end
end

local function restoreGraySky()
    if customGraySky then pcall(function() customGraySky:Destroy() end) customGraySky = nil end
    if customGrayAtmo then pcall(function() customGrayAtmo:Destroy() end) customGrayAtmo = nil end
    for _, obj in ipairs(backups.graySky) do if obj then pcall(function() obj.Parent = Lighting end) end end
    backups.graySky, state.graySky = {}, false
end

local function restoreMap()
    if not state.mapDeleted then return end
    pcall(function() Workspace.PerfectFPSBaseplate:Destroy() end)
    for _, d in ipairs(backups.objects) do
        pcall(function() local r = d.clone:Clone(); r.Parent = d.parent; d.original = r end)
    end
    state.mapDeleted = false
end

local function restoreMaterials()
    for obj, d in pairs(backups.materials) do
        if obj and obj.Parent then
            pcall(function()
                obj.Material, obj.CastShadow = d.mat, d.shadow
                if d.ref then obj.Reflectance = d.ref end
                if obj:IsA("MeshPart") then obj.TextureID = d.tex end
                if obj:IsA("Texture") or obj:IsA("Decal") then obj.Texture = d.tex end
            end)
        end
    end
    backups.materials = {}
end

local function restorePlayers()
    for _, char in pairs(backups.players) do if char then pcall(function() char.Parent = Workspace end) end end
    backups.players = {}
end

local function restoreUltra()
    for obj, p in pairs(backups.skybox) do if obj then pcall(function() obj.Parent = p end) end end
    for s, d in pairs(backups.sounds) do if s and s.Parent then pcall(function() s.SoundGroup, s.PlayOnRemove = d.group, d.por end) end end
    backups.skybox, backups.sounds = {}, {}
end

local function applyBoost(level)
    Lighting.GlobalShadows = false
    settings().Rendering.QualityLevel = level == 2 and 2 or 1
    if level == 2 then
        for _, e in ipairs(Lighting:GetChildren()) do
            if e:IsA("PostEffect") then pcall(function() e:Destroy() end) end
        end
    elseif level == 4 then
        for _, c in ipairs(Lighting:GetChildren()) do
            if c:IsA("Sky") or c:IsA("Atmosphere") or c:IsA("Clouds") then
                backups.skybox[c], c.Parent = c.Parent, nil
            end
        end
    end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            if not backups.materials[obj] then backups.materials[obj] = {mat = obj.Material, shadow = obj.CastShadow, tex = "", ref = obj.Reflectance} end
            if obj:IsA("MeshPart") and obj.TextureID ~= "" then backups.materials[obj].tex, obj.TextureID = obj.TextureID, "" end
            obj.CastShadow = false
            if level >= 3 then obj.Material, obj.Reflectance = Enum.Material.SmoothPlastic, 0 end
        elseif level >= 3 and (obj:IsA("Texture") or obj:IsA("Decal")) then
            if not backups.materials[obj] then backups.materials[obj] = {tex = obj.Texture} end
            obj.Texture = ""
        elseif level == 3 and (obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("CharacterMesh")) then
            pcall(function() obj:Destroy() end)
        elseif level == 4 and (obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Sparkles") or obj:IsA("Fire") or obj:IsA("Smoke")) then
            pcall(function() obj.Enabled = false end)
        elseif level == 4 and obj:IsA("Sound") then
            backups.sounds[obj] = {group = obj.SoundGroup, por = obj.PlayOnRemove}
            pcall(function() obj.SoundGroup, obj.PlayOnRemove = nil, false end)
        end
    end
end

-- FPS COUNTER & LOOPS
local frames, lastTime, fpsConn = 0, os.clock(), nil
fpsConn = RunService.RenderStepped:Connect(function()
    if not state.running then fpsConn:Disconnect() return end
    frames += 1
    if os.clock() - lastTime >= 1 then
        fpsLabel.Text, frames, lastTime = "FPS: " .. frames, 0, os.clock()
    end
end)

LocalPlayer.Idled:Connect(function()
    if state.antiAfk and state.running then
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end
end)

task.spawn(function()
    while state.running do
        task.wait(0.1)
        if state.autoHidePlayers then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character.Parent == Workspace then
                    pcall(function()
                        backups.players[p] = p.Character
                        p.Character.Parent = ReplicatedStorage
                    end)
                end
            end
        else
            for _, char in pairs(backups.players) do
                if char and char.Parent ~= Workspace then
                    pcall(function() char.Parent = Workspace end)
                end
            end
        end
    end
end)

-- BUTTON EVENTS
afkBtn.MouseButton1Click:Connect(function()
    state.antiAfk = not state.antiAfk
    toggleStyle(afkBtn, state.antiAfk, "Anti-AFK: ON", "Anti-AFK: OFF", Color3.fromRGB(100, 50, 150))
end)

mapBtn.MouseButton1Click:Connect(function()
    state.mapDeleted = not state.mapDeleted
    if state.mapDeleted then
        if #backups.objects == 0 then
            for _, obj in ipairs(Workspace:GetChildren()) do
                if not Players:GetPlayerFromCharacter(obj) and obj.Name ~= "Camera" and obj.Name ~= "Terrain" then
                    pcall(function()
                        table.insert(backups.objects, {original = obj, clone = obj:Clone(), parent = Workspace})
                    end)
                end
            end
        end
        local root = (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart")
        local bp = Instance.new("Part")
        bp.Name = "PerfectFPSBaseplate"
        bp.Size = Vector3.new(650, 4, 650)
        bp.Position = root.Position - Vector3.new(0, 5.5, 0)
        bp.Anchored = true
        bp.Material = Enum.Material.SmoothPlastic
        bp.Color = Color3.fromRGB(163, 162, 165)
        bp.Parent = Workspace
        for _, d in ipairs(backups.objects) do
            pcall(function() d.original:Destroy() end)
        end
    else
        restoreMap()
    end
    toggleStyle(mapBtn, state.mapDeleted, "Map: DELETED", "Delete Map (x2)", Color3.fromRGB(163, 162, 165), Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0))
end)

playersBtn.MouseButton1Click:Connect(function()
    state.autoHidePlayers = not state.autoHidePlayers
    if not state.autoHidePlayers then restorePlayers() end
    toggleStyle(playersBtn, state.autoHidePlayers, "Auto-Hide Players: ON", "Auto-Hide Players: OFF", Color3.fromRGB(200, 50, 50))
end)

guiBtn.MouseButton1Click:Connect(function()
    state.guiHidden = not state.guiHidden
    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, not state.guiHidden) end)
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        for _, g in ipairs(pGui:GetChildren()) do
            if g:IsA("ScreenGui") and g ~= screenGui then
                g.Enabled = not state.guiHidden
            end
        end
    end
    toggleStyle(guiBtn, state.guiHidden, "Game GUI: HIDDEN", "Game GUI: VISIBLE", Color3.fromRGB(200, 120, 30))
end)

freezeBtn.MouseButton1Click:Connect(function()
    state.renderDisabled = not state.renderDisabled
    local cam = Workspace.CurrentCamera
    blackFrame.Visible = state.renderDisabled
    pcall(function()
        if state.renderDisabled then
            cam.CameraType = Enum.CameraType.Scriptable
            cam.CFrame = CFrame.new(999999, 999999, 999999)
        else
            cam.CameraType = Enum.CameraType.Custom
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then cam.CameraSubject = hum end
        end
    end)
    toggleStyle(freezeBtn, state.renderDisabled, "Black Screen Farm: ON", "Black Screen Farm: OFF", Color3.fromRGB(70, 70, 150))
end)

graySkyBtn.MouseButton1Click:Connect(function()
    state.graySky = not state.graySky
    if state.graySky then
        for _, c in ipairs(Lighting:GetChildren()) do
            if c:IsA("Sky") or c:IsA("Clouds") or c:IsA("Atmosphere") then
                table.insert(backups.graySky, c)
                c.Parent = nil
            end
        end
        pcall(function()
            local gray = Color3.fromRGB(128, 128, 128)
            customGraySky = Instance.new("Sky")
            customGraySky.Name = "CustomGraySky"
            customGraySky.CelestialBodiesShown = false
            customGraySky.Parent = Lighting
            for _, face in ipairs({"Bk", "Dn", "Ft", "Lf", "Rt", "Up"}) do
                customGraySky["Skybox" .. face] = ""
            end

            customGrayAtmo = Instance.new("Atmosphere")
            customGrayAtmo.Name = "CustomGrayAtmo"
            customGrayAtmo.Density = 0.01
            customGrayAtmo.Offset = 1
            customGrayAtmo.Color = gray
            customGrayAtmo.Decay = gray
            customGrayAtmo.Glare = 0
            customGrayAtmo.Haze = 10
            customGrayAtmo.Parent = Lighting
        end)
    else
        restoreGraySky()
    end
    toggleStyle(graySkyBtn, state.graySky, "Toggle Gray Sky: ON", "Toggle Gray Sky: OFF", Color3.fromRGB(100, 100, 105))
end)

lowBtn.MouseButton1Click:Connect(function()
    state.lowBoost = not state.lowBoost
    if state.lowBoost then Lighting.GlobalShadows = false else resetLighting() end
    toggleStyle(lowBtn, state.lowBoost, "Low Boost: ON", "Low FPS Boost", Color3.fromRGB(60, 120, 60))
end)

medBtn.MouseButton1Click:Connect(function()
    state.medBoost = not state.medBoost
    if state.medBoost then applyBoost(2) else resetLighting(); settings().Rendering.QualityLevel = 0; restoreMaterials() end
    toggleStyle(medBtn, state.medBoost, "Medium Boost: ON", "Medium FPS Boost", Color3.fromRGB(140, 110, 40))
end)

highBtn.MouseButton1Click:Connect(function()
    state.highBoost = not state.highBoost
    if state.highBoost then applyBoost(3) else resetLighting(); settings().Rendering.QualityLevel = 0; restoreMaterials() end
    toggleStyle(highBtn, state.highBoost, "High Boost: ON", "High FPS Boost", Color3.fromRGB(150, 40, 40))
end)

ultraBtn.MouseButton1Click:Connect(function()
    state.ultraBoost = not state.ultraBoost
    if state.ultraBoost then applyBoost(4) else resetLighting(); settings().Rendering.QualityLevel = 0; restoreMaterials(); restoreUltra() end
    toggleStyle(ultraBtn, state.ultraBoost, "Ultra Boost: MAXED ✔", "Ultra FPS Boost", Color3.fromRGB(90, 20, 120))
end)

unloadBtn.MouseButton1Click:Connect(function()
    for k in pairs(state) do state[k] = false end
    pcall(function()
        local cam = Workspace.CurrentCamera
        cam.CameraType = Enum.CameraType.Custom
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then cam.CameraSubject = hum end
    end)
    restoreMap()
    restoreGraySky()
    resetLighting()
    restoreMaterials()
    restorePlayers()
    restoreUltra()
    settings().Rendering.QualityLevel = 0
    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        for _, g in ipairs(pGui:GetChildren()) do
            if g:IsA("ScreenGui") then g.Enabled = true end
        end
    end
    screenGui:Destroy()
end)
