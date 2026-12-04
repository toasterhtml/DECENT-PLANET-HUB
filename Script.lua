local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remoteSpawnEvent: RemoteEvent? = ReplicatedStorage:FindFirstChild("SpawnRocksEvent") :: RemoteEvent?

local existingGui = playerGui:FindFirstChild("DecentPlanetMenuGui")
if existingGui then existingGui:Destroy() end

local PLANETS = {
	{ name = "Earth", x = -11817, y = 351, z = 191 },
	{ name = "The Iris", x = 10696, y = 84, z = -8543 },
	{ name = "Halley's Comet", x = -2826, y = 16587, z = 4972 },
	{ name = "Proxima D", x = -8774, y = 4259, z = -74257 },
	{ name = "Yalagan", x = -32700, y = -346763, z = 39306 },
	{ name = "Garium", x = -37011, y = -359979, z = 36534 },
	{ name = "Oiyo", x = -45339, y = -364411, z = 16939 },
	{ name = "Joima", x = -46038, y = -364759, z = 13837 },
	{ name = "MAX1M", x = -61457, y = 79085, z = -19824 },
	{ name = "Qarm", x = -72366, y = -6151, z = 22787 },
	{ name = "Millia", x = -73839, y = 38570, z = 185313 },
	{ name = "Burog", x = 85000, y = 8000, z = 204000 },
	{ name = "Rim", x = 171755, y = -16892, z = 97532 },
	{ name = "Mercury" }, { name = "Venus" }, { name = "The Moon" }, { name = "Mars" },
	{ name = "Phobos" }, { name = "Deimos" }, { name = "Maori" }, { name = "Jupiter" },
	{ name = "Ganymede" }, { name = "Io" }, { name = "Europa" }, { name = "Callisto" },
	{ name = "Saturn" }, { name = "Titan" }, { name = "Iapetus" }, { name = "Endeladus" },
	{ name = "Mimas" }, { name = "Rhea" }, { name = "Uranus" }, { name = "Oberon" },
	{ name = "Titania" }, { name = "Miranda" }, { name = "Umbriel" }, { name = "Ariel" },
	{ name = "Neptune" }, { name = "Triton" }, { name = "Ceres" }, { name = "Pluto" },
	{ name = "Charon" }, { name = "Makemake" }, { name = "Haumea" }, { name = "Eris" },
	{ name = "Sedna" }, { name = "Addiama" }, { name = "Altisidora" }, { name = "Aphrodite" },
	{ name = "Aquila" }, { name = "Aurelius" }, { name = "Ausarm" }, { name = "Balpimol" },
	{ name = "Bersoin-A" }, { name = "Borch" }, { name = "Caiese" }, { name = "Celestoid" },
	{ name = "Ceplolox" }, { name = "Chimilco" }, { name = "Cromso" }, { name = "Dehoig" },
	{ name = "Delea" }, { name = "Depos" }, { name = "Drenos" }, { name = "Drilom" },
	{ name = "Dulcinea" }, { name = "Duzerion" }, { name = "Eden" }, { name = "Erminus" },
	{ name = "Folha" }, { name = "Galimas" }, { name = "Grottevi" }, { name = "Gul" },
	{ name = "Gulcosas" }, { name = "Hasgita" }, { name = "Hermes" }, { name = "J1407b" },
	{ name = "Jasce" }, { name = "Javia" }, { name = "Jonne" }, { name = "Juriss" },
	{ name = "Kallor" }, { name = "Kestrel" }, { name = "Kilmor" }, { name = "Kimbab" },
	{ name = "Kypam Ylejm" }, { name = "Lakshmi" }, { name = "Lomaalo" }, { name = "Maat" },
	{ name = "Maja" }, { name = "Meshoma" }, { name = "Moris" }, { name = "Naidles" },
	{ name = "Neameis" }, { name = "Nelio" }, { name = "Nephida" }, { name = "Norosk" },
	{ name = "Null (N.U.L.L)" }, { name = "Ogi" }, { name = "Olaou" }, { name = "Oorodimia" },
	{ name = "Origin" }, { name = "Osal" }, { name = "Pallas" }, { name = "Photon" },
	{ name = "Pilink" }, { name = "Procul" }, { name = "Pux" }, { name = "Quari" },
	{ name = "Quijote" }, { name = "Ralph" }, { name = "Rocinante" }, { name = "Scilatos" },
	{ name = "Serum" }, { name = "Seupot" }, { name = "Sodbhu" }, { name = "Solerra" },
	{ name = "Telex" }, { name = "Thor" }, { name = "Trappist-1e" }, { name = "Tresa" },
	{ name = "Ugagola" }, { name = "Varpa" }, { name = "Velkisto" }, { name = "Vlux" },
	{ name = "Vudgun" }, { name = "Xoret" }, { name = "Zamkac" }, { name = "Zamtia" },
	{ name = "Zeus" }, { name = "Zirmga" }, { name = "Zlik" }, { name = "42-Tipson" },
}
local ROCK_ORDER = { "DPG_Rock_1", "DPG_Rock_2", "DPG_Rock_3" }
local ROCK_PRESETS = {
	DPG_Rock_1 = { color = Color3.fromRGB(110, 115, 125), material = Enum.Material.Rock, minSize = 3, maxSize = 8 },
	DPG_Rock_2 = { color = Color3.fromRGB(145, 130, 105), material = Enum.Material.Sandstone, minSize = 3, maxSize = 9 },
	DPG_Rock_3 = { color = Color3.fromRGB(95, 125, 155), material = Enum.Material.Slate, minSize = 4, maxSize = 10 },
}
local rockIdx, rockCount, spawnRadius, anchorRocks = 1, 15, 35, true

