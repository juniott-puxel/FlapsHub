-- ═══════════════════════════════════════════════════════════
-- FLAPS HUB v11 — MAX POWER (AUTO GEN, AIM, ESP)
-- ═══════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ═══════════════════════════════════════════════════════════
-- 1. UI WINDUI
-- ═══════════════════════════════════════════════════════════
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua"))()
local Window = WindUI:CreateWindow({
    Title = "Flaps Hub v11",
    Author = "Dev Vero",
    Folder = "FlapsMax",
    Size = UDim2.fromOffset(580, 420),
    Theme = "Dark",
    SideBarWidth = 180,
})

local Config = {
    ESP = true, GenESP = true, SilentAim = true, AutoGen = false, LegitGen = true, GodMode = false
}

-- ═══════════════════════════════════════════════════════════
-- 2. TAB UI
-- ═══════════════════════════════════════════════════════════
local TabVisual = Window:Tab({ Title = "Visual", Icon = "eye" })
TabVisual:Toggle({ Title = "Player & Bot ESP", Default = true }, function(v) Config.ESP = v end)
TabVisual:Toggle({ Title = "Generator ESP", Default = true }, function(v) Config.GenESP = v end)

local TabCombat = Window:Tab({ Title = "Combat", Icon = "crosshair" })
TabCombat:Toggle({ Title = "Silent Aim (Veil/ToF)", Default = true }, function(v) Config.SilentAim = v end)
TabCombat:Toggle({ Title = "Auto Generator (Max)", Default = false }, function(v) Config.AutoGen = v end)
TabCombat:Toggle({ Title = "Legit Mode (Anti-Ban)", Default = true }, function(v) Config.LegitGen = v end)

local TabMisc = Window:Tab({ Title = "Misc", Icon = "settings" })
TabMisc:Toggle({ Title = "God Mode (Anti-Knock)", Default = false }, function(v) Config.GodMode = v end)

-- ═══════════════════════════════════════════════════════════
-- 3. VISUAL: ESP, GENERATOR, & TARGET LINE
-- ═══════════════════════════════════════════════════════════
local espCache = {}
local genCache = {}
local Drawings = {}

-- Setup Target Line (Drawing API)
pcall(function()
    Drawings.line = Drawing.new("Line")
    Drawings.line.Thickness = 1
    Drawings.line.Color = Color3.fromRGB(0, 255, 100)
    Drawings.line.Visible = false

    Drawings.text = Drawing.new("Text")
    Drawings.text.Size = 16
    Drawings.text.Center = true
    Drawings.text.Outline = true
    Drawings.text.Color = Color3.fromRGB(0, 255, 100)
    Drawings.text.Visible = false
end)

local function updateESP()
    -- Player/Bot ESP (Highlight)
    if Config.ESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if not espCache[plr] then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(255, 0, 0)
                    h.OutlineColor = Color3.fromRGB(255, 255, 255)
                    h.FillTransparency = 0.5
                    h.Parent = (gethui and gethui()) or game.CoreGui
                    espCache[plr] = h
                end
                espCache[plr].Adornee = plr.Character
            end
        end
    else
        for _, h in pairs(espCache) do h.Adornee = nil end
    end
    
    -- Generator ESP
    if Config.GenESP then
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj:IsA("Model") and obj.Name:lower():find("generator") then
                if not genCache[obj] then
                    local bb = Instance.new("BillboardGui")
                    bb.Size = UDim2.new(0, 100, 0, 50)
                    bb.StudsOffset = Vector3.new(0, 5, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = (gethui and gethui()) or game.CoreGui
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
-- 4. AUTO GENERATOR (MAX POWER)
-- ═══════════════════════════════════════════════════════════
local function doSkillCheck()
    if not Config.AutoGen then return end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return end
    
    -- 1. Cari Remote Event (Bypass UI)
    for _, obj in ipairs(pg:GetDescendants()) do
        if obj:IsA("RemoteEvent") and (obj.Name:lower():find("skill") or obj.Name:lower():find("hit")) then
            pcall(function() obj:FireServer(true) end)
        end
    end

    -- 2. Cari GUI & Klik
    for _, gui in ipairs(pg:GetDescendants()) do
        if gui.Name:lower():find("skill") or gui.Name:lower():find("qte") or gui.Name:lower():find("generator") then
            for _, btn in ipairs(gui:GetDescendants()) do
                if btn:IsA("TextButton") or btn:IsA("ImageButton") then
                    -- Legit delay
                    if Config.LegitGen then task.wait(math.random(10, 30) / 100) end
                    pcall(function() btn:Click() end)
                    -- Kadang VD pakai MouseButton1Click
                    pcall(function() firesignal(btn.MouseButton1Click) end)
                end
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- 5. TARGETING & SILENT AIM
-- ═══════════════════════════════════════════════════════════
local function getClosestTarget()
    local center = Camera.ViewportSize / 2
    local closest, dist = nil, 500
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
-- 6. MAIN LOOP (ANTI LAG)
-- ═══════════════════════════════════════════════════════════
local loopAccum = 0
RunService.RenderStepped:Connect(function(dt)
    loopAccum += dt
    if loopAccum < 0.05 then return end
    loopAccum = 0
    
    updateESP()
    doSkillCheck()

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and Config.GodMode then
            hum.Health = hum.MaxHealth
            hum.PlatformStand = false
        end
    end

    -- Update Target Line
    local target = getClosestTarget()
    if target and Config.SilentAim then
        local sp, on = Camera:WorldToViewportPoint(target.Position)
        if on then
            local center = Camera.ViewportSize / 2
            Drawings.line.From = Vector2.new(center.X, Camera.ViewportSize.Y)
            Drawings.line.To = Vector2.new(sp.X, sp.Y)
            Drawings.line.Visible = true
            Drawings.text.Text = "LOCKED 100%"
            Drawings.text.Position = Vector2.new(sp.X, sp.Y - 20)
            Drawings.text.Visible = true
        end
    else
        Drawings.line.Visible = false
        Drawings.text.Visible = false
    end
end)

print("[Flaps Hub v11] Loaded — Max Power Active.")
