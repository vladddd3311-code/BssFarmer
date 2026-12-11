-- Bee Token Observer: экспериментальная проверка связи вращения пчёл с токенами.
-- Предположение не гарантирует тип или позицию будущего токена.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
while not player do
	task.wait(0.1)
	player = Players.LocalPlayer
end

local playerGui = player:WaitForChild("PlayerGui")
if type(_G.BeeTokenObserverCleanup) == "function" then
	pcall(_G.BeeTokenObserverCleanup)
end
local oldGui = playerGui:FindFirstChild("BeeTokenObserver")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BeeTokenObserver"
gui.ResetOnSpawn = false
gui.Parent = playerGui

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
title.Text = "Мои пчёлы — вращение"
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
status.Text = "Ищу твоих пчёл..."
status.TextWrapped = true
status.TextColor3 = Color3.fromRGB(255, 210, 115)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = frame

local feed = Instance.new("TextLabel")
feed.Position = UDim2.fromOffset(10, 65)
feed.Size = UDim2.new(1, -20, 1, -105)
feed.BackgroundTransparency = 1
feed.TextColor3 = Color3.fromRGB(220, 230, 245)
feed.TextXAlignment = Enum.TextXAlignment.Left
feed.TextYAlignment = Enum.TextYAlignment.Top
feed.Font = Enum.Font.Code
feed.TextSize = 11
feed.TextWrapped = true
feed.Text = "Ожидание событий..."
feed.Parent = frame

local inspect = Instance.new("TextButton")
inspect.Size = UDim2.new(1, -20, 0, 25)
inspect.Position = UDim2.new(0, 10, 1, -30)
inspect.Text = "Скопировать структуру пчёл"
inspect.TextColor3 = Color3.new(1, 1, 1)
inspect.BackgroundColor3 = Color3.fromRGB(45, 65, 95)
inspect.Font = Enum.Font.Gotham
inspect.TextSize = 11
inspect.Parent = frame
Instance.new("UICorner", inspect).CornerRadius = UDim.new(0, 5)

