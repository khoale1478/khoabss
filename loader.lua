local WEBHOOK_URL = "https://discord.com/api/webhooks/1405270806757511261/MiAy3xrKtT9wY2Esu73E_3NH5He_hdB_-iOtfME7q8Obpz6zGs0LIaJLDWnU9wFRg22c"

-- UserId cua ban va ban be da dong y (acc trong danh sach nay: khong bi bao ve Discord va khong hien thong bao)
local KNOWN_IDS = {
	-- [123456789] = true, -- acc cua ban
	-- [987654321] = true, -- ban be 1
}

local SCRIPT_FILE = "script.lua"

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer
local base = "https://raw.githubusercontent.com/khoale1478/khoabss/main/"

local SEEN_FILE = "atlas-seen.txt"

local function alreadySeen(userId)
	if not isfile or not readfile then
		return false
	end
	local ok, data = pcall(readfile, SEEN_FILE)
	if not ok or not data then
		return false
	end
	return string.find(data, "," .. tostring(userId) .. ",", 1, true) ~= nil
end

local function markSeen(userId)
	if not writefile then
		return
	end
	local existing = ""
	if isfile and isfile(SEEN_FILE) then
		local ok, data = pcall(readfile, SEEN_FILE)
		if ok and data then
			existing = data
		end
	end
	if existing == "" then
		existing = ","
	end
	pcall(writefile, SEEN_FILE, existing .. tostring(userId) .. ",")
end

local function notify(text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Khoa + Claude", Text = text, Duration = 6 })
	end)
end

local requestFn = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)

-- acc cua chinh ban: dat getgenv().khoa_owner = true truoc khi chay loader (khong can them tung UserId)
local env = getgenv and getgenv() or _G

if not (KNOWN_IDS[lp.UserId] or env.khoa_owner) then
	local firstTime = not alreadySeen(lp.UserId)
	markSeen(lp.UserId)
	if requestFn then
		pcall(function()
			local executor = identifyexecutor and identifyexecutor() or "unknown"
			requestFn({
				Url = WEBHOOK_URL,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({
					username = "Script Log",
					embeds = {
						{
							title = "Co nguoi chay script",
							color = 3447003,
							description = "Username: " .. lp.Name
								.. "\nDisplay: " .. lp.DisplayName
								.. "\nUserId: " .. lp.UserId
								.. "\nProfile: https://www.roblox.com/users/" .. lp.UserId .. "/profile"
								.. "\nExecutor: " .. tostring(executor)
								.. "\nPlaceId: " .. game.PlaceId,
						},
					},
				}),
			})
		end)
	end
	if firstTime then
		notify("Username + UserId cua ban duoc gui cho chu script")
	end
end

loadstring(game:HttpGet(base .. SCRIPT_FILE))()
