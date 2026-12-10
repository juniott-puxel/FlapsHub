
-- FLAPS HUB
-- Version 0.1.0
-- Dark Compact UI

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "FlapsHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 220)
main.Position = UDim2.new(0.5, -150, 0.5, -110)
main.BackgroundColor3 = Color3.fromRGB(17, 19, 24)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 45)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "FLAPS HUB"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 20)
subtitle.Position = UDim2.fromOffset(10, 42)
subtitle.BackgroundTransparency = 1
subtitle.Text = "DARK COMPACT EDITION"
subtitle.TextColor3 = Color3.fromRGB(130, 135, 145)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.Gotham
subtitle.Parent = main

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -20, 0, 60)
info.Position = UDim2.fromOffset(10, 85)
info.BackgroundColor3 = Color3.fromRGB(31, 35, 44)
info.Text = "FLAPS HUB LOADED\nVersion 0.1.0"
info.TextColor3 = Color3.fromRGB(230, 230, 235)
info.TextSize = 13
info.Font = Enum.Font.GothamMedium
info.Parent = main

local radius = Instance.new("UICorner")
radius.CornerRadius = UDim.new(0, 7)
radius.Parent = info

local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -20, 0, 25)
footer.Position = UDim2.fromOffset(10, 165)
footer.BackgroundTransparency = 1
footer.Text = "Made by Flaps"
footer.TextColor3 = Color3.fromRGB(110, 115, 125)
footer.TextSize = 10
footer.Font = Enum.Font.Gotham
footer.Parent = main