local lines, recent, orientations = {}, {}, {}
local connections = {}
local running = true
inspect.MouseButton1Click:Connect(function()
	local bees = workspace:FindFirstChild("Bees")
	if not bees then status.Text = "Папка workspace.Bees не найдена"; return end
	local report = { "workspace.Bees: " .. #bees:GetChildren() .. " объектов" }
	local candidates = bees:GetChildren()
	local characterRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if characterRoot then
		table.sort(candidates, function(a, b)
			local function distance(object)
				local part = object:IsA("BasePart") and object or object:FindFirstChildWhichIsA("BasePart", true)
				return part and (part.Position - characterRoot.Position).Magnitude or math.huge
			end
			return distance(a) < distance(b)
		end)
	end
	for i, bee in ipairs(candidates) do
		if i > 5 then break end
		table.insert(report, "--- " .. bee.Name .. " (" .. bee.ClassName .. ") ---")
		for key, value in pairs(bee:GetAttributes()) do
			table.insert(report, "attribute " .. key .. " = " .. tostring(value))
		end
		local shown = 0
		for _, child in ipairs(bee:GetDescendants()) do
			if child:IsA("ValueBase") or child:IsA("JointInstance") or child:IsA("WeldConstraint") or child:IsA("ObjectValue") then
				shown += 1
				if shown > 30 then break end
				local value = child:IsA("ValueBase") and (" = " .. tostring(child.Value)) or ""
				if child:IsA("JointInstance") or child:IsA("WeldConstraint") then
					local function path(part) return part and part:GetFullName() or "nil" end
					value = " Part0=" .. path(child.Part0) .. " Part1=" .. path(child.Part1)
				end
				table.insert(report, child:GetFullName() .. " (" .. child.ClassName .. ")" .. value)
			end
		end
		if bee:IsA("BasePart") then
			local ok, parts = pcall(function() return bee:GetConnectedParts(true) end)
			if ok then
				for j, part in ipairs(parts) do
					if j > 10 then break end
					table.insert(report, "connected: " .. part:GetFullName())
				end
			end
		end
	end
	local modules = {}
	for _, child in ipairs(game:GetService("ReplicatedStorage"):GetChildren()) do
		local name = child.Name:lower()
		if child:IsA("ModuleScript") and (name:find("bee") or name:find("swarm") or name:find("entity")) then
			table.insert(modules, child.Name)
		end
	end
	table.insert(report, "Клиентские модули: " .. table.concat(modules, ", "))
	local okLocalBees, localBeesInfo = pcall(function()
		local module = game:GetService("ReplicatedStorage"):FindFirstChild("LocalBees")
		if not module then return "LocalBees не найден" end
		local api = require(module)
		if type(api) ~= "table" then return "LocalBees: " .. typeof(api) end
		local result = { "--- LocalBees ---" }
		local getter = getupvalue or (debug and debug.getupvalue)
		local count = 0
		for key, value in pairs(api) do
			if type(key) == "string" then
				count += 1
				if count > 35 then break end
				table.insert(result, key .. " = <" .. typeof(value) .. ">")
				if type(value) == "function" and type(getter) == "function" then
					for index = 1, 8 do
						local ok, first, second = pcall(getter, value, index)
						if not ok or (first == nil and second == nil) then break end
						local captured = second ~= nil and second or first
						if type(captured) == "table" then
							local keys = {}
							for capturedKey, capturedValue in pairs(captured) do
								if #keys >= 12 then break end
								table.insert(keys, tostring(capturedKey) .. ":" .. typeof(capturedValue))
							end
							table.insert(result, "  upvalue " .. index .. " {" .. table.concat(keys, ", ") .. "}")
						end
					end
				end
			end
		end
		return table.concat(result, "\n")
	end)
	table.insert(report, okLocalBees and tostring(localBeesInfo) or ("LocalBees ошибка: " .. tostring(localBeesInfo)))
	local okEntities, entityInfo = pcall(function()
		local module = require(game:GetService("ReplicatedStorage"):WaitForChild("LocalFlyingEntity", 5))
		local getter = getupvalue or (debug and debug.getupvalue)
		if type(getter) ~= "function" then return "getupvalue недоступен" end
		local first, second = getter(module.Destroy, 3)
		local groups = type(first) == "table" and first or second
		if type(groups) ~= "table" then return "Таблица объектов не найдена" end
		local group = groups.Bee
		if type(group) ~= "table" then return "Группа Bee не найдена" end
		local result = { "--- LocalFlyingEntity.Bee ---" }
		local count = 0
		for key, value in pairs(group) do
			local entity = type(key) == "table" and key or type(value) == "table" and value
			if entity then
				count += 1
				if count > 3 then break end
				table.insert(result, "Объект " .. count)
				local fields = 0
				for field, fieldValue in pairs(entity) do
					if type(field) == "string" then
						fields += 1
						if fields > 35 then break end
						local kind = typeof(fieldValue)
						local description = kind == "Instance" and fieldValue:GetFullName()
							or (kind == "string" or kind == "number" or kind == "boolean") and tostring(fieldValue)
							or "<" .. kind .. ">"
						table.insert(result, field .. " = " .. description)
						if kind == "table" and (field:lower():find("owner") or field:lower():find("player") or field:lower():find("bee") or field:lower():find("messenger")) then
							local nestedCount = 0
							for nestedKey, nestedValue in pairs(fieldValue) do
								if type(nestedKey) == "string" then
									nestedCount += 1
									if nestedCount > 20 then break end
									local nestedType = typeof(nestedValue)
									local nestedDescription = nestedType == "Instance" and nestedValue:GetFullName()
										or (nestedType == "string" or nestedType == "number" or nestedType == "boolean") and tostring(nestedValue)
										or "<" .. nestedType .. ">"
									table.insert(result, "  " .. field .. "." .. nestedKey .. " = " .. nestedDescription)
								end
							end
						end
					end
				end
			end
		end
		return table.concat(result, "\n")
	end)
	table.insert(report, okEntities and tostring(entityInfo) or ("LocalFlyingEntity: " .. tostring(entityInfo)))
	local text = table.concat(report, "\n")
	print("[BeeObserver] " .. text)
	if type(setclipboard) == "function" then
		local ok = pcall(setclipboard, text)
		status.Text = ok and "Структура скопирована" or "Не удалось скопировать; смотри консоль"
		inspect.Text = ok and "Скопировано! Вставь в чат" or "Смотри консоль"
	else
		status.Text = "Буфер недоступен; структура напечатана в консоль"
		inspect.Text = "Структура в консоли F9"
	end
end)
local function log(message)
	table.insert(lines, 1, message)
	while #lines > 7 do table.remove(lines) end
	feed.Text = table.concat(lines, "\n")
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
	if parent and (parent.Name == player.Name or parent.Name == tostring(player.UserId)) then return true end
	return nil
end

local estimated = {}
local nextEstimate = 0
local estimateError
local function estimateBees(bees, now)
	if now < nextEstimate then return estimated end
	nextEstimate = now + 2
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then estimated = {}; return estimated end
	local ok, honeycomb = pcall(function()
		local cache = require(game:GetService("ReplicatedStorage"):WaitForChild("ClientStatCache", 3))
		return cache.Get(nil, "Honeycomb")
	end)
	if not ok or type(honeycomb) ~= "table" then
		estimateError = "Нет доступа к данным улья"
		estimated = {}
		return estimated
	end
	estimateError = nil
	local counts, candidates, selected = {}, {}, {}
	local function normalize(name)
		return tostring(name):lower():gsub("[^%a]", ""):gsub("bee$", "")
	end
	for _, column in pairs(honeycomb) do
		if type(column) == "table" then
			for _, cell in pairs(column) do
				if type(cell) == "table" and type(cell.Type) == "string" then
					local kind = normalize(cell.Type)
					counts[kind] = (counts[kind] or 0) + 1
				end
			end
		end
	end
	for _, bee in ipairs(bees:GetChildren()) do
		local owner = belongsToPlayer(bee)
		local part = bee:IsA("BasePart") and bee or bee:FindFirstChildWhichIsA("BasePart", true)
		if part and owner ~= false then
			local kind = normalize(bee:GetAttribute("BeeType") or bee:GetAttribute("Type") or bee.Name)
			if counts[kind] then
				table.insert(candidates, { bee = bee, kind = kind, distance = (part.Position - root.Position).Magnitude, confirmed = owner == true })
			end
		end
	end
	table.sort(candidates, function(a, b)
		if a.confirmed ~= b.confirmed then return a.confirmed end
		return a.distance < b.distance
	end)
	for _, item in ipairs(candidates) do
		if counts[item.kind] and counts[item.kind] > 0 then
			selected[item.bee] = true
			counts[item.kind] -= 1
		end
	end
	estimated = selected
	return selected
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
	local ownFolder = bees:FindFirstChild(player.Name) or bees:FindFirstChild(tostring(player.UserId))
	local candidates = ownFolder and ownFolder:GetChildren() or bees:GetChildren()
	local ownBees = not ownFolder and estimateBees(bees, now)
	for _, bee in ipairs(candidates) do
		if ownFolder or (ownBees and ownBees[bee]) then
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
					log("Вращение: " .. bee.Name .. " | вращается")
				end
			end
		end
		end
	end
	status.Text = estimateError or ("Предположительно твоих: " .. ownCount .. ". Жду вращения.")
	for bee, item in pairs(recent) do if now - item.time > 3 then recent[bee] = nil end end
	for bee in pairs(orientations) do if not bee.Parent then orientations[bee] = nil end end
end))

local function cleanup()
	running = false
	for _, connection in ipairs(connections) do connection:Disconnect() end
	gui:Destroy()
	if _G.BeeTokenObserverCleanup == cleanup then _G.BeeTokenObserverCleanup = nil end
end
_G.BeeTokenObserverCleanup = cleanup
close.MouseButton1Click:Connect(cleanup)