local function getCharParts()
	local char = player.Character or player.CharacterAdded:Wait()
	return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function tpPos(x: number, y: number, z: number)
	local _, hum, hrp = getCharParts()
	if not hum or not hrp then return end
	local target = CFrame.new(x, y + 6, z)
	local seat = hum.SeatPart
	if seat and seat:IsA("BasePart") and seat.AssemblyRootPart then
		local root = seat.AssemblyRootPart
		local offset = root.CFrame:ToObjectSpace(hrp.CFrame)
		local wasAnc = root.Anchored
		root.Anchored = true
		root.CFrame = target * offset:Inverse()
		task.wait(0.05)
		root.Anchored = wasAnc
		return
	end
	local wasAnc = hrp.Anchored
	hrp.Anchored = true
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = target
	task.wait(0.05)
	hrp.Anchored = wasAnc
end

local function findByName(q: string): Vector3?
	local s = q:lower():match("^%s*(.-)%s*$")
	if not s or s == "" then return nil end
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d.Name:lower():find(s, 1, true) then
			if d:IsA("Model") then return d:GetPivot().Position end
			if d:IsA("BasePart") then return d.Position end
		end
	end
	return nil
end

local function tpPlanet(entry): Vector3?
	if entry.x and entry.y and entry.z then
		tpPos(entry.x, entry.y, entry.z)
		return Vector3.new(entry.x, entry.y, entry.z)
	end
	local found = findByName(entry.name)
	if found then tpPos(found.X, found.Y, found.Z) end
	return found
end

local function getRocksFolder(): Folder
	local f = Workspace:FindFirstChild("GeneratedRocks") :: Folder?
	if not f then
		f = Instance.new("Folder")
		f.Name = "GeneratedRocks"
		f.Parent = Workspace
	end
	return f
end

