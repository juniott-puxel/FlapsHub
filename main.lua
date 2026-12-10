-- ═══════════════════════════════════════════════════════════
-- FLAPS HUB v3 — Violence District
-- Twist of Fate + Tombak Veil silent aim dengan lock indicator
-- ═══════════════════════════════════════════════════════════

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local Lighting         = game:GetService("Lighting")
local TweenService     = game:GetService("TweenService")
local LocalPlayer      = Players.LocalPlayer

local Config = {
    ESP = {
        enabled = true, box = true, health = true, name = false,
        distance = true, max = 1500,
        colorAlly = Color3.fromRGB(0, 255, 140),
        colorEnemy = Color3.fromRGB(255, 50, 50),
    },
    Aimbot = {
        enabled = false, fov = 120, smooth = 0.25,
        part = "Head", wall = true, team = true,
    },
    SilentAim = {
        enabled = false, fov = 300, part = "Head",
        toolMode = true,  -- hanya aktif saat pegang Twist of Fate / Tombak Veil
        showLock = true,  -- tampilkan indikator LOCKED 100%
    },
    Movement = {
        speed = false, speedVal = 60,
        jump = false, jumpVal = 80,
        fly = false, flyVal = 80,
        noclip = false,
    },
    Combat = { antiStun = false, reach = false, reachVal = 14 },
    Misc = { fullbright = false, noFog = false },
}

-- Tool yang di-whitelist untuk silent aim
local TARGET_TOOLS = {
    ["Twist of Fate"] = true,
    ["Tombak Veil"]   = true,
}

-- ═══════════════════════════════════════════════════════════
-- UI FRAMEWORK
-- ═══════════════════════════════════════════════════════════
local parentGui = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")

local Gui = Instance.new("ScreenGui")
Gui.Name = "FlapsHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.DisplayOrder = 999
Gui.Parent = parentGui

local C = {
    bg      = Color3.fromRGB(14, 14, 18),
    panel   = Color3.fromRGB(22, 22, 28),
    card    = Color3.fromRGB(30, 30, 38),
    accent  = Color3.fromRGB(120, 200, 255),
    text    = Color3.fromRGB(230, 230, 235),
    textDim = Color3.fromRGB(140, 140, 150),
    green   = Color3.fromRGB(0, 220, 130),
    red     = Color3.fromRGB(240, 70, 70),
    gold    = Color3.fromRGB(255, 200, 60),
}

local function corner(o, r)
    local c = Instance.new("UICorner", o)
    c.CornerRadius = UDim.new(0, r or 6)
    return c
end

local function stroke(o, col, t)
    local s = Instance.new("UIStroke", o)
    s.Color = col or C.card
    s.Thickness = t or 1
    s.Transparency = 0.4
    return s
end

-- Main
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 560, 0, 400)
Main.Position = UDim2.new(0.5, -280, 0.5, -200)
Main.BackgroundColor3 = C.bg
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.ClipsDescendants = true
Main.Parent = Gui
corner(Main, 12)
stroke(Main, C.card, 1.5)

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 40)
Top.BackgroundColor3 = C.panel
Top.BorderSizePixel = 0
Top.Parent = Main
corner(Top, 12)

local TopFix = Instance.new("Frame")
TopFix.Size = UDim2.new(1, 0, 0, 12)
TopFix.Position = UDim2.new(0, 0, 1, -12)
TopFix.BackgroundColor3 = C.panel
TopFix.BorderSizePixel = 0
TopFix.Parent = Top

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(0, 200, 1, 0)
Logo.Position = UDim2.new(0, 16, 0, 0)
Logo.BackgroundTransparency = 1
Logo.Text = "FLAPS HUB"
Logo.TextColor3 = C.text
Logo.Font = Enum.Font.GothamBold
Logo.TextSize = 16
Logo.TextXAlignment = Enum.TextXAlignment.Left
Logo.Parent = Top

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.new(0, 200, 1, 0)
Sub.Position = UDim2.new(0, 110, 0, 0)
Sub.BackgroundTransparency = 1
Sub.Text = "· v3 Tool-Lock"
Sub.TextColor3 = C.gold
Sub.Font = Enum.Font.Gotham
Sub.TextSize = 12
Sub.TextXAlignment = Enum.TextXAlignment.Left
Sub.Parent = Top

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -72, 0, 5)
MinBtn.BackgroundColor3 = C.card
MinBtn.Text = "—"
MinBtn.TextColor3 = C.text
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.Parent = Top
corner(MinBtn, 6)
MinBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -38, 0, 5)
CloseBtn.BackgroundColor3 = C.red
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.Parent = Top
corner(CloseBtn, 6)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

