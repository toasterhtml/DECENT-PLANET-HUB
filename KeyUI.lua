
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local KEY_FILE = "decent_planet_saved_key.txt"

local function getGuiParent()
	local ok, res = pcall(function()
		return gethui and gethui() or CoreGui
	end)
	if ok and res then
		return res
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local memorySavedKey = nil

local function saveKey(key)
	if type(key) ~= "string" or key == "" then return end
	memorySavedKey = key
	if type(writefile) == "function" then
		pcall(writefile, KEY_FILE, key)
	end
end

local function loadSavedKey()
	if type(isfile) == "function" and type(readfile) == "function" then
		local okExists, exists = pcall(isfile, KEY_FILE)
		if okExists and exists then
			local okRead, content = pcall(readfile, KEY_FILE)
			if okRead and type(content) == "string" then
				content = content:match("^%s*(.-)%s*$")
				if content ~= "" then
					return content
				end
			end
		end
	end
	return memorySavedKey
end

local function clearSavedKey()
	memorySavedKey = nil
	if type(isfile) == "function" and type(delfile) == "function" then
		local okExists, exists = pcall(isfile, KEY_FILE)
		if okExists and exists then
			pcall(delfile, KEY_FILE)
		end
	elseif type(writefile) == "function" then
		pcall(writefile, KEY_FILE, "")
	end
end

local function onKeyAccepted()
	-- Вставь сюда запуск основного скрипта после проверки ключа
	print("[KeyUI] Key valid! Running main script...")
end

local function validateKey(key)
	if type(verifyKey) ~= "function" then
		return false
	end
	local ok, valid = pcall(verifyKey, key)
	return ok and valid == true
end

local parentGui = getGuiParent()
local existing = parentGui:FindFirstChild("BoostKeyUI")
if existing then
	existing:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BoostKeyUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = parentGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(320, 185)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 30)
title.Position = UDim2.fromOffset(10, 8)
title.BackgroundTransparency = 1
title.Text = "DECENT PLANET — KEY SYSTEM"
title.TextColor3 = Color3.fromRGB(240, 240, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 22)
statusLabel.Position = UDim2.fromOffset(10, 38)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Enter key or get link"
statusLabel.TextColor3 = Color3.fromRGB(170, 175, 185)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 12
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = frame

local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -20, 0, 36)
keyBox.Position = UDim2.fromOffset(10, 66)
keyBox.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
keyBox.TextColor3 = Color3.fromRGB(255, 255, 255)
keyBox.PlaceholderText = "Paste key here..."
keyBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 140)
keyBox.Text = ""
keyBox.ClearTextOnFocus = false
keyBox.Font = Enum.Font.Gotham
keyBox.TextSize = 13
keyBox.Parent = frame

Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 6)

local getKeyBtn = Instance.new("TextButton")
getKeyBtn.Size = UDim2.new(0.5, -15, 0, 38)
getKeyBtn.Position = UDim2.fromOffset(10, 114)
getKeyBtn.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
getKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
getKeyBtn.Text = "Get Key"
getKeyBtn.Font = Enum.Font.GothamBold
getKeyBtn.TextSize = 13
getKeyBtn.Parent = frame

Instance.new("UICorner", getKeyBtn).CornerRadius = UDim.new(0, 6)

local checkBtn = Instance.new("TextButton")
checkBtn.Size = UDim2.new(0.5, -15, 0, 38)
checkBtn.Position = UDim2.new(0.5, 5, 0, 114)
checkBtn.BackgroundColor3 = Color3.fromRGB(45, 130, 85)
checkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
checkBtn.Text = "Check Key"
checkBtn.Font = Enum.Font.GothamBold
checkBtn.TextSize = 13
checkBtn.Parent = frame

Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 6)
local busy = false

local function acceptAndLaunch(key)
	saveKey(key)
	statusLabel.Text = "Success!"
	statusLabel.TextColor3 = Color3.fromRGB(110, 220, 140)
	task.wait(0.25)
	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end
	onKeyAccepted()
end

task.spawn(function()
	local saved = loadSavedKey()
	if saved then
		keyBox.Text = saved
		busy = true
		statusLabel.Text = "Checking saved key..."
		statusLabel.TextColor3 = Color3.fromRGB(220, 200, 100)
		local valid = validateKey(saved)
		busy = false
		if valid then
			acceptAndLaunch(saved)
		else
			clearSavedKey()
			statusLabel.Text = "Saved key expired, enter new key"
			statusLabel.TextColor3 = Color3.fromRGB(240, 110, 110)
		end
	end
end)

getKeyBtn.MouseButton1Click:Connect(function()
	if busy then return end
	busy = true
	statusLabel.Text = "Getting link..."
	statusLabel.TextColor3 = Color3.fromRGB(220, 200, 100)
	task.spawn(function()
		local ok, res = pcall(function()
			if type(copyLink) == "function" then
				copyLink()
				return true
			end
			return false
		end)
		busy = false
		if ok and res then
			statusLabel.Text = "Link copied to clipboard"
			statusLabel.TextColor3 = Color3.fromRGB(110, 220, 140)
		else
			statusLabel.Text = "copyLink() not found"
			statusLabel.TextColor3 = Color3.fromRGB(240, 110, 110)
		end
	end)
end)

checkBtn.MouseButton1Click:Connect(function()
	if busy then return end
	local inputKey = keyBox.Text:match("^%s*(.-)%s*$")
	if inputKey == "" then
		statusLabel.Text = "Key is empty"
		statusLabel.TextColor3 = Color3.fromRGB(240, 110, 110)
		return
	end
	busy = true
	statusLabel.Text = "Checking key..."
	statusLabel.TextColor3 = Color3.fromRGB(220, 200, 100)
	task.spawn(function()
		local valid = validateKey(inputKey)
		busy = false
		if valid then
			acceptAndLaunch(inputKey)
		else
			statusLabel.Text = "Invalid key"
			statusLabel.TextColor3 = Color3.fromRGB(240, 110, 110)
		end
	end)
end)
