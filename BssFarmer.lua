-- BssFarmer: minimalist interface
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
if not player then return end
local parent = player:WaitForChild("PlayerGui")
local old = parent:FindFirstChild("BssFarmer")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "BssFarmer"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent
local function make(class, props, parentObject)
    local object = Instance.new(class)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parentObject
    return object
end
local function round(object, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius)}, object)
end
local panel = make("Frame", {
    Name = "Panel", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(700, 420),
    BackgroundColor3 = Color3.fromRGB(10, 24, 56), BackgroundTransparency = 0.18, BorderSizePixel = 0,
    ClipsDescendants = true, Active = true,
}, gui)
round(panel, 18)
make("UIStroke", {Color = Color3.fromRGB(65, 67, 95), Thickness = 1}, panel)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 28, 64)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(17, 37, 77)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 27, 67)),
    }), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.5, 0.32), NumberSequenceKeypoint.new(1, 0.12)}), Rotation = 25,
}, panel)
local function fit()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    panel.Size = UDim2.fromOffset(math.max(1, math.min(700, v.X - 24)), math.max(1, math.min(420, v.Y - 24)))
end
fit()
local camera = workspace.CurrentCamera
local cameraConnection
if camera then cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end
local stars = {
    {0.09,0.24,2}, {0.19,0.40,1}, {0.32,0.23,2}, {0.48,0.38,1},
    {0.66,0.22,2}, {0.84,0.35,1}, {0.93,0.17,2}, {0.12,0.70,1},
    {0.28,0.83,2}, {0.43,0.63,1}, {0.59,0.79,2}, {0.73,0.59,1},
    {0.89,0.80,2}, {0.96,0.64,1},
}
for index, star in ipairs(stars) do
    local dot = make("Frame", {Position = UDim2.fromScale(star[1], star[2]), Size = UDim2.fromOffset(star[3], star[3]), BackgroundColor3 = Color3.fromRGB(207, 208, 245), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 1}, panel)
    round(dot, 4)
    TweenService:Create(dot, TweenInfo.new(1.6 + (index % 5) * 0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, (index % 4) * 0.3), {BackgroundTransparency = 0.85}):Play()
end
local glow = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.75, 0.64), Size = UDim2.fromOffset(230, 230), BackgroundColor3 = Color3.fromRGB(58, 101, 202), BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 1}, panel)
round(glow, 200)
TweenService:Create(glow, TweenInfo.new(9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Position = UDim2.fromScale(0.52, 0.73), BackgroundTransparency = 0.88}):Play()
local header = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 62), Active = true, ZIndex = 2}, panel)
make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -90, 1, 0), Text = "BssFarmer", TextColor3 = Color3.fromRGB(242, 241, 250), Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2}, header)
local close = make("TextButton", {Position = UDim2.new(1, -50, 0, 16), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Color3.fromRGB(44, 44, 63), BorderSizePixel = 0, Text = "×", TextColor3 = Color3.fromRGB(240, 239, 250), Font = Enum.Font.GothamBold, TextSize = 16, ZIndex = 3}, header)
round(close, 10)
close.MouseButton1Click:Connect(function()
    if cameraConnection then cameraConnection:Disconnect() end
    gui:Destroy()
end)
make("Frame", {Position = UDim2.fromOffset(24, 61), Size = UDim2.new(1, -48, 0, 1), BackgroundColor3 = Color3.fromRGB(66, 65, 88), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 2}, panel)
local dragging, dragStart, startPosition = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPosition = true, input.Position, panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
local moveConnection
moveConnection = UserInputService.InputChanged:Connect(function(input)
    if not gui.Parent then moveConnection:Disconnect(); return end
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)