-- Sidebar
local Side = Instance.new("Frame")
Side.Size = UDim2.new(0, 130, 1, -56)
Side.Position = UDim2.new(0, 8, 0, 48)
Side.BackgroundColor3 = C.panel
Side.BorderSizePixel = 0
Side.Parent = Main
corner(Side, 8)
local SideList = Instance.new("UIListLayout", Side)
SideList.Padding = UDim.new(0, 4)
SideList.SortOrder = Enum.SortOrder.LayoutOrder
local SidePad = Instance.new("UIPadding", Side)
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingLeft = UDim.new(0, 6)
SidePad.PaddingRight = UDim.new(0, 6)

-- Content
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -154, 1, -56)
Content.Position = UDim2.new(0, 146, 0, 48)
Content.BackgroundColor3 = C.panel
Content.BorderSizePixel = 0
Content.Parent = Main
corner(Content, 8)

local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, -16, 1, -16)
ContentScroll.Position = UDim2.new(0, 8, 0, 8)
ContentScroll.BackgroundTransparency = 1
ContentScroll.BorderSizePixel = 0
ContentScroll.ScrollBarThickness = 4
ContentScroll.ScrollBarImageColor3 = C.accent
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.Parent = Content

local ContentList = Instance.new("UIListLayout", ContentScroll)
ContentList.Padding = UDim.new(0, 8)
ContentList.SortOrder = Enum.SortOrder.LayoutOrder

-- Tab system
local tabs = {}
local function CreateTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = C.bg
    btn.BorderSizePixel = 0
    btn.Text = "  " .. name
    btn.TextColor3 = C.textDim
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = Side
    corner(btn, 6)

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.BackgroundTransparency = 1
    container.Visible = false
    container.Parent = ContentScroll
    local cl = Instance.new("UIListLayout", container)
    cl.Padding = UDim.new(0, 8)
    cl.SortOrder = Enum.SortOrder.LayoutOrder

    tabs[name] = { btn = btn, container = container }
    btn.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.container.Visible = false
            t.btn.BackgroundColor3 = C.bg
            t.btn.TextColor3 = C.textDim
        end
        container.Visible = true
        btn.BackgroundColor3 = C.card
        btn.TextColor3 = C.accent
    end)
    return container
end

local function Section(parent, text)
    local h = Instance.new("Frame")
    h.Size = UDim2.new(1, 0, 0, 24)
    h.BackgroundTransparency = 1
    h.LayoutOrder = -1
    h.Parent = parent
    local line = Instance.new("Frame")
    line.Size = UDim2.new(0, 3, 0, 14)
    line.Position = UDim2.new(0, 0, 0, 5)
    line.BackgroundColor3 = C.accent
    line.BorderSizePixel = 0
    line.Parent = h
    corner(line, 2)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -14, 1, 0)
    l.Position = UDim2.new(0, 14, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = C.text
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = h
end

local function Toggle(parent, name, default, cb)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 42)
    card.BackgroundColor3 = C.card
    card.BorderSizePixel = 0
    card.Parent = parent
    corner(card, 8)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 44, 0, 22)
    btn.Position = UDim2.new(1, -56, 0.5, -11)
    btn.BackgroundColor3 = default and C.green or C.bg
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.Parent = card
    corner(btn, 11)
    stroke(btn, C.card, 1)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default and UDim2.new(1, -20, 0.5, -8) or UDim2.new(0, 4, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.BorderSizePixel = 0
    knob.Parent = btn
    corner(knob, 8)
    local state = default
    local function render()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = state and C.green or C.bg}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {Position = state and UDim2.new(1, -20, 0.5, -8) or UDim2.new(0, 4, 0.5, -8)}):Play()
    end
    btn.MouseButton1Click:Connect(function()
        state = not state; render()
        if cb then cb(state) end
    end)
end

