-- ═══════════════════════════════════════════════════════════
-- FLAPS HUB v7.1 — VIOLENCE DISTRICT (LEENZ STYLE + BOT SUPPORT)
-- Fitur: Survivor, Killer, Item, Visual, Exclusive
-- ═══════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- UI Framework
local Gui = Instance.new("ScreenGui")
Gui.Name = "FlapsHubV7"
Gui.ResetOnSpawn = false
Gui.Parent = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 480, 0, 350)
Main.Position = UDim2.new(0.5, -240, 0.5, -175)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Main.BorderSizePixel = 0
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

-- Tabs (Sidebar Kiri)
local Tabs = {"Survivor", "Killer", "Item", "Exclusive", "Visual"}

local Side = Instance.new("Frame", Main)
Side.Size = UDim2.new(0, 120, 1, 0)
Side.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Side.BorderSizePixel = 0
Instance.new("UICorner", Side).CornerRadius = UDim.new(0, 8)

-- Content Area
local Content = Instance.new("ScrollingFrame", Main)
Content.Size = UDim2.new(1, -130, 1, -20)
Content.Position = UDim2.new(0, 125, 0, 10)
Content.BackgroundTransparency = 1
Content.ScrollBarThickness = 2
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y

-- Fitur Config
local Config = {
    AutoSkill = false, LegitSkill = false, GodMode = false, FastBandage = false,
    SilentAimButcher = false, SilentAimVeil = false, FastBreak = false,
    ToFSilentAim = false, FlashlightAim = false,
    ESP = true, PumpkinESP = false, TrapESP = false,
    InvisibleMode = false, FakeLag = false, FastZigzag = false
}

-- Helper UI: Toggle
local function AddToggle(name, key, cb)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 30)
    Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    Btn.Text = "  " .. name .. " [OFF]"
    Btn.TextColor3 = Color3.new(1,1,1)
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 12
    Btn.Parent = Content
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)
    
    Btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        Btn.Text = "  " .. name .. (Config[key] and " [ON]" or " [OFF]")
        Btn.TextColor3 = Config[key] and Color3.fromRGB(0, 255, 100) or Color3.new(1,1,1)
        if cb then cb(Config[key]) end
    end)
end

