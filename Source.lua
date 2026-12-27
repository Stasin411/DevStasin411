-- SERVICES
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

-- VARIABLES
local LocalPlayer = Players.LocalPlayer
local mapDeleted = false
local autoDeletePlayers = false
local gameGuiHidden = false
local antiAfkEnabled = false
local lowBoostActive = false
local medBoostActive = false
local highBoostActive = false
local render3DDisabled = false
local graySkyActive = false
local scriptRunning = true

local originalObjects = {}
local originalLightingChildren = {}
local originalMaterials = {}
local originalShadows = Lighting.GlobalShadows
local hiddenPlayersData = {}
local originalLightingProps = {
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
    FogColor = Lighting.FogColor,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}
local graySkyBackup = {}
local customGraySky = nil
local customGrayAtmo = nil

-- BACKUPS
for _, effect in ipairs(Lighting:GetChildren()) do
    table.insert(originalLightingChildren, effect:Clone())
end

local function backupWorkspace()
    if #originalObjects == 0 then
        for _, obj in ipairs(Workspace:GetChildren()) do
            if not Players:GetPlayerFromCharacter(obj) and obj.Name ~= "Camera" and obj.Name ~= "Terrain" then
                pcall(function()
                    table.insert(originalObjects, {original = obj, clone = obj:Clone(), parent = Workspace})
                end)
            end
        end
    end
end

-- MAIN GUI CREATION
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FPS_Optimizer_Gui_Final"
screenGui.ResetOnSpawn = false
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 260, 0, 350)
mainFrame.Position = UDim2.new(0.05, 0, 0.4, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local function addCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
end
addCorner(mainFrame, 8)

-- TITLE
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 30)
titleLabel.Position = UDim2.new(0, 0, 0, 5)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ FPS BOOSTER ⚡"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 16
titleLabel.Parent = mainFrame

-- 3 TABS SYSTEM
local function createTabBtn(text, posX, width, isActive)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, width, 0, 30)
    btn.Position = UDim2.new(0, posX, 0, 35)
    btn.BackgroundColor3 = isActive and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(15, 15, 15)
    btn.Text = text
    btn.TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 160)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 11
    btn.Parent = mainFrame
    addCorner(btn, 4)
    return btn
end
local tabMainBtn = createTabBtn("General", 6, 75, true)
local tabPresetsBtn = createTabBtn("FPS Presets", 85, 85, false)
local tabRenderBtn = createTabBtn("Rendering", 174, 80, false)

local function createSubFrame(visible)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, -75)
    frame.Position = UDim2.new(0, 0, 0, 75)
    frame.BackgroundTransparency = 1
    frame.Visible = visible
    frame.Parent = mainFrame
    return frame
end
local mainTabFrame = createSubFrame(true)
local farmTabFrame = createSubFrame(false)
local renderTabFrame = createSubFrame(false)

-- TABS LOGIC
local function switchTabs(showFrame, hideFrame1, hideFrame2, activeBtn, inactiveBtn1, inactiveBtn2)
    showFrame.Visible = true
    hideFrame1.Visible = false
    hideFrame2.Visible = false
    activeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    activeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    inactiveBtn1.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    inactiveBtn1.TextColor3 = Color3.fromRGB(160, 160, 160)
    inactiveBtn2.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    inactiveBtn2.TextColor3 = Color3.fromRGB(160, 160, 160)
end
tabMainBtn.MouseButton1Click:Connect(function() switchTabs(mainTabFrame, farmTabFrame, renderTabFrame, tabMainBtn, tabPresetsBtn, tabRenderBtn) end)
tabPresetsBtn.MouseButton1Click:Connect(function() switchTabs(farmTabFrame, mainTabFrame, renderTabFrame, tabPresetsBtn, tabMainBtn, tabRenderBtn) end)
tabRenderBtn.MouseButton1Click:Connect(function() switchTabs(renderTabFrame, mainTabFrame, farmTabFrame, tabRenderBtn, tabMainBtn, tabPresetsBtn) end)

-- BUTTON CREATION UTILS
local function createButton(text, posY, color, parent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 230, 0, 35)
    btn.Position = UDim2.new(0, 15, 0, posY)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 13
    btn.Parent = parent
    addCorner(btn, 5)
    return btn
end

