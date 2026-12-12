-- Nexus Panel v24 - Blox Fruits
-- Giao dien theo ban Blox Fruits Control Panel (Sea 1): sidebar + tab
-- Ghi lai TOAN BO: moi lenh remote, moi nut bam, moi phim, gui Discord dinh ky
-- Tu dong nhap toan bo giftcode (x2 EXP...) khi chay + bao ket qua Discord
-- Auto farm / auto nhiem vu / ESP / di chuyen / dump full / bao cao Discord
-- Bam icon N de dong/mo panel.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local WEBHOOK_URL = "https://discord.com/api/webhooks/1580896170971238430/uo6zuH617S56jPHHogh8887pp90agOa7prWoBhozRmYCQ8r9IIsp47rJa9A9IehnuaF9"
local MAX_ROWS = 600

local REMOTE_DESC = {
	CommF_ = "RemoteFunction chinh: nhan nhiem vu, mua trai, nang chi so",
	CommE = "RemoteEvent chinh: su kien game",
	Redeem = "Nhap giftcode",
	QuestUpdate = "Cap nhat tien do nhiem vu",
}

local ROOT_NAMES = {
	"Workspace", "ReplicatedStorage", "ReplicatedFirst", "Players",
	"StarterGui", "StarterPack", "StarterPlayer", "Lighting",
	"Teams", "SoundService", "Chat", "TextChatService",
}
local roots = {}
for _, name in ipairs(ROOT_NAMES) do
	local ok, svc = pcall(function()
		return game:GetService(name)
	end)
	if ok and svc then
		table.insert(roots, svc)
	end
end

-- Trang thai tinh nang
local autoFarm = false
local autoQuest = true
local autoReport = true
local recordAll = true
local autoRedeem = true
local fastAttack = true
local bringMobs = false
local farmBosses = false
local weaponCategory = "Melee"
local hoverDist = 4.5
local attackDelay = 0
local panelFrame = nil
local tweenSpeed = 220
local autoHaki = false
local autoKen = false
local autoStats = false
local selectedStat = "Melee"
local walkSpeedOn = false
local walkSpeedVal = 32
local jumpPowerOn = false
local jumpPowerVal = 75
local infJump = false
local noclip = false
local flyOn = false
local flySpeed = 80
local espPlayer = false
local espFruit = false
local espChest = false
local espBoss = false
local autoChests = false
local autoGrabFruit = false
local autoStoreFruit = false
local antiAfk = true
local suppressCapture = false
local capturedHitHash = nil
local farmStatus = "Tắt"
local lastQuestTry = 0

----------------------------------------------------------------------
-- Song ngu Anh / Viet
----------------------------------------------------------------------

local lang = "vi"
local EN_MAP = {
	["Chiến đấu"] = "Combat",
	["Di chuyển"] = "Movement",
	["Hiển thị"] = "Visuals",
	["Thế giới / Farm"] = "World / Farm",
	["Tiện ích"] = "Misc",
	["Nhân vật"] = "Character",
	["Quái vật"] = "Enemies",
	["Người chơi"] = "Players",
	["Dịch chuyển"] = "Teleport",
	["Tự farm quái"] = "Auto Farm Enemies",
	["Tự nhận nhiệm vụ (Sea 1)"] = "Auto Quest (Sea 1 Level)",
	["Ưu tiên đánh Boss"] = "Prioritize Bosses",
	["Đánh nhanh (Net Remote)"] = "Fast Attack (Net Remote)",
	["Kéo quái lại gần"] = "Bring Nearby Mobs",
	["Loại vũ khí"] = "Weapon Category",
	["Độ cao trên đầu địch"] = "Hover Height Above Enemy",
	["Tốc độ bay"] = "Tween Speed",
	["Tốc độ đánh (ms)"] = "Attack Speed (ms)",
	["Tự bật Buso Haki (cần mở khóa)"] = "Auto Buso Haki (unlock required)",
	["Tự bật Ken (cần mở khóa)"] = "Auto Ken (unlock required)",
	["Tự cộng điểm chỉ số"] = "Auto Allocate Stats",
	["Chỉ số ưu tiên"] = "Target Stat",
	["Trạng thái farm"] = "Farm Status",
	["Tốc độ chạy tùy chỉnh"] = "Custom WalkSpeed",
	["Tốc độ chạy"] = "WalkSpeed",
	["Lực nhảy tùy chỉnh"] = "Custom JumpPower",
	["Lực nhảy"] = "JumpPower",
	["Nhảy vô hạn"] = "Infinite Jump",
	["Xuyên tường"] = "Noclip",
	["Bay (Fly)"] = "Fly",
	["Tốc độ Fly"] = "Fly Speed",
	["ESP người chơi"] = "Player ESP",
	["ESP trái ác quỷ"] = "Fruit ESP",
	["ESP rương"] = "Chest ESP",
	["ESP Boss"] = "Boss ESP",
	["Tăng FPS (giảm đồ họa)"] = "FPS Boost (Low Graphics)",
	["Tự nhặt rương"] = "Auto Collect Chests",
	["Tự nhặt trái rơi"] = "Auto Grab Spawned Fruits",
	["Tự cất trái vào kho"] = "Auto Store Fruits",
	["Mua trái ngẫu nhiên (Gacha)"] = "Buy Random Fruit (Gacha)",
	["Mở shop trái ác quỷ"] = "Open Devil Fruit Shop",
	["Tự động nhập giftcode khi chạy"] = "Auto redeem giftcodes on start",
	["Nhập toàn bộ giftcode"] = "Redeem All Giftcodes",
	["Ghi lại + báo cáo Discord"] = "Recording + Discord report",
	["Ghi lại mọi thứ (lệnh/nút/phím)"] = "Record everything (commands/buttons/keys)",
	["Gửi nhật ký lên Discord ngay"] = "Send log to Discord now",
	["Tự gửi báo cáo Discord"] = "Auto Discord report",
	["Gửi báo cáo ngay"] = "Send report now",
	["Dump dữ liệu"] = "Data dump",
	["Xuất toàn bộ ra 1 file (nexus_dump.txt)"] = "Export all to 1 file (nexus_dump.txt)",
	["Gửi dump lên Discord"] = "Send dump to Discord",
	["Vào lại server này"] = "Rejoin Current Server",
	["Đổi server (Public)"] = "Server Hop (Public)",
	["Tìm kiếm..."] = "Search...",
}

local function tr(text)
	if lang == "en" and EN_MAP[text] then
		return EN_MAP[text]
	end
	return text
end

local function L(vi, en)
	return lang == "en" and en or vi
end

local langRegistry = {}

local function regLang(obj, viText, suffixFn, prop)
	table.insert(langRegistry, {
		obj = obj, vi = viText, suffixFn = suffixFn, prop = prop or "Text",
	})
	obj[prop or "Text"] = tr(viText) .. (suffixFn and suffixFn() or "")
end

local function setLanguage(newLang)
	lang = newLang
	for _, item in ipairs(langRegistry) do
		if item.obj and item.obj.Parent then
			item.obj[item.prop] = tr(item.vi)
				.. (item.suffixFn and item.suffixFn() or "")
		end
	end
end


----------------------------------------------------------------------
-- HTTP + Discord
----------------------------------------------------------------------

local function httpRequest(opts)
	local req = (syn and syn.request) or (http and http.request) or http_request or request
	if not req then
		return nil, "executor khong co ham request"
	end
	local ok, res = pcall(req, opts)
	if ok then
		return res
	end
	return nil, tostring(res)
end

local function jsonEscape(s)
	s = string.gsub(s, "\\", "\\\\")
	s = string.gsub(s, '"', '\\"')
	s = string.gsub(s, "\n", "\\n")
	return s
end

local function sendDiscord(content)
	task.spawn(function()
		httpRequest({
			Url = WEBHOOK_URL,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = '{"content":"' .. jsonEscape(content) .. '"}',
		})
	end)
end

----------------------------------------------------------------------
-- Ghi lai toan bo: lenh remote, nut bam, phim, trang bi
----------------------------------------------------------------------

local logBuffer = {}
local logIndex = {}
local sessionLog = {}

local function record(text)
	if not recordAll then
		return
	end
	local entry = logIndex[text]
	if entry then
		entry.count = entry.count + 1
	else
		if #logBuffer >= 500 then
			local old = table.remove(logBuffer, 1)
			logIndex[old.text] = nil
		end
		entry = { text = text, count = 1 }
		logIndex[text] = entry
		table.insert(logBuffer, entry)
	end
end

local function flushLog(reason)
	if #logBuffer == 0 then
		return
	end
	local lines = { "Nexus Panel - nhat ky (" .. reason .. ") "
		.. os.date("%H:%M:%S") }
	for _, entry in ipairs(logBuffer) do
		local line = entry.text
		if entry.count > 1 then
			line = line .. " (x" .. entry.count .. ")"
		end
		table.insert(lines, line)
		table.insert(sessionLog, os.date("%H:%M:%S") .. " " .. line)
	end
	logBuffer = {}
	logIndex = {}
	-- Gui Discord, cat nho duoi 1900 ky tu
	local chunk = ""
	for _, line in ipairs(lines) do
		if #chunk + #line + 1 > 1900 then
			sendDiscord(chunk)
			chunk = line
		else
			chunk = chunk == "" and line or (chunk .. "\n" .. line)
		end
	end
	if chunk ~= "" then
		sendDiscord(chunk)
	end
	-- Ghi file log trong may
	pcall(function()
		writefile("nexus_log.txt", table.concat(sessionLog, "\n"))
	end)
end

task.spawn(function()
	while true do
		task.wait(60)
		flushLog("tu dong")
	end
end)

local function serialize(v, depth)
	local t = typeof(v)
	if t == "Instance" then
		return "game." .. v:GetFullName()
	end
	if t == "table" then
		if depth > 1 then
			return "{...}"
		end
		local parts = {}
		for k, val in pairs(v) do
			table.insert(parts, tostring(k) .. "=" .. serialize(val, depth + 1))
			if #parts >= 8 then
				break
			end
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	end
	return tostring(v)
end

local function argsText(...)
	local parts = {}
	for i = 1, select("#", ...) do
		table.insert(parts, serialize(select(i, ...), 0))
	end
	return table.concat(parts, ", ")
end

