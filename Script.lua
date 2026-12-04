local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local PLANETS_DATA = {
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
local function findInWorkspace(bodyName)
	local query = string.lower(tostring(bodyName or ""))
	if query == "" then return nil end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if string.find(string.lower(obj.Name), query, 1, true) then
			if obj:IsA("BasePart") then
				return obj.Position + Vector3.new(0, (obj.Size.Y * 0.5) + 8, 0)
			elseif obj:IsA("Model") then
				return obj:GetPivot().Position + Vector3.new(0, 8, 0)
			end
		end
	end
	return nil
end

local function teleportToPlanet(entry)
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not entry then return false end

	if type(entry.x) == "number" and type(entry.y) == "number" and type(entry.z) == "number" then
		root.CFrame = CFrame.new(entry.x, entry.y + 8, entry.z)
		return true
	end

	local foundPos = findInWorkspace(entry.name)
	if foundPos then
		root.CFrame = CFrame.new(foundPos)
		return true
	end

	warn("[DecentPlanet] No coords or workspace part for: " .. tostring(entry.name))
	return false
end
local rockGenActive = false
local rockGenThread = nil

local function setRockGenerator(enabled, interval, limit)
	rockGenActive = enabled == true
	local delaySec = tonumber(interval) or 1.5
	local maxRocks = tonumber(limit) or 20

	if not rockGenActive then
		rockGenThread = nil
		return
	end
	if rockGenThread then return end

	local folder = workspace:FindFirstChild("PlanetRocks") or Instance.new("Folder")
	folder.Name = "PlanetRocks"
	folder.Parent = workspace

	rockGenThread = task.spawn(function()
		while rockGenActive do
			task.wait(delaySec)
			if not rockGenActive then break end

			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local items = folder:GetChildren()
				if #items >= maxRocks then
					items[1]:Destroy()
				end

				local rock = Instance.new("Part")
				rock.Name = "RockNode"
				rock.Shape = Enum.PartType.Ball
				rock.Size = Vector3.new(4, 4, 4)
				rock.Material = Enum.Material.Rock
				rock.Color = Color3.fromRGB(120, 120, 130)
				rock.CFrame = CFrame.new(root.Position + Vector3.new(
					math.random(-15, 15), 2, math.random(-15, 15)
				))
				rock.Parent = folder
			end
		end
	end)
end
local function getGuiRoot()
	local ok, ui = pcall(function() return gethui and gethui() or CoreGui end)
	return (ok and ui) or LocalPlayer:WaitForChild("PlayerGui")
end

local rootGui = getGuiRoot()
if rootGui:FindFirstChild("DecentPlanetHubUI") then rootGui.DecentPlanetHubUI:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "DecentPlanetHubUI"
gui.ResetOnSpawn = false
gui.Parent = rootGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(260, 300)
main.Position = UDim2.new(0, 18, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

local rockBtn = Instance.new("TextButton")
rockBtn.Size = UDim2.new(1, -16, 0, 30)
rockBtn.Position = UDim2.fromOffset(8, 8)
rockBtn.BackgroundColor3 = Color3.fromRGB(45, 120, 85)
rockBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
rockBtn.Text = "Rocks Generator: OFF"
rockBtn.Font = Enum.Font.GothamBold
rockBtn.TextSize = 12
rockBtn.Parent = main
Instance.new("UICorner", rockBtn).CornerRadius = UDim.new(0, 6)

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -16, 0, 28)
searchBox.Position = UDim2.fromOffset(8, 44)
searchBox.BackgroundColor3 = Color3.fromRGB(36, 40, 52)
searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
searchBox.PlaceholderText = "Search planet or moon..."
searchBox.Text = ""
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.Parent = main
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 6)

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -16, 1, -86)
list.Position = UDim2.fromOffset(8, 78)
list.BackgroundColor3 = Color3.fromRGB(30, 34, 44)
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.Parent = main
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 6)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.Parent = list

local function renderPlanets(filterText)
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local needle = string.lower(tostring(filterText or ""))
	local count = 0
	for _, item in ipairs(PLANETS_DATA) do
		if needle == "" or string.find(string.lower(item.name), needle, 1, true) then
			count += 1
			local hasCoords = type(item.x) == "number"
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -8, 0, 28)
			btn.BackgroundColor3 = hasCoords and Color3.fromRGB(45, 105, 145) or Color3.fromRGB(46, 66, 105)
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			btn.Text = hasCoords and (item.name .. " [XYZ]") or item.name
			btn.Font = Enum.Font.GothamSemibold
			btn.TextSize = 11
			btn.Parent = list
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
			btn.MouseButton1Click:Connect(function()
				teleportToPlanet(item)
			end)
		end
	end

	list.CanvasSize = UDim2.fromOffset(0, count * 32)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	renderPlanets(searchBox.Text)
end)

local rocksOn = false
rockBtn.MouseButton1Click:Connect(function()
	rocksOn = not rocksOn
	setRockGenerator(rocksOn, 1.5, 20)
	rockBtn.Text = rocksOn and "Rocks Generator: ON" or "Rocks Generator: OFF"
end)

renderPlanets("")