local function Slider(parent, name, minV, maxV, defV, cb)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 54)
    card.BackgroundColor3 = C.card
    card.BorderSizePixel = 0
    card.Parent = parent
    corner(card, 8)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -100, 0, 20)
    lbl.Position = UDim2.new(0, 14, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card
    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0, 80, 0, 20)
    val.Position = UDim2.new(1, -94, 0, 6)
    val.BackgroundTransparency = 1
    val.Text = tostring(defV)
    val.TextColor3 = C.accent
    val.Font = Enum.Font.GothamBold
    val.TextSize = 13
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = card
    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -28, 0, 6)
    barBg.Position = UDim2.new(0, 14, 0, 36)
    barBg.BackgroundColor3 = C.bg
    barBg.BorderSizePixel = 0
    barBg.Parent = card
    corner(barBg, 3)
    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new((defV - minV) / (maxV - minV), 0, 1, 0)
    barFill.BackgroundColor3 = C.accent
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    corner(barFill, 3)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((defV - minV) / (maxV - minV), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.BorderSizePixel = 0
    knob.Parent = barFill
    corner(knob, 7)
    stroke(knob, C.accent, 2)
    local dragging = false
    local function apply(x)
        local rel = math.clamp((x - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
        local v = minV + (maxV - minV) * rel
        local step = (maxV - minV) > 10 and 1 or 0.05
        v = math.floor(v / step + 0.5) * step
        barFill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        val.Text = (step < 1) and string.format("%.2f", v) or tostring(math.floor(v))
        if cb then cb(v) end
    end
    barBg.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; apply(i.Position.X)
        end
    end)
    barBg.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            apply(i.Position.X)
        end
    end)
end

local function Dropdown(parent, name, options, default, cb)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 42)
    card.BackgroundColor3 = C.card
    card.BorderSizePixel = 0
    card.Parent = parent
    corner(card, 8)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 140, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card
    local sel = Instance.new("TextButton")
    sel.Size = UDim2.new(0, 130, 0, 26)
    sel.Position = UDim2.new(1, -144, 0.5, -13)
    sel.BackgroundColor3 = C.bg
    sel.Text = default .. " ▾"
    sel.TextColor3 = C.accent
    sel.Font = Enum.Font.GothamMedium
    sel.TextSize = 12
    sel.Parent = card
    corner(sel, 6)
    local list = Instance.new("Frame")
    list.Size = UDim2.new(0, 130, 0, #options * 26 + 4)
    list.Position = UDim2.new(1, -144, 1, 4)
    list.BackgroundColor3 = C.bg
    list.BorderSizePixel = 0
    list.Visible = false
    list.ZIndex = 10
    list.Parent = card
    corner(list, 6)
    stroke(list, C.card, 1)
    local ll = Instance.new("UIListLayout", list)
    ll.Padding = UDim.new(0, 0)
    local lp = Instance.new("UIPadding", list)
    lp.PaddingTop = UDim.new(0, 2)
    sel.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
    for _, opt in ipairs(options) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 26)
        b.BackgroundColor3 = C.bg
        b.Text = opt
        b.TextColor3 = C.text
        b.Font = Enum.Font.Gotham
        b.TextSize = 12
        b.ZIndex = 11
        b.Parent = list
        b.MouseButton1Click:Connect(function()
            sel.Text = opt .. " ▾"
            list.Visible = false
            if cb then cb(opt) end
        end)
    end
end

-- Build tabs
local tabESP    = CreateTab("Visual")
local tabAim    = CreateTab("Aimbot")
local tabSilent = CreateTab("Tool Silent")
local tabMove   = CreateTab("Movement")
local tabCombat = CreateTab("Combat")
local tabMisc   = CreateTab("Misc")

tabs["Visual"].container.Visible = true
tabs["Visual"].btn.BackgroundColor3 = C.card
tabs["Visual"].btn.TextColor3 = C.accent

-- VISUAL
Section(tabESP, "ESP SETTINGS")
Toggle(tabESP, "Player ESP", Config.ESP.enabled, function(v) Config.ESP.enabled = v end)
Toggle(tabESP, "Box ESP", Config.ESP.box, function(v) Config.ESP.box = v end)
Toggle(tabESP, "Health Bar", Config.ESP.health, function(v) Config.ESP.health = v end)
Toggle(tabESP, "Name Tag", Config.ESP.name, function(v) Config.ESP.name = v end)
Toggle(tabESP, "Distance", Config.ESP.distance, function(v) Config.ESP.distance = v end)
Slider(tabESP, "ESP Range", 100, 3000, 1500, function(v) Config.ESP.max = v end)