local function spawnRocks(count: number, radius: number, rType: string, anchored: boolean)
	local _, _, hrp = getCharParts()
	if not hrp then return end
	local origin = hrp.Position + hrp.CFrame.LookVector * math.min(radius * 0.5, 25)
	if remoteSpawnEvent then
		remoteSpawnEvent:FireServer({ count = count, radius = radius, rockType = rType, anchored = anchored, origin = origin })
	end
	local p = ROCK_PRESETS[rType] or ROCK_PRESETS.DPG_Rock_1
	local folder = getRocksFolder()
	local rng = Random.new()
	for i = 1, count do
		local ang = rng:NextNumber(0, math.pi * 2)
		local dist = rng:NextNumber(3, radius)
		local part = Instance.new("Part")
		part.Name = rType .. "_" .. i
		part.Size = Vector3.new(rng:NextNumber(p.minSize, p.maxSize), rng:NextNumber(p.minSize, p.maxSize), rng:NextNumber(p.minSize, p.maxSize))
		part.Color, part.Material, part.Anchored = p.color, p.material, anchored
		part.CFrame = CFrame.new(origin + Vector3.new(math.cos(ang) * dist, rng:NextNumber(1, 5), math.sin(ang) * dist)) * CFrame.Angles(rng:NextNumber(-3, 3), rng:NextNumber(-3, 3), rng:NextNumber(-3, 3))
		part.Parent = folder
	end
end
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.ZIndexBehavior, gui.Parent = "DecentPlanetMenuGui", false, Enum.ZIndexBehavior.Sibling, playerGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size, toggleBtn.Position = UDim2.fromOffset(120, 34), UDim2.fromOffset(16, 16)
toggleBtn.BackgroundColor3, toggleBtn.TextColor3 = Color3.fromRGB(30, 33, 40), Color3.fromRGB(240, 244, 248)
toggleBtn.Font, toggleBtn.TextSize, toggleBtn.Text, toggleBtn.BorderSizePixel = Enum.Font.GothamBold, 13, "Меню [OFF]", 0
toggleBtn.Parent = gui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)

local frame = Instance.new("Frame")
frame.Size, frame.Position = UDim2.fromOffset(315, 455), UDim2.fromOffset(16, 58)
frame.BackgroundColor3, frame.BorderSizePixel, frame.Visible, frame.Active, frame.Draggable = Color3.fromRGB(22, 24, 29), 0, false, true, true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", frame).Color = Color3.fromRGB(60, 66, 78)

local coordBox = Instance.new("TextBox")
coordBox.Size, coordBox.Position = UDim2.new(1, -96, 0, 30), UDim2.fromOffset(8, 10)
coordBox.BackgroundColor3, coordBox.TextColor3 = Color3.fromRGB(34, 38, 46), Color3.fromRGB(245, 248, 255)
coordBox.PlaceholderText, coordBox.Text, coordBox.ClearTextOnFocus = "X, Y, Z или имя", "", false
coordBox.Font, coordBox.TextSize, coordBox.BorderSizePixel = Enum.Font.Code, 12, 0
coordBox.Parent = frame
Instance.new("UICorner", coordBox).CornerRadius = UDim.new(0, 6)

local tpFindBtn = Instance.new("TextButton")
tpFindBtn.Size, tpFindBtn.Position = UDim2.fromOffset(76, 30), UDim2.new(1, -84, 0, 10)
tpFindBtn.BackgroundColor3, tpFindBtn.TextColor3 = Color3.fromRGB(46, 125, 90), Color3.fromRGB(255, 255, 255)
tpFindBtn.Font, tpFindBtn.TextSize, tpFindBtn.Text, tpFindBtn.BorderSizePixel = Enum.Font.GothamBold, 12, "TP / Find", 0
tpFindBtn.Parent = frame
Instance.new("UICorner", tpFindBtn).CornerRadius = UDim.new(0, 6)

