-- Blox Fruits Hub - UI template
-- Visual interface only. The buttons do not automate or exploit the game.
-- Paste into a Lua executor only if you are permitted to run local UI scripts.
-- This script creates a draggable hub with working UI toggles and status messages.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("BloxFruitsHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BloxFruitsHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(310, 355)
main.Position = UDim2.new(0.5, -155, 0.5, -177)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(190, 45, 65)
stroke.Thickness = 1.5
stroke.Parent = main

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 48)
top.BackgroundColor3 = Color3.fromRGB(35, 20, 28)
top.BorderSizePixel = 0
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -95, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Text = "BLOX FRUITS HUB"
title.TextColor3 = Color3.fromRGB(255, 235, 238)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(32, 28)
minimize.Position = UDim2.new(1, -42, 0, 10)
minimize.BackgroundColor3 = Color3.fromRGB(170, 42, 62)
minimize.Text = "—"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 18
minimize.Parent = top
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 7)

local body = Instance.new("Frame")
body.Position = UDim2.fromOffset(12, 60)
body.Size = UDim2.new(1, -24, 1, -105)
body.BackgroundTransparency = 1
body.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = body

local status = Instance.new("TextLabel")
status.Position = UDim2.new(0, 12, 1, -35)
status.Size = UDim2.new(1, -24, 0, 24)
status.BackgroundColor3 = Color3.fromRGB(29, 29, 38)
status.Text = "Status: Hub loaded"
status.TextColor3 = Color3.fromRGB(190, 190, 200)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = main
Instance.new("UICorner", status).CornerRadius = UDim.new(0, 6)

local minimized = false
local fullSize = main.Size

local function makeToggle(label)
    local enabled = false
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 43)
    button.BackgroundColor3 = Color3.fromRGB(39, 39, 50)
    button.Text = ""
    button.AutoButtonColor = false
    button.Parent = body
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(1, -75, 1, 0)
    name.Position = UDim2.fromOffset(12, 0)
    name.BackgroundTransparency = 1
    name.Text = label
    name.TextColor3 = Color3.fromRGB(245, 245, 248)
    name.Font = Enum.Font.GothamSemibold
    name.TextSize = 13
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = button

    local pill = Instance.new("TextLabel")
    pill.Size = UDim2.fromOffset(48, 24)
    pill.Position = UDim2.new(1, -59, 0.5, -12)
    pill.BackgroundColor3 = Color3.fromRGB(75, 75, 86)
    pill.Text = "OFF"
    pill.TextColor3 = Color3.new(1, 1, 1)
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 10
    pill.Parent = button
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    button.Activated:Connect(function()
        enabled = not enabled
        pill.Text = enabled and "ON" or "OFF"
        pill.BackgroundColor3 = enabled and Color3.fromRGB(185, 45, 67) or Color3.fromRGB(75, 75, 86)
        status.Text = label .. (enabled and ": enabled (UI demo only)" or ": disabled")
        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = enabled and Color3.fromRGB(55, 35, 45) or Color3.fromRGB(39, 39, 50)
        }):Play()
    end)
end

makeToggle("Auto Farm Level")
makeToggle("Fruit Finder")
makeToggle("Money Tracker")

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, 0, 0, 42)
info.BackgroundTransparency = 1
info.Text = "UI template only — no game automation is attached."
info.TextWrapped = true
info.TextColor3 = Color3.fromRGB(160, 160, 172)
info.Font = Enum.Font.Gotham
info.TextSize = 11
info.LayoutOrder = 10
info.Parent = body

minimize.Activated:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    status.Visible = not minimized
    main:TweenSize(minimized and UDim2.fromOffset(190, 48) or fullSize, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.18, true)
    minimize.Text = minimized and "+" or "—"
end)

-- Drag the window from its title bar (mouse and touch).
local dragging = false
local dragStart, startPos

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