-- AIMBOT
Section(tabAim, "AIMBOT")
Toggle(tabAim, "Aimbot Enabled", Config.Aimbot.enabled, function(v) Config.Aimbot.enabled = v end)
Slider(tabAim, "FOV", 20, 400, 120, function(v) Config.Aimbot.fov = v end)
Slider(tabAim, "Smooth", 0, 1, 0.25, function(v) Config.Aimbot.smooth = v end)
Dropdown(tabAim, "Target Part", {"Head", "UpperTorso", "HumanoidRootPart"}, "Head", function(v) Config.Aimbot.part = v end)
Toggle(tabAim, "Wall Check", Config.Aimbot.wall, function(v) Config.Aimbot.wall = v end)
Toggle(tabAim, "Team Check", Config.Aimbot.team, function(v) Config.Aimbot.team = v end)

-- TOOL SILENT
Section(tabSilent, "TWIST OF FATE / TOMBAK VEIL")
Toggle(tabSilent, "Silent Aim (Tool Only)", Config.SilentAim.enabled, function(v) Config.SilentAim.enabled = v end)
Toggle(tabSilent, "Require Tool Equipped", Config.SilentAim.toolMode, function(v) Config.SilentAim.toolMode = v end)
Toggle(tabSilent, "Show LOCK 100% Indicator", Config.SilentAim.showLock, function(v) Config.SilentAim.showLock = v end)
Slider(tabSilent, "Silent FOV", 20, 500, 300, function(v) Config.SilentAim.fov = v end)
Dropdown(tabSilent, "Target Part", {"Head", "UpperTorso", "HumanoidRootPart"}, "Head", function(v) Config.SilentAim.part = v end)

-- MOVEMENT
Section(tabMove, "MOVEMENT")
Toggle(tabMove, "Speed Hack", Config.Movement.speed, function(v) Config.Movement.speed = v end)
Slider(tabMove, "Speed Value", 16, 200, 60, function(v) Config.Movement.speedVal = v end)
Toggle(tabMove, "Jump Power", Config.Movement.jump, function(v) Config.Movement.jump = v end)
Slider(tabMove, "Jump Value", 50, 300, 80, function(v) Config.Movement.jumpVal = v end)
Toggle(tabMove, "Fly", Config.Movement.fly, function(v) Config.Movement.fly = v end)
Slider(tabMove, "Fly Speed", 20, 300, 80, function(v) Config.Movement.flyVal = v end)
Toggle(tabMove, "Noclip", Config.Movement.noclip, function(v) Config.Movement.noclip = v end)

-- COMBAT
Section(tabCombat, "COMBAT")
Toggle(tabCombat, "Anti Stun", Config.Combat.antiStun, function(v) Config.Combat.antiStun = v end)
Toggle(tabCombat, "Reach", Config.Combat.reach, function(v) Config.Combat.reach = v end)
Slider(tabCombat, "Reach Studs", 5, 40, 14, function(v) Config.Combat.reachVal = v end)

-- MISC
Section(tabMisc, "VISUAL MISC")
Toggle(tabMisc, "Fullbright", Config.Misc.fullbright, function(v)
    Config.Misc.fullbright = v
    Lighting.Brightness = v and 3 or 2
    Lighting.Ambient = v and Color3.fromRGB(180,180,180) or Color3.fromRGB(70,70,70)
end)
Toggle(tabMisc, "No Fog", Config.Misc.noFog, function(v)
    Config.Misc.noFog = v
    Lighting.FogEnd = v and 1e6 or 100000
end)

-- ═══════════════════════════════════════════════════════════
-- LOGIC
-- ═══════════════════════════════════════════════════════════
local function alive(plr)
    local c = plr.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function getPart(plr, name)
    local c = plr.Character
    if not c then return nil end
    return c:FindFirstChild(name) or c:FindFirstChild("HumanoidRootPart")
end

local function hasTargetTool()
    local char = LocalPlayer.Character
    if not char then return false end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and TARGET_TOOLS[t.Name] then
            return true, t.Name
        end
    end
    return false, nil
