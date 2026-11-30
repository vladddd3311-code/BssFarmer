-- BssFarmer — interface foundation
-- Farming features will be added when their behavior is specified.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end
local parent = player:WaitForChild("PlayerGui")
local previous = parent:FindFirstChild("BssFarmer")
if previous then previous:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BssFarmer"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local function create(class, properties, parentObject)
    local object = Instance.new(class)
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parentObject
    return object
end
local function corner(object, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, object)
end
local function label(parentObject, text, position, size, color, font, textSize)
    return create("TextLabel", {
        BackgroundTransparency = 1, Position = position, Size = size,
        Text = text, TextColor3 = color, Font = font, TextSize = textSize,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parentObject)
end
local ink = Color3.fromRGB(241, 240, 232)
local muted = Color3.fromRGB(151, 157, 151)
local accent = Color3.fromRGB(244, 194, 82)
local panel = create("Frame", {
    Name = "Panel", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(560, 340),
    BackgroundColor3 = Color3.fromRGB(23, 28, 27), BorderSizePixel = 0,
    Active = true,
}, gui)
corner(panel, 18)
create("UIStroke", {Color = Color3.fromRGB(53, 61, 56), Thickness = 1}, panel)
create("UISizeConstraint", {MaxSize = Vector2.new(560, 340), MinSize = Vector2.new(280, 230)}, panel)
-- Keep the panel within smaller phone screens.
local function fit()
    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if viewport then panel.Size = UDim2.fromOffset(math.min(560, viewport.X - 24), math.min(340, viewport.Y - 24)) end
end
fit()
local camera = workspace.CurrentCamera
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end

local header = create("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 66), Active = true}, panel)
local mark = create("Frame", {Position = UDim2.fromOffset(22, 19), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = accent, BorderSizePixel = 0}, header)
corner(mark, 10)
local bee = label(mark, "B", UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), Color3.fromRGB(37, 32, 22), Enum.Font.GothamBold, 14)
bee.TextXAlignment = Enum.TextXAlignment.Center
label(header, "BssFarmer", UDim2.fromOffset(64, 18), UDim2.fromOffset(180, 21), ink, Enum.Font.GothamBold, 14)
label(header, "BEE SWARM SIMULATOR", UDim2.fromOffset(65, 40), UDim2.fromOffset(200, 14), muted, Enum.Font.GothamBold, 8)
local close = create("TextButton", {Position = UDim2.new(1, -52, 0, 19), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Color3.fromRGB(37, 43, 40), BorderSizePixel = 0, Text = "×", TextColor3 = ink, Font = Enum.Font.Gotham, TextSize = 20, AutoButtonColor = true}, header)
corner(close, 10)
close.MouseButton1Click:Connect(function() gui:Destroy() end)
create("Frame", {Position = UDim2.fromOffset(22, 65), Size = UDim2.new(1, -44, 0, 1), BackgroundColor3 = Color3.fromRGB(49, 56, 52), BorderSizePixel = 0}, panel)

label(panel, "Панель управления", UDim2.fromOffset(24, 88), UDim2.new(1, -48, 0, 27), ink, Enum.Font.GothamBold, 15)
local description = label(panel, "Здесь появятся настройки ферма, когда мы добавим функции.", UDim2.fromOffset(24, 123), UDim2.new(1, -48, 0, 38), muted, Enum.Font.GothamBold, 11)
description.TextWrapped = true
description.TextYAlignment = Enum.TextYAlignment.Top
local status = create("Frame", {Position = UDim2.new(0, 22, 1, -66), Size = UDim2.new(1, -44, 0, 44), BackgroundColor3 = Color3.fromRGB(32, 39, 35), BorderSizePixel = 0}, panel)
corner(status, 12)
local dot = create("Frame", {Position = UDim2.fromOffset(15, 18), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = accent, BorderSizePixel = 0}, status)
corner(dot, 4)
label(status, "Готов к настройке", UDim2.fromOffset(32, 0), UDim2.new(1, -44, 1, 0), ink, Enum.Font.GothamBold, 10)

-- Drag using the header, with mouse or touch.
local dragging, dragStart, startPosition = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPosition = true, input.Position, panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

