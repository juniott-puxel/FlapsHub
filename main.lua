-- ═══════════════════════════════════════════════════════════
-- FLAPS HUB v20 — FULL EDITION (W3 ENGINE STYLE)
-- ═══════════════════════════════════════════════════════════

local success, Rayfield = pcall(function() return loadstring(game:HttpGet('https://sirius.menu/rayfield'))() end)
if not success or not Rayfield then return warn("Gagal load Rayfield") end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")

local Window = Rayfield:CreateWindow({
    Name = "Flaps Hub v20",
    LoadingTitle = "Loading Full Edition...",
    LoadingSubtitle = "by Dev Vero",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

local Config = {
    -- ESP
    KillerESP = false, SurvivorESP = false, GenESP = false, TrapESP = false,
    -- Combat
    SilentAim = false, AutoParry = false, AntiStun = false,
    -- Exploits
    AntiGenFail = false, AutoSkill = false, LegitSkill = true, FastHeal = false,
    -- Movement
    Speed = false, SpeedValue = 16, JumpPower = false, JumpVal = 50, Noclip = false
}

-- ═══════════════════════════════════════════════════════════
-- 1. TAB VISUAL (ESP)
-- ═══════════════════════════════════════════════════════════
local TabVisual = Window:CreateTab("Visual", nil)
TabVisual:CreateToggle({ Name = "Killer ESP", CurrentValue = false, Flag = "K_ESP", Callback = function(v) Config.KillerESP = v end })
TabVisual:CreateToggle({ Name = "Survivor ESP", CurrentValue = false, Flag = "S_ESP", Callback = function(v) Config.SurvivorESP = v end })
TabVisual:CreateToggle({ Name = "Generator ESP", CurrentValue = false, Flag = "G_ESP", Callback = function(v) Config.GenESP = v end })
TabVisual:CreateToggle({ Name = "Trap ESP", CurrentValue = false, Flag = "T_ESP", Callback = function(v) Config.TrapESP = v end })

-- ═══════════════════════════════════════════════════════════
-- 2. TAB COMBAT (AIM & PARRY)
-- ═══════════════════════════════════════════════════════════
local TabCombat = Window:CreateTab("Combat", nil)
TabCombat:CreateToggle({ Name = "Silent Aim", CurrentValue = false, Flag = "S_Aim", Callback = function(v) Config.SilentAim = v end })
TabCombat:CreateToggle({ Name = "Auto Parry (Survivor)", CurrentValue = false, Flag = "A_Parry", Callback = function(v) Config.AutoParry = v end })
TabCombat:CreateToggle({ Name = "Anti Stun", CurrentValue = false, Flag = "A_Stun", Callback = function(v) Config.AntiStun = v end })

-- ═══════════════════════════════════════════════════════════
-- 3. TAB EXPLOITS (GEN & HEAL)
-- ═══════════════════════════════════════════════════════════
local TabExploit = Window:CreateTab("Exploits", nil)
TabExploit:CreateToggle({ Name = "Anti Gen Fail (Hook)", CurrentValue = false, Flag = "A_Gen", Callback = function(v) Config.AntiGenFail = v end })
TabExploit:CreateToggle({ Name = "Auto Skillcheck Perfect", CurrentValue = false, Flag = "Auto_Skill", Callback = function(v) Config.AutoSkill = v end })
TabExploit:CreateToggle({ Name = "Legit Mode Skillcheck", CurrentValue = true, Flag = "Legit_Skill", Callback = function(v) Config.LegitSkill = v end })
TabExploit:CreateToggle({ Name = "Fast Heal/Bandage", CurrentValue = false, Flag = "F_Heal", Callback = function(v) Config.FastHeal = v end })

-- ═══════════════════════════════════════════════════════════
-- 4. TAB MOVEMENT
-- ═══════════════════════════════════════════════════════════
local TabMove = Window:CreateTab("Movement", nil)
TabMove:CreateToggle({ Name = "Speed Hack", CurrentValue = false, Flag = "Speed", Callback = function(v) Config.Speed = v end })
TabMove:CreateSlider({ Name = "Speed Value", Range = {16, 100}, Increment = 1, CurrentValue = 16, Flag = "SpeedVal", Callback = function(v) Config.SpeedValue = v end })
TabMove:CreateToggle({ Name = "Jump Power", CurrentValue = false, Flag = "Jump", Callback = function(v) Config.JumpPower = v end })
TabMove:CreateSlider({ Name = "Jump Value", Range = {50, 200}, Increment = 5, CurrentValue = 50, Flag = "JumpVal", Callback = function(v) Config.JumpVal = v end })
TabMove:CreateToggle({ Name = "Noclip", CurrentValue = false, Flag = "Noclip", Callback = function(v) Config.Noclip = v end })

-- ═══════════════════════════════════════════════════════════
-- 5. TAB MISC (VISUAL LIGHTING)
-- ═══════════════════════════════════════════════════════════
local TabMisc = Window:CreateTab("Misc", nil)
TabMisc:CreateButton({
    Name = "Fullbright & No Fog",
    Callback = function()
        for _, v in pairs(Lighting:GetDescendants()) do
            if v:IsA("Atmosphere") then v:Destroy() end
        end
        Lighting.FogEnd = 999999
        Lighting.Brightness = 2
    end
})

-- ═══════════════════════════════════════════════════════════
-- LOGIKA 1: HOOK ANTI FAIL (Paling OP)
-- ═══════════════════════════════════════════════════════════
pcall(function()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        if not checkcaller() then
            local method = getnamecallmethod()
            if Config.AntiGenFail and tostring(self) == "SkillCheckResultEvent" then return end
            -- Heal fail hook (seringnya namanya HealingSkillCheckResultEvent)
            if Config.FastHeal and tostring(self) == "HealingSkillCheckResultEvent" then return end 
        end
        return oldNamecall(self, ...)
    end)
end)

-- ═══════════════════════════════════════════════════════════
-- LOGIKA 2: AUTO SKILLCHECK (Nembak Remote)
-- ═══════════════════════════════════════════════════════════
local function fireGenerator()
    if not Config.AutoSkill then return end
    local map = Workspace:FindFirstChild("Map")
    if not map or not map:FindFirstChild("resources") then return end
    local generators = map.resources:FindFirstChild("Generators")
    if not generators then return end
    local remotes = RS:FindFirstChild("Remotes")
    if not remotes or not remotes:FindFirstChild("Generator") then return end
    local event = remotes.Generator:FindFirstChild("SkillCheckResultEvent")
    if not event then return end

    for _, gen in ipairs(generators:GetChildren()) do
        if gen:IsA("Model") then
            local point = gen:FindFirstChild("GeneratorPoint1")
            if point then
                local uuid = gen:FindFirstChild("UUID")
                local genId = uuid and uuid.Value or "94ae5697-e847-4e22-b7d2-2c3e47f45445"
                pcall(function()
                    event:FireServer("perfect", 100, gen, point, genId, LocalPlayer.Character)
                end)
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════
-- LOGIKA 3: MAIN LOOP (ESP, AIM, MOVE)
-- ═══════════════════════════════════════════════════════════
local espCache = {}
local loopAccum = 0

RunService.Heartbeat:Connect(function(dt)
    loopAccum += dt
    if loopAccum < 0.1 then return end
    loopAccum = 0

    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")

    -- Movement
    if hum then
        if Config.Speed then hum.WalkSpeed = Config.SpeedValue end
        if Config.JumpPower then hum.JumpPower = Config.JumpVal end
        if Config.AntiStun then hum.PlatformStand = false end
        if Config.Noclip then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end
    end

    -- Auto Gen
    fireGenerator()

    -- ESP System (Player & Bot)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local isKiller = plr.Team and tostring(plr.Team) == "Killer"
            local shouldESP = (isKiller and Config.KillerESP) or (not isKiller and Config.SurvivorESP)
            
            if shouldESP then
                if not espCache[plr] then
                    local h = Instance.new("Highlight")
                    h.FillColor = isKiller and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 255, 255)
                    h.OutlineColor = Color3.fromRGB(255, 255, 255)
                    h.Parent = game.CoreGui
                    espCache[plr] = h
                end
                espCache[plr].Adornee = plr.Character
            else
                if espCache[plr] then espCache[plr].Adornee = nil end
            end
        end
    end

    -- Generator ESP (Basic Name Scanner)
    if Config.GenESP then
        for _, obj in ipairs(Workspace:GetChildren()) do
            if obj.Name == "Map" and obj:FindFirstChild("resources") then
                for _, gen in ipairs(obj.resources:FindFirstChild("Generators"):GetChildren()) do
                    if not espCache[gen] then
                        local h = Instance.new("Highlight")
                        h.FillColor = Color3.fromRGB(255, 255, 0)
                        h.OutlineColor = Color3.fromRGB(255, 255, 255)
                        h.Parent = game.CoreGui
                        espCache[gen] = h
                    end
                    espCache[gen].Adornee = gen
                end
            end
        end
    end
end)

-- ═══════════════════════════════════════════════════════════
-- LOGIKA 4: SILENT AIM HOOK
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
                if closest then
                    if method == "Raycast" then
                        args[2] = (closest.Position - args[1]).Unit * 1000
                    else
                        args[1] = Ray.new(args[1].Origin, (closest.Position - args[1].Origin).Unit * 1000)
                    end
                end
            end
        end
        return oldNamecall(self, table.unpack(args))
    end)
    if setreadonly then setreadonly(mt, true) end
end)

print("[Flaps Hub v20] Loaded — Full Edition Active.")