-- Bat moi lenh remote game gui len server (loc bo lenh rac telemetry)
local NOISE_REMOTES = {
	InputTelemetry = true, OnAnalyticsUpdate = true,
	OnAnalyticsActivity = true, DelayedRequestFunction = true,
	GetProfileBackgroundList = true, GetSetting = true,
	GetIsComingSoon = true, GetUpdates = true,
	MissingLocalization = true, xisd = true, Location = true,
	CheckTeleportGlitchFix = true, RobloxAnalytics = true,
}
pcall(function()
	local mt = getrawmetatable(game)
	local oldNamecall = mt.__namecall
	setreadonly(mt, false)
	mt.__namecall = newcclosure(function(self, ...)
		local method = getnamecallmethod()
		if not suppressCapture and method == "FireServer"
			and self.Name == "RE/RegisterHit" then
			local a = { ... }
			if type(a[4]) == "string" then
				capturedHitHash = a[4]
			end
		end
		if recordAll and not suppressCapture
			and (method == "InvokeServer" or method == "FireServer")
			and not NOISE_REMOTES[self.Name]
			and (self:IsA("RemoteFunction") or self:IsA("RemoteEvent")
				or self:IsA("UnreliableRemoteEvent")) then
			record("game." .. self:GetFullName() .. ":" .. method
				.. "(" .. argsText(...) .. ")")
		end
		return oldNamecall(self, ...)
	end)
	setreadonly(mt, true)
end)

-- Ghi lai nut bam tren giao dien game + phim
UserInputService.InputBegan:Connect(function(input, processed)
	if not recordAll then
		return
	end
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if pg then
			local ok, objs = pcall(function()
				return pg:GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)
			end)
			if ok and objs then
				for _, obj in ipairs(objs) do
					if obj:IsA("GuiButton")
						and not string.find(obj:GetFullName(), "NexusBloxPanel") then
						record("Bam nut: game." .. obj:GetFullName())
						break
					end
				end
			end
		end
	elseif input.KeyCode ~= Enum.KeyCode.Unknown then
		record("Phim: " .. input.KeyCode.Name)
	end
end)

local function hookCharacter(char)
	char.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			record("Cam vu khi: " .. child.Name)
		end
	end)
end
if LocalPlayer.Character then
	hookCharacter(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(hookCharacter)

----------------------------------------------------------------------
-- Du lieu nhan vat + nhiem vu
----------------------------------------------------------------------

local function myRoot()
	local char = LocalPlayer.Character
	if char then
		return char:FindFirstChild("HumanoidRootPart")
	end
	return nil
end

local function myHumanoid()
	local char = LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function dataOf(player)
	return player:FindFirstChild("Data")
end

local function dataValue(player, name)
	local data = dataOf(player)
	local v = data and data:FindFirstChild(name)
	if v then
		return v.Value
	end
	return nil
end

local QUEST_TABLE = {
	{ 1, "BanditQuest1", "Bandit", 1, "Pirate", Vector3.new(1059, 16, 1550) },
	{ 10, "JungleQuest", "Monkey", 1, "Jungle", Vector3.new(-1598, 36, 153) },
	{ 15, "JungleQuest", "Gorilla", 2, "Jungle", Vector3.new(-1598, 36, 153) },
	{ 30, "BuggyQuest1", "Pirate", 1, "Town", Vector3.new(-1141, 4, 3828) },
	{ 40, "BuggyQuest1", "Brute", 2, "Town", Vector3.new(-1141, 4, 3828) },
	{ 60, "DesertQuest", "Desert Bandit", 1, "Desert", Vector3.new(894, 6, 4392) },
	{ 75, "DesertQuest", "Desert Officer", 2, "Desert", Vector3.new(894, 6, 4392) },
	{ 90, "SnowQuest", "Snow Bandit", 1, "Ice", Vector3.new(1389, 88, -1298) },
	{ 100, "SnowQuest", "Snowman", 2, "Ice", Vector3.new(1389, 88, -1298) },
	{ 120, "MarineQuest2", "Chief Petty Officer", 1, "MarineBase", Vector3.new(-5039, 27, 4324) },
	{ 150, "SkyQuest", "Sky Bandit", 1, "Sky", Vector3.new(-4839, 717, -2619) },
	{ 175, "SkyQuest", "Dark Master", 2, "Sky", Vector3.new(-4839, 717, -2619) },
	{ 190, "PrisonerQuest", "Prisoner", 1, "Prison", Vector3.new(5308, 1, 475) },
	{ 210, "PrisonerQuest", "Dangerous Prisoner", 2, "Prison", Vector3.new(5308, 1, 475) },
	{ 250, "ColosseumQuest", "Toga Warrior", 1, "Colosseum", Vector3.new(-1580, 7, -2986) },
	{ 275, "ColosseumQuest", "Gladiator", 2, "Colosseum", Vector3.new(-1580, 7, -2986) },
	{ 300, "MagmaQuest", "Military Soldier", 1, "Magma", Vector3.new(-5313, 12, 8515) },
	{ 325, "MagmaQuest", "Military Spy", 2, "Magma", Vector3.new(-5313, 12, 8515) },
	{ 375, "FishmanQuest", "Fishman Warrior", 1, "Fishmen", Vector3.new(61122, 18, 1569) },
	{ 400, "FishmanQuest", "Fishman Commando", 2, "Fishmen", Vector3.new(61122, 18, 1569) },
	{ 450, "SkyExp1Quest", "God's Guard", 1, "SkyArea2", Vector3.new(-4721, 843, -1949) },
	{ 475, "SkyExp1Quest", "Shanda", 2, "SkyArea2", Vector3.new(-7859, 5544, -381) },
	{ 525, "SkyExp2Quest", "Royal Squad", 1, "SkyArea2", Vector3.new(-7906, 5634, -1411) },
	{ 550, "SkyExp2Quest", "Royal Soldier", 2, "SkyArea2", Vector3.new(-7906, 5634, -1411) },
	{ 625, "FountainQuest", "Galley Pirate", 1, "Fountain", Vector3.new(5259, 37, 4050) },
	{ 650, "FountainQuest", "Galley Captain", 2, "Fountain", Vector3.new(5259, 37, 4050) },
}

local QUEST_NPC = {
	MarineQuest = "Marine Leader",
	JungleQuest = "Adventurer",
	PirateQuest = "Pirate Recruiter",
}

local SEA1_BOSSES = {
	["The Gorilla King"] = true, ["Bobby"] = true, ["Yeti"] = true,
	["Mob Leader"] = true, ["Vice Admiral"] = true, ["Warden"] = true,
	["Chief Warden"] = true, ["Swan"] = true, ["Magma Admiral"] = true,
	["Fishman Lord"] = true, ["Wysper"] = true, ["Thunder God"] = true,
	["Cyborg"] = true, ["Greybeard"] = true, ["The Saw"] = true,
}

local function questForLevel(level)
	if level < 10 and LocalPlayer.Team and LocalPlayer.Team.Name == "Marines" then
		return { 1, "MarineQuest", "Trainee", 1, "MarineStart", Vector3.new(-2573, 7, 2046) }
	end
	local best = QUEST_TABLE[1]
	for _, q in ipairs(QUEST_TABLE) do
		if level >= q[1] then
			best = q
		end
	end
	return best
end

local function commF()
	local rs = game:GetService("ReplicatedStorage")
	local remotes = rs:FindFirstChild("Remotes")
	return remotes and (remotes:FindFirstChild("CommF")
		or remotes:FindFirstChild("CommF_"))
end

local function invokeCommF(...)
	local cf = commF()
	if not cf then
		return nil
	end
	suppressCapture = true
	local ok, res = pcall(cf.InvokeServer, cf, ...)
	suppressCapture = false
	if ok then
		return res
	end
	return nil
end

local function fireCommE(...)
	local rs = game:GetService("ReplicatedStorage")
	local remotes = rs:FindFirstChild("Remotes")
	local ce = remotes and remotes:FindFirstChild("CommE")
	if ce then
		suppressCapture = true
		pcall(ce.FireServer, ce, ...)
		suppressCapture = false
	end
end

local questCacheText = nil
local questCacheTime = 0

-- Nhan dien nhiem vu qua khung theo doi tren man hinh:
-- nhan dang "Danh bai 5 Nguoi Tap Su (0/5)" / "Defeat 5 Trainee (0/5)"
local function questTitle()
	if os.clock() - questCacheTime < 1 then
		return questCacheText
	end
	questCacheTime = os.clock()
	questCacheText = nil
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then
		return nil
	end
	for _, obj in ipairs(pg:GetDescendants()) do
		if obj:IsA("TextLabel") and obj.Visible and obj.Text ~= ""
			and not string.find(obj:GetFullName(), "NexusBloxPanel") then
			local cur, total = string.match(obj.Text, "%((%d+)/(%d+)%)")
			-- Chi nhan nhiem vu that: mau so nho (0/5, 0/8...),
			-- loai nhan chon title dang (45/162)
			if cur and total and tonumber(total) <= 30
				and not string.find(string.lower(obj.Text), "title") then
				questCacheText = obj.Text
				break
			end
		end
	end
	return questCacheText
end

local function questActive()
	return questTitle() ~= nil
end

local function questInGameText()
	local title = questTitle()
	if title then
		return title
	end
	return "chua nhan"
end

----------------------------------------------------------------------
-- Dich chuyen + danh quai
----------------------------------------------------------------------

local isTweening = false
local teleportTarget = nil

-- Di chuyen tung buoc nho, khong neo nhan vat: tranh bi server
-- keo nguoc ve cho cu (rubber-band) nhu tween neo truoc day.
local function teleportTo(targetCFrame, force)
	local hrp = myRoot()
	if not hrp then
		return
	end
	local dest = targetCFrame + Vector3.new(0, 5, 0)
	if (hrp.Position - dest.Position).Magnitude < 40 then
		teleportTarget = nil
		hrp.CFrame = dest
		return
	end
	teleportTarget = dest
	if isTweening then
		return
	end
	isTweening = true
	task.spawn(function()
		while teleportTarget do
			local root = myRoot()
			if not root then
				break
			end
			root.Anchored = false
			local delta = teleportTarget.Position - root.Position
			local dist = delta.Magnitude
			if dist < 8 then
				root.CFrame = teleportTarget
				teleportTarget = nil
				break
			end
			local step = math.min(dist, math.max(tweenSpeed, 50) / 60)
			local newPos = root.Position + delta.Unit * step
			if dist > 60 then
				local cruiseY = math.max(root.Position.Y, teleportTarget.Position.Y) + 15
				if newPos.Y < cruiseY then
					newPos = Vector3.new(newPos.X,
						math.min(cruiseY, newPos.Y + step), newPos.Z)
				end
			end
			local flatDir = Vector3.new(delta.X, 0, delta.Z)
			if flatDir.Magnitude > 0.5 then
				root.CFrame = CFrame.lookAt(newPos, newPos + flatDir.Unit)
			else
				root.CFrame = CFrame.new(newPos)
					* (root.CFrame - root.CFrame.Position)
			end
			root.AssemblyLinearVelocity = Vector3.zero
			RunService.Heartbeat:Wait()
		end
		isTweening = false
	end)
end

local function modelCFrame(model)
	if model.PrimaryPart then
		return model.PrimaryPart.CFrame
	end
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if hrp then
		return hrp.CFrame
	end
	local part = model:FindFirstChildWhichIsA("BasePart", true)
	if part then
		return part.CFrame
	end
	return nil
end

local function equipTool()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local equipped = char:FindFirstChildOfClass("Tool")
	if equipped and equipped.ToolTip == weaponCategory then
		return equipped
	end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not backpack or not hum then
		return equipped
	end
	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") and (item.ToolTip == weaponCategory
			or string.find(string.lower(item.Name), string.lower(weaponCategory))) then
			hum:EquipTool(item)
			return item
		end
	end
	if equipped then
		return equipped
	end
	local tool = backpack:FindFirstChild("Combat")
		or backpack:FindFirstChildOfClass("Tool")
	if tool then
		hum:EquipTool(tool)
		return tool
	end
	return nil
