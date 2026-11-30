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
    BackgroundColor3 = Color3.fromRGB(10, 24, 56), BackgroundTransparency = 0.10, BorderSizePixel = 0,
    ClipsDescendants = true, Active = true,
}, gui)
round(panel, 18)
make("UIStroke", {Color = Color3.fromRGB(65, 67, 95), Thickness = 1}, panel)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 28, 64)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(17, 37, 77)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 27, 67)),
    }), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.5, 0.18), NumberSequenceKeypoint.new(1, 0.12)}), Rotation = 25,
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
-- Sparse field of tiny stars with independent, gentle brightness changes.
local rng = Random.new(732195)
local palette = {Color3.fromRGB(228, 240, 255), Color3.fromRGB(127, 197, 255), Color3.fromRGB(76, 158, 242), Color3.fromRGB(224, 218, 172)}
for index = 1, 210 do
    local size = rng:NextNumber() < 0.93 and 1 or 2
    local base = rng:NextNumber(0.15, 0.6)
    local dot = make("Frame", {
        Position = UDim2.fromScale(rng:NextNumber(0.01, 0.99), rng:NextNumber(0.17, 0.98)),
        Size = UDim2.fromOffset(size, size), BackgroundColor3 = palette[rng:NextInteger(1, #palette)],
        BackgroundTransparency = base, BorderSizePixel = 0, ZIndex = 1,
    }, panel)
    round(dot, 4)
    TweenService:Create(dot, TweenInfo.new(rng:NextNumber(2.5, 6), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, rng:NextNumber(0, 3)), {BackgroundTransparency = rng:NextNumber(0.72, 0.96)}):Play()
end
local header = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 62), Active = true, ZIndex = 2}, panel)
make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -90, 1, 0), Text = "BssFarmer", TextColor3 = Color3.fromRGB(242, 241, 250), Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2}, header)
local close = make("TextButton", {Position = UDim2.new(1, -50, 0, 16), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Color3.fromRGB(44, 44, 63), BorderSizePixel = 0, Text = "×", TextColor3 = Color3.fromRGB(240, 239, 250), Font = Enum.Font.GothamBold, TextSize = 16, ZIndex = 3}, header)
round(close, 10)
close.MouseButton1Click:Connect(function()
    if cameraConnection then cameraConnection:Disconnect() end
    gui:Destroy()
end)
local sidebar = make("Frame", {Name = "Sidebar", Position = UDim2.fromOffset(8, 8), Size = UDim2.new(0, 137, 1, -16), BackgroundColor3 = Color3.fromRGB(9, 15, 31), BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 1}, panel)
round(sidebar, 18)
local content = make("Frame", {Name = "Content", Position = UDim2.fromOffset(153, 8), Size = UDim2.new(1, -161, 1, -16), BackgroundColor3 = Color3.fromRGB(28, 37, 60), BackgroundTransparency = 0.28, BorderSizePixel = 0, ZIndex = 1}, panel)
round(content, 12)
local title = make("TextLabel", {Name = "PageTitle", BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 20), Size = UDim2.new(1, -70, 0, 25), Text = "Farm", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(235, 241, 255), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3}, content)
local function makeTab(name, position)
    local button = make("TextButton", {Name = name, Position = position, Size = UDim2.new(1, -16, 0, 38), BackgroundColor3 = Color3.fromRGB(45, 66, 106), BackgroundTransparency = 1, BorderSizePixel = 0, Text = name, TextColor3 = Color3.fromRGB(170, 184, 211), Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, ZIndex = 3}, sidebar)
    round(button, 9)
    make("UIPadding", {PaddingLeft = UDim.new(0, 12)}, button)
    return button
end
local farmTab = makeTab("Farm", UDim2.fromOffset(8, 60))
local configTab = makeTab("Config", UDim2.new(0, 8, 1, -46))
local function selectTab(name)
    title.Text = name
    for _, button in ipairs({farmTab, configTab}) do
        local active = button.Name == name
        button.BackgroundTransparency = active and 0.3 or 1
        button.TextColor3 = active and Color3.fromRGB(243, 247, 255) or Color3.fromRGB(170, 184, 211)
    end
end
farmTab.MouseButton1Click:Connect(function() selectTab("Farm") end)
configTab.MouseButton1Click:Connect(function() selectTab("Config") end)
selectTab("Farm")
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








