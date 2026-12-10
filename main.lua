-- VERO VD HUB — main.lua
-- Violence District, Delta Android
-- UI: Rayfield (mobile-friendly)

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local Config = {
    ESP = { enabled = true, health = true, distance = true, max = 1000 },
    Aimbot = { enabled = false, fov = 120, smooth = 0.2, part = "Head", wall = true },
    Movement = { speed = false, speedVal = 60, jump = false, jumpVal = 80, fly = false, flyVal = 80 },
    Combat = { antiStun = false, autoParry = false, reach = false, reachVal = 14 },
}

local Window = Rayfield:CreateWindow({
    Name = "Vero VD Hub",
    LoadingTitle = "Vero Hub",
    LoadingSubtitle = "Violence District",
    ConfigurationSaving = { Enabled = true, FileName = "VeroVD" },
    KeySystem = false,
})

-- ============ VISUAL TAB ============
local VisTab = Window:CreateTab("Visual", nil)
VisTab:CreateToggle({
    Name = "Player ESP",
    CurrentValue = Config.ESP.enabled,
    Flag = "esp",
    Callback = function(v) Config.ESP.enabled = v end,
})
VisTab:CreateToggle({
    Name = "Health Bar",
    CurrentValue = Config.ESP.health,
    Flag = "esp_hp",
    Callback = function(v) Config.ESP.health = v end,
})
VisTab:CreateSlider({
    Name = "ESP Range",
    Range = {100, 3000},
    Increment = 50,
    CurrentValue = 1000,
    Flag = "esp_range",
    Callback = function(v) Config.ESP.max = v end,
})

-- ============ AIMBOT TAB ============
local AimTab = Window:CreateTab("Aimbot", nil)
AimTab:CreateToggle({
    Name = "Aimbot (Hold RMB)",
    CurrentValue = false,
    Flag = "aim",
    Callback = function(v) Config.Aimbot.enabled = v end,
})
AimTab:CreateSlider({
    Name = "FOV",
    Range = {20, 400},
    Increment = 10,
    CurrentValue = 120,
    Flag = "aim_fov",
    Callback = function(v) Config.Aimbot.fov = v end,
})
AimTab:CreateSlider({
    Name = "Smooth",
    Range = {0, 1},
    Increment = 0.05,
    CurrentValue = 0.2,
    Flag = "aim_smooth",
    Callback = function(v) Config.Aimbot.smooth = v end,
})
AimTab:CreateToggle({
    Name = "Wall Check",
    CurrentValue = true,
    Flag = "aim_wall",
    Callback = function(v) Config.Aimbot.wall = v end,
})

-- ============ MOVEMENT TAB ============
local MoveTab = Window:CreateTab("Movement", nil)
MoveTab:CreateToggle({
    Name = "Speed",
    CurrentValue = false,
    Flag = "spd",
    Callback = function(v) Config.Movement.speed = v end,
})
MoveTab:CreateSlider({
    Name = "Speed Value",
    Range = {16, 200},
    Increment = 1,
    CurrentValue = 60,
    Flag = "spd_val",
    Callback = function(v) Config.Movement.speedVal = v end,
})
MoveTab:CreateToggle({
    Name = "Jump Power",
    CurrentValue = false,
    Flag = "jmp",
    Callback = function(v) Config.Movement.jump = v end,
})
MoveTab:CreateSlider({
    Name = "Jump Value",
    Range = {50, 300},
    Increment = 5,
    CurrentValue = 80,
    Flag = "jmp_val",
    Callback = function(v) Config.Movement.jumpVal = v end,
})
MoveTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "fly",
    Callback = function(v) Config.Movement.fly = v end,
})
MoveTab:CreateSlider({
    Name = "Fly Speed",
    Range = {20, 300},
    Increment = 5,
    CurrentValue = 80,
    Flag = "fly_val",
    Callback = function(v) Config.Movement.flyVal = v end,
})

-- ============ COMBAT TAB ============
local CombatTab = Window:CreateTab("Combat", nil)
CombatTab:CreateToggle({
    Name = "Anti Stun",
    CurrentValue = false,
    Flag = "stun",
    Callback = function(v) Config.Combat.antiStun = v end,
})
CombatTab:CreateToggle({
    Name = "Auto Parry",
    CurrentValue = false,
    Flag = "parry",
    Callback = function(v) Config.Combat.autoParry = v end,
})
CombatTab:CreateToggle({
    Name = "Reach",
    CurrentValue = false,
    Flag = "reach",
    Callback = function(v) Config.Combat.reach = v end,
})
CombatTab:CreateSlider({
    Name = "Reach Studs",
    Range = {5, 40},
    Increment = 1,
    CurrentValue = 14,
    Flag = "reach_val",
    Callback = function(v) Config.Combat.reachVal = v end,
})