end

local comboIndex = 0
local currentTarget = nil

-- Danh lien tuc kieu script tren mang: tap lien tuc + ban
-- RegisterAttack/RegisterHit theo combo 1-4, lap moi 0.08 giay
-- khi co muc tieu, thay vi tap mot lan moi buoc farm.
local function attackOnce(tool, mob)
	-- Truyen thang lenh danh qua remote, khong thao tac man hinh.
	if tool then
		pcall(function()
			tool:Activate()
		end)
	end
	if fastAttack and mob then
		local rs = game:GetService("ReplicatedStorage")
		local modules = rs:FindFirstChild("Modules")
		local net = modules and modules:FindFirstChild("Net")
		local regAttack = net and net:FindFirstChild("RE/RegisterAttack")
		local regHit = net and net:FindFirstChild("RE/RegisterHit")
		local hitPart = mob:FindFirstChild("Head")
			or mob:FindFirstChild("HumanoidRootPart")
		if regAttack and regHit and hitPart then
			local hitList = {}
			local folder = Workspace:FindFirstChild("Enemies")
			if folder then
				for _, m in ipairs(folder:GetChildren()) do
					local mHrp = m:FindFirstChild("HumanoidRootPart")
					local mHum = m:FindFirstChildOfClass("Humanoid")
					if mHrp and mHum and mHum.Health > 0
						and (mHrp.Position - hitPart.Position).Magnitude <= 35 then
						table.insert(hitList, { m, mHrp })
					end
				end
			end
			suppressCapture = true
			comboIndex = (comboIndex % 4) + 1
			pcall(regAttack.FireServer, regAttack, 0.5, comboIndex)
			if capturedHitHash then
				pcall(regHit.FireServer, regHit, hitPart, hitList, nil, capturedHitHash)
				for _, entry in ipairs(hitList) do
					if entry[2] ~= hitPart then
						pcall(regHit.FireServer, regHit, entry[2], hitList, nil, capturedHitHash)
					end
				end
			else
				pcall(regHit.FireServer, regHit, hitPart, hitList)
			end
			suppressCapture = false
		end
	end
end

-- Giu nhan vat lo lung tren dau dich moi frame, khong roi xuong
-- giua chum quai bi danh chet truoc khi farm xong.
RunService.Heartbeat:Connect(function(dt)
	if not autoFarm or not currentTarget or not currentTarget.Parent then
		return
	end
	local hrp = myRoot()
	local mHrp = currentTarget:FindFirstChild("HumanoidRootPart")
	local hum = currentTarget:FindFirstChildOfClass("Humanoid")
	if hrp and mHrp and hum and hum.Health > 0 then
		-- Tat trang thai boi/vat ly cua nhan vat khi farm, tranh ket nuoc
		local myHum = LocalPlayer.Character
			and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if myHum and myHum:GetState() == Enum.HumanoidStateType.Swimming then
			myHum:ChangeState(Enum.HumanoidStateType.Physics)
		end
		local above = mHrp.Position + Vector3.new(0, hoverDist, 0)
		if (above - hrp.Position).Magnitude > 25 then
			above = above + Vector3.new(0, 15, 0)
		end
		local dist = (above - hrp.Position).Magnitude
		local pos
		if dist <= 6 then
			pos = mHrp.Position + Vector3.new(0, hoverDist, 0)
		else
			local step = math.min(dist, tweenSpeed * dt)
			pos = hrp.Position + (above - hrp.Position).Unit * step
		end
		-- Giu than thang dung, chi quay ngang ve phia dich
		-- (lookAt thang xuong lam nhan vat nam ngang)
		local flat = Vector3.new(mHrp.Position.X, pos.Y, mHrp.Position.Z)
		if (flat - pos).Magnitude > 0.5 then
			hrp.CFrame = CFrame.lookAt(pos, flat)
		else
			hrp.CFrame = CFrame.new(pos) * (hrp.CFrame - hrp.CFrame.Position)
		end
		hrp.AssemblyLinearVelocity = Vector3.zero
	end
end)

task.spawn(function()
	while true do
		local mob = currentTarget
		if autoFarm and mob and mob.Parent then
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local hrp = myRoot()
			local mHrp = mob:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and hrp and mHrp
				and (mHrp.Position - hrp.Position).Magnitude <= 45 then
				attackOnce(equipTool(), mob)
				task.wait(attackDelay)
			else
				task.wait(0.15)
			end
		else
			task.wait(0.15)
		end
	end
end)

local function findMob(name)
	local folder = Workspace:FindFirstChild("Enemies")
	if not folder then
		return nil
	end
	local root = myRoot()
	local best, bestDist = nil, math.huge
	for _, mob in ipairs(folder:GetChildren()) do
		if mob.Name == name then
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local hrp = mob:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 then
				local d = root and (hrp.Position - root.Position).Magnitude or 0
				if d < bestDist then
					best, bestDist = mob, d
				end
			end
		end
	end
	return best
end

local function findBoss()
	local folder = Workspace:FindFirstChild("Enemies")
	if not folder then
		return nil
	end
	local root = myRoot()
	local best, bestDist = nil, math.huge
	for _, mob in ipairs(folder:GetChildren()) do
		if SEA1_BOSSES[mob.Name] then
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local hrp = mob:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 then
				local d = root and (hrp.Position - root.Position).Magnitude or 0
				if d < bestDist then
					best, bestDist = mob, d
				end
			end
		end
	end
	return best
end

local function bringNearbyMobs(anchorCF)
	if not bringMobs then
		return
	end
	local folder = Workspace:FindFirstChild("Enemies")
	if not folder then
		return
	end
	pcall(function()
		if typeof(sethiddenproperty) == "function" then
			sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
		end
	end)
	for _, mob in ipairs(folder:GetChildren()) do
		if not SEA1_BOSSES[mob.Name] then
			local mHrp = mob:FindFirstChild("HumanoidRootPart")
			local mHum = mob:FindFirstChildOfClass("Humanoid")
			if mHrp and mHum and mHum.Health > 0
				and (mHrp.Position - anchorCF.Position).Magnitude <= 140 then
				mHrp.CFrame = anchorCF
				mHrp.CanCollide = false
				mHum.WalkSpeed = 0
			end
		end
	end
end

local function findFruitHandle()
	local root = myRoot()
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj:IsA("Tool") and string.find(obj.Name, "Fruit") then
			local handle = obj:FindFirstChild("Handle")
			if handle and root
				and (handle.Position - root.Position).Magnitude <= 1500 then
				return handle
			end
		end
	end
	return nil
end

local function findChestPart()
	local folder = Workspace:FindFirstChild("ChestModels")
	if not folder then
		return nil
	end
	local root = myRoot()
	local best, bestDist = nil, math.huge
	for _, chest in ipairs(folder:GetChildren()) do
		local part = chest:IsA("BasePart") and chest or chest.PrimaryPart
			or chest:FindFirstChildWhichIsA("BasePart")
		if part then
			local d = root and (part.Position - root.Position).Magnitude or 0
			if d < bestDist then
				best, bestDist = part, d
			end
		end
	end
	return best
end

local function farmStep()
	local level = dataValue(LocalPlayer, "Level") or 1
	local q = questForLevel(level)
	local questName, mobName, part, island, npcPos = q[2], q[3], q[4], q[5], q[6]
	local hrp = myRoot()
	if not hrp then
		return
	end

	if autoGrabFruit then
		local handle = findFruitHandle()
		if handle then
			farmStatus = L("Nhặt trái rơi", "Grabbing fruit")
			teleportTo(handle.CFrame)
			task.wait(0.5)
			return
		end
	end

	if autoChests then
		local chestPart = findChestPart()
		if chestPart then
			farmStatus = L("Nhặt rương", "Collecting chest")
			teleportTo(chestPart.CFrame)
			task.wait(0.5)
			return
		end
	end

	if not autoFarm then
		return
	end

	local mob = nil
	if farmBosses then
		mob = findBoss()
	end
	if not mob then
		mob = findMob(mobName)
	end

	if mob then
		local mhrp = mob:FindFirstChild("HumanoidRootPart")
		local hum = mob:FindFirstChildOfClass("Humanoid")
		if mhrp and hum and hum.Health > 0 then
			if autoQuest and not questActive()
				and os.clock() - lastQuestTry > 5 then
				lastQuestTry = os.clock()
				farmStatus = L("Nhận nhiệm vụ ", "Accepting quest ") .. questName
				invokeCommF("StartQuest", questName, part)
			end
			farmStatus = string.format(L("Đánh %s (HP %d/%d)", "Fighting %s (HP %d/%d)"), mob.Name,
				math.floor(hum.Health), math.floor(hum.MaxHealth))
			if mhrp.Size.X < 10 then
				mhrp.Size = Vector3.new(12, 12, 12)
				mhrp.CanCollide = false
			end
			bringNearbyMobs(mhrp.CFrame)
			currentTarget = mob
			equipTool()
			return
		end
	end

	-- Vi tri NPC that trong game, sat hon toa do cung trong bang
	local npcFolder = Workspace:FindFirstChild("NPCs")
	if npcFolder then
		local npcName = QUEST_NPC[questName]
		local npc = npcName and npcFolder:FindFirstChild(npcName)
		if npc then
			local cf = modelCFrame(npc)
			if cf then
				npcPos = cf.Position
			end
		end
	end

	currentTarget = nil
	if npcPos and (hrp.Position - npcPos).Magnitude > 15 then
		farmStatus = L("Bay tới NPC ", "Flying to NPC ") .. questName .. L(" tìm ", " for ") .. mobName
		teleportTo(CFrame.new(npcPos + Vector3.new(0, 10, 0)))
		task.wait(1)
		return
	end

	if autoQuest and not questActive() and os.clock() - lastQuestTry > 5 then
		lastQuestTry = os.clock()
		farmStatus = L("Nhận nhiệm vụ ", "Accepting quest ") .. questName
		invokeCommF("StartQuest", questName, part)
		task.wait(0.5)
		return
	end

	farmStatus = L("Chờ ", "Waiting for ") .. mobName .. L(" xuất hiện ở ", " at ") .. island
end

----------------------------------------------------------------------
-- Bao cao Discord dinh ky
----------------------------------------------------------------------

