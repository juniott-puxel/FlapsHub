-- ═══════════════════════════════════════════════════════════
-- FLAPS HUB v4.1 — Bolong UI Style (ANTI-LAG ANDROID)
-- ═══════════════════════════════════════════════════════════

local TARGET_PLACE_ID = 6739698191
if game.PlaceId ~= TARGET_PLACE_ID then
    local StarterGui = game:GetService("StarterGui")
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = "Flaps Hub", Text = "Bukan Violence District!", Duration = 5})
    end)
    return warn("[Flaps Hub] Bukan VD.")
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local Config = {
    ESP = { enabled = true },
    Combat = { autoParry = false, autoParryRadius = 12, godMode = false },
}

-- ═══════════════════════════════════════════════════════════
-- UI SYSTEM (BOLONG STYLE - NO TWEEN LAG)
-- ═══════════════════════════════════════════════════════════
local parentGui = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
local Gui = Instance.new("ScreenGui")
Gui.Name = "FlapsHub"
Gui.ResetOnSpawn = false
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.DisplayOrder = 999
Gui.Parent = parentGui

local C = {
    bg = Color3.fromRGB(15, 15, 18),
    sidebar = Color3.fromRGB(22, 22, 26),
    card = Color3.fromRGB(30, 30, 36),
    cardHover = Color3.fromRGB(40, 40, 48),
    text = Color3.fromRGB(240, 240, 245),
    textDim = Color3.fromRGB(150, 150, 160),
    accent = Color3.fromRGB(110, 110, 255),
    green = Color3.fromRGB(0, 220, 130),
}

local function corner(o, r) local c = Instance.new("UICorner", o) c.CornerRadius = UDim.new(0, r or 8) return c end
local function stroke(o, col, t) local s = Instance.new("UIStroke", o) s.Color = col or C.card s.Thickness = t or 1 s.Transparency = 0.5 return s end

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
stroke(Main, C.cardHover, 1.5)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 140, 1, 0)
Sidebar.BackgroundColor3 = C.sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main
corner(Sidebar, 12)
local sideFix = Instance.new("Frame", Sidebar) sideFix.Size = UDim2.new(0, 10, 1, 0) sideFix.Position = UDim2.new(1, -10, 0, 0) sideFix.BackgroundColor3 = C.sidebar sideFix.BorderSizePixel = 0

-- Top Bar
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, -140, 0, 50)
TopBar.Position = UDim2.new(0, 140, 0, 0)
TopBar.BackgroundTransparency = 1
TopBar.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.new(0, 20, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "FLAPS-HUB"
Title.TextColor3 = C.text
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -40, 0.5, -15)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = C.textDim
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.Parent = TopBar
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

-- Content Area
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -155, 1, -65)
Content.Position = UDim2.new(0, 145, 0, 55)
Content.BackgroundTransparency = 1
Content.Parent = Main

local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, 0, 1, 0)
ContentScroll.BackgroundTransparency = 1
ContentScroll.BorderSizePixel = 0
ContentScroll.ScrollBarThickness = 3
ContentScroll.ScrollBarImageColor3 = C.textDim
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.Parent = Content
local cList = Instance.new("UIListLayout", ContentScroll) cList.Padding = UDim.new(0, 10) cList.SortOrder = Enum.SortOrder.LayoutOrder

local tabs = {}
local function CreateTabBtn(name, icon, layoutOrder)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 34)
    btn.BackgroundColor3 = C.sidebar
    btn.BorderSizePixel = 0
    btn.Text = "  " .. icon .. "  " .. name
    btn.TextColor3 = C.textDim
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.LayoutOrder = layoutOrder
    btn.Parent = Sidebar
    btn.Position = UDim2.new(0, 10, 0, layoutOrder * 38 + 10)
    corner(btn, 6)

    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.BackgroundTransparency = 1
    container.Visible = false
    container.Parent = ContentScroll
    local cl = Instance.new("UIListLayout", container) cl.Padding = UDim.new(0, 10) cl.SortOrder = Enum.SortOrder.LayoutOrder

    tabs[name] = { btn = btn, container = container }
    btn.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.container.Visible = false
            t.btn.BackgroundColor3 = C.sidebar
            t.btn.TextColor3 = C.textDim
        end
        container.Visible = true
        btn.BackgroundColor3 = C.card
        btn.TextColor3 = C.text
    end)
    return container
end

-- 1. Collapsible Card (No Tween, Instan)
local function CreateCard(parent, title, icon)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 44)
    card.BackgroundColor3 = C.card
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = parent
    corner(card, 10)
    stroke(card, C.cardHover, 1)

    local header = Instance.new("TextButton")
    header.Size = UDim2.new(1, 0, 0, 44)
    header.BackgroundTransparency = 1
    header.Text = ""
    header.Parent = card

    local titleTxt = Instance.new("TextLabel")
    titleTxt.Size = UDim2.new(1, -60, 1, 0)
    titleTxt.Position = UDim2.new(0, 16, 0, 0)
    titleTxt.BackgroundTransparency = 1
    titleTxt.Text = icon .. "  " .. title
    titleTxt.TextColor3 = C.text
    titleTxt.Font = Enum.Font.GothamBold
    titleTxt.TextSize = 14
    titleTxt.TextXAlignment = Enum.TextXAlignment.Left
    titleTxt.Parent = header

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 30, 0, 30)
    arrow.Position = UDim2.new(1, -40, 0.5, -15)
    arrow.BackgroundTransparency = 1
    arrow.Text = "⌄"
    arrow.TextColor3 = C.textDim
    arrow.Font = Enum.Font.GothamBold
    arrow.TextSize = 20
    arrow.Parent = header

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -32, 0, 0)
    content.Position = UDim2.new(0, 16, 0, 44)
    content.BackgroundTransparency = 1
    content.Parent = card
    local cl = Instance.new("UIListLayout", content) cl.Padding = UDim.new(0, 8) cl.SortOrder = Enum.SortOrder.LayoutOrder
    content.AutomaticSize = Enum.AutomaticSize.Y

    local isOpen = false
    header.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        arrow.Text = isOpen and "⌃" or "⌄"
        content.Visible = isOpen
        if isOpen then
            card.Size = UDim2.new(1, 0, 0, 44 + content.AbsoluteSize.Y + 16)
        else
            card.Size = UDim2.new(1, 0, 0, 44)
        end
    end)
    return content
