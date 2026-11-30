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
local launcher = make("TextButton", {Name = "Launcher", Position = UDim2.fromOffset(16, 160), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.fromRGB(28, 39, 69), BorderSizePixel = 0, Text = "", Visible = false, AutoButtonColor = false, ZIndex = 10}, gui)
round(launcher, 12)
make("UIStroke", {Color = Color3.fromRGB(109, 143, 211), Transparency = 0.3, Thickness = 1}, launcher)
local points = {}
for i = 0, 9 do
    local angle = -math.pi / 2 + i * math.pi / 5
    local radius = i % 2 == 0 and 12 or 5.5
    points[i + 1] = Vector2.new(22 + math.cos(angle) * radius, 22 + math.sin(angle) * radius)
end
for i = 1, 10 do
    local a, b = points[i], points[i % 10 + 1]
    local delta = b - a
    local edge = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2), Size = UDim2.fromOffset(delta.Magnitude, 2), Rotation = math.deg(math.atan2(delta.Y, delta.X)), BackgroundColor3 = Color3.fromRGB(255, 225, 145), BorderSizePixel = 0, ZIndex = 11}, launcher)
    round(edge, 2)
end
launcher.MouseButton1Click:Connect(function() panel.Visible = true; launcher.Visible = false end)
close.MouseButton1Click:Connect(function() panel.Visible = false; launcher.Visible = true end)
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
local HttpService = game:GetService("HttpService")
local saved, current = {}, {}
local fileName = "BssFarmer_configs.json"
local canSave = type(readfile) == "function" and type(writefile) == "function"
if canSave then
    pcall(function()
        local decoded = HttpService:JSONDecode(readfile(fileName))
        if type(decoded) == "table" then saved = decoded end
    end)
end
local function persist()
    if not canSave then return false end
    return pcall(function() writefile(fileName, HttpService:JSONEncode(saved)) end)
end
local function animate(object, properties)
    TweenService:Create(object, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties):Play()
end
local function action(parentObject, text, pos)
    local button = make("TextButton", {Position = pos, Size = UDim2.fromOffset(29, 29), BackgroundColor3 = Color3.fromRGB(51, 68, 98), BackgroundTransparency = 0.4, BorderSizePixel = 0, Text = text, TextColor3 = Color3.fromRGB(230, 237, 255), Font = Enum.Font.GothamBold, TextSize = 17, AutoButtonColor = false, ZIndex = 5}, parentObject)
    round(button, 8)
    if text == "↻" then
        button.Text = ""
        local icon = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(17, 17), BackgroundTransparency = 1, ZIndex = 6}, button)
        for _, angle in ipairs({210, 240, 270, 300, 30, 60, 90, 120}) do
            local rad = math.rad(angle)
            local line = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(8.5 + math.cos(rad) * 5.4, 8.5 + math.sin(rad) * 5.4), Size = UDim2.fromOffset(3.8, 1.4), Rotation = angle + 90, BackgroundColor3 = Color3.fromRGB(230, 237, 255), BorderSizePixel = 0, ZIndex = 6}, icon)
            round(line, 1)
        end
        for _, part in ipairs({{13.2, 4.0, 35}, {13.2, 4.0, 125}, {3.8, 13.0, 35}, {3.8, 13.0, 125}}) do
            local line = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(part[1], part[2]), Size = UDim2.fromOffset(4, 1.5), Rotation = part[3], BackgroundColor3 = Color3.fromRGB(230, 237, 255), BorderSizePixel = 0, ZIndex = 6}, icon)
            round(line, 1)
        end
    end
    button.MouseEnter:Connect(function() animate(button, {BackgroundTransparency = 0.1}) end)
    button.MouseLeave:Connect(function() animate(button, {BackgroundTransparency = 0.4}) end)
    return button