local lastReportLevel = nil
local lastReportQuest = nil
local lastPeriodicReport = 0

local function sendReport(reason)
	if not autoReport then
		return
	end
	local level = dataValue(LocalPlayer, "Level") or 1
	local beli = dataValue(LocalPlayer, "Beli") or 0
	local q = questForLevel(level)
	local questText = questInGameText()
	lastReportLevel = level
	lastReportQuest = questText
	sendDiscord(table.concat({
		"Nexus Panel - " .. reason,
		"Nhan vat: " .. LocalPlayer.Name .. " | Cap " .. tostring(level)
			.. " | Beli " .. tostring(beli),
		"Nhiem vu theo bang: " .. q[2] .. " (phan " .. q[4] .. ") - quai "
			.. q[3] .. " - dao " .. q[5],
		"Nhiem vu trong game: " .. questText,
		"Auto farm: " .. (autoFarm and "BAT" or "TAT")
			.. " | Trang thai: " .. farmStatus,
	}, "\n"))
end

----------------------------------------------------------------------
-- Giftcode: tu dong nhap toan bo, bao ket qua Discord
-- Danh sach kiem chung thang 12/2026 (GamesRadar, Dexerto, Beebom...)
----------------------------------------------------------------------

local REDEEM_CODES = {
	-- x2 EXP 20 phut
	"EASTEREXP", "Sub2CaptainMaui",
	"Sub2Fer999", "Enyu_is_Pro", "Magicbus", "JCWK", "kittgaming",
	"Bluxxy", "Starcodeheo", "StrawHatMaine", "Sub2Daigrock",
	"Sub2NoobMaster123", "Sub2OfficialNoobie", "TantaiGaming",
	"TheGreatAce", "Axiore",
	-- x2 EXP 30 phut
	"SUB2GAMERROBOT_EXP1",
	-- Reset chi so
	"KITT_RESET", "SUB2GAMERROBOT_RESET1", "Sub2UncleKizaru",
	-- Danh hieu + Beli
	"BIGNEWS", "FUDD10", "fudd10_v2", "CHANDLER",
}

local redeeming = false

local function redeemAllCodes()
	if redeeming then
		return
	end
	local rs = game:GetService("ReplicatedStorage")
	local remotes = rs:FindFirstChild("Remotes")
	local redeem = remotes and remotes:FindFirstChild("Redeem")
	if not redeem then
		return
	end
	redeeming = true
	task.spawn(function()
		local results = { "Nexus Panel - ket qua nhap giftcode ("
			.. #REDEEM_CODES .. " code)" }
		for _, code in ipairs(REDEEM_CODES) do
			suppressCapture = true
			local ok, res = pcall(redeem.InvokeServer, redeem, code)
			suppressCapture = false
			table.insert(results, code .. " -> "
				.. (ok and tostring(res) or "loi"))
			task.wait(0.3)
		end
		redeeming = false
		local chunk = ""
		for _, line in ipairs(results) do
			if #chunk + #line + 1 > 1900 then
				sendDiscord(chunk)
				chunk = line
			else
				chunk = chunk == "" and line or (chunk .. "\n" .. line)
			end
		end
		if chunk ~= "" then
			sendDiscord(chunk)
		end
	end)
end

local function serverHop()
	task.spawn(function()
		local url = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",
			game.PlaceId)
		local ok, raw = pcall(game.HttpGet, game, url)
		if not ok or not raw then
			return
		end
		local ok2, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
		if not ok2 or not decoded or not decoded.data then
			return
		end
		for _, srv in ipairs(decoded.data) do
			if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
				return
			end
		end
	end)
end

local function fpsBoost()
	local lighting = game:GetService("Lighting")
	lighting.FogEnd = 9e9
	for _, v in ipairs(Workspace:GetDescendants()) do
		if v:IsA("ParticleEmitter") or v:IsA("Trail") then
			v.Enabled = false
		elseif v:IsA("BasePart") then
			v.Material = Enum.Material.SmoothPlastic
			v.CastShadow = false
		end
	end
end

----------------------------------------------------------------------
-- Vong nen: di chuyen, fly, ESP, tu dong phu
----------------------------------------------------------------------

RunService.Stepped:Connect(function()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	if noclip or autoFarm or autoChests or autoGrabFruit or isTweening then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
	local hum = myHumanoid()
	if hum then
		if walkSpeedOn then
			hum.WalkSpeed = walkSpeedVal
		end
		if jumpPowerOn then
			hum.UseJumpPower = true
			hum.JumpPower = jumpPowerVal
		end
	end
end)