end

-- 2. Toggle Switch (No Tween)
local function Toggle(parent, text, default, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundTransparency = 1
    row.Parent = parent
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 40, 0, 20)
    btn.Position = UDim2.new(1, -40, 0.5, -10)
    btn.BackgroundColor3 = default and C.green or C.cardHover
    btn.Text = ""
    btn.Parent = row
    corner(btn, 10)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.Parent = btn
    corner(knob, 8)

    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and C.green or C.cardHover
        knob.Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        if cb then cb(state) end
    end)
end

-- 3. Slider (No Tween)
local function Slider(parent, text, minV, maxV, defV, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -50, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0, 40, 0, 16)
    val.Position = UDim2.new(1, -40, 0, 0)
    val.BackgroundTransparency = 1
    val.Text = tostring(defV)
    val.TextColor3 = C.textDim
    val.Font = Enum.Font.Gotham
    val.TextSize = 12
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = row

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, 0, 0, 4)
    barBg.Position = UDim2.new(0, 0, 0, 26)
    barBg.BackgroundColor3 = C.cardHover
    barBg.Parent = row
    corner(barBg, 2)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defV - minV) / (maxV - minV), 0, 1, 0)
    fill.BackgroundColor3 = C.accent
    fill.Parent = barBg
    corner(fill, 2)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((defV - minV) / (maxV - minV), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.Parent = fill
    corner(knob, 6)
    stroke(knob, C.accent, 2)

    local dragging = false
    local function apply(x)
        local rel = math.clamp((x - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
        local v = math.floor((minV + (maxV - minV) * rel) * 10 + 0.5) / 10
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        val.Text = tostring(v)
        if cb then cb(v) end
    end
    barBg.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true apply(i.Position.X) end end)
    barBg.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
    UserInputService.InputChanged:Connect(function(i) if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then apply(i.Position.X) end end)
end

-- ═══════════════════════════════════════════════════════════
-- BUILD UI TABS
-- ═══════════════════════════════════════════════════════════
local tabExclusive = CreateTabBtn("Exclusive", "⚡", 1)
local tabKiller = CreateTabBtn("Killer", "🔪", 2)
local tabSurvivor = CreateTabBtn("Survivor", "🏃", 3)
local tabVisual = CreateTabBtn("Visual", "👁️", 4)
local tabMisc = CreateTabBtn("Misc", "⚙️", 5)

tabs["Exclusive"].container.Visible = true
tabs["Exclusive"].btn.BackgroundColor3 = C.card
tabs["Exclusive"].btn.TextColor3 = C.text

-- TAB EXCLUSIVE
local cardAutoParry = CreateCard(tabExclusive, "Auto Parry", "🛡️")
local rowAP = Instance.new("Frame", cardAutoParry) rowAP.Size = UDim2.new(1,0,0,30) rowAP.BackgroundTransparency = 1
local rowAPLayout = Instance.new("UIListLayout", rowAP) rowAPLayout.FillDirection = Enum.FillDirection.Horizontal; rowAPLayout.Padding = UDim.new(0,10)
Toggle(rowAP, "Auto Parry", false, function(v) Config.Combat.autoParry = v end)
Slider(cardAutoParry, "Radius (Stud)", 5, 50, 12, function(v) Config.Combat.autoParryRadius = v end)

local cardGodMode = CreateCard(tabExclusive, "God Mode", "🛡️")
Toggle(cardGodMode, "Enable God Mode", false, function(v) Config.Combat.godMode = v end)

-- ═══════════════════════════════════════════════════════════
-- LOGIC (THROTTLED FOR ANTI-LAG)
-- ═══════════════════════════════════════════════════════════
local function getEquippedTool()
    local char = LocalPlayer.Character
    if not char then return nil end
    return char:FindFirstChildOfClass("Tool")
end

local loopAccum = 0
RunService.Heartbeat:Connect(function(dt)
    -- Throttle: Jalanin cuma ~15 FPS (0.06 detik) biar ga berat
    loopAccum += dt
    if loopAccum < 0.06 then return end
    loopAccum = 0

    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    -- Auto Parry
    if Config.Combat.autoParry then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (plr.Character.HumanoidRootPart.Position - char.HumanoidRootPart.Position).Magnitude
                if dist < Config.Combat.autoParryRadius then
                    local tool = getEquippedTool()
                    if tool then pcall(function() tool:Activate() end) end
                end
            end
        end
    end

    -- God Mode
    if Config.Combat.godMode then
        hum.Health = hum.MaxHealth
    end
end)

-- Floating toggle
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 50, 0, 50)
OpenBtn.Position = UDim2.new(0, 14, 0.5, -25)
OpenBtn.BackgroundColor3 = C.bg
OpenBtn.Text = "FH"
OpenBtn.TextColor3 = C.text
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.Parent = Gui
corner(OpenBtn, 25)
stroke(OpenBtn, C.cardHover, 1.5)
OpenBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)

print("[Flaps Hub v4.1] Loaded — Anti-Lag UI Active.")