end

local function getClosestTarget(fov)
    local cam = Workspace.CurrentCamera
    local center = cam.ViewportSize / 2
    local best, bestD, bestPlr = nil, fov, nil
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not alive(plr) then continue end
        if plr.Team and plr.Team == LocalPlayer.Team then continue end
        local part = getPart(plr, Config.SilentAim.part)
        if not part then continue end
        local sp, on = cam:WorldToViewportPoint(part.Position)
        if not on then continue end
        local d = math.sqrt((sp.X - center.X)^2 + (sp.Y - center.Y)^2)
        if d < bestD then
            bestD = d; best = part; bestPlr = plr
        end
    end
    return best, bestPlr
end

-- ═══════════════════════════════════════════════════════════
-- ESP
-- ═══════════════════════════════════════════════════════════
local espCache = {}

local function createESP(plr)
    if plr == LocalPlayer then return end
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "FlapsESP"
    box.AlwaysOnTop = true
    box.Transparency = 0.4
    box.Size = Vector3.new(4, 6, 4)
    box.Color3 = Config.ESP.colorEnemy
    box.Parent = parentGui

    local hb = Instance.new("BillboardGui")
    hb.Name = "FlapsHB"
    hb.Size = UDim2.new(0, 220, 0, 90)
    hb.StudsOffset = Vector3.new(0, 4.5, 0)
    hb.AlwaysOnTop = true
    hb.Enabled = false
    hb.Parent = parentGui

    local barBg = Instance.new("Frame", hb)
    barBg.Size = UDim2.new(0, 100, 0, 6)
    barBg.Position = UDim2.new(0.5, -50, 0, 0)
    barBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    barBg.BorderSizePixel = 0
    corner(barBg, 3)

    local fill = Instance.new("Frame", barBg)
    fill.Size = UDim2.new(1, 0, 1, 0)
    fill.BackgroundColor3 = C.green
    fill.BorderSizePixel = 0
    corner(fill, 3)

    local nameLbl = Instance.new("TextLabel", hb)
    nameLbl.Size = UDim2.new(1, 0, 0, 16)
    nameLbl.Position = UDim2.new(0, 0, 0, 10)
    nameLbl.BackgroundTransparency = 1
    nameLbl.TextColor3 = Color3.fromRGB(255,255,255)
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 12

    local distLbl = Instance.new("TextLabel", hb)
    distLbl.Size = UDim2.new(1, 0, 0, 16)
    distLbl.Position = UDim2.new(0, 0, 0, 26)
    distLbl.BackgroundTransparency = 1
    distLbl.TextColor3 = Color3.fromRGB(200,200,200)
    distLbl.Font = Enum.Font.Gotham
    distLbl.TextSize = 11

    local lockLbl = Instance.new("TextLabel", hb)
    lockLbl.Size = UDim2.new(0, 140, 0, 22)
    lockLbl.Position = UDim2.new(0.5, -70, 0, 46)
    lockLbl.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    lockLbl.BackgroundTransparency = 0.2
    lockLbl.Text = "◎ LOCKED — 100% HIT"
    lockLbl.TextColor3 = C.gold
    lockLbl.Font = Enum.Font.GothamBold
    lockLbl.TextSize = 11
    lockLbl.Visible = false
    lockLbl.Parent = hb
    corner(lockLbl, 4)
    stroke(lockLbl, C.gold, 1)

    espCache[plr] = { box = box, hb = hb, fill = fill, name = nameLbl, dist = distLbl, lock = lockLbl }
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(function(p) task.wait(0.5); createESP(p) end)
Players.PlayerRemoving:Connect(function(p)
    local c = espCache[p]
    if c then
        if c.box then c.box:Destroy() end
        if c.hb then c.hb:Destroy() end
        espCache[p] = nil
    end
end)

-- ═══════════════════════════════════════════════════════════
-- SILENT AIM — TOOL-AWARE
-- ═══════════════════════════════════════════════════════════
local lockedTarget = nil
local lockedUntil = 0