UserInputService.JumpRequest:Connect(function()
	if infJump then
		local hum = myHumanoid()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

LocalPlayer.Idled:Connect(function()
	if antiAfk then
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end
end)

local flyBV, flyBG = nil, nil
RunService.RenderStepped:Connect(function()
	local hrp = myRoot()
	local hum = myHumanoid()
	if not flyOn or not hrp or not hum then
		if flyBV then
			flyBV:Destroy()
			flyBV = nil
		end
		if flyBG then
			flyBG:Destroy()
			flyBG = nil
		end
		return
	end
	if not flyBV or flyBV.Parent ~= hrp then
		flyBV = Instance.new("BodyVelocity")
		flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		flyBV.Velocity = Vector3.zero
		flyBV.Parent = hrp
	end
	if not flyBG or flyBG.Parent ~= hrp then
		flyBG = Instance.new("BodyGyro")
		flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		flyBG.P = 1e4
		flyBG.Parent = hrp
	end
	local cam = Workspace.CurrentCamera
	local camCF = cam and cam.CFrame or hrp.CFrame
	local moveDir = hum.MoveDirection
	local vel = Vector3.zero
	if moveDir.Magnitude > 0 then
		vel = moveDir * flySpeed
		vel = Vector3.new(vel.X, camCF.LookVector.Y * flySpeed, vel.Z)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		vel = vel + Vector3.new(0, flySpeed, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		vel = vel - Vector3.new(0, flySpeed, 0)
	end
	flyBV.Velocity = vel
	flyBG.CFrame = camCF
end)

-- ESP (BillboardGui, chay duoc tren dien thoai)
local espObjects = {}
local guiRef = nil

local function clearEsp(prefix)
	for key, obj in pairs(espObjects) do
		if string.sub(key, 1, #prefix) == prefix then
			if obj and obj.Parent then
				obj:Destroy()
			end
			espObjects[key] = nil
		end
	end
end

local function attachEsp(adornee, key, text, color)
	local existing = espObjects[key]
	if existing and existing.Parent then
		local lbl = existing:FindFirstChildOfClass("TextLabel")
		if lbl then
			lbl.Text = text
		end
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "NexusESP_" .. key
	bb.Adornee = adornee
	bb.Size = UDim2.new(0, 180, 0, 36)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Parent = guiRef
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = color
	lbl.TextStrokeTransparency = 0.2
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.Text = text
	lbl.Parent = bb
	espObjects[key] = bb
end

local function espScan(prefix, items)
	local seen = {}
	for _, item in ipairs(items) do
		seen[item.key] = true
		attachEsp(item.part, item.key, item.text, item.color)
	end
	for k, v in pairs(espObjects) do
		if string.sub(k, 1, #prefix) == prefix and not seen[k] then
			if v then
				v:Destroy()
			end
			espObjects[k] = nil
		end
	end
end

task.spawn(function()
	while true do
		task.wait(0.25)
		local hrp = myRoot()

		if espPlayer and hrp then
			local items = {}
			for _, plr in ipairs(Players:GetPlayers()) do
				local char = plr.Character
				local pHrp = char and char:FindFirstChild("HumanoidRootPart")
				if plr ~= LocalPlayer and pHrp then
					table.insert(items, {
						part = pHrp, key = "PLR_" .. plr.Name,
						text = string.format("%s [%dm]", plr.DisplayName,
							math.floor((hrp.Position - pHrp.Position).Magnitude)),
						color = Color3.fromRGB(90, 200, 255),
					})
				end
			end
			espScan("PLR_", items)
		else
			clearEsp("PLR_")
		end

		if espFruit and hrp then
			local items = {}
			for _, obj in ipairs(Workspace:GetChildren()) do
				if obj:IsA("Tool") and string.find(obj.Name, "Fruit") then
					local handle = obj:FindFirstChild("Handle")
					if handle then
						table.insert(items, {
							part = handle, key = "FRT_" .. obj:GetDebugId(),
							text = string.format("%s [%dm]", obj.Name,
								math.floor((hrp.Position - handle.Position).Magnitude)),
							color = Color3.fromRGB(255, 190, 60),
						})
					end
				end
			end
			espScan("FRT_", items)
		else
			clearEsp("FRT_")
		end

		if espChest and hrp then
			local items = {}
			local folder = Workspace:FindFirstChild("ChestModels")
			if folder then
				for _, chest in ipairs(folder:GetChildren()) do
					local part = chest:IsA("BasePart") and chest or chest.PrimaryPart
						or chest:FindFirstChildWhichIsA("BasePart")
					if part then
						table.insert(items, {
							part = part, key = "CHS_" .. chest:GetDebugId(),
							text = string.format("%s [%dm]", chest.Name,
								math.floor((hrp.Position - part.Position).Magnitude)),
							color = Color3.fromRGB(255, 235, 100),
						})
					end
				end
			end
			espScan("CHS_", items)
		else
			clearEsp("CHS_")
		end

		if espBoss and hrp then
			local items = {}
			local folder = Workspace:FindFirstChild("Enemies")
			if folder then
				for _, mob in ipairs(folder:GetChildren()) do
					if SEA1_BOSSES[mob.Name] then
						local mHrp = mob:FindFirstChild("HumanoidRootPart")
						local mHum = mob:FindFirstChildOfClass("Humanoid")
						if mHrp and mHum and mHum.Health > 0 then
							table.insert(items, {
								part = mHrp, key = "BOS_" .. mob:GetDebugId(),
								text = string.format("[BOSS] %s (%d HP) [%dm]",
									mob.Name, math.floor(mHum.Health),
									math.floor((hrp.Position - mHrp.Position).Magnitude)),
								color = Color3.fromRGB(255, 95, 95),
							})
						end
					end
				end
			end
			espScan("BOS_", items)
		else
			clearEsp("BOS_")
		end

		if autoStats then
			invokeCommF("AddPoint", selectedStat, 1)
		end
		if autoHaki and LocalPlayer.Character
			and not LocalPlayer.Character:FindFirstChild("HasBuso") then
			invokeCommF("Buso")
		end
		if autoKen then
			fireCommE("Ken", true)
		end
		if autoStoreFruit then
			local backpack = LocalPlayer:FindFirstChild("Backpack")
			if backpack then
				for _, item in ipairs(backpack:GetChildren()) do
					if item:IsA("Tool") and string.find(item.Name, "Fruit") then
						local fruitKey = string.gsub(item.Name, " Fruit", "")
						invokeCommF("StoreFruit", fruitKey .. "-" .. fruitKey, item)
					end
				end
			end
		end
	end
end)

----------------------------------------------------------------------
-- Dump toan bo + gui Discord
----------------------------------------------------------------------

local lastDumpText = nil
local lastDumpTotal = 0
local collecting = false
local pendingCallbacks = {}
local setStatus = function(_) end

local function valueOf(obj)
	if obj:IsA("IntValue") or obj:IsA("NumberValue")
		or obj:IsA("StringValue") or obj:IsA("BoolValue") then
		return tostring(obj.Value)
	end
	if obj:IsA("Humanoid") then
		return string.format("HP %d/%d", math.floor(obj.Health),
			math.floor(obj.MaxHealth))
	end
	return nil
end

local function collectAll(onDone)
	if collecting then
		table.insert(pendingCallbacks, onDone)
		return
	end
	collecting = true
	setStatus("Dang gom toan bo du lieu...")
	task.spawn(function()
		local lines = {}
		table.insert(lines, "Nexus Dump FULL - Blox Fruits - "
			.. os.date("%Y-%m-%d %H:%M:%S"))
		table.insert(lines, "PlaceId: " .. tostring(game.PlaceId))
		table.insert(lines, "Dinh dang: duong dan | Class | gia tri (neu co)")
		table.insert(lines, "")
		local total = 0
		for _, root in ipairs(roots) do
			table.insert(lines, "game." .. root.Name .. " | " .. root.ClassName)
			total = total + 1
			for i, obj in ipairs(root:GetDescendants()) do
				local v = valueOf(obj)
				if v then
					table.insert(lines, "game." .. obj:GetFullName()
						.. " | " .. obj.ClassName .. " | " .. v)
				else
					table.insert(lines, "game." .. obj:GetFullName()
						.. " | " .. obj.ClassName)
				end
				total = total + 1
				if i % 3000 == 0 then
					setStatus("Dang gom... " .. total .. " muc")
					task.wait()
				end
			end
		end
		table.insert(lines, "")
		table.insert(lines, "Tong cong: " .. total .. " muc")
		lastDumpText = table.concat(lines, "\n")
		lastDumpTotal = total
		collecting = false
		onDone(lastDumpText, total)
		for _, cb in ipairs(pendingCallbacks) do
			cb(lastDumpText, total)
		end
		pendingCallbacks = {}
	end)
end

local function sizeText(text)
	return string.format("%.0f KB", #text / 1024)
end

local function exportDump()
	collectAll(function(text, total)
		local ok = pcall(function()
			writefile("nexus_dump.txt", text)
		end)
		setStatus(ok
			and string.format("Da xuat %d muc (%s) vao nexus_dump.txt",
				total, sizeText(text))
			or "Executor khong ghi duoc file - dung nut gui Discord")
	end)
end

local function splitText(text, maxBytes)
	local parts = {}
	local pos = 1
	while pos <= #text do
		local chunk = string.sub(text, pos, pos + maxBytes - 1)
		if pos + maxBytes - 1 < #text then
			local lastNl = nil
			for i = #chunk, 1, -1 do
				if string.sub(chunk, i, i) == "\n" then
					lastNl = i
					break
				end
			end
			if lastNl then
				chunk = string.sub(chunk, 1, lastNl)
			end
		end
		table.insert(parts, chunk)
		pos = pos + #chunk
	end
	return parts
end

local function sendWebhookFile(filename, text, content)
	local boundary = "----NexusBoundary" .. tostring(math.random(100000, 999999))
	local body = "--" .. boundary .. "\r\n"
		.. 'Content-Disposition: form-data; name="payload_json"\r\n'
		.. "Content-Type: application/json\r\n\r\n"
		.. '{"content":"' .. content .. '"}' .. "\r\n"
		.. "--" .. boundary .. "\r\n"
		.. 'Content-Disposition: form-data; name="files[0]"; filename="'
		.. filename .. '"\r\n'
		.. "Content-Type: text/plain\r\n\r\n"
		.. text .. "\r\n"
		.. "--" .. boundary .. "--\r\n"
	local res, err = httpRequest({
		Url = WEBHOOK_URL,
		Method = "POST",
		Headers = { ["Content-Type"] = "multipart/form-data; boundary=" .. boundary },
		Body = body,
	})
	if res and (res.StatusCode == 200 or res.StatusCode == 204) then
		return true
	end
	if res then
		return false, "HTTP " .. tostring(res.StatusCode)
	end
	return false, err or "khong gui duoc"
end

local sendingDump = false

local function shareDump()
	if sendingDump then
		return
	end
	local function doSend(text, total)
		sendingDump = true
		task.spawn(function()
			local parts = splitText(text, 20 * 1024 * 1024)
			local okAll, lastErr = true, nil
			for i, part in ipairs(parts) do
				setStatus(string.format("Dang gui dump phan %d/%d...", i, #parts))
				local fname = (#parts == 1) and "nexus_dump.txt"
					or string.format("nexus_dump_phan%d.txt", i)
				local content = string.format(
					"Nexus Dump FULL - %d muc - %s - phan %d/%d",
					total, sizeText(text), i, #parts)
				local ok, err = sendWebhookFile(fname, part, content)
				if not ok then
					okAll, lastErr = false, err
					break
				end
				if i < #parts then
					task.wait(1)
				end
			end
			sendingDump = false
			setStatus(okAll
				and string.format("Da gui dump %d muc (%s) qua Discord",
					total, sizeText(text))
				or ("Gui dump that bai: " .. tostring(lastErr)))
		end)
	end
	if lastDumpText then
		doSend(lastDumpText, lastDumpTotal)
	else
		collectAll(doSend)
	end
end

(function() -- khoi giao dien rieng, tranh gioi han 200 local cua Luau
----------------------------------------------------------------------
-- Giao dien: sidebar + tab (theo ban Blox Fruits Control Panel)
----------------------------------------------------------------------


local GUI_NAME = "NexusBloxPanel"

local function getParent()
	local ok, hui = pcall(function()
		return gethui()
	end)
	if ok and hui then
		return hui
	end
	local ok2, cg = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok2 and cg then
		return cg
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local parent = getParent()
local old = parent:FindFirstChild(GUI_NAME)
if old then
	old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent
guiRef = gui

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = obj
	return c
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = gui
panelFrame = MainFrame
corner(MainFrame, 10)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(55, 62, 78)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

local Sidebar, ContentHolder, StatusLabel

local function fitPanel()
	local cam = Workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(900, 600)
	local w = math.clamp(vp.X * 0.94, 340, 580)
	local h = math.clamp(vp.Y * 0.92, 300, 410)
	MainFrame.Size = UDim2.new(0, w, 0, h)
	MainFrame.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
	local sideW = math.clamp(w * 0.28, 96, 132)
	if Sidebar then
		Sidebar.Size = UDim2.new(0, sideW, 1, -68)
	end
	if ContentHolder then
		ContentHolder.Size = UDim2.new(1, -sideW - 22, 1, -68)
		ContentHolder.Position = UDim2.new(0, sideW + 14, 0, 44)
	end
end
fitPanel()
if Workspace.CurrentCamera then
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitPanel)
end

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
Header.BorderSizePixel = 0
Header.Parent = MainFrame
corner(Header, 10)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -90, 1, 0)
TitleLabel.Position = UDim2.new(0, 14, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Blox Fruits Control Panel (Sea 1)"
TitleLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
TitleLabel.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -66, 0, 6)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 50, 64)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(230, 230, 230)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.BorderSizePixel = 0
MinBtn.Parent = Header
corner(MinBtn, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0, 6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(175, 55, 65)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = Header
corner(CloseBtn, 6)

CloseBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
end)

local minimized = false
local fullHeight = 410
MinBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	if Sidebar then
		Sidebar.Visible = not minimized
	end
	if ContentHolder then
		ContentHolder.Visible = not minimized
	end
	if StatusLabel then
		StatusLabel.Visible = not minimized
	end
	if minimized then
		fullHeight = MainFrame.Size.Y.Offset
		MainFrame.Size = UDim2.new(0, MainFrame.Size.X.Offset, 0, 40)
	else
		MainFrame.Size = UDim2.new(0, MainFrame.Size.X.Offset, 0, fullHeight)
	end
	MinBtn.Text = minimized and "+" or "-"
end)

-- Keo panel bang header (chuot + cam ung)
local dragging, dragStart, frameStart = false, nil, nil
Header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		frameStart = MainFrame.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - dragStart
		MainFrame.Position = UDim2.new(frameStart.X.Scale,
			frameStart.X.Offset + d.X, frameStart.Y.Scale,
			frameStart.Y.Offset + d.Y)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- Sidebar + Content
Sidebar = Instance.new("ScrollingFrame")
Sidebar.Position = UDim2.new(0, 8, 0, 44)
Sidebar.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 3
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.Parent = MainFrame
corner(Sidebar, 8)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 6)
SideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideLayout.Parent = Sidebar

local SidePad = Instance.new("UIPadding")
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingBottom = UDim.new(0, 8)
SidePad.Parent = Sidebar

ContentHolder = Instance.new("Frame")
ContentHolder.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame
corner(ContentHolder, 8)

StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -16, 0, 18)
StatusLabel.Position = UDim2.new(0, 8, 1, -22)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = ""
StatusLabel.TextColor3 = Color3.fromRGB(160, 170, 190)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 12
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
StatusLabel.Parent = MainFrame

setStatus = function(text)
	StatusLabel.Text = text
end

fitPanel()

local Tabs = {}
local TabButtons = {}
local currentTabName = nil
local dynamicRefresh = {}

local function selectTab(name)
	currentTabName = name
	for tName, tPage in pairs(Tabs) do
		tPage.Visible = (tName == name)
	end
	for tName, tBtn in pairs(TabButtons) do
		tBtn.BackgroundColor3 = (tName == name)
			and Color3.fromRGB(65, 115, 220) or Color3.fromRGB(36, 40, 52)
		tBtn.TextColor3 = (tName == name)
			and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 198, 215)
	end
	if dynamicRefresh[name] then
		dynamicRefresh[name]()
	end
end

local TAB_DISPLAY = {
	Combat = "Chiến đấu", Movement = "Di chuyển", Visuals = "Hiển thị",
	["World / Farm"] = "Thế giới / Farm", Misc = "Tiện ích",
	["Nhan vat"] = "Nhân vật", ["Quai vat"] = "Quái vật",
	["Nguoi choi"] = "Người chơi", Teleport = "Dịch chuyển",
	Remotes = "Remotes", Explorer = "Explorer",
}

local function makeTabButton(name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(36, 40, 52)
	btn.Text = tr(TAB_DISPLAY[name] or name)
	btn.TextColor3 = Color3.fromRGB(190, 198, 215)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.BorderSizePixel = 0
	btn.Parent = Sidebar
	corner(btn, 6)
	regLang(btn, TAB_DISPLAY[name] or name)
	TabButtons[name] = btn
	btn.MouseButton1Click:Connect(function()
		selectTab(name)
	end)
	return btn
end

local function createTab(name)
	makeTabButton(name)
	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -12, 1, -12)
	page.Position = UDim2.new(0, 6, 0, 6)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = ContentHolder
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.Parent = page
	Tabs[name] = page
	return page
end

-- Trang dong: o tim kiem + danh sach
local function createDynamicTab(name)
	makeTabButton(name)
	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, -12, 1, -12)
	page.Position = UDim2.new(0, 6, 0, 6)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = ContentHolder

	local search = Instance.new("TextBox")
	search.Size = UDim2.new(1, -6, 0, 30)
	search.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	search.PlaceholderText = tr("Tìm kiếm...")
	search.Text = ""
	search.TextColor3 = Color3.fromRGB(225, 230, 240)
	search.PlaceholderColor3 = Color3.fromRGB(140, 150, 170)
	search.Font = Enum.Font.Gotham
	search.TextSize = 13
	search.BorderSizePixel = 0
	search.ClearTextOnFocus = false
	search.Parent = page
	corner(search, 6)
	regLang(search, "Tìm kiếm...", nil, "PlaceholderText")

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, 0, 1, -38)
	list.Position = UDim2.new(0, 0, 0, 38)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.Parent = page
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
	end)

	Tabs[name] = page
	search:GetPropertyChangedSignal("Text"):Connect(function()
		if dynamicRefresh[name] then
			dynamicRefresh[name]()
		end
	end)
	return search, list
