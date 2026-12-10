
-- FLAPS HUB V0.2
-- Dark Compact Edition
-- For your own Roblox Studio game

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "FlapsHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- MAIN WINDOW
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(320, 270)
main.Position = UDim2.new(0.5, -160, 0.5, -135)
main.BackgroundColor3 = Color3.fromRGB(17, 19, 24)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(48, 53, 65)
stroke.Parent = main

-- HEADER
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 35)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "FLAPS HUB"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 19
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 18)
subtitle.Position = UDim2.fromOffset(10, 35)
subtitle.BackgroundTransparency = 1
subtitle.Text = "DARK COMPACT  |  V0.2"
subtitle.TextColor3 = Color3.fromRGB(130,135,145)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = main

-- TAB BUTTONS
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 32)
tabBar.Position = UDim2.fromOffset(10, 65)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main

local tabNames = {"MAIN", "VISUALS", "SETTINGS"}
local pages = {}
local tabButtons = {}

local function createPage(name)
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.new(1, -20, 1, -112)
    page.Position = UDim2.fromOffset(10, 105)
    page.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
    page.BorderSizePixel = 0
    page.Visible = false
    page.Parent = main

    local radius = Instance.new("UICorner")
    radius.CornerRadius = UDim.new(0, 7)
    radius.Parent = page

    pages[name] = page
    return page
end

local function createTab(name, index)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1/3, -4, 1, 0)
    button.Position = UDim2.new((index-1)/3, 0, 0, 0)
    button.BackgroundColor3 = Color3.fromRGB(31,35,44)
    button.Text = name
    button.TextColor3 = Color3.fromRGB(220,220,225)
    button.TextSize = 10
    button.Font = Enum.Font.GothamBold
    button.Parent = tabBar

    local radius = Instance.new("UICorner")
    radius.CornerRadius = UDim.new(0, 5)
    radius.Parent = button

    tabButtons[name] = button
    return button
end

local function showTab(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end

    for tabName, button in pairs(tabButtons) do
        button.BackgroundColor3 = tabName == name
            and Color3.fromRGB(65,75,95)
            or Color3.fromRGB(31,35,44)
    end
end

for index, name in ipairs(tabNames) do
    createPage(name)
    local button = createTab(name, index)

    button.MouseButton1Click:Connect(function()
        showTab(name)
    end)
end

-- REUSABLE LABEL
local function addLabel(page, text, y)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 30)
    label.Position = UDim2.fromOffset(10, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(225,225,230)
    label.TextSize = 12
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = page
end

-- MAIN PAGE
addLabel(pages.MAIN, "Welcome to FLAPS HUB!", 10)
addLabel(pages.MAIN, "Development build V0.2", 45)
addLabel(pages.MAIN, "Status: Ready", 80)

-- VISUALS PAGE
addLabel(pages.VISUALS, "VISUAL SETTINGS", 10)
addLabel(pages.VISUALS, "Visual modules will be added here.", 45)

-- SETTINGS PAGE
addLabel(pages.SETTINGS, "GUI SETTINGS", 10)

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(65, 25)
closeButton.Position = UDim2.new(1, -75, 1, -35)
closeButton.BackgroundColor3 = Color3.fromRGB(120,45,45)
closeButton.Text = "CLOSE"
closeButton.TextColor3 = Color3.new(1,1,1)
closeButton.TextSize = 10
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = pages.SETTINGS

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0,5)
closeCorner.Parent = closeButton

closeButton.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- INITIAL TAB
showTab("MAIN")

print("FLAPS HUB V0.2 loaded successfully")