-- ============ HELPERS ============
local function alive(plr)
    local c = plr.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function getHRP(plr)
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getPart(plr, name)
    local c = plr.Character
    if not c then return nil end
    return c:FindFirstChild(name) or c:FindFirstChild("HumanoidRootPart")
end

local function visible(part)
    local cam = Workspace.CurrentCamera
    local ray = Ray.new(cam.CFrame.Position, (part.Position - cam.CFrame.Position).Unit * 500)
    local hit = Workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, part.Parent})
    return hit == nil
end

-- ============ ESP ============
local espCache = {}

local function createESP(plr)
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "VeroESP"
    box.AlwaysOnTop = true
    box.Transparency = 0.4
    box.Size = Vector3.new(4, 6, 4)
    box.Color3 = Color3.fromRGB(255, 40, 40)
    box.Parent = (gethui and gethui()) or game:GetService("CoreGui")

    local hb = Instance.new("BillboardGui")
    hb.Name = "VeroHB"
    hb.Size = UDim2.new(0, 200, 0, 50)
    hb.StudsOffset = Vector3.new(0, 3.5, 0)
    hb.AlwaysOnTop = true
    hb.Parent = (gethui and gethui()) or game:GetService("CoreGui")

    local bar = Instance.new("Frame", hb)
    bar.Size = UDim2.new(0, 100, 0, 6)
    bar.Position = UDim2.new(0.5, -50, 0, 0)
    bar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bar.BorderSizePixel = 0

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new(1, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
    fill.BorderSizePixel = 0

    local dist = Instance.new("TextLabel", hb)
    dist.Size = UDim2.new(1, 0, 0, 16)
    dist.Position = UDim2.new(0, 0, 0, 10)
    dist.BackgroundTransparency = 1
    dist.TextColor3 = Color3.fromRGB(255, 255, 255)
    dist.Font = Enum.Font.GothamBold
    dist.TextSize = 11

    espCache[plr] = { box = box, hb = hb, fill = fill, dist = dist }
end

Players.PlayerAdded:Connect(function(p) task.wait(1); if p ~= LocalPlayer then createESP(p) end end)
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then createESP(p) end
end
Players.PlayerRemoving:Connect(function(p)
    local c = espCache[p]
    if c then
        if c.box then c.box:Destroy() end
        if c.hb then c.hb:Destroy() end
        espCache[p] = nil
    end
end)

-- ============ LOOPS ============
RunService.RenderStepped:Connect(function()
    if not Config.ESP.enabled then
        for _, c in pairs(espCache) do
            if c.box then c.box.Adornee = nil end
            if c.hb then c.hb.Enabled = false end
-- FLAPS HUB — main.lua
-- Violence District, Delta Android
-- UI: Rayfield

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local Config = {
    ESP = { enabled = true, health = true, distance = true, max = 1000 },
    Aimbot = { enabled = false, fov = 120, smooth = 0.2, part = "Head", wall = true },
    Movement = { speed = false, speedVal = 60, jump = false, jumpVal = 80, fly = false, flyVal = 80 },
    Combat = { antiStun = false, autoParry = false, reach = false, reachVal = 14 },
}

local Window = Rayfield:CreateWindow({
    Name = "Flaps Hub",
    LoadingTitle = "Flaps Hub",
    LoadingSubtitle = "Violence District",
    ConfigurationSaving = { Enabled = true, FileName = "FlapsHub" },
    KeySystem = false,
})

-- ============ VISUAL TAB ============
local VisTab = Window:CreateTab("Visual", nil)
VisTab:CreateToggle({
    Name = "Player ESP",
    CurrentValue = Config.ESP.enabled,
    Flag = "esp",
    Callback = function(v) Config.ESP.enabled = v end,
})
VisTab:CreateToggle({
    Name = "Health Bar",
    CurrentValue = Config.ESP.health,
    Flag = "esp_hp",
    Callback = function(v) Config.ESP.health = v end,
})
VisTab:CreateSlider({
    Name = "ESP Range",
    Range = {100, 3000},
    Increment = 50,
    CurrentValue = 1000,
    Flag = "esp_range",
    Callback = function(v) Config.ESP.max = v end,
})

-- ============ AIMBOT TAB ============
local AimTab = Window:CreateTab("Aimbot", nil)
AimTab:CreateToggle({
    Name = "Aimbot (Hold RMB)",
    CurrentValue = false,
    Flag = "aim",
    Callback = function(v) Config.Aimbot.enabled = v end,
})
AimTab:CreateSlider({
    Name = "FOV",
    Range = {20, 400},
    Increment = 10,
    CurrentValue = 120,
    Flag = "aim_fov",
    Callback = function(v) Config.Aimbot.fov = v end,
})
AimTab:CreateSlider({
    Name = "Smooth",
    Range = {0, 1},
    Increment = 0.05,
    CurrentValue = 0.2,
    Flag = "aim_smooth",
    Callback = function(v) Config.Aimbot.smooth = v end,
})
AimTab:CreateToggle({
    Name = "Wall Check",
    CurrentValue = true,
    Flag = "aim_wall",
    Callback = function(v) Config.Aimbot.wall = v end,
})

-- ============ MOVEMENT TAB ============
local MoveTab = Window:CreateTab("Movement", nil)
MoveTab:CreateToggle({
    Name = "Speed",
    CurrentValue = false,
    Flag = "spd",
    Callback = function(v) Config.Movement.speed = v end,
})
MoveTab:CreateSlider({
    Name = "Speed Value",
    Range = {16, 200},
    Increment = 1,
    CurrentValue = 60,
    Flag = "spd_val",
    Callback = function(v) Config.Movement.speedVal = v end,
})
MoveTab:CreateToggle({
    Name = "Jump Power",
    CurrentValue = false,
    Flag = "jmp",
    Callback = function(v) Config.Movement.jump = v end,
})
MoveTab:CreateSlider({
    Name = "Jump Value",
    Range = {50, 300},
    Increment = 5,
    CurrentValue = 80,
    Flag = "jmp_val",
    Callback = function(v) Config.Movement.jumpVal = v end,
})
MoveTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "fly",
    Callback = function(v) Config.Movement.fly = v end,
})
MoveTab:CreateSlider({
    Name = "Fly Speed",
    Range = {20, 300},
    Increment = 5,
    CurrentValue = 80,
    Flag = "fly_val",
    Callback = function(v) Config.Movement.flyVal = v end,
})