-- GENERAL TAB ELEMENTS
local fpsCounterLabel = Instance.new("TextLabel")
fpsCounterLabel.Size = UDim2.new(0, 230, 0, 25)
fpsCounterLabel.Position = UDim2.new(0, 15, 0, 0)
fpsCounterLabel.BackgroundTransparency = 1
fpsCounterLabel.Text = "FPS: Calculating..."
fpsCounterLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
fpsCounterLabel.Font = Enum.Font.SourceSansBold
fpsCounterLabel.TextSize = 14
fpsCounterLabel.Parent = mainTabFrame
local mapButton = createButton("Delete Map (x2)", 30, Color3.fromRGB(163, 162, 165), mainTabFrame)
mapButton.TextColor3 = Color3.fromRGB(0, 0, 0)
local playersButton = createButton("Auto-Hide Players: OFF", 75, Color3.fromRGB(200, 50, 50), mainTabFrame)
local guiButton = createButton("Game GUI: VISIBLE", 120, Color3.fromRGB(200, 120, 30), mainTabFrame)
local afkButton = createButton("Anti-AFK: OFF", 165, Color3.fromRGB(100, 50, 150), mainTabFrame)
local unloadButton = createButton("Unload Script", 210, Color3.fromRGB(120, 30, 30), mainTabFrame)

-- PRESETS TAB ELEMENTS
local lowBoostBtn = createButton("Low FPS Boost", 15, Color3.fromRGB(60, 120, 60), farmTabFrame)
local medBoostBtn = createButton("Medium FPS Boost", 60, Color3.fromRGB(140, 110, 40), farmTabFrame)
local highBoostBtn = createButton("High FPS Boost", 105, Color3.fromRGB(150, 40, 40), farmTabFrame)
local ultraBoostBtn = createButton("Ultra FPS Boost", 150, Color3.fromRGB(90, 20, 120), farmTabFrame)

-- RENDERING TAB ELEMENTS
local freezeRenderBtn = createButton("Black Screen Farm: OFF", 10, Color3.fromRGB(70, 70, 150), renderTabFrame)
local graySkyBtn = createButton("Toggle Gray Sky: OFF", 55, Color3.fromRGB(100, 100, 105), renderTabFrame)

-- Black frame overlay for UI aesthetic
local blackFrame = Instance.new("Frame")
blackFrame.Name = "AntiRenderBlackFrame"
blackFrame.Size = UDim2.new(1, 0, 1, 0)
blackFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
blackFrame.ZIndex = 999999
blackFrame.Visible = false
blackFrame.Parent = screenGui

-- Storage for original objects used in Ultra Boost
local ultraBoostActive = false
local originalSkybox = {}
local originalSounds = {}

-- REVERT FUNCTIONS
local function resetLighting()
    Lighting.GlobalShadows = originalShadows
    for _, eff in ipairs(Lighting:GetChildren()) do pcall(function() eff:Destroy() end) end
    for _, eff in ipairs(originalLightingChildren) do pcall(function() eff:Clone().Parent = Lighting end) end
end

local function restoreGraySky()
    if customGraySky then pcall(function() customGraySky:Destroy() end) customGraySky = nil end
    if customGrayAtmo then pcall(function() customGrayAtmo:Destroy() end) customGrayAtmo = nil end
    for _, obj in ipairs(graySkyBackup) do
        if obj then pcall(function() obj.Parent = Lighting end) end
    end
    graySkyBackup = {}
    pcall(function()
        Lighting.FogEnd = originalLightingProps.FogEnd
        Lighting.FogStart = originalLightingProps.FogStart
        Lighting.FogColor = originalLightingProps.FogColor
        Lighting.Ambient = originalLightingProps.Ambient
        Lighting.OutdoorAmbient = originalLightingProps.OutdoorAmbient
    end)
    graySkyActive = false
end

local function restoreMap()
    if mapDeleted then
        pcall(function() Workspace.PerfectFPSBaseplate:Destroy() end)
        for _, data in ipairs(originalObjects) do
            pcall(function()
                local restored = data.clone:Clone()
                restored.Parent = data.parent
                data.original = restored
            end)
        end
        mapDeleted = false
    end
end

local function restoreMaterials()
    for obj, data in pairs(originalMaterials) do
        if obj and obj.Parent then 
            pcall(function() 
                obj.Material = data.mat
                obj.CastShadow = data.shadow
                if data.ref then pcall(function() obj.Reflectance = data.ref end) end
                if obj:IsA("MeshPart") then obj.TextureID = data.tex end
                if obj:IsA("Texture") or obj:IsA("Decal") then obj.Texture = data.tex end
            end) 
        end
    end
    originalMaterials = {}