tpFindBtn.MouseButton1Click:Connect(function()
	local raw = coordBox.Text
	local p = string.split(raw, ",")
	if #p == 3 then
		local x, y, z = tonumber(p[1]:match("^%s*(.-)%s*$")), tonumber(p[2]:match("^%s*(.-)%s*$")), tonumber(p[3]:match("^%s*(.-)%s*$"))
		if x and y and z then tpPos(x, y, z); return end
	end
	local found = findByName(raw)
	if found then
		coordBox.Text = string.format("%.1f, %.1f, %.1f", found.X, found.Y, found.Z)
		tpPos(found.X, found.Y, found.Z)
	end
end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size, scroll.Position = UDim2.new(1, -16, 1, -50), UDim2.fromOffset(8, 46)
scroll.BackgroundTransparency, scroll.ScrollBarThickness, scroll.CanvasSize, scroll.AutomaticCanvasSize = 1, 4, UDim2.fromOffset(0, 0), Enum.AutomaticSize.Y
scroll.Parent = frame
local layout = Instance.new("UIListLayout", scroll)
layout.Padding, layout.SortOrder = UDim.new(0, 6), Enum.SortOrder.LayoutOrder

local order = 0
local function nextOrd() order += 1; return order end

for _, pl in ipairs(PLANETS) do
	local b = Instance.new("TextButton")
	b.LayoutOrder, b.Size, b.BackgroundColor3, b.TextColor3 = nextOrd(), UDim2.new(1, 0, 0, 30), Color3.fromRGB(40, 56, 72), Color3.fromRGB(235, 240, 250)
	b.Font, b.TextSize, b.Text, b.BorderSizePixel = Enum.Font.GothamMedium, 12, "TP: " .. pl.name, 0
	b.Parent = scroll
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function()
		local pos = tpPlanet(pl)
		if pos then coordBox.Text = string.format("%.1f, %.1f, %.1f", pos.X, pos.Y, pos.Z) end
	end)