-- ============ COMBAT TAB ============
local CombatTab = Window:CreateTab("Combat", nil)
CombatTab:CreateToggle({
    Name = "Anti Stun",
    CurrentValue = false,
    Flag = "stun",
    Callback = function(v) Config.Combat.antiStun = v end,
})
CombatTab:CreateToggle({
    Name = "Auto Parry",
    CurrentValue = false,
    Flag = "parry",
    Callback = function(v) Config.Combat.autoParry = v end,
})
CombatTab:CreateToggle({
    Name = "Reach",
    CurrentValue = false,
    Flag = "reach",
    Callback = function(v) Config.Combat.reach = v end,
})
CombatTab:CreateSlider({
    Name = "Reach Studs",
    Range = {5, 40},
    Increment = 1,
    CurrentValue = 14,
    Flag = "reach_val",
    Callback = function(v) Config.Combat.reachVal = v end,
})

-- ============ HELPERS ============
local function alive(plr)
    local c = plr.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function getHRP(plr)
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getPart(plr, name)
    local c = plr.Character
    if not c then return nil end
    return c:FindFirstChild(name) or c:FindFirstChild("HumanoidRootPart")
end

local function visible(part)
    local cam = Workspace.CurrentCamera
    local ray = Ray.new(cam.CFrame.Position, (part.Position - cam.CFrame.Position).Unit * 500)
    local hit = Workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, part.Parent})
    return hit == nil
end

-- ============ ESP ============
local espCache = {}