end

local function restorePlayers()
    for player, char in pairs(hiddenPlayersData) do
        if player and char then pcall(function() char.Parent = Workspace end) end
    end
    hiddenPlayersData = {}
end

local function restoreUltraSettings()
    for obj, parent in pairs(originalSkybox) do if obj then pcall(function() obj.Parent = parent end) end end
    for sound, data in pairs(originalSounds) do if sound and sound.Parent then pcall(function() sound.SoundGroup = data.group; sound.PlayOnRemove = data.por end) end end
    originalSkybox = {}
    originalSounds = {}
end

-- RELIABLE FPS COUNTER (NO TABLES OR COMPARISON ERRORS)
local fpsFrames = 0
local fpsLastTime = os.clock()
local fpsConnection
fpsConnection = RunService.RenderStepped:Connect(function()
    if not scriptRunning then
        fpsConnection:Disconnect()
        return
    end
    fpsFrames = fpsFrames + 1
    local currentTime = os.clock()
    if currentTime - fpsLastTime >= 1 then
        fpsCounterLabel.Text = "FPS: " .. fpsFrames
        fpsFrames = 0
        fpsLastTime = currentTime
    end
end)

-- ANTI-AFK WORKING
LocalPlayer.Idled:Connect(function()
    if antiAfkEnabled and scriptRunning then
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new(0, 0))
        end)
    end
end)

afkButton.MouseButton1Click:Connect(function()
    antiAfkEnabled = not antiAfkEnabled
    afkButton.Text = antiAfkEnabled and "Anti-AFK: ON" or "Anti-AFK: OFF"
    afkButton.BackgroundColor3 = antiAfkEnabled and Color3.fromRGB(45, 140, 45) or Color3.fromRGB(100, 50, 150)
end)

-- MAP TOGGLE WORKING
mapButton.MouseButton1Click:Connect(function()
    mapDeleted = not mapDeleted
    if mapDeleted then
        backupWorkspace()
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local root = char:WaitForChild("HumanoidRootPart")
        local bp = Instance.new("Part")
        bp.Name = "PerfectFPSBaseplate"
        bp.Size = Vector3.new(650, 4, 650)
        bp.Position = Vector3.new(root.Position.X, root.Position.Y - 5.5, root.Position.Z)
        bp.Anchored = true
        bp.Material = Enum.Material.SmoothPlastic
        bp.Color = Color3.fromRGB(163, 162, 165)
        bp.Parent = Workspace
        for _, data in ipairs(originalObjects) do
            pcall(function() data.original:Destroy() end)
        end
        mapButton.Text = "Map: DELETED"
        mapButton.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
        mapButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
        restoreMap()
        mapButton.Text = "Delete Map (x2)"
        mapButton.BackgroundColor3 = Color3.fromRGB(163, 162, 165)
        mapButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    end
end)

-- LOCAL PLAYERS STORAGE FILTER
local storage = game:GetService("ReplicatedStorage")
task.spawn(function()
    while scriptRunning do
        task.wait(0.1)
        if autoDeletePlayers then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character.Parent == Workspace then
                    pcall(function()
                        hiddenPlayersData[p] = p.Character
                        p.Character.Parent = storage
                    end)
                end
            end
        else
            for p, char in pairs(hiddenPlayersData) do
                if p and char and char.Parent ~= Workspace then
                    pcall(function() char.Parent = Workspace end)
                end
            end
        end
    end
end)

playersButton.MouseButton1Click:Connect(function()
    autoDeletePlayers = not autoDeletePlayers
    if autoDeletePlayers then
        playersButton.Text = "Auto-Hide Players: ON"
        playersButton.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        restorePlayers()
        playersButton.Text = "Auto-Hide Players: OFF"
        playersButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end)