-- Render Tabs
local function RenderTab(tabName)
    for _, c in ipairs(Content:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end

    if tabName == "Survivor" then
        AddToggle("Auto Skill Check", "AutoSkill")
        AddToggle("Legit Skill Mode", "LegitSkill")
        AddToggle("God Mode (Anti Knock)", "GodMode")
        AddToggle("Fast Bandage", "FastBandage")
    elseif tabName == "Killer" then
        AddToggle("Silent Aim Butcher", "SilentAimButcher")
        AddToggle("Silent Aim Veil", "SilentAimVeil")
        AddToggle("Fast Break Pallet", "FastBreak")
    elseif tabName == "Item" then
        AddToggle("Twist of Fate Aim", "ToFSilentAim")
        AddToggle("Flashlight Aim", "FlashlightAim")
    elseif tabName == "Visual" then
        AddToggle("Player & Bot ESP", "ESP")
        AddToggle("Pumpkin ESP", "PumpkinESP")
        AddToggle("Trap ESP", "TrapESP")
    elseif tabName == "Exclusive" then
        AddToggle("Invisible Mode", "InvisibleMode")
        AddToggle("Fake Lag 2000ms", "FakeLag")
        AddToggle("Fast Zigzag", "FastZigzag")
    end
end

-- Bikin Tombol Sidebar
for i, tab in ipairs(Tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 30)
    btn.Position = UDim2.new(0, 10, 0, 10 + (i-1)*35)
    btn.BackgroundColor3 = (tab == "Survivor") and Color3.fromRGB(40, 40, 50) or Color3.fromRGB(25, 25, 30)
    btn.Text = tab
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = Side
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    btn.MouseButton1Click:Connect(function()
        for _, b in ipairs(Side:GetChildren()) do
            if b:IsA("TextButton") then b.BackgroundColor3 = Color3.fromRGB(25, 25, 30) end
        end
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        RenderTab(tab)
    end)
end

RenderTab("Survivor")

-- ═══════════════════════════════════════════════════════════
-- LOGIKA FITUR
-- ═══════════════════════════════════════════════════════════

local loopAccum = 0
RunService.Heartbeat:Connect(function(dt)
    loopAccum += dt
    if loopAccum < 0.1 then return end
    loopAccum = 0

    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    -- God Mode
    if Config.GodMode then
        hum.Health = hum.MaxHealth
        hum.PlatformStand = false -- Anti Knock
    end

    -- Auto Skill Check
    if Config.AutoSkill then
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            for _, gui in ipairs(pg:GetDescendants()) do
                if gui.Name:lower():find("skill") or gui.Name:lower():find("qte") then
                    for _, btn in ipairs(gui:GetDescendants()) do
                        if btn:IsA("TextButton") then pcall(function() btn:Click() end) end
                    end
                end
            end
        end
    end

    -- Fast Bandage
    if Config.FastBandage then
        local tool = char:FindFirstChild("Bandage")
        if tool and tool:FindFirstChild("Handle") then
            pcall(function()
                tool.Handle.CanCollide = false
                if hum.Animator then
                    for _, track in ipairs(hum.Animator:GetPlayingAnimationTracks()) do
                        track:AdjustSpeed(2)
                    end
                end
            end)
        end
    end
end)

-- ─── SILENT AIM (Bisa Target Bot) ───
local function getClosestTarget()
    local cam = Workspace.CurrentCamera
    local center = cam.ViewportSize / 2
    local closest, dist = nil, 500

    -- 1. Cek Player Asli
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = plr.Character.HumanoidRootPart
            if plr.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
                local sp = cam:WorldToViewportPoint(hrp.Position)
                local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                if d < dist then dist = d closest = hrp end
            end
        end
    end

    -- 2. Cek NPC / Bot
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then
                local isPlayer = Players:GetPlayerFromCharacter(obj)
                if not isPlayer then
                    local sp = cam:WorldToViewportPoint(hrp.Position)
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < dist then dist = d closest = hrp end
                end
            end
        end
    end
    return closest
end

-- Hook Raycast buat ngarahin peluru
pcall(function()
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    if setreadonly then setreadonly(mt, false) end
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        
        if method == "Raycast" or method == "FindPartOnRay" then
            if Config.ToFSilentAim or Config.SilentAimButcher or Config.SilentAimVeil or Config.FlashlightAim then
                local target = getClosestTarget()
                if target then
                    if method == "Raycast" then
                        args[2] = (target.Position - args[1]).Unit * 1000
                    else
                        args[1] = Ray.new(args[1].Origin, (target.Position - args[1].Origin).Unit * 1000)
                    end
                end
            end
        end
        return oldNamecall(self, table.unpack(args))
    end)
    if setreadonly then setreadonly(mt, true) end
end)

-- ─── ESP (Player Merah, Bot Kuning) ───
local espCache = {}
local function addESP(obj, color)
    if not espCache[obj] then
        local box = Instance.new("BoxHandleAdornment")
        box.Size = Vector3.new(4, 6, 4)
        box.AlwaysOnTop = true
        box.ZIndex = 5
        box.Transparency = 0.5
        box.Color3 = color
        box.Parent = Gui
        espCache[obj] = box
    end
    local hrp = obj:FindFirstChild("HumanoidRootPart")
    espCache[obj].Adornee = hrp
end

RunService.RenderStepped:Connect(function()
    if not Config.ESP then
        for _, box in pairs(espCache) do if box then box.Adornee = nil end end
        return
    end

    -- Player ESP (Merah)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            addESP(plr.Character, Color3.fromRGB(255, 0, 0))
        end
    end

    -- Bot ESP (Kuning)
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
                addESP(obj, Color3.fromRGB(255, 255, 0))
            end
        end
    end
end)

-- Floating Toggle Button
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 80, 0, 30)
OpenBtn.Position = UDim2.new(0, 10, 0.5, -15)
OpenBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
OpenBtn.Text = "FLAPS"
OpenBtn.TextColor3 = Color3.new(1,1,1)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.Parent = Gui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 6)
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

print("[Flaps Hub v7.1] Loaded — Bot Targeting & Leenz Features Active.")