end

----------------------------------------------------------------------
-- Thanh phan giao dien
----------------------------------------------------------------------

local function addToggle(parent, labelText, defaultVal, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 34)
	row.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	row.BorderSizePixel = 0
	row.Parent = parent
	corner(row, 6)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -60, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = tr(labelText)
	lbl.TextColor3 = Color3.fromRGB(225, 230, 240)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = row
	regLang(lbl, labelText)
	local state = defaultVal
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 44, 0, 22)
	btn.Position = UDim2.new(1, -52, 0.5, -11)
	btn.BackgroundColor3 = state and Color3.fromRGB(60, 175, 110)
		or Color3.fromRGB(70, 75, 90)
	btn.Text = state and "ON" or "OFF"
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.BorderSizePixel = 0
	btn.Parent = row
	corner(btn, 5)
	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.BackgroundColor3 = state and Color3.fromRGB(60, 175, 110)
			or Color3.fromRGB(70, 75, 90)
		btn.Text = state and "ON" or "OFF"
		callback(state)
	end)
end

local function addSlider(parent, labelText, minVal, maxVal, defaultVal, callback)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, -6, 0, 48)
	box.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	box.BorderSizePixel = 0
	box.Parent = parent
	corner(box, 6)
	local val = defaultVal
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -20, 0, 22)
	lbl.Position = UDim2.new(0, 10, 0, 2)
	lbl.BackgroundTransparency = 1
	lbl.Text = string.format("%s: %s", tr(labelText), tostring(val))
	lbl.TextColor3 = Color3.fromRGB(225, 230, 240)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = box
	regLang(lbl, labelText, function()
		return ": " .. tostring(val)
	end)
	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -20, 0, 8)
	track.Position = UDim2.new(0, 10, 0, 30)
	track.BackgroundColor3 = Color3.fromRGB(50, 55, 70)
	track.BorderSizePixel = 0
	track.Parent = box
	corner(track, 4)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((val - minVal) / (maxVal - minVal), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(65, 130, 235)
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 4)
	local draggingSlider = false
	local function updateFromInput(inputPos)
		local rel = math.clamp(
			(inputPos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		val = math.floor(minVal + (maxVal - minVal) * rel)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		lbl.Text = string.format("%s: %s", tr(labelText), tostring(val))
		callback(val)
	end
	track.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1
			or inp.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = true
			updateFromInput(inp.Position)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1
			or inp.UserInputType == Enum.UserInputType.Touch then
			draggingSlider = false
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if draggingSlider and (inp.UserInputType == Enum.UserInputType.MouseMovement
			or inp.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(inp.Position)
		end
	end)
end

local function addButton(parent, labelText, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(48, 85, 165)
	btn.Text = tr(labelText)
	btn.TextColor3 = Color3.fromRGB(245, 248, 255)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.BorderSizePixel = 0
	btn.Parent = parent
	corner(btn, 6)
	regLang(btn, labelText)
	btn.MouseButton1Click:Connect(callback)
end

local function addCycleSelector(parent, labelText, options, defaultIdx, callback)
	local idx = defaultIdx or 1
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	btn.Text = string.format("%s: %s", tr(labelText), options[idx])
	btn.TextColor3 = Color3.fromRGB(225, 230, 240)
	btn.Font = Enum.Font.Gotham
	btn.TextSize = 13
	btn.BorderSizePixel = 0
	btn.Parent = parent
	corner(btn, 6)
	regLang(btn, labelText, function()
		return ": " .. options[idx]
	end)
	btn.MouseButton1Click:Connect(function()
		idx = (idx % #options) + 1
		btn.Text = string.format("%s: %s", tr(labelText), options[idx])
		callback(options[idx])
	end)
end

local function addHeader(parent, text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -6, 0, 24)
	lbl.BackgroundTransparency = 1
	lbl.Text = tr(text)
	lbl.TextColor3 = Color3.fromRGB(120, 170, 255)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = parent
	regLang(lbl, text)
	return lbl
end

local function addInfo(parent, text)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -6, 0, 22)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(190, 198, 215)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Parent = parent
	return lbl
end

-- Dong danh sach dong (tab Nhan vat / Quai / Nguoi choi / Teleport...)
local function copyText(text)
	local ok = pcall(function()
		setclipboard(text)
	end)
	setStatus(ok and ("Da copy: " .. text) or text)
end

local function clearList(list)
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("Frame") or child:IsA("TextButton")
			or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
end

local function matchSearch(search, text)
	local q = string.lower(search.Text)
	if q == "" then
		return true
	end
	return string.find(string.lower(text), q, 1, true) ~= nil
end

local function makeSectionHeader(list, order, text)
	local h = Instance.new("TextLabel")
	h.Size = UDim2.new(1, -6, 0, 26)
	h.BackgroundTransparency = 1
	h.Text = text
	h.TextColor3 = Color3.fromRGB(120, 170, 255)
	h.Font = Enum.Font.GothamBold
	h.TextSize = 14
	h.TextXAlignment = Enum.TextXAlignment.Left
	h.LayoutOrder = order
	h.Parent = list
end

local function makeRow(list, order, line1, line2, hpRatio, path, onClick)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -6, 0, hpRatio and 58 or 50)
	row.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	row.Text = ""
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.AutoButtonColor = false
	row.Parent = list
	corner(row, 6)
	local textW = onClick and -76 or -16
	local t1 = Instance.new("TextLabel")
	t1.Size = UDim2.new(1, textW, 0, 20)
	t1.Position = UDim2.new(0, 8, 0, 4)
	t1.BackgroundTransparency = 1
	t1.Text = line1
	t1.TextColor3 = Color3.fromRGB(235, 240, 250)
	t1.Font = Enum.Font.GothamBold
	t1.TextSize = 13
	t1.TextXAlignment = Enum.TextXAlignment.Left
	t1.TextTruncate = Enum.TextTruncate.AtEnd
	t1.Parent = row
	local t2 = Instance.new("TextLabel")
	t2.Size = UDim2.new(1, textW, 0, 18)
	t2.Position = UDim2.new(0, 8, 0, 24)
	t2.BackgroundTransparency = 1
	t2.Text = line2
	t2.TextColor3 = Color3.fromRGB(160, 170, 190)
	t2.Font = Enum.Font.Gotham
	t2.TextSize = 12
	t2.TextXAlignment = Enum.TextXAlignment.Left
	t2.TextTruncate = Enum.TextTruncate.AtEnd
	t2.Parent = row
	if hpRatio then
		local barBg = Instance.new("Frame")
		barBg.Size = UDim2.new(1, textW, 0, 6)
		barBg.Position = UDim2.new(0, 8, 1, -12)
		barBg.BackgroundColor3 = Color3.fromRGB(50, 55, 70)
		barBg.BorderSizePixel = 0
		barBg.Parent = row
		corner(barBg, 3)
		local ratio = math.clamp(hpRatio, 0, 1)
		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		fill.BackgroundColor3 = Color3.fromRGB(230, 60, 60)
			:Lerp(Color3.fromRGB(60, 200, 90), ratio)
		fill.BorderSizePixel = 0
		fill.Parent = barBg
		corner(fill, 3)
	end
	if onClick then
		local copyBtn = Instance.new("TextButton")
		copyBtn.Size = UDim2.new(0, 56, 0, 24)
		copyBtn.Position = UDim2.new(1, -60, 0.5, -12)
		copyBtn.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
		copyBtn.Text = "Copy"
		copyBtn.TextColor3 = Color3.fromRGB(120, 170, 255)
		copyBtn.Font = Enum.Font.GothamBold
		copyBtn.TextSize = 12
		copyBtn.BorderSizePixel = 0
		copyBtn.Parent = row
		corner(copyBtn, 6)
		copyBtn.MouseButton1Click:Connect(function()
			copyText(path)
		end)
		row.MouseButton1Click:Connect(onClick)
	else
		row.MouseButton1Click:Connect(function()
			copyText(path)
		end)
	end
end

----------------------------------------------------------------------
-- Tao cac tab
----------------------------------------------------------------------

local CombatTab = createTab("Combat")
local MovementTab = createTab("Movement")
local VisualTab = createTab("Visuals")
local FarmTab = createTab("World / Farm")
local MiscTab = createTab("Misc")
local charSearch, charList = createDynamicTab("Nhan vat")
local enemySearch, enemyList = createDynamicTab("Quai vat")
local playerSearch, playerList = createDynamicTab("Nguoi choi")
local teleSearch, teleList = createDynamicTab("Teleport")
local remoteSearch, remoteList = createDynamicTab("Remotes")
local explorerSearch, explorerList = createDynamicTab("Explorer")

-- Combat
addToggle(CombatTab, "Tự farm quái", false, function(v)
	autoFarm = v
	if not v then
		local hrp = myRoot()
		if hrp then
			hrp.Anchored = false
		end
		farmStatus = L("Tắt", "Off")
	end
end)
addToggle(CombatTab, "Tự nhận nhiệm vụ (Sea 1)", true, function(v) autoQuest = v end)
addToggle(CombatTab, "Ưu tiên đánh Boss", false, function(v) farmBosses = v end)
addToggle(CombatTab, "Đánh nhanh (Net Remote)", true, function(v) fastAttack = v end)
addToggle(CombatTab, "Kéo quái lại gần", false, function(v) bringMobs = v end)
addCycleSelector(CombatTab, "Loại vũ khí",
	{ "Melee", "Sword", "Blox Fruit", "Gun" }, 1,
	function(v) weaponCategory = v end)
addSlider(CombatTab, "Độ cao trên đầu địch", 3, 25, 4, function(v) hoverDist = v end)
addSlider(CombatTab, "Tốc độ đánh (ms)", 0, 200, 0, function(v) attackDelay = v / 1000 end)
addSlider(CombatTab, "Tốc độ bay", 100, 500, 220, function(v) tweenSpeed = v end)
addToggle(CombatTab, "Tự bật Buso Haki (cần mở khóa)", false, function(v) autoHaki = v end)
addToggle(CombatTab, "Tự bật Ken (cần mở khóa)", false, function(v) autoKen = v end)
addToggle(CombatTab, "Tự cộng điểm chỉ số", false, function(v) autoStats = v end)
addCycleSelector(CombatTab, "Chỉ số ưu tiên",
	{ "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, 1,
	function(v) selectedStat = v end)
addHeader(CombatTab, "Trạng thái farm")
local farmInfo1 = addInfo(CombatTab, "")
local farmInfo2 = addInfo(CombatTab, "")
local farmInfo3 = addInfo(CombatTab, "")

-- Movement
addToggle(MovementTab, "Tốc độ chạy tùy chỉnh", false, function(v)
	walkSpeedOn = v
	if not v then
		local hum = myHumanoid()
		if hum then
			hum.WalkSpeed = 16
		end
	end
end)
addSlider(MovementTab, "Tốc độ chạy", 16, 200, 32, function(v) walkSpeedVal = v end)
addToggle(MovementTab, "Lực nhảy tùy chỉnh", false, function(v) jumpPowerOn = v end)
addSlider(MovementTab, "Lực nhảy", 50, 250, 75, function(v) jumpPowerVal = v end)
addToggle(MovementTab, "Nhảy vô hạn", false, function(v) infJump = v end)
addToggle(MovementTab, "Xuyên tường", false, function(v) noclip = v end)
addToggle(MovementTab, "Bay (Fly)", false, function(v) flyOn = v end)
addSlider(MovementTab, "Tốc độ Fly", 30, 250, 80, function(v) flySpeed = v end)

-- Visuals
addToggle(VisualTab, "ESP người chơi", false, function(v) espPlayer = v end)
addToggle(VisualTab, "ESP trái ác quỷ", false, function(v) espFruit = v end)
addToggle(VisualTab, "ESP rương", false, function(v) espChest = v end)
addToggle(VisualTab, "ESP Boss", false, function(v) espBoss = v end)
addButton(VisualTab, "Tăng FPS (giảm đồ họa)", function()
	fpsBoost()
	setStatus("Da giam do hoa tang FPS")
end)

-- World / Farm
addToggle(FarmTab, "Tự nhặt rương", false, function(v) autoChests = v end)
addToggle(FarmTab, "Tự nhặt trái rơi", false, function(v) autoGrabFruit = v end)
addToggle(FarmTab, "Tự cất trái vào kho", false, function(v) autoStoreFruit = v end)
addButton(FarmTab, "Mua trái ngẫu nhiên (Gacha)", function()
	invokeCommF("Cousin", "Buy")
	setStatus("Da gui lenh mua trai ngau nhien")
end)
addButton(FarmTab, "Mở shop trái ác quỷ", function()
	invokeCommF("GetFruits")
	setStatus("Da gui lenh mo shop trai")
end)

-- Misc
addCycleSelector(MiscTab, "Ngôn ngữ / Language",
	{ "Tiếng Việt", "English" }, 1, function(v)
		setLanguage(v == "English" and "en" or "vi")
	end)
addHeader(MiscTab, "Giftcode x2 EXP")
addToggle(MiscTab, "Tự động nhập giftcode khi chạy", true,
	function(v) autoRedeem = v end)
addButton(MiscTab, "Nhập toàn bộ giftcode", function()
	redeemAllCodes()
	setStatus("Dang nhap toan bo giftcode, ket qua gui Discord")
end)
addHeader(MiscTab, "Ghi lại + báo cáo Discord")
addToggle(MiscTab, "Ghi lại mọi thứ (lệnh/nút/phím)", true,
	function(v) recordAll = v end)
addButton(MiscTab, "Gửi nhật ký lên Discord ngay", function()
	flushLog("thu cong")
	setStatus("Da gui nhat ky len Discord")
end)
addToggle(MiscTab, "Tự gửi báo cáo Discord", true, function(v) autoReport = v end)
addButton(MiscTab, "Gửi báo cáo ngay", function()
	sendReport("thu cong")
	setStatus("Da gui bao cao len Discord")
end)
addHeader(MiscTab, "Dump dữ liệu")
addButton(MiscTab, "Xuất toàn bộ ra 1 file (nexus_dump.txt)", exportDump)
addButton(MiscTab, "Gửi dump lên Discord", shareDump)
addHeader(MiscTab, "Server")
addToggle(MiscTab, "Anti-AFK", true, function(v) antiAfk = v end)
addButton(MiscTab, "Vào lại server này", function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)
addButton(MiscTab, "Đổi server (Public)", function()
	serverHop()
	setStatus("Dang tim server khac...")
end)

----------------------------------------------------------------------
-- Tab dong: Nhan vat / Quai / Nguoi choi / Teleport / Remotes / Explorer
----------------------------------------------------------------------

local CHAR_FIELDS = {
	{ "Level", "Cap" }, { "Exp", "Kinh nghiem" }, { "Beli", "Beli" },
	{ "Fragments", "Fragments" }, { "Valor", "Valor" },
	{ "Points", "Diem chi so" }, { "Race", "Toc" },
	{ "DevilFruit", "Trai ac quy" }, { "SpawnPoint", "Diem hoi sinh" },
	{ "FruitCap", "Gioi han trai" }, { "StatRefunds", "Luot reset chi so" },
	{ "RaceRerolls", "Luot doi toc" },
}
local STAT_NAMES = { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }

dynamicRefresh["Nhan vat"] = function()
	clearList(charList)
	local order = 0
	order = order + 1
	makeSectionHeader(charList, order, LocalPlayer.Name)
	for _, field in ipairs(CHAR_FIELDS) do
		local val = dataValue(LocalPlayer, field[1])
		if val ~= nil and tostring(val) ~= "" then
			order = order + 1
			local path = "game.Players." .. LocalPlayer.Name .. ".Data." .. field[1]
			makeRow(charList, order, field[2] .. ": " .. tostring(val), path, nil, path)
		end
	end
	order = order + 1
	makeSectionHeader(charList, order, "Chi so")
	local data = dataOf(LocalPlayer)
	local stats = data and data:FindFirstChild("Stats")
	for _, statName in ipairs(STAT_NAMES) do
		local folder = stats and stats:FindFirstChild(statName)
		if folder then
			local lv = folder:FindFirstChild("Level")
			local exp = folder:FindFirstChild("Exp")
			order = order + 1
			local path = "game.Players." .. LocalPlayer.Name
				.. ".Data.Stats." .. statName
			makeRow(charList, order,
				string.format("%s: Lv %s (Exp %s)", statName,
					lv and tostring(lv.Value) or "?",
					exp and tostring(exp.Value) or "?"),
				path, nil, path)
		end
	end
end

dynamicRefresh["Quai vat"] = function()
	clearList(enemyList)
	local folder = Workspace:FindFirstChild("Enemies")
	if not folder then
		setStatus("Khong thay game.Workspace.Enemies")
		return
	end
	local root = myRoot()
	local rows = {}
	for _, mob in ipairs(folder:GetChildren()) do
		local hum = mob:FindFirstChildOfClass("Humanoid")
		local hrp = mob:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then
			local dist = root and (hrp.Position - root.Position).Magnitude or 0
			table.insert(rows, { mob = mob, hum = hum, hrp = hrp, dist = dist })
		end
	end
	table.sort(rows, function(a, b)
		return a.dist < b.dist
	end)
	local shown = 0
	for i, r in ipairs(rows) do
		local p = r.hrp.Position
		local line1 = "game.Workspace.Enemies." .. r.mob.Name
		local line2 = string.format("HP %d/%d  |  (%.0f, %.0f, %.0f)  |  cach %.0f stud",
			math.floor(r.hum.Health), math.floor(r.hum.MaxHealth),
			p.X, p.Y, p.Z, r.dist)
		if matchSearch(enemySearch, line1) then
			shown = shown + 1
			local hrp = r.hrp
			makeRow(enemyList, i, line1, line2,
				r.hum.Health / r.hum.MaxHealth, line1, function()
					teleportTo(hrp.CFrame, true)
					setStatus("Dang bay toi " .. r.mob.Name)
				end)
		end
	end
	setStatus(string.format("Quai dang song: %d (hien %d) - bam de bay toi",
		#rows, shown))
end

dynamicRefresh["Nguoi choi"] = function()
	clearList(playerList)
	local root = myRoot()
	local rows = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local dist = (root and hrp)
			and (hrp.Position - root.Position).Magnitude or 999999
		table.insert(rows, { player = player, hrp = hrp, dist = dist })
	end
	table.sort(rows, function(a, b)
		return a.dist < b.dist
	end)
	for i, r in ipairs(rows) do
		local p = r.player
		local fruit = dataValue(p, "DevilFruit")
		local line1 = p.Name .. (p == LocalPlayer and " (ban)" or "")
		local line2 = string.format("Lv %s | Beli %s | %s | %s | cach %.0f stud",
			tostring(dataValue(p, "Level") or "?"),
			tostring(dataValue(p, "Beli") or "?"),
			(fruit and tostring(fruit) ~= "") and tostring(fruit) or "khong trai",
			tostring(dataValue(p, "Race") or "?"), r.dist)
		if matchSearch(playerSearch, line1) then
			local hrp = r.hrp
			makeRow(playerList, i, line1, line2, nil, "game.Players." .. p.Name,
				function()
					if hrp then
						teleportTo(hrp.CFrame, true)
						setStatus("Dang bay toi " .. p.Name)
					else
						setStatus(p.Name .. " chua co nhan vat")
					end
				end)
		end
	end
	setStatus(string.format("Nguoi choi trong server: %d - bam de bay toi", #rows))
end

dynamicRefresh["Teleport"] = function()
	clearList(teleList)
	local root = myRoot()
	local order = 0

	local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
	local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
	if locations then
		order = order + 1
		makeSectionHeader(teleList, order, "Dia diem (Locations)")
		local locs, seenLoc = {}, {}
		for _, loc in ipairs(locations:GetChildren()) do
			if loc:IsA("BasePart") and loc.Name ~= "Sea" and not seenLoc[loc.Name] then
				seenLoc[loc.Name] = true
				local dist = root and (loc.Position - root.Position).Magnitude or 999999
				table.insert(locs, { loc = loc, dist = dist })
			end
		end
		table.sort(locs, function(a, b)
			return a.dist < b.dist
		end)
		for _, item in ipairs(locs) do
			if matchSearch(teleSearch, item.loc.Name) then
				order = order + 1
				local loc = item.loc
				local path = "game.Workspace._WorldOrigin.Locations." .. loc.Name
				makeRow(teleList, order, loc.Name,
					string.format("%s | cach %.0f stud", path, item.dist),
					nil, path, function()
						teleportTo(loc.CFrame + Vector3.new(0, 15, 0), true)
						setStatus("Dang bay toi " .. loc.Name)
					end)
			end
		end
	end

	local function addSection(titleText, folder)
		if not folder then
			return
		end
		order = order + 1
		makeSectionHeader(teleList, order, titleText)
		local items = {}
		for _, obj in ipairs(folder:GetChildren()) do
			if obj:IsA("Model") then
				local cf = modelCFrame(obj)
				local dist = (root and cf)
					and (cf.Position - root.Position).Magnitude or 999999
				table.insert(items, { obj = obj, cf = cf, dist = dist })
			end
		end
		table.sort(items, function(a, b)
			return a.dist < b.dist
		end)
		for _, item in ipairs(items) do
			local obj = item.obj
			if matchSearch(teleSearch, obj.Name) then
				order = order + 1
				local path = "game." .. obj:GetFullName()
				makeRow(teleList, order, obj.Name,
					string.format("%s | cach %.0f stud", path, item.dist),
					nil, path, function()
						local now = modelCFrame(obj) or item.cf
						if now then
							teleportTo(now, true)
							setStatus("Dang bay toi " .. obj.Name)
						else
							setStatus("Khong tim thay vi tri cua " .. obj.Name)
						end
					end)
			end
		end
	end

	addSection("NPC", Workspace:FindFirstChild("NPCs"))
	addSection("Dao / Dia diem (Map)", Workspace:FindFirstChild("Map"))
	setStatus("Bam de bay toi - sap xep theo khoang cach")
end

local remoteCache = nil

dynamicRefresh["Remotes"] = function()
	clearList(remoteList)
	if not remoteCache then
		setStatus("Dang quet toan bo game...")
		remoteCache = {}
		for _, obj in ipairs(game:GetDescendants()) do
			if obj:IsA("RemoteFunction") or obj:IsA("RemoteEvent")
				or obj:IsA("BindableFunction") or obj:IsA("BindableEvent") then
				table.insert(remoteCache, obj)
			end
		end
		table.sort(remoteCache, function(a, b)
			return a:GetFullName() < b:GetFullName()
		end)
	end
	local shown = 0
	for i, obj in ipairs(remoteCache) do
		if shown >= MAX_ROWS then
			break
		end
		local path = "game." .. obj:GetFullName()
		local desc = REMOTE_DESC[obj.Name]
		local line2 = desc and (obj.ClassName .. " - " .. desc) or obj.ClassName
		if matchSearch(remoteSearch, path .. " " .. line2) then
			shown = shown + 1
			makeRow(remoteList, i, path, line2, nil, path)
		end
	end
	setStatus(string.format("Tong %d remote toan game (hien %d)",
		#remoteCache, shown))
end

local expanded = {}

local function makeTreeRow(order, obj, depth)
	local children = obj:GetChildren()
	local hasChildren = #children > 0
	local isOpen = expanded[obj] == true
	local path = "game." .. obj:GetFullName()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 34)
	row.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = explorerList
	corner(row, 6)
	local indent = 8 + depth * 16
	local mainBtn = Instance.new("TextButton")
	mainBtn.Size = UDim2.new(1, -64, 1, 0)
	mainBtn.BackgroundTransparency = 1
	mainBtn.Text = ""
	mainBtn.AutoButtonColor = false
	mainBtn.Parent = row
	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.new(0, 18, 1, 0)
	arrow.Position = UDim2.new(0, indent, 0, 0)
	arrow.BackgroundTransparency = 1
	arrow.Text = hasChildren and (isOpen and "v" or ">") or "-"
	arrow.TextColor3 = Color3.fromRGB(120, 170, 255)
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 13
	arrow.Parent = mainBtn
	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, -indent - 24, 1, 0)
	name.Position = UDim2.new(0, indent + 20, 0, 0)
	name.BackgroundTransparency = 1
	name.Text = string.format("%s  [%s]%s", obj.Name, obj.ClassName,
		hasChildren and ("  (" .. #children .. ")") or "")
	name.TextColor3 = Color3.fromRGB(235, 240, 250)
	name.Font = Enum.Font.Gotham
	name.TextSize = 13
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.Parent = mainBtn
	local copyBtn = Instance.new("TextButton")
	copyBtn.Size = UDim2.new(0, 56, 0, 24)
	copyBtn.Position = UDim2.new(1, -60, 0.5, -12)
	copyBtn.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
	copyBtn.Text = "Copy"
	copyBtn.TextColor3 = Color3.fromRGB(120, 170, 255)
	copyBtn.Font = Enum.Font.GothamBold
	copyBtn.TextSize = 12
	copyBtn.BorderSizePixel = 0
	copyBtn.Parent = row
	corner(copyBtn, 6)
	copyBtn.MouseButton1Click:Connect(function()
		copyText(path)
	end)
	mainBtn.MouseButton1Click:Connect(function()
		if hasChildren then
			expanded[obj] = not isOpen
			dynamicRefresh["Explorer"]()
		else
			copyText(path)
		end
	end)
end

dynamicRefresh["Explorer"] = function()
	clearList(explorerList)
	local q = string.lower(explorerSearch.Text)
	if q ~= "" then
		local shown = 0
		for _, obj in ipairs(game:GetDescendants()) do
			if shown >= 300 then
				break
			end
			local path = "game." .. obj:GetFullName()
			if string.find(string.lower(path), q, 1, true) then
				shown = shown + 1
				makeRow(explorerList, shown, path, obj.ClassName, nil, path)
			end
		end
		setStatus(string.format("Tim thay %d ket qua (toi da 300)", shown))
		return
	end
	local count = 0
	local function walk(obj, depth)
		if count >= MAX_ROWS then
			return
		end
		count = count + 1
		makeTreeRow(count, obj, depth)
		if expanded[obj] then
			local children = obj:GetChildren()
			table.sort(children, function(a, b)
				return a.Name < b.Name
			end)
			for _, child in ipairs(children) do
				walk(child, depth + 1)
				if count >= MAX_ROWS then
					return
				end
			end
		end
	end
	for _, root in ipairs(roots) do
		walk(root, 0)
	end
	setStatus(count >= MAX_ROWS
		and ("Hien " .. MAX_ROWS .. " dong dau - dung tim kiem")
		or "Bam muc de mo/dong, nut Copy de copy duong dan")
end

----------------------------------------------------------------------
-- Icon noi dong/mo + phim tat
----------------------------------------------------------------------

local iconBtn = Instance.new("TextButton")
iconBtn.Name = "NexusIcon"
iconBtn.Size = UDim2.new(0, 52, 0, 52)
iconBtn.Position = UDim2.new(0, 16, 0.5, -26)
iconBtn.BackgroundColor3 = Color3.fromRGB(65, 115, 220)
iconBtn.Text = "N"
iconBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
iconBtn.Font = Enum.Font.GothamBold
iconBtn.TextSize = 24
iconBtn.BorderSizePixel = 0
iconBtn.AutoButtonColor = false
iconBtn.Parent = gui
corner(iconBtn, 26)

local function togglePanel()
	MainFrame.Visible = not MainFrame.Visible
	if MainFrame.Visible and dynamicRefresh[currentTabName] then
		dynamicRefresh[currentTabName]()
	end
end

local iconDrag, iconStart, iconPosStart, iconMoved = false, nil, nil, false
iconBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		iconDrag = true
		iconMoved = false
		iconStart = input.Position
		iconPosStart = iconBtn.Position
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if iconDrag and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local d = input.Position - iconStart
		if d.Magnitude > 8 then
			iconMoved = true
		end
		if iconMoved then
			iconBtn.Position = UDim2.new(iconPosStart.X.Scale,
				iconPosStart.X.Offset + d.X, iconPosStart.Y.Scale,
				iconPosStart.Y.Offset + d.Y)
		end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if iconDrag and (input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch) then
		iconDrag = false
		if not iconMoved then
			togglePanel()
		end
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.RightShift then
		togglePanel()
	end
end)

----------------------------------------------------------------------
-- Vong chay chinh + khoi dong
----------------------------------------------------------------------

selectTab("Combat")
setStatus("San sang - bat Auto Farm o tab Combat")

task.spawn(function()
	while gui.Parent do
		if autoFarm or autoChests or autoGrabFruit then
			local ok, err = pcall(farmStep)
			if not ok then
				farmStatus = "Loi: " .. tostring(err)
			end
		end
		task.wait(0.15)
	end
end)

task.spawn(function()
	while gui.Parent do
		task.wait(0.5)
		if MainFrame.Visible and currentTabName then
			if currentTabName == "Combat" then
				local level = dataValue(LocalPlayer, "Level") or 1
				local q = questForLevel(level)
				farmInfo1.Text = "Cap " .. tostring(level)
					.. " | Nhiem vu: " .. q[2] .. " (phan " .. q[4] .. ")"
				farmInfo2.Text = "Quai: " .. q[3] .. " | Dao: " .. q[5]
					.. " | Trong game: " .. questInGameText()
				farmInfo3.Text = "Trang thai: " .. farmStatus
			elseif dynamicRefresh[currentTabName]
				and currentTabName ~= "Explorer"
				and currentTabName ~= "Remotes"
				and currentTabName ~= "Teleport" then
				dynamicRefresh[currentTabName]()
			end
		end
	end
end)

task.spawn(function()
	task.wait(3)
	sendReport("script da chay")
	lastPeriodicReport = os.clock()
	if autoRedeem then
		task.wait(2)
		redeemAllCodes()
	end
	while gui.Parent do
		task.wait(3)
		if autoReport then
			local level = dataValue(LocalPlayer, "Level") or 1
			local questText = questInGameText()
			if lastReportLevel and level > lastReportLevel then
				sendReport("len cap " .. tostring(level))
				lastPeriodicReport = os.clock()
			elseif lastReportQuest and questText ~= lastReportQuest
				and questText ~= "chua nhan" then
				sendReport("nhiem vu thay doi")
				lastPeriodicReport = os.clock()
			elseif autoFarm and os.clock() - lastPeriodicReport > 300 then
				sendReport("bao cao dinh ky")
				lastPeriodicReport = os.clock()
			end
		end
	end
end)

print("[Nexus Panel v24] Da chay. Bam icon N de dong/mo panel.")
end)()