local function createESP(plr)
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "FlapsESP"
    box.AlwaysOnTop = true
    box.Transparency = 0.4
    box.Size = Vector3.new(4, 6, 4)
    box.Color3 = Color3.fromRGB(255, 40, 40)
    box.Parent = (gethui and gethui()) or game:GetService("CoreGui")

    local hb = Instance.new("BillboardGui")
    hb.Name = "FlapsHB"
    hb.Size = UDim2.new(0, 200, 0, 50)
    hb.StudsOffset = Vector3.new(0, 3.5, 0)
    hb.AlwaysOnTop = true
    hb.Parent = (gethui and gethui()) or game:GetService("CoreGui")

    local bar = Instance.new("Frame", hb)
    bar.Size = UDim2.new(0, 100, 0, 6)
    bar.Position = UDim2.new(0.5, -50, 0, 0)
    bar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bar.BorderSizePixel = 0

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new(1, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
    fill.BorderSizePixel = 0

    local dist = Instance.new("TextLabel", hb)
    dist.Size = UDim2.new(1, 0, 0, 16)
    dist.Position = UDim2.new(0, 0, 0, 10)
    dist.BackgroundTransparency = 1
    dist.TextColor3 = Color3.fromRGB(255, 255, 255)
    dist.Font = Enum.Font.GothamBold
    dist.TextSize = 11

    espCache[plr] = { box = box, hb = hb, fill = fill, dist = dist }
end

Players.PlayerAdded:Connect(function(p) task.wait(1); if p ~= LocalPlayer then createESP(p) end end)
for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then createESP(p) end
end
Players.PlayerRemoving:Connect(function(p)
    local c = espCache[p]
    if c then
        if c.box then c.box:Destroy() end
        if c.hb then c.hb:Destroy() end
        espCache[p] = nil
    end
end)

-- ============ LOOPS ============
RunService.RenderStepped:Connect(function()
    if not Config.ESP.enabled then
        for _, c in pairs(espCache) do
            if c.box then c.box.Adornee = nil end
            if c.hb then c.hb.Enabled = false end
        end
        return
    end
    local cam = Workspace.CurrentCamera
    for plr, c in pairs(espCache) do
        if plr == LocalPlayer or not alive(plr) then
            if c.box then c.box.Adornee = nil end
            if c.hb then c.hb.Enabled = false end
            continue
        end
        local hrp = getHRP(plr)
        if not hrp then continue end
        local d = (hrp.Position - cam.CFrame.Position).Magnitude
        if d > Config.ESP.max then
            if c.box then c.box.Adornee = nil end
            if c.hb then c.hb.Enabled = false end
            continue
        end
        if c.box then c.box.Adornee = hrp end
        if c.hb then
            c.hb.Enabled = true
            c.hb.Adornee = hrp
            local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
            if hum and Config.ESP.health then
                c.fill.Size = UDim2.new(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0, 1, 0)
                c.fill.BackgroundColor3 = Color3.fromRGB(255 * (1 - hum.Health / hum.MaxHealth), 255 * (hum.Health / hum.MaxHealth), 60)
            end
            c.dist.Text = string.format("%d studs", math.floor(d))
        end
    end
end)

-- Aimbot
RunService.RenderStepped:Connect(function()
    if not Config.Aimbot.enabled then return end
    if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
    local cam = Workspace.CurrentCamera
    local center = cam.ViewportSize / 2
    local best, bestD = nil, Config.Aimbot.fov
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not alive(plr) then continue end
        local part = getPart(plr, Config.Aimbot.part)
        if not part then continue end
        local sp, on = cam:WorldToViewportPoint(part.Position)
        if not on then continue end
        local d = math.sqrt((sp.X - center.X)^2 + (sp.Y - center.Y)^2)
        if d < bestD and (not Config.Aimbot.wall or visible(part)) then
            bestD = d
            best = part
        end
    end
    if best then
        cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, best.Position), Config.Aimbot.smooth)
    end
end)

-- Movement & Combat
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    if Config.Movement.speed then hum.WalkSpeed = Config.Movement.speedVal end
    if Config.Movement.jump then
        hum.JumpPower = Config.Movement.jumpVal
        if not hum.UseJumpPower then hum.UseJumpPower = true end
    end

    if Config.Movement.fly then
        local move = Vector3.zero
        local cam = Workspace.CurrentCamera
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0,1,0) end
        hrp.Velocity = move.Magnitude > 0 and move.Unit * Config.Movement.flyVal or Vector3.zero
    end
end)

-- Anti Stun
spawn(function()
    while task.wait(0.1) do
        if Config.Combat.antiStun and LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum.PlatformStand = false
                    hum:ChangeState(Enum.HumanoidStateType.Running)
                end)
            end
        end
    end
end)

print("[Flaps Hub] Loaded — Violence District.")
