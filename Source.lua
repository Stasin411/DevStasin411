local P, W, S, L, R = game:GetService("Players"), game:GetService("Workspace"), game:GetService("StarterGui"), game:GetService("Lighting"), game:GetService("RunService")
local LP = P.LocalPlayer
local delMap, delP, hidGui, afkOn, lowOn, medOn, highOn, scriptRunning = false, false, false, false, false, false, false, true
local origObj, origLt, origMat, origShad = {}, {}, {}, L.GlobalShadows

for _, e in ipairs(L:GetChildren()) do table.insert(origLt, e:Clone()) end

local function backupWorkspace()
    if #origObj == 0 then
        for _, o in ipairs(W:GetChildren()) do
            if not P:GetPlayerFromCharacter(o) and o.Name ~= "Camera" and o.Name ~= "Terrain" then
                pcall(function() table.insert(origObj, {original = o, clone = o:Clone(), parent = W}) end)
            end
        end
    end
end

local sg = Instance.new("ScreenGui") sg.Name, sg.ResetOnSpawn, sg.Parent = "FPS_Gui_Final", false, LP:WaitForChild("PlayerGui")
local mf = Instance.new("Frame") mf.Size, mf.Position, mf.BackgroundColor3, mf.BorderSizePixel, mf.Active, mf.Draggable, mf.Parent = UDim2.new(0, 250, 0, 350), UDim2.new(0.05, 0, 0.4, 0), Color3.fromRGB(25, 25, 25), 0, true, true, sg
local function cnr(p, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r) c.Parent = p end cnr(mf, 8)

local tl = Instance.new("TextLabel") tl.Size, tl.Position, tl.BackgroundTransparency, tl.Text, tl.TextColor3, tl.Font, tl.TextSize, tl.Parent = UDim2.new(1, 0, 0, 30), UDim2.new(0, 0, 0, 5), 1, "⚡ FPS BOOSTER ⚡", Color3.fromRGB(255, 255, 255), Enum.Font.SourceSansBold, 16, mf

local function tBtn(t, x, a)
    local b = Instance.new("TextButton") b.Size, b.Position, b.BackgroundColor3 = UDim2.new(0, 115, 0, 30), UDim2.new(0, x, 0, 35), a and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(15, 15, 15)
    b.Text, b.TextColor3, b.Font, b.TextSize, b.Parent = t, a and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 160), Enum.Font.SourceSansBold, 13, mf cnr(b, 4) return b
end
local tm, tf = tBtn("General", 8, true), tBtn("FPS boost presets", 127, false)

local function cSub(v) local f = Instance.new("Frame") f.Size, f.Position, f.BackgroundTransparency, f.Visible, f.Parent = UDim2.new(1, 0, 1, -75), UDim2.new(0, 0, 0, 75), 1, v, mf return f end
local mTab, fTab = cSub(true), cSub(false)

local function swtch(sF, hF, aB, iB) sF.Visible, hF.Visible = true, false aB.BackgroundColor3, aB.TextColor3 = Color3.fromRGB(50, 50, 50), Color3.fromRGB(255, 255, 255) iB.BackgroundColor3, iB.TextColor3 = Color3.fromRGB(15, 15, 15), Color3.fromRGB(160, 160, 160) end
tm.MouseButton1Click:Connect(function() swtch(mTab, fTab, tm, tf) end) tf.MouseButton1Click:Connect(function() swtch(fTab, mTab, tf, tm) end)

local function cBtn(t, y, c, pr)
    local b = Instance.new("TextButton") b.Size, b.Position, b.BackgroundColor3, b.Text = UDim2.new(0, 220, 0, 35), UDim2.new(0, 15, 0, y), c, t
    b.TextColor3, b.Font, b.TextSize, b.Parent = Color3.fromRGB(255, 255, 255), Enum.Font.SourceSansBold, 13, pr cnr(b, 5) return b
end

local lbl = Instance.new("TextLabel") lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.Parent = UDim2.new(0, 220, 0, 25), UDim2.new(0, 15, 0, 0), 1, "FPS: ...", Color3.fromRGB(0, 255, 100), Enum.Font.SourceSansBold, 14, mTab
local btnMap = cBtn("Delete Map (x2)", 30, Color3.fromRGB(163, 162, 165), mTab) btnMap.TextColor3 = Color3.fromRGB(0, 0, 0)
local btnPlr = cBtn("Auto-Delete Players: OFF", 75, Color3.fromRGB(200, 50, 50), mTab)
local btnGui = cBtn("Game GUI: VISIBLE", 120, Color3.fromRGB(200, 120, 30), mTab)
local btnAfk = cBtn("Anti-AFK: OFF", 165, Color3.fromRGB(100, 50, 150), mTab)
local btnUnl = cBtn("Unload Script", 210, Color3.fromRGB(120, 30, 30), mTab)
local bL = cBtn("Low FPS Boost", 10, Color3.fromRGB(60, 120, 60), fTab)
local bM = cBtn("Medium FPS Boost", 55, Color3.fromRGB(140, 110, 40), fTab)
local bH = cBtn("High FPS Boost", 100, Color3.fromRGB(150, 40, 40), fTab)

local function rstL() L.GlobalShadows = origShad for _, e in ipairs(L:GetChildren()) do pcall(function() e:Destroy() end) end for _, e in ipairs(origLt) do pcall(function() e:Clone().Parent = L end) end end
local function rstM() if mapDeleted then pcall(function() W.PerfectFPSBaseplate:Destroy() end) for _, d in ipairs(origObj) do pcall(function() local r = d.clone:Clone() r.Parent = d.parent d.original = r end) end mapDeleted = false end end
local function rstMat() for o, d in pairs(origMat) do if o and o.Parent then pcall(function() o.Material, o.CastShadow = d.mat, d.shadow end) end end origMat = {} end

