local BASE_URL = "https://raw.githubusercontent.com/toasterhtml/DECENT-PLANET-HUB/refs/heads/main/"

local function runRemote(fileName)
	local url = BASE_URL .. fileName
	local okFetch, src = pcall(function()
		return game:HttpGet(url)
	end)
	if not okFetch or type(src) ~= "string" or src == "" then
		warn("[Loader] Failed to fetch " .. fileName)
		return false
	end

	local fn, loadErr = loadstring(src)
	if type(fn) ~= "function" then
		warn("[Loader] Compile error in " .. fileName .. ": " .. tostring(loadErr))
		return false
	end

	local okRun, runErr = pcall(fn)
	if not okRun then
		warn("[Loader] Runtime error in " .. fileName .. ": " .. tostring(runErr))
		return false
	end

	return true
end

if runRemote("Boost.lua") then
	runRemote("KeyUI.lua")
end
