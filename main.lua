-- ═══════════════════════════════════════════════════════════
-- FLAPS HUB v10 — ULTIMATE RAYFIELD (VD WORKING EDITION)
-- ═══════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- 1. LOAD RAYFIELD
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Flaps Hub",
    LoadingTitle = "Flaps Ultimate",
    LoadingSubtitle = "by Dev Vero",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

local Config = {
    ESP = true,
    SilentAim = true,
    SilentFOV = 500,
    AutoGen = false,
    LegitGen = true,
    GodMode = false,
    WalkSpeed = false,
    SpeedValue = 50
}

-- ═══════════════════════════════════════════════════════════
-- TAB 1: VISUAL (ESP)
-- ═══════════════════════════════════════════════════════════
local VisTab = Window:CreateTab("Visual", nil)
VisTab:CreateToggle({
    Name = "Player & Bot ESP (Avatar)",
    CurrentValue = true,
    Flag = "ESP",
    Callback = function(Value) Config.ESP = Value end,
})
VisTab:CreateToggle({
    Name = "Generator ESP",
    CurrentValue = true,
    Flag = "GenESP",
    Callback = function(Value) Config.GenESP = Value end,
})

-- ═══════════════════════════════════════════════════════════
-- TAB 2: COMBAT (AIM & GEN)
-- ═══════════════════════════════════════════════════════════
local CombatTab = Window:CreateTab("Combat", nil)
CombatTab:CreateToggle({
    Name = "Silent Aim (Veil/ToF/Bot)",
    CurrentValue = true,
    Flag = "Aim",
    Callback = function(Value) Config.SilentAim = Value end,
})
CombatTab:CreateToggle({
    Name = "Auto Generator (Skillcheck)",
    CurrentValue = false,
    Flag = "AutoGen",
    Callback = function(Value) Config.AutoGen = Value end,
})
CombatTab:CreateToggle({
    Name = "Legit Mode (Anti-Ban)",
    CurrentValue = true,
    Flag = "Legit",
    Callback = function(Value) Config.LegitGen = Value end,
})

-- ═══════════════════════════════════════════════════════════
-- TAB 3: EXPLOIT (MISC)
-- ═══════════════════════════════════════════════════════════
local ExploitTab = Window:CreateTab("Exploit", nil)
ExploitTab:CreateToggle({
    Name = "God Mode (Anti-Knock)",
    CurrentValue = false,
    Flag = "God",
    Callback = function(Value) Config.GodMode = Value end,
})
ExploitTab:CreateToggle({
    Name = "Speed Hack",
    CurrentValue = false,
    Flag = "Speed",
    Callback = function(Value) Config.WalkSpeed = Value end,
})
ExploitTab:CreateSlider({
    Name = "Speed Value",
    Range = {16, 150},
    Increment = 1,
    Suffix = "WalkSpeed",
    CurrentValue = 50,
    Flag = "SpeedVal",
    Callback = function(Value) Config.SpeedValue = Value end,
})

-- ═══════════════════════════════════════════════════════════
-- LOGIKA 1: ESP (HIGHLIGHT & GENERATOR)
-- ═══════════════════════════════════════════════════════════
local espCache = {}
local genCache = {}

local function updateESP()
    -- Player/Bot ESP
    if Config.ESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if not espCache[plr] then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(255, 0, 0)
                    h.OutlineColor = Color3.fromRGB(255, 255, 255)
                    h.FillTransparency = 0.5
                    h.Parent = LocalPlayer:WaitForChild("PlayerGui")
                    espCache[plr] = h
                end
                espCache[plr].Adornee = plr.Character
            end
        end
    else
        for _, h in pairs(espCache) do h.Adornee = nil end
    end
    
    -- Generator ESP (Cari objek bernama 'Generator')
    if Config.GenESP then
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj.Name:lower():find("generator") then
                if not genCache[obj] then
                    local bb = Instance.new("BillboardGui")
                    bb.Size = UDim2.new(0, 100, 0, 50)
                    bb.StudsOffset = Vector3.new(0, 5, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = LocalPlayer:WaitForChild("PlayerGui")
                    local t = Instance.new("TextLabel", bb)
                    t.Size = UDim2.new(1, 0, 1, 0)
                    t.BackgroundTransparency = 1
                    t.TextColor3 = Color3.fromRGB(255, 255, 0)
                    t.Font = Enum.Font.GothamBold
                    t.Text = "GEN: 0%"
                    genCache[obj] = {bb = bb, text = t}
                end
                genCache[obj].bb.Adornee = obj.PrimaryPart or obj:FindFirstChild("Base")
            end
        end
    else
        for _, gen in pairs(genCache) do gen.bb.Enabled = false end
    end
end

-- ═══════════════════════════════════════════════════════════
-- LOGIKA 2: AUTO GEN & GOD MODE
-- ═══════════════════════════════════════════════════════════
local function doSkillCheck()
    if not Config.AutoGen then return end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return end

    -- Delay Legit
    if Config.LegitGen then task.wait(math.random(15, 40) / 100) end

    for _, gui in ipairs(pg:GetDescendants()) do
        if gui.Name:lower():find("skill") or gui.Name:lower():find("generator") or gui.Name:lower():find("qte") then
            for _, btn in ipairs(gui:GetDescendants()) do
                if btn:IsA("TextButton") or btn:IsA("ImageButton") then
                    pcall(function() btn:Click() end)
                end
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- LOGIKA 3: SILENT AIM (TARGETING SYSTEM)
-- ═══════════════════════════════════════════════════════════
local function getClosestTarget()
    local center = Camera.ViewportSize / 2
    local closest, dist = nil, Config.SilentFOV
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local sp, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                if onScreen then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < dist then dist = d; closest = hrp end
                end
            end
        end
    end
    return closest
end

pcall(function()
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    if setreadonly then setreadonly(mt, false) end
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        if method == "Raycast" or method == "FindPartOnRay" then
            if Config.SilentAim then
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

-- ═══════════════════════════════════════════════════════════
-- MAIN LOOP (THROTTLED)
-- ═══════════════════════════════════════════════════════════
local loopAccum = 0
RunService.Heartbeat:Connect(function(dt)
    loopAccum += dt
    if loopAccum < 0.1 then return end
    loopAccum = 0
    
    updateESP()
    doSkillCheck()

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if Config.GodMode then
                hum.Health = hum.MaxHealth
                hum.PlatformStand = false
            end
            if Config.WalkSpeed then
                hum.WalkSpeed = Config.SpeedValue
            end
        end
    end
end)

print("[Flaps Hub v10] Loaded — Ultimate Edition.")
