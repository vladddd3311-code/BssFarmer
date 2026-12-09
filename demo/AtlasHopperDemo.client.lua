-- LocalScript: place in StarterPlayer > StarterPlayerScripts in Roblox Studio.
-- Studio-only demo. Counters represent Atlas jobs and a simulated Hopper.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

if not RunService:IsStudio() then
    return
end

local gui = Instance.new("ScreenGui")
gui.Name = "AtlasHopperDemo"
gui.ResetOnSpawn = false

local function panel(className, parent, name, size, color)
    local item = Instance.new(className)
    item.Name = name
    item.Size = size
    item.BackgroundColor3 = color
    item.BorderSizePixel = 0
    item.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = item
    return item
end

local background = Color3.fromRGB(9, 15, 31)
local surface = Color3.fromRGB(23, 34, 57)
local accent = Color3.fromRGB(41, 74, 122)
local shell = panel("Frame", gui, "Atlas", UDim2.new(0.92, 0, 0, 250), background)
shell.AnchorPoint = Vector2.new(0.5, 0.5)
shell.Position = UDim2.fromScale(0.5, 0.5)

local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(420, 250)
limit.Parent = shell

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 14)
padding.PaddingLeft = UDim.new(0, 14)
padding.PaddingRight = UDim.new(0, 14)
padding.Parent = shell

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = shell

local function row(className, name, order, height, color)
    local item = panel(className, shell, name, UDim2.new(1, 0, 0, height), color)
    item.LayoutOrder = order
    item.Font = Enum.Font.GothamBold
    item.TextColor3 = Color3.fromRGB(232, 241, 255)
    item.TextSize = 15
    return item
end

local title = row("TextLabel", "Title", 1, 34, background)
title.Text = "ATLAS  /  STUDIO DEMO"
local tab = row("TextLabel", "HopperTab", 2, 32, accent)
tab.Text = "Hopper"
local atlasStatus = row("TextLabel", "AtlasStatus", 3, 34, surface)
local hopperStatus = row("TextLabel", "HopperStatus", 4, 34, surface)
local toggle = row("TextButton", "ToggleHopper", 5, 40, accent)

local hopperRunning = false
local atlasTicks = 0
local hopperTicks = 0

local function render()
    local atlasState = hopperRunning and "Paused" or "Running"
    local hopperState = hopperRunning and "Running" or "Stopped"
    atlasStatus.Text = ("Atlas demo jobs: %s  |  %d"):format(atlasState, atlasTicks)
    hopperStatus.Text = ("Hopper simulation: %s  |  %d"):format(hopperState, hopperTicks)
    toggle.Text = hopperRunning and "Stop Hopper simulation" or "Start Hopper simulation"
end

toggle.Activated:Connect(function()
    hopperRunning = not hopperRunning
    render()
end)

render()
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

while gui.Parent do
    task.wait(1)
    if not gui.Parent then
        break
    end
    if hopperRunning then
        hopperTicks += 1
    else
        atlasTicks += 1
    end
    render()
end