local fTs = {} local fpsC; fpsC = R.RenderStepped:Connect(function() if not scriptRunning then fpsC:Disconnect() return end local t = os.clock() table.insert(fTs, t) while fTs and fTs < t - 1 do table.remove(fTs, 1) end lbl.Text = "FPS: " .. #fTs end)
LP.Idled:Connect(function() if afkOn and scriptRunning then pcall(function() local v = game:GetService("VirtualUser") v:CaptureController() v:ClickButton2(Vector2.new(0, 0)) end) end end)
btnAfk.MouseButton1Click:Connect(function() afkOn = not afkOn btnAfk.Text = afkOn and "Anti-AFK: ON" or "Anti-AFK: OFF" btnAfk.BackgroundColor3 = afkOn and Color3.fromRGB(45, 140, 45) or Color3.fromRGB(100, 50, 150) end)

btnMap.MouseButton1Click:Connect(function() mapDeleted = not mapDeleted if mapDeleted then backupWorkspace() local ch = LP.Character or LP.CharacterAdded:Wait() local r = ch:WaitForChild("HumanoidRootPart") local bp = Instance.new("Part") bp.Name, bp.Size, bp.Position, bp.Anchored, bp.Material, bp.Color, bp.Parent = "PerfectFPSBaseplate", Vector3.new(650, 4, 650), Vector3.new(r.Position.X, r.Position.Y - 5.5, r.Position.Z), true, Enum.Material.SmoothPlastic, Color3.fromRGB(163, 162, 165), W for _, d in ipairs(origObj) do pcall(function() d.original:Destroy() end) end btnMap.Text, btnMap.BackgroundColor3, btnMap.TextColor3 = "Map: DELETED", Color3.fromRGB(45, 140, 45), Color3.fromRGB(255, 255, 255) else rstM() btnMap.Text, btnMap.BackgroundColor3, btnMap.TextColor3 = "Delete Map (x2)", Color3.fromRGB(163, 162, 165), Color3.fromRGB(0, 0, 0) end end)
task.spawn(function() while scriptRunning do task.wait(0.1) if delP then for _, pld in ipairs(P:GetPlayers()) do if pld ~= LP and pld.Character then pcall(function() pld.Character:SetPrimaryPartCFrame(CFrame.new(0, -99999, 0)) pld.Character:Destroy() end) end end end end)
btnPlr.MouseButton1Click:Connect(function() delP = not delP btnPlr.Text = delP and "Auto-Delete Players: ON" or "Auto-Delete Players: OFF" btnPlr.BackgroundColor3 = delP and Color3.fromRGB(45, 140, 45) or Color3.fromRGB(200, 50, 50) end)

btnGui.MouseButton1Click:Connect(function() hidGui = not hidGui btnGui.Text = hidGui and "Game GUI: HIDDEN" or "Game GUI: VISIBLE" btnGui.BackgroundColor3 = hidGui and Color3.fromRGB(45, 140, 45) or Color3.fromRGB(200, 120, 30) pcall(function() S:SetCoreGuiEnabled(Enum.CoreGuiType.All, not hidGui) end) local pg = LP:FindFirstChild("PlayerGui") if pg then for _, g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Name ~= "FPS_Gui_Final" then g.Enabled = not hidGui end end end end)
bL.MouseButton1Click:Connect(function() lowOn = not lowOn if lowOn then L.GlobalShadows = false bL.Text, bL.BackgroundColor3 = "Low Boost: ON", Color3.fromRGB(45, 140, 45) else rstL() bL.Text, bL.BackgroundColor3 = "Low FPS Boost", Color3.fromRGB(60, 120, 60) end end)
bM.MouseButton1Click:Connect(function() medOn = not medOn if medOn then L.GlobalShadows = false settings().Rendering.QualityLevel = 2 for _, e in ipairs(L:GetChildren()) do if e:IsA("PostEffect") or e:IsA("BlurEffect") or e:IsA("BloomEffect") or e:IsA("SunRaysEffect") then pcall(function() e:Destroy() end) end end for _, o in ipairs(W:GetDescendants()) do if o:IsA("BasePart") then o.CastShadow = false end end bM.Text, bM.BackgroundColor3 = "Medium Boost: ON", Color3.fromRGB(45, 140, 45) else rstL() settings().Rendering.QualityLevel = 0 for _, o in ipairs(W:GetDescendants()) do if o:IsA("BasePart") then o.CastShadow = true end end bM.Text, bM.BackgroundColor3 = "Medium FPS Boost", Color3.fromRGB(140, 110, 40) end end)
bH.MouseButton1Click:Connect(function() highOn = not highOn if highOn then L.GlobalShadows = false settings().Rendering.QualityLevel = 1 for _, o in ipairs(W:GetDescendants()) do if o:IsA("BasePart") then origMat[o] = {mat = o.Material, shadow = o.CastShadow} o.Material, o.CastShadow = Enum.Material.SmoothPlastic, false end end bH.Text, bH.BackgroundColor3 = "High Boost: ON", Color3.fromRGB(45, 140, 45) else rstL() settings().Rendering.QualityLevel = 0 rstMat() bH.Text, bH.BackgroundColor3 = "High FPS Boost", Color3.fromRGB(150, 40, 40) end end)

btnUnl.MouseButton1Click:Connect(function() scriptRunning = false delP = false rstM() rstL() rstMat() settings().Rendering.QualityLevel = 0 pcall(function() S:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end) local pg = LP:FindFirstChild("PlayerGui") if pg then for _, g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") then g.Enabled = true end end end sg:Destroy() end)