end
local page = make("Frame", {Name = "ConfigPage", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 3}, content)
local reset = action(page, "↻", UDim2.new(1, -114, 0, 16))
local add = action(page, "+", UDim2.new(1, -78, 0, 16))
local nameInput = make("TextBox", {Position = UDim2.fromOffset(20, 61), Size = UDim2.new(1, -40, 0, 34), BackgroundColor3 = Color3.fromRGB(18, 28, 49), BackgroundTransparency = 0.18, BorderSizePixel = 0, Text = "", PlaceholderText = "Название конфига", PlaceholderColor3 = Color3.fromRGB(141, 157, 184), TextColor3 = Color3.fromRGB(240, 245, 255), Font = Enum.Font.GothamBold, TextSize = 12, ClearTextOnFocus = false, ZIndex = 4}, page)
round(nameInput, 8)
local status = make("TextLabel", {Position = UDim2.new(0, 20, 1, -31), Size = UDim2.new(1, -40, 0, 22), BackgroundTransparency = 1, Text = canSave and "" or "Сохранение недоступно: executor не поддерживает файлы", TextColor3 = Color3.fromRGB(164, 183, 210), Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4}, page)
status.Visible = false
local list = make("ScrollingFrame", {Position = UDim2.fromOffset(20, 106), Size = UDim2.new(1, -40, 1, -145), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 3}, page)
make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, list)
local function copy(value)
    return HttpService:JSONDecode(HttpService:JSONEncode(value))
end
local render
render = function()
    for _, child in ipairs(list:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
    local names = {}
    for name, value in pairs(saved) do if type(name) == "string" and type(value) == "table" then table.insert(names, name) end end
    table.sort(names)
    for _, name in ipairs(names) do
        local row = make("Frame", {Size = UDim2.new(1, -5, 0, 38), BackgroundColor3 = Color3.fromRGB(23, 34, 57), BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 4}, list)
        round(row, 8)
        local loadButton = make("TextButton", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -90, 1, 0), BackgroundTransparency = 1, Text = name, TextColor3 = Color3.fromRGB(226, 235, 250), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 5}, row)
        loadButton.MouseButton1Click:Connect(function() current = copy(saved[name]); status.Text = "Загружено: " .. name end)
        local overwrite = action(row, "↻", UDim2.new(1, -70, 0, 4))
        local remove = action(row, "🗑", UDim2.new(1, -35, 0, 4))
        overwrite.MouseButton1Click:Connect(function() saved[name] = copy(current); status.Text = persist() and "Перезаписано: " .. name or "Не удалось сохранить"; animate(row, {BackgroundTransparency = 0.4}); task.delay(0.2, function() if row.Parent then animate(row, {BackgroundTransparency = 0.12}) end end) end)
        remove.MouseButton1Click:Connect(function() saved[name] = nil; status.Text = persist() and "Удалено: " .. name or "Не удалось сохранить"; row:Destroy() end)
    end
end
reset.MouseButton1Click:Connect(function() current = {}; status.Text = "Текущие настройки сброшены"; animate(reset, {Rotation = reset.Rotation + 180}) end)
add.MouseButton1Click:Connect(function()
    local name = nameInput.Text:match("^%s*(.-)%s*$")
    if name == "" then status.Text = "Введи название конфига"; nameInput:CaptureFocus(); return end
    if saved[name] then status.Text = "Такой конфиг уже есть"; return end
    saved[name] = copy(current)
    status.Text = persist() and "Сохранено: " .. name or "Только в памяти: сохранение недоступно"
    nameInput.Text = ""; render()
end)
local function selectTab(name)
    title.Text = name
    page.Visible = name == "Config"
    for _, button in ipairs({farmTab, configTab}) do
        local active = button.Name == name
        animate(button, {BackgroundTransparency = active and 0.3 or 1, TextColor3 = active and Color3.fromRGB(243, 247, 255) or Color3.fromRGB(170, 184, 211)})
    end
    title.TextTransparency = 1
    animate(title, {TextTransparency = 0})
end
farmTab.MouseButton1Click:Connect(function() selectTab("Farm") end)
configTab.MouseButton1Click:Connect(function() selectTab("Config") end)
render()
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













