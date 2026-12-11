-- ═══════════════════════════════════════════════════════════
-- FLAPS HUB v8.1 — ESP, SILENT AIM, AUTO GENERATOR (LEGIT)
-- ═══════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ═══════════════════════════════════════════════════════════
-- 1. UI SETUP
-- ═══════════════════════════════════════════════════════════
local Gui = Instance.new("ScreenGui")
Gui.Name = "FlapsHubV8"
Gui.ResetOnSpawn = false
Gui.Parent = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")

local Main = Instance.new("Frame", Gui)
Main.Size = UDim2.new(0, 340, 0, 280)
Main.Position = UDim2.new(0.5, -170, 0.5, -140)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Title.Text = "FLAPS HUB — GEN & AIM"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 8)

local Config = {
    ESP = true,
    SilentAim = true,
    AutoGen = false,
    LegitMode = true,
    SilentFOV = 500
}

-- Toggle UI Generator
local function AddToggle(name, key, pos)
    local Btn = Instance.new("TextButton", Main)
    Btn.Size = UDim2.new(1, -20, 0, 35)
    Btn.Position = UDim2.new(0, 10, 0, pos)
    Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    Btn.Text = "  " .. name .. (Config[key] and " [ON]" or " [OFF]")
    Btn.TextColor3 = Config[key] and Color3.fromRGB(0, 255, 100) or Color3.new(1,1,1)
    Btn.TextXAlignment = Enum.TextXAlignment.Left
    Btn.Font = Enum.Font.Gotham
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)
    
    Btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        Btn.Text = "  " .. name .. (Config[key] and " [ON]" or " [OFF]")
        Btn.TextColor3 = Config[key] and Color3.fromRGB(0, 255, 100) or Color3.new(1,1,1)
    end)
end

AddToggle("Avatar ESP", "ESP", 50)
AddToggle("Silent Aim (Veil/ToF)", "SilentAim", 90)
AddToggle("Auto Generator (Legit)", "AutoGen", 130)
AddToggle("Legit Mode (Anti-Kick)", "LegitMode", 170)

-- Close
local CloseBtn = Instance.new("TextButton", Main)
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

-- ═══════════════════════════════════════════════════════════
-- 2. ESP HIGHLIGHT
-- ═══════════════════════════════════════════════════════════
local espCache = {}
local function createESP(plr)
    if plr == LocalPlayer then return end
    local h = Instance.new("Highlight")
    h.Name = "FlapsHighlight"
    h.FillColor = Color3.fromRGB(255, 0, 0)
    h.OutlineColor = Color3.fromRGB(255, 255, 255)
    h.FillTransparency = 0.5
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = Gui
    espCache[plr] = h
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(function(p)
    if espCache[p] then espCache[p]:Destroy() espCache[p] = nil end
end)

-- ═══════════════════════════════════════════════════════════
-- 3. AUTO GENERATOR (SKILLCHECK LEGIT)
-- ═══════════════════════════════════════════════════════════
local function doSkillCheck()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return end

    -- Nyari GUI Skillcheck VD
    for _, gui in ipairs(pg:GetDescendants()) do
        if gui.Name:lower():find("skillcheck") or gui.Name:lower():find("generator") then
            if gui:IsA("Frame") or gui:IsA("ScreenGui") then
                -- Cari bagian yang bisa diklik (zona hijau)
                for _, obj in ipairs(gui:GetDescendants()) do
                    if obj:IsA("TextButton") or obj:IsA("ImageButton") then
                        pcall(function() obj:Click() end)
                    elseif obj:IsA("Frame") and obj.Name:lower():find("hit") then
                        -- Kalau ada hitbox khusus
                        pcall(function()
                            local clickEvent = obj:FindFirstChildOfClass("ClickDetector")
                            if clickEvent then clickEvent:FireClick() end
                        end)
                    end
                end
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- 4. TARGETING SYSTEM (Player & Bot)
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

    -- Bot Support
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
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

-- ═══════════════════════════════════════════════════════════
-- 5. MAIN LOOP (Anti-Lag)
-- ═══════════════════════════════════════════════════════════
local loopAccum = 0
RunService.Heartbeat:Connect(function(dt)
    loopAccum += dt
    if loopAccum < 0.1 then return end
    loopAccum = 0

    -- Update ESP
    if Config.ESP then
        for plr, h in pairs(espCache) do
            if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                h.Adornee = plr.Character
                local isKiller = plr.Team and plr.Team.Name == "Killer"
                h.FillColor = isKiller and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 255)
            else
                h.Adornee = nil
            end
        end
    else
        for _, h in pairs(espCache) do h.Adornee = nil end
    end

    -- Auto Gen Legit (Delay biar ga ketahuan bot)
    if Config.AutoGen then
        if Config.LegitMode then
            task.wait(math.random(15, 40) / 100) -- Delay 150-400ms
        end
        doSkillCheck()
    end
end)

-- ═══════════════════════════════════════════════════════════
-- 6. SILENT AIM HOOK
-- ═══════════════════════════════════════════════════════════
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

print("[Flaps Hub v8.1] Loaded — Auto Gen Legit Ready.")
