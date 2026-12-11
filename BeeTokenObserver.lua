-- Bee Token Observer: экспериментальная проверка связи вращения пчёл с токенами.
-- Предположение не гарантирует тип или позицию будущего токена.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
while not player do
	task.wait(0.1)
	player = Players.LocalPlayer
end

local gui = Instance.new("ScreenGui")
gui.Name = "BeeTokenObserver"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 220)
frame.Position = UDim2.new(0, 20, 0.5, -110)
frame.BackgroundColor3 = Color3.fromRGB(25, 29, 39)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -35, 0, 28)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "Bee Token Observer — эксперимент"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local close = Instance.new("TextButton")
close.Position = UDim2.new(1, -30, 0, 2)
close.Size = UDim2.fromOffset(26, 24)
close.BackgroundTransparency = 1
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 20
close.Parent = frame

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(10, 29)
status.Size = UDim2.new(1, -20, 0, 34)
status.BackgroundTransparency = 1
status.Text = "Ищу пчёл и токены..."
status.TextWrapped = true
status.TextColor3 = Color3.fromRGB(255, 210, 115)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = frame

local feed = Instance.new("TextLabel")
feed.Position = UDim2.fromOffset(10, 65)
feed.Size = UDim2.new(1, -20, 1, -75)
feed.BackgroundTransparency = 1
feed.TextColor3 = Color3.fromRGB(220, 230, 245)
feed.TextXAlignment = Enum.TextXAlignment.Left
feed.TextYAlignment = Enum.TextYAlignment.Top
feed.Font = Enum.Font.Code
feed.TextSize = 11
feed.TextWrapped = true
feed.Text = "Ожидание событий..."
feed.Parent = frame

local lines, recent, orientations = {}, {}, {}
local connections = {}
local running = true
local function log(message)
	table.insert(lines, 1, message)
	while #lines > 7 do table.remove(lines) end
	feed.Text = table.concat(lines, "\n")
end

local function positionOf(object)
	if object:IsA("BasePart") then return object.Position end
	if object:IsA("Model") then return object:GetPivot().Position end
	local part = object:FindFirstChildWhichIsA("BasePart", true)
	return part and part.Position
end

local function belongsToPlayer(bee)
	local function matches(value)
		return value == player or value == player.Name or value == player.UserId
			or tostring(value) == tostring(player.UserId)
	end
	for _, key in ipairs({ "Owner", "Player", "OwnerName", "PlayerName", "OwnerId", "UserId" }) do
		local value = bee:GetAttribute(key)
		if value ~= nil then return matches(value) end
		local marker = bee:FindFirstChild(key, true)
		if marker and marker:IsA("ValueBase") then return matches(marker.Value) end
	end
	local parent = bee.Parent
	return parent ~= nil and (parent.Name == player.Name or parent.Name == tostring(player.UserId))
end

local function tokenIcon(token)
	local decal = token:FindFirstChildWhichIsA("Decal", true)
	local image = token:FindFirstChildWhichIsA("ImageLabel", true)
	local raw = decal and decal.Texture or image and image.Image or "неизвестен"
	return tostring(raw):match("%d+") or tostring(raw)
end

local collectibles = workspace:FindFirstChild("Collectibles") or workspace:WaitForChild("Collectibles", 15)
if collectibles then
	table.insert(connections, collectibles.ChildAdded:Connect(function(token)
		local spawnedAt = os.clock()
		task.delay(0.15, function()
			if not running or not token.Parent then return end
			local pos = positionOf(token)
			local best, bestDistance
			for _, item in pairs(recent) do
				if pos and spawnedAt >= item.time and spawnedAt - item.time <= 3 then
					local distance = (pos - item.pos).Magnitude
					if distance <= 20 and (not bestDistance or distance < bestDistance) then
						best, bestDistance = item, distance
					end
				end
			end
			local bee = best and (best.name .. " | " .. string.format("%.2f сек, %.1f studs", spawnedAt - best.time, bestDistance)) or "не определена"
			log("Токен " .. tokenIcon(token) .. " | пчела: " .. bee)
		end)
	end))
else
	log("Папка Collectibles не найдена")
end

local elapsed = 0
table.insert(connections, RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.15 then return end
	elapsed = 0
	local bees = workspace:FindFirstChild("Bees")
	if not bees then status.Text = "Папка workspace.Bees не найдена"; return end
	local ownCount = 0
	local now = os.clock()
	for _, bee in ipairs(bees:GetChildren()) do
		if belongsToPlayer(bee) then
		ownCount += 1
		local part = bee:IsA("BasePart") and bee or bee:FindFirstChildWhichIsA("BasePart", true)
		if part then
			local direction = part.CFrame.LookVector
			local angle = math.atan2(direction.X, direction.Z)
			local previous = orientations[bee]
			orientations[bee] = { angle = angle, time = now }
			if previous then
				local change = math.abs(math.atan2(math.sin(angle - previous.angle), math.cos(angle - previous.angle)))
				local speed = change / math.max(now - previous.time, 0.01)
				if speed > 4 and (not recent[bee] or now - recent[bee].time > 2) then
					recent[bee] = { name = bee.Name, pos = part.Position, time = now }
					log("Вращение: " .. bee.Name .. " | токен пока неизвестен")
				end
			end
		end
		end
	end
	status.Text = "Твоих пчёл найдено: " .. ownCount .. ". Жду вращения и токены."
	for bee, item in pairs(recent) do if now - item.time > 3 then recent[bee] = nil end end
	for bee in pairs(orientations) do if not bee.Parent then orientations[bee] = nil end end
end))

close.MouseButton1Click:Connect(function()
	running = false
	for _, connection in ipairs(connections) do connection:Disconnect() end
	gui:Destroy()
end)

