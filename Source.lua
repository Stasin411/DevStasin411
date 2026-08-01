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

local originalObjects = {}
local originalLightingChildren = {}
local originalMaterials = {}
local originalShadows = Lighting.GlobalShadows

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
mainFrame.Size = UDim2.new(0, 250, 0, 310)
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

-- TAB BUTTONS UTILS
local function createTabBtn(text, posX, isActive)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 115, 0, 30)
    btn.Position = UDim2.new(0, posX, 0, 35)
    btn.BackgroundColor3 = isActive and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(15, 15, 15)
    btn.Text = text
    btn.TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 160)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 13
    btn.Parent = mainFrame
    addCorner(btn, 4)
    return btn
end
local tabMainBtn = createTabBtn("General", 8, true)
local tabFarmBtn = createTabBtn("FPS boost presets", 127, false)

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

-- TABS LOGIC
local function switchTabs(showFrame, hideFrame, activeBtn, inactiveBtn)
    showFrame.Visible = true
    hideFrame.Visible = false
    activeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    activeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    inactiveBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    inactiveBtn.TextColor3 = Color3.fromRGB(160, 160, 160)
end
tabMainBtn.MouseButton1Click:Connect(function() switchTabs(mainTabFrame, farmTabFrame, tabMainBtn, tabFarmBtn) end)
tabFarmBtn.MouseButton1Click:Connect(function() switchTabs(farmTabFrame, mainTabFrame, tabFarmBtn, tabMainBtn) end)

-- BUTTON CREATION UTILS
local function createButton(text, posY, color, parent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 220, 0, 35)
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
fpsCounterLabel.Size = UDim2.new(0, 220, 0, 25)
fpsCounterLabel.Position = UDim2.new(0, 15, 0, 0)
fpsCounterLabel.BackgroundTransparency = 1
fpsCounterLabel.Text = "FPS: Calculating..."
fpsCounterLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
fpsCounterLabel.Font = Enum.Font.SourceSansBold
fpsCounterLabel.TextSize = 14
fpsCounterLabel.Parent = mainTabFrame

local mapButton = createButton("Delete Map (x2)", 30, Color3.fromRGB(163, 162, 165), mainTabFrame)
mapButton.TextColor3 = Color3.fromRGB(0, 0, 0)
local playersButton = createButton("Auto-Delete Players: OFF", 75, Color3.fromRGB(200, 50, 50), mainTabFrame)
local guiButton = createButton("Game GUI: VISIBLE", 120, Color3.fromRGB(200, 120, 30), mainTabFrame)
local afkButton = createButton("Anti-AFK: OFF", 165, Color3.fromRGB(100, 50, 150), mainTabFrame)

-- PRESETS TAB ELEMENTS
local lowBoostBtn = createButton("Low FPS Boost", 10, Color3.fromRGB(60, 120, 60), farmTabFrame)
local medBoostBtn = createButton("Medium FPS Boost", 55, Color3.fromRGB(140, 110, 40), farmTabFrame)
local highBoostBtn = createButton("High FPS Boost", 100, Color3.fromRGB(150, 40, 40), farmTabFrame)

-- FPS COUNTER WORKING
local fpsTimeTable = {}
RunService.RenderStepped:Connect(function()
    local currentTime = os.clock()
    table.insert(fpsTimeTable, currentTime)
    while fpsTimeTable[1] and fpsTimeTable[1] < currentTime - 1 do
        table.remove(fpsTimeTable, 1)
    end
    fpsCounterLabel.Text = "FPS: " .. #fpsTimeTable
end)

-- ANTI-AFK WORKING
LocalPlayer.Idled:Connect(function()
    if antiAfkEnabled then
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
        pcall(function() Workspace.PerfectFPSBaseplate:Destroy() end)
        for _, data in ipairs(originalObjects) do
            pcall(function()
                local restored = data.clone:Clone()
                restored.Parent = data.parent
                data.original = restored
            end)
        end
        mapButton.Text = "Delete Map (x2)"
        mapButton.BackgroundColor3 = Color3.fromRGB(163, 162, 165)
        mapButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    end
end)

-- PLAYERS FILTER WORKING
task.spawn(function()
    while true do
        task.wait(0.1)
        if autoDeletePlayers then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    pcall(function()
                        p.Character:SetPrimaryPartCFrame(CFrame.new(0, -99999, 0))
                        p.Character:Destroy()
                    end)
                end
            end
        end
    end
end)
playersButton.MouseButton1Click:Connect(function()
    autoDeletePlayers = not autoDeletePlayers
    playersButton.Text = autoDeletePlayers and "Auto-Delete Players: ON" or "Auto-Delete Players: OFF"
    playersButton.BackgroundColor3 = autoDeletePlayers and Color3.fromRGB(45, 140, 45) or Color3.fromRGB(200, 50, 50)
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

-- PRESETS UTILS
local function resetLighting()
    Lighting.GlobalShadows = originalShadows
    for _, eff in ipairs(Lighting:GetChildren()) do pcall(function() eff:Destroy() end) end
    for _, eff in ipairs(originalLightingChildren) do pcall(function() eff:Clone().Parent = Lighting end) end
end

-- LOW PRESET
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
            end
        end
        medBoostBtn.Text = "Medium Boost: ON"
        medBoostBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        resetLighting()
        settings().Rendering.QualityLevel = 0
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.CastShadow = true
            end
        end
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
                originalMaterials[obj] = {mat = obj.Material, shadow = obj.CastShadow}
                obj.Material = Enum.Material.SmoothPlastic
                obj.CastShadow = false
            end
        end
        highBoostBtn.Text = "High Boost: ON"
        highBoostBtn.BackgroundColor3 = Color3.fromRGB(45, 140, 45)
    else
        resetLighting()
        settings().Rendering.QualityLevel = 0
        for obj, data in pairs(originalMaterials) do
            if obj and obj.Parent then
                pcall(function()
                    obj.Material = data.mat
                    obj.CastShadow = data.shadow
                end)
            end
        end
        originalMaterials = {}
        highBoostBtn.Text = "High FPS Boost"
        highBoostBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
    end
end)