-- GAME GUI TOGGLE WORKING
guiButton.MouseButton1Click:Connect(function()
    gameGuiHidden = not gameGuiHidden
    guiButton.Text = gameGuiHidden and "Game GUI: HIDDEN" or "Game GUI: VISIBLE"
    guiButton.BackgroundColor3 = gameGuiHidden and Color3.fromRGB(45, 140, 45) or Color3.fromRGB(200, 120, 30)
    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, not gameGuiHidden) end)
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        for _, g in ipairs(pGui:GetChildren()) do
            if g:IsA("ScreenGui") and g.Name ~= "FPS_Optimizer_Gui_Final" then
                g.Enabled = not gameGuiHidden
            end
        end
    end
end)

-- BLACK SCREEN RENDERING FARM
freezeRenderBtn.MouseButton1Click:Connect(function()
    render3DDisabled = not render3DDisabled
    local camera = Workspace.CurrentCamera
    if render3DDisabled then
        blackFrame.Visible = true
        mainFrame.Parent = screenGui
        pcall(function()
            camera.CameraType = Enum.CameraType.Scriptable
            camera.CFrame = CFrame.new(999999, 999999, 999999)
        end)
        freezeRenderBtn.Text = "Black Screen Farm: ON"
        freezeRenderBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        blackFrame.Visible = false
        pcall(function()
            camera.CameraType = Enum.CameraType.Custom
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                camera.CameraSubject = char.Humanoid
            end
        end)
        freezeRenderBtn.Text = "Black Screen Farm: OFF"
        freezeRenderBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 150)
    end
end)

-- GRAY SKY TOGGLE
graySkyBtn.MouseButton1Click:Connect(function()
    graySkyActive = not graySkyActive
    if graySkyActive then
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Sky") or child:IsA("Atmosphere") or child:IsA("Clouds") then
                table.insert(graySkyBackup, child)
                child.Parent = nil
            end
        end
        pcall(function()
            local grayColor = Color3.fromRGB(128, 128, 128)

            -- Empty sky without textures or celestial bodies
            customGraySky = Instance.new("Sky")
            customGraySky.Name = "CustomGraySky"
            customGraySky.SkyboxBk = ""
            customGraySky.SkyboxDn = ""
            customGraySky.SkyboxFt = ""
            customGraySky.SkyboxLf = ""
            customGraySky.SkyboxRt = ""
            customGraySky.SkyboxUp = ""
            customGraySky.CelestialBodiesShown = false
            customGraySky.Parent = Lighting

            -- Atmosphere to tint the sky dome solid gray without heavy nearby fog
            customGrayAtmo = Instance.new("Atmosphere")
            customGrayAtmo.Name = "CustomGrayAtmo"
            customGrayAtmo.Density = 0.45
            customGrayAtmo.Offset = 1
            customGrayAtmo.Color = grayColor
            customGrayAtmo.Decay = grayColor
            customGrayAtmo.Glare = 0
            customGrayAtmo.Haze = 10
            customGrayAtmo.Parent = Lighting

            Lighting.Ambient = Color3.fromRGB(140, 140, 140)
            Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 140)
        end)
        graySkyBtn.Text = "Toggle Gray Sky: ON"
        graySkyBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        restoreGraySky()
        graySkyBtn.Text = "Toggle Gray Sky: OFF"
        graySkyBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 105)
    end
end)

-- PRESETS WORKING
lowBoostBtn.MouseButton1Click:Connect(function()
    lowBoostActive = not lowBoostActive
    if lowBoostActive then
        Lighting.GlobalShadows = false
        lowBoostBtn.Text = "Low Boost: ON"
        lowBoostBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        resetLighting()
        lowBoostBtn.Text = "Low FPS Boost"
        lowBoostBtn.BackgroundColor3 = Color3.fromRGB(60, 120, 60)
    end
end)

medBoostBtn.MouseButton1Click:Connect(function()
    medBoostActive = not medBoostActive
    if medBoostActive then
        Lighting.GlobalShadows = false
        settings().Rendering.QualityLevel = 2
        for _, eff in ipairs(Lighting:GetChildren()) do
            if eff:IsA("PostEffect") or eff:IsA("BlurEffect") or eff:IsA("BloomEffect") or eff:IsA("SunRaysEffect") then
                pcall(function() eff:Destroy() end)
            end
        end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.CastShadow = false
                if not originalMaterials[obj] then
                    originalMaterials[obj] = {mat = obj.Material, shadow = obj.CastShadow, tex = "", ref = obj.Reflectance}
                end
                if obj:IsA("MeshPart") and obj.TextureID ~= "" then
                    originalMaterials[obj].tex = obj.TextureID
                    obj.TextureID = ""
                end
            end
        end
        medBoostBtn.Text = "Medium Boost: ON"
        medBoostBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        resetLighting()
        settings().Rendering.QualityLevel = 0
        restoreMaterials()
        medBoostBtn.Text = "Medium FPS Boost"
        medBoostBtn.BackgroundColor3 = Color3.fromRGB(140, 110, 40)
    end
end)