pcall(function()
    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    if setreadonly then setreadonly(mt, false) end
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if Config.SilentAim.enabled and (method == "FindPartOnRayWithIgnoreList" or method == "Raycast") then
            local hasTool = true
            if Config.SilentAim.toolMode then
                hasTool = hasTargetTool()
            end
            if hasTool then
                local target, targetPlr = getClosestTarget(Config.SilentAim.fov)
                if target then
                    lockedTarget = targetPlr
                    lockedUntil = tick() + 1.5
                    local args = {...}
                    if method == "FindPartOnRayWithIgnoreList" then
                        args[1] = Ray.new(args[1].Origin, (target.Position - args[1].Origin).Unit * 1000)
                    elseif method == "Raycast" then
                        args[2] = (target.Position - args[1]).Unit * 1000
                    end
                    return oldNamecall(self, table.unpack(args))
                end
            end
        end
        return oldNamecall(self, ...)
    end)
    if setreadonly then setreadonly(mt, true) end
end)

-- ═══════════════════════════════════════════════════════════
-- ESP LOOP + LOCK INDICATOR
-- ═══════════════════════════════════════════════════════════
RunService.RenderStepped:Connect(function()
    if not Config.ESP.enabled then
        for _, c in pairs(espCache) do
            if c.box then c.box.Adornee = nil end
            if c.hb then c.hb.Enabled = false end
        end
        return
    end
    local cam = Workspace.CurrentCamera
    local now = tick()
    for plr, c in pairs(espCache) do
        if not alive(plr) then
            if c.box then c.box.Adornee = nil end
            if c.hb then c.hb.Enabled = false end
            continue
        end
        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local d = (hrp.Position - cam.CFrame.Position).Magnitude
        if d > Config.ESP.max then
            if c.box then c.box.Adornee = nil end
            if c.hb then c.hb.Enabled = false end
            continue
        end

        local isAlly = plr.Team and plr.Team == LocalPlayer.Team
        local col = isAlly and Config.ESP.colorAlly or Config.ESP.colorEnemy
        local isLocked = (lockedTarget == plr) and (now < lockedUntil) and Config.SilentAim.showLock
        if isLocked then col = C.gold end

        if c.box then
            c.box.Adornee = Config.ESP.box and hrp or nil
            c.box.Color3 = col
        end
        if c.hb then
            c.hb.Enabled = true
            c.hb.Adornee = hrp
            local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
            if hum and Config.ESP.health then
                c.fill.Size = UDim2.new(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0, 1, 0)
                c.fill.BackgroundColor3 = Color3.fromRGB(
                    255 * (1 - hum.Health / hum.MaxHealth),
                    255 * (hum.Health / hum.MaxHealth), 60)
            end
            c.name.Text = Config.ESP.name and plr.Name or ""
            c.name.TextColor3 = col
            c.dist.Text = Config.ESP.distance and string.format("%d studs", math.floor(d)) or ""
            c.lock.Visible = isLocked
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- AIMBOT
-- ═══════════════════════════════════════════════════════════
RunService.RenderStepped:Connect(function()
    if not Config.Aimbot.enabled then return end
    if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
    local cam = Workspace.CurrentCamera
    local center = cam.ViewportSize / 2
    local best, bestD = nil, Config.Aimbot.fov
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or not alive(plr) then continue end
        if Config.Aimbot.team and plr.Team and plr.Team == LocalPlayer.Team then continue end
        local part = getPart(plr, Config.Aimbot.part)
        if not part then continue end
        local sp, on = cam:WorldToViewportPoint(part.Position)
        if not on then continue end
        local d = math.sqrt((sp.X - center.X)^2 + (sp.Y - center.Y)^2)
        if d < bestD then bestD = d; best = part end
    end
    if best then
        cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, best.Position), Config.Aimbot.smooth)
    end
end)

-- ═══════════════════════════════════════════════════════════
-- MOVEMENT
-- ═══════════════════════════════════════════════════════════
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
    if Config.Movement.noclip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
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

-- Anti stun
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

-- Floating toggle
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 90, 0, 34)
OpenBtn.Position = UDim2.new(0, 14, 0.5, 0)
OpenBtn.BackgroundColor3 = C.bg
OpenBtn.Text = "FLAPS"
OpenBtn.TextColor3 = C.accent
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 13
OpenBtn.Parent = Gui
corner(OpenBtn, 8)
stroke(OpenBtn, C.card, 1.5)
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

print("[Flaps Hub v3] Loaded — Tool silent aim ready (Twist of Fate / Tombak Veil).")
