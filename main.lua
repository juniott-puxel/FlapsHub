-- FLAPS HUB — standalone, no external deps
-- Violence District, Delta Android

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local Config = {
    ESP = { enabled = true, health = true, distance = true, max = 1000 },
    Aimbot = { enabled = false, fov = 120, smooth = 0.2, part = "Head", wall = true },
    Movement = { speed = false, speedVal = 60, jump = false, jumpVal = 80, fly = false, flyVal = 80 },
    Combat = { antiStun = false, autoParry = false },
}

-- ============ UI ============
local parentGui = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FlapsHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 360, 0, 480)
Main.Position = UDim2.new(0.5, -180, 0.5, -240)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 36)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
Title.BorderSizePixel = 0
Title.Text = "  FLAPS HUB — Violence District"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 10)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -34, 0, 3)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Title
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -16, 1, -50)
Scroll.Position = UDim2.new(0, 8, 0, 42)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Main
local List = Instance.new("UIListLayout", Scroll)
List.Padding = UDim.new(0, 6)
List.SortOrder = Enum.SortOrder.LayoutOrder

local function Section(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 22)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(120, 200, 255)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = Scroll
end

local function Toggle(name, default, cb)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = Scroll
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local state = default
    local function upd()
        btn.Text = "  " .. name .. (state and "   [ON]" or "   [OFF]")
        btn.TextColor3 = state and Color3.fromRGB(120, 255, 160) or Color3.fromRGB(200, 200, 200)
    end
    upd()
    btn.MouseButton1Click:Connect(function()
        state = not state
        upd()
        if cb then cb(state) end
    end)
end

local function Slider(name, minV, maxV, defV, cb)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 46)
    holder.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    holder.BorderSizePixel = 0
    holder.Parent = Scroll
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 0, 18)
    lbl.Position = UDim2.new(0, 8, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = name .. ": " .. defV
    lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = holder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -16, 0, 8)
    bar.Position = UDim2.new(0, 8, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    bar.BorderSizePixel = 0
    bar.Parent = holder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 4)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defV - minV) / (maxV - minV), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(120, 200, 255)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

    local dragging = false
    local function setVal(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = minV + (maxV - minV) * rel
        v = math.floor(v * 10 + 0.5) / 10
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = name .. ": " .. v
        if cb then cb(v) end
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            setVal(i.Position.X)
        end
    end)
    bar.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            setVal(i.Position.X)
        end
    end)
end

-- ============ UI BUILD ============
Section("VISUAL")
Toggle("Player ESP", Config.ESP.enabled, function(v) Config.ESP.enabled = v end)
Toggle("Health Bar", Config.ESP.health, function(v) Config.ESP.health = v end)
Slider("ESP Range", 100, 3000, 1000, function(v) Config.ESP.max = v end)

Section("AIMBOT")
Toggle("Aimbot (hold RMB)", Config.Aimbot.enabled, function(v) Config.Aimbot.enabled = v end)
Slider("FOV", 20, 400, 120, function(v) Config.Aimbot.fov = v end)
Slider("Smooth", 0, 1, 0.2, function(v) Config.Aimbot.smooth = v end)
Toggle("Wall Check", Config.Aimbot.wall, function(v) Config.Aimbot.wall = v end)

Section("MOVEMENT")
Toggle("Speed", Config.Movement.speed, function(v) Config.Movement.speed = v end)
Slider("Speed Value", 16, 200, 60, function(v) Config.Movement.speedVal = v end)
Toggle("Jump Power", Config.Movement.jump, function(v) Config.Movement.jump = v end)
Slider("Jump Value", 50, 300, 80, function(v) Config.Movement.jumpVal = v end)
Toggle("Fly", Config.Movement.fly, function(v) Config.Movement.fly = v end)
Slider("Fly Speed", 20, 300, 80, function(v) Config.Movement.flyVal = v end)

Section("COMBAT")
Toggle("Anti Stun", Config.Combat.antiStun, function(v) Config.Combat.antiStun = v end)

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
    box.Parent = parentGui

    local hb = Instance.new("BillboardGui")
    hb.Name = "FlapsHB"
    hb.Size = UDim2.new(0, 200, 0, 50)
    hb.StudsOffset = Vector3.new(0, 3.5, 0)
    hb.AlwaysOnTop = true
    hb.Parent = parentGui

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
                c.fill.BackgroundColor3 = Color3.fromRGB(
                    255 * (1 - hum.Health / hum.MaxHealth),
                    255 * (hum.Health / hum.MaxHealth),
                    60)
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

-- Movement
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

-- Toggle UI: tombol kecil kalau ketutup
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 80, 0, 30)
OpenBtn.Position = UDim2.new(0, 10, 0.5, 0)
OpenBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
OpenBtn.Text = "FLAPS"
OpenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 12
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 6)
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

print("[Flaps Hub] Loaded — standalone, no external deps.")
