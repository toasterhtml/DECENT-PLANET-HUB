local REPO_RAW = "https://raw.githubusercontent.com/toasterhtml/DECENT-PLANET-HUB/refs/heads/main/"

local function fetchMainScriptSource()
	for _, fileName in ipairs({ "Script.lua", "script.lua" }) do
		local res = safeReq({ Url = REPO_RAW .. fileName .. "?t=" .. tostring(os.clock()), Method = "GET" })
		if res and type(res.Body) == "string" and #res.Body > 50 then
			return res.Body, fileName
		end
	end
	return nil, nil
end

local function ensureMainScriptLoaded()
	if type(_G.StartDecentPlanetScript) == "function" then
		return true
	end
	local src, usedName = fetchMainScriptSource()
	if not src then
		warn("[Boost] Failed to fetch Script.lua")
		return false
	end
	local fn, lErr = loadstring(src)
	if type(fn) ~= "function" then
		warn("[Boost] Compile error in " .. tostring(usedName) .. ": " .. tostring(lErr))
		return false
	end
	_G.StartDecentPlanetScript = function()
		local ok, rErr = pcall(fn)
		if not ok then
			warn("[Boost] Runtime error in Script.lua: " .. tostring(rErr))
		end
	end
	return true
end

ensureMainScriptLoaded()
local origVerifyKey = verifyKey
verifyKey = function(key)
	local ok = origVerifyKey(key)
	if ok == true then
		ensureMainScriptLoaded()
	end
	return ok
end

local env = (type(getgenv) == "function" and getgenv()) or _G
env.copyLink = copyLink
env.verifyKey = verifyKey
env.getFlag = getFlag
env.StartDecentPlanetScript = _G.StartDecentPlanetScript