end
local rockBtn = Instance.new("TextButton")
rockBtn.LayoutOrder, rockBtn.Size, rockBtn.BackgroundColor3, rockBtn.TextColor3 = nextOrd(), UDim2.new(1, 0, 0, 30), Color3.fromRGB(40, 46, 58), Color3.fromRGB(240, 244, 250)
rockBtn.Font, rockBtn.TextSize, rockBtn.Text, rockBtn.BorderSizePixel = Enum.Font.GothamMedium, 12, "Rock: " .. ROCK_ORDER[rockIdx], 0
rockBtn.Parent = scroll
Instance.new("UICorner", rockBtn).CornerRadius = UDim.new(0, 6)
rockBtn.MouseButton1Click:Connect(function()
	rockIdx = (rockIdx % #ROCK_ORDER) + 1
	rockBtn.Text = "Rock: " .. ROCK_ORDER[rockIdx]
end)

local cntBox = Instance.new("TextBox")
cntBox.LayoutOrder, cntBox.Size, cntBox.BackgroundColor3, cntBox.TextColor3 = nextOrd(), UDim2.new(1, 0, 0, 28), Color3.fromRGB(34, 38, 46), Color3.fromRGB(245, 248, 255)
cntBox.Text, cntBox.ClearTextOnFocus, cntBox.Font, cntBox.TextSize, cntBox.BorderSizePixel = tostring(rockCount), false, Enum.Font.Code, 12, 0
cntBox.Parent = scroll
Instance.new("UICorner", cntBox).CornerRadius = UDim.new(0, 6)

local radBox = Instance.new("TextBox")
radBox.LayoutOrder, radBox.Size, radBox.BackgroundColor3, radBox.TextColor3 = nextOrd(), UDim2.new(1, 0, 0, 28), Color3.fromRGB(34, 38, 46), Color3.fromRGB(245, 248, 255)
radBox.Text, radBox.ClearTextOnFocus, radBox.Font, radBox.TextSize, radBox.BorderSizePixel = tostring(spawnRadius), false, Enum.Font.Code, 12, 0
radBox.Parent = scroll
Instance.new("UICorner", radBox).CornerRadius = UDim.new(0, 6)

local ancBtn = Instance.new("TextButton")
ancBtn.LayoutOrder, ancBtn.Size, ancBtn.BackgroundColor3, ancBtn.TextColor3 = nextOrd(), UDim2.new(1, 0, 0, 30), Color3.fromRGB(46, 125, 90), Color3.fromRGB(255, 255, 255)
ancBtn.Font, ancBtn.TextSize, ancBtn.Text, ancBtn.BorderSizePixel = Enum.Font.GothamBold, 12, "Anchored: ON", 0
ancBtn.Parent = scroll
Instance.new("UICorner", ancBtn).CornerRadius = UDim.new(0, 6)
ancBtn.MouseButton1Click:Connect(function()
	anchorRocks = not anchorRocks
	ancBtn.Text = anchorRocks and "Anchored: ON" or "Anchored: OFF"
	ancBtn.BackgroundColor3 = anchorRocks and Color3.fromRGB(46, 125, 90) or Color3.fromRGB(52, 58, 70)
end)

local spawnBtn = Instance.new("TextButton")
spawnBtn.LayoutOrder, spawnBtn.Size, spawnBtn.BackgroundColor3, spawnBtn.TextColor3 = nextOrd(), UDim2.new(1, 0, 0, 32), Color3.fromRGB(64, 110, 175), Color3.fromRGB(255, 255, 255)
spawnBtn.Font, spawnBtn.TextSize, spawnBtn.Text, spawnBtn.BorderSizePixel = Enum.Font.GothamBold, 12, "Spawn Rocks", 0
spawnBtn.Parent = scroll
Instance.new("UICorner", spawnBtn).CornerRadius = UDim.new(0, 6)
spawnBtn.MouseButton1Click:Connect(function()
	spawnRocks(math.clamp(tonumber(cntBox.Text) or rockCount, 1, 200), math.clamp(tonumber(radBox.Text) or spawnRadius, 5, 250), ROCK_ORDER[rockIdx], anchorRocks)
end)

local clrBtn = Instance.new("TextButton")
clrBtn.LayoutOrder, clrBtn.Size, clrBtn.BackgroundColor3, clrBtn.TextColor3 = nextOrd(), UDim2.new(1, 0, 0, 30), Color3.fromRGB(130, 52, 58), Color3.fromRGB(255, 255, 255)
clrBtn.Font, clrBtn.TextSize, clrBtn.Text, clrBtn.BorderSizePixel = Enum.Font.GothamBold, 12, "Clear Rocks", 0
clrBtn.Parent = scroll
Instance.new("UICorner", clrBtn).CornerRadius = UDim.new(0, 6)
clrBtn.MouseButton1Click:Connect(function()
	local f = Workspace:FindFirstChild("GeneratedRocks")
	if f then f:ClearAllChildren() end
end)

local function addToggle(label: string, fn: (boolean) -> ())
	local on = false
	local b = Instance.new("TextButton")
	b.LayoutOrder, b.Size, b.BackgroundColor3, b.TextColor3 = nextOrd(), UDim2.new(1, 0, 0, 32), Color3.fromRGB(34, 38, 46), Color3.fromRGB(235, 238, 245)
	b.Font, b.TextSize, b.Text, b.BorderSizePixel = Enum.Font.GothamMedium, 12, label .. ": OFF", 0
	b.Parent = scroll
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	b.MouseButton1Click:Connect(function()
		on = not on
		b.Text = label .. (on and ": ON" or ": OFF")
		TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = on and Color3.fromRGB(46, 125, 90) or Color3.fromRGB(34, 38, 46) }):Play()
		fn(on)
	end)
end

addToggle("Скорость (28)", function(on) local _, h = getCharParts(); if h then h.WalkSpeed = on and 28 or 16 end end)
addToggle("Прыжок (75)", function(on) local _, h = getCharParts(); if h then h.UseJumpPower = true; h.JumpPower = on and 75 or 50 end end)

local afkConn: RBXScriptConnection? = nil
addToggle("Anti-AFK", function(on)
	if afkConn then afkConn:Disconnect(); afkConn = nil end
	if on then
		afkConn = player.Idled:Connect(function()
			local c = Workspace.CurrentCamera
			if c then c.CFrame = c.CFrame * CFrame.Angles(0, math.rad(0.01), 0) end
		end)
	end
end)

local function setOpen(v: boolean)
	frame.Visible = v
	toggleBtn.Text = v and "Меню [ON]" or "Меню [OFF]"
end
toggleBtn.MouseButton1Click:Connect(function() setOpen(not frame.Visible) end)
UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.RightShift then setOpen(not frame.Visible) end
end)
