-- ═══════════════════════════════════════════════════════════
-- FLAPS HUB v12 — RAYFIELD CLEAN (AUTO GEN & AIM)
-- ═══════════════════════════════════════════════════════════

-- 1. LOAD RAYFIELD DENGAN SAFE CALL
local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)

if not success or not Rayfield then
    warn("[Flaps Hub] Gagal load Rayfield. Cek koneksi internet lo!")
    return
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- 2. BIKIN WINDOW
local Window = Rayfield:CreateWindow({
    Name = "Flaps Hub v12",
    LoadingTitle = "Memuat Flaps Hub",
    LoadingSubtitle = "by Dev Vero",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

local Config = {
    ESP = true,
    AutoGen = false,
    SilentAim = true
}

-- 3. BIKIN TAB UI
local TabVisual = Window:CreateTab("Visual", nil)
TabVisual:CreateToggle({
    Name = "Player & Bot ESP",
    CurrentValue = true,
    Flag = "ESP",
    Callback = function(Value) Config.ESP = Value end,
})

local TabCombat = Window:CreateTab("Combat", nil)
TabCombat:CreateToggle({
    Name = "Auto Generator (Skillcheck)",
    CurrentValue = false,
    Flag = "AutoGen",
    Callback = function(Value) Config.AutoGen = Value end,
})
TabCombat:CreateToggle({
    Name = "Silent Aim (Veil/ToF)",
    CurrentValue = true,
    Flag = "SilentAim",
    Callback = function(Value) Config.SilentAim = Value end,
})

-- 4. LOGIKA ESP (HIGHLIGHT)
local espCache = {}
local function updateESP()
    if Config.ESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                if not espCache[plr] then
                    local h = Instance.new("Highlight")
                    h.FillColor = Color3.fromRGB(255, 0, 0)
                    h.OutlineColor = Color3.fromRGB(255, 255, 255)
                    h.FillTransparency = 0.5
                    h.Parent = game.CoreGui
                    espCache[plr] = h
                end
                espCache[plr].Adornee = plr.Character
            end
        end
    else
        for _, h in pairs(espCache) do h.Adornee = nil end
    end
end

-- 5. LOGIKA AUTO GENERATOR (SKILLCHECK)
local function doSkillCheck()
    if not Config.AutoGen then return end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return end

    -- Nyari GUI yang namanya ada unsur skillcheck/generator
    for _, gui in ipairs(pg:GetDescendants()) do
        if gui.Name:lower():find("skill") or gui.Name:lower():find("qte") or gui.Name:lower():find("generator") then
            for _, btn in ipairs(gui:GetDescendants()) do
                -- Nembak tombolnya kalau ada
                if btn:IsA("TextButton") or btn:IsA("ImageButton") then
                    pcall(function() btn:Click() end)
                end
            end
        end
    end
end

-- 6. LOGIKA SILENT AIM
local function getClosestTarget()
    local center = Workspace.CurrentCamera.ViewportSize / 2
    local closest, dist = nil, 500
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp and plr.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
                local sp, on = Workspace.CurrentCamera:WorldToViewportPoint(hrp.Position)
                if on then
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

-- 7. MAIN LOOP (ANTI LAG)
local loopAccum = 0
RunService.Heartbeat:Connect(function(dt)
    loopAccum += dt
    if loopAccum < 0.1 then return end
    loopAccum = 0
    
    updateESP()
    doSkillCheck()
end)

print("[Flaps Hub v12] Loaded Successfully!")