highBoostBtn.MouseButton1Click:Connect(function()
    highBoostActive = not highBoostActive
    if highBoostActive then
        Lighting.GlobalShadows = false
        settings().Rendering.QualityLevel = 1
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                if not originalMaterials[obj] then
                    originalMaterials[obj] = {mat = obj.Material, shadow = obj.CastShadow, tex = "", ref = obj.Reflectance}
                end
                if obj:IsA("MeshPart") and obj.TextureID ~= "" then
                    originalMaterials[obj].tex = obj.TextureID
                    obj.TextureID = ""
                end
                obj.Material = Enum.Material.SmoothPlastic
                obj.CastShadow = false
                obj.Reflectance = 0
            elseif obj:IsA("Texture") or obj:IsA("Decal") then
                if not originalMaterials[obj] then
                    originalMaterials[obj] = {tex = obj.Texture}
                end
                obj.Texture = ""
            elseif obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("CharacterMesh") then
                pcall(function() obj:Destroy() end)
            end
        end
        highBoostBtn.Text = "High Boost: ON"
        highBoostBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        resetLighting()
        settings().Rendering.QualityLevel = 0
        restoreMaterials()
        highBoostBtn.Text = "High FPS Boost"
        highBoostBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
    end
end)

ultraBoostBtn.MouseButton1Click:Connect(function()
    ultraBoostActive = not ultraBoostActive
    if ultraBoostActive then
        Lighting.GlobalShadows = false
        settings().Rendering.QualityLevel = 1
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Sky") or child:IsA("Atmosphere") or child:IsA("Clouds") then
                originalSkybox[child] = child.Parent
                child.Parent = nil
            end
        end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                if not originalMaterials[obj] then
                    originalMaterials[obj] = {mat = obj.Material, shadow = obj.CastShadow, tex = "", ref = obj.Reflectance}
                end
                if obj:IsA("MeshPart") and obj.TextureID ~= "" then
                    originalMaterials[obj].tex = obj.TextureID
                    obj.TextureID = ""
                end
                obj.Material = Enum.Material.SmoothPlastic
                obj.CastShadow = false
                obj.Reflectance = 0
            elseif obj:IsA("Texture") or obj:IsA("Decal") then
                if not originalMaterials[obj] then
                    originalMaterials[obj] = {tex = obj.Texture}
                end
                obj.Texture = ""
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Sparkles") or obj:IsA("Fire") or obj:IsA("Smoke") then
                pcall(function() obj.Enabled = false end)
            elseif obj:IsA("Sound") then
                originalSounds[obj] = {group = obj.SoundGroup, por = obj.PlayOnRemove}
                pcall(function()
                    obj.SoundGroup = nil
                    obj.PlayOnRemove = false
                end)
            end
        end
        ultraBoostBtn.Text = "Ultra Boost: MAXED ✔"
        ultraBoostBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        resetLighting()
        settings().Rendering.QualityLevel = 0
        restoreMaterials()
        restoreUltraSettings()
        ultraBoostBtn.Text = "Ultra FPS Boost"
        ultraBoostBtn.BackgroundColor3 = Color3.fromRGB(90, 20, 120)
    end
end)

-- UNLOAD SCRIPT LOGIC
unloadButton.MouseButton1Click:Connect(function()
    scriptRunning = false
    autoDeletePlayers = false
    render3DDisabled = false
    pcall(function()
        local camera = Workspace.CurrentCamera
        camera.CameraType = Enum.CameraType.Custom
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            camera.CameraSubject = char.Humanoid
        end
    end)
    restoreMap()
    restoreGraySky()
    resetLighting()
    restoreMaterials()
    restorePlayers()
    restoreUltraSettings()
    settings().Rendering.QualityLevel = 0
    pcall(function()
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
    end)
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        for _, g in ipairs(pGui:GetChildren()) do
            if g:IsA("ScreenGui") then
                g.Enabled = true
            end
        end
    end
    screenGui:Destroy()
end)
