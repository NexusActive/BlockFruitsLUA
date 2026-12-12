-- Nexus Hub v29 - Blox Fruits (Sea 1)
-- Clean Banana-style tab layout: Farm | Player | Teleport & Fruit | Visuals | Misc
-- Press icon N or RightShift to toggle panel.
--
-- Progress / Changelog:
--   v25: Removed Discord webhook/telemetry; centralized State/UI; fixed hover/tween/noclip/water bugs
--   v26: Streamlined into 5 Banana-style tabs (Farm, Player, World & Fruit, Visuals, Misc); fixed hit-hash attack
--   v27-v28: Fixed N button single-click toggle, PlayerGui parenting fallback, pcall-safe tween, startup toast
--   v29: Fixed quest->mob spawn flying (EnemySpawns), WalkSpeed/JumpPower Heartbeat bypass, ASCII UI icons

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

-- Centralized state
local State = {
	autoFarm = false,
	autoQuest = true,
	autoRedeem = true,
	fastAttack = true,
	bringMobs = false,
	farmBosses = false,
	weaponCategory = "Melee",
	hoverDist = 5,
	attackDelay = 0,
	tweenSpeed = 220,
	autoHaki = false,
	autoKen = false,
	autoStats = false,
	selectedStat = "Melee",
	walkSpeedOn = false,
	walkSpeedVal = 32,
	jumpPowerOn = false,
	jumpPowerVal = 75,
	infJump = false,
	noclip = false,
	flyOn = false,
	flySpeed = 80,
	espPlayer = false,
	espFruit = false,
	espChest = false,
	espBoss = false,
	autoChests = false,
	autoGrabFruit = false,
	autoStoreFruit = false,
	antiAfk = true,
	suppressCapture = false,
	capturedHitHash = nil,
	farmStatus = "Tat",
	lastQuestTry = 0,
	currentTarget = nil,
	isTweening = false,
	teleportTarget = nil,
	redeeming = false,
	lang = "vi",
}

----------------------------------------------------------------------
-- Bilingual (Vietnamese / English)
----------------------------------------------------------------------

local EN_MAP = {
	["Farm"] = "Farm",
	["Nhân vật"] = "Player",
	["Dịch chuyển & Trái"] = "World & Fruit",
	["Hiển thị"] = "Visuals",
	["Tiện ích"] = "Misc",
	["Tự farm quái"] = "Auto Farm Enemies",
	["Tự nhận nhiệm vụ (Sea 1)"] = "Auto Quest (Sea 1)",
	["Ưu tiên đánh Boss"] = "Prioritize Bosses",
	["Đánh nhanh (Net Remote)"] = "Fast Attack (Net Remote)",
	["Kéo quái lại gần"] = "Bring Nearby Mobs",
	["Loại vũ khí"] = "Weapon Category",
	["Độ cao trên đầu địch"] = "Hover Height",
	["Tốc độ bay"] = "Tween Speed",
	["Độ trễ đánh (ms)"] = "Attack Delay (ms)",
	["Trạng thái farm"] = "Farm Status",
	["Cài đặt Farm"] = "Farm Settings",
	["Haki & Chỉ số"] = "Haki & Stats",
	["Tự bật Buso Haki"] = "Auto Buso Haki",
	["Tự bật Ken (Quan sát)"] = "Auto Observation (Ken)",
	["Tự cộng điểm chỉ số"] = "Auto Allocate Stats",
	["Chỉ số ưu tiên"] = "Target Stat",
	["Di chuyển"] = "Movement",
	["Tốc độ chạy tùy chỉnh"] = "Custom WalkSpeed",
	["Tốc độ chạy"] = "WalkSpeed",
	["Lực nhảy tùy chỉnh"] = "Custom JumpPower",
	["Lực nhảy"] = "JumpPower",
	["Nhảy vô hạn"] = "Infinite Jump",
	["Xuyên tường"] = "Noclip",
	["Bay (Fly)"] = "Fly",
	["Tốc độ Fly"] = "Fly Speed",
	["Rương & Trái ác quỷ"] = "Chests & Fruits",
	["Tự nhặt rương"] = "Auto Collect Chests",
	["Tự nhặt trái rơi"] = "Auto Grab Fruits",
	["Tự cất trái vào kho"] = "Auto Store Fruits",
	["Mua trái ngẫu nhiên (Gacha)"] = "Buy Random Fruit (Gacha)",
	["Mở shop trái ác quỷ"] = "Open Devil Fruit Shop",
	["Dịch chuyển đảo / NPC"] = "Island / NPC Teleport",
	["Tìm đảo hoặc NPC..."] = "Search island or NPC...",
	["ESP & Hiệu năng"] = "ESP & Performance",
	["ESP người chơi"] = "Player ESP",
	["ESP trái ác quỷ"] = "Fruit ESP",
	["ESP rương"] = "Chest ESP",
	["ESP Boss"] = "Boss ESP",
	["Tăng FPS (giảm đồ họa)"] = "FPS Boost (Low Graphics)",
	["Ngôn ngữ / Language"] = "Language",
	["Giftcode x2 EXP"] = "Giftcodes (2x EXP)",
	["Tự nhập giftcode khi chạy"] = "Auto Redeem on Start",
	["Nhập toàn bộ giftcode"] = "Redeem All Giftcodes",
	["Server & Hệ thống"] = "Server & System",
	["Vào lại server này"] = "Rejoin Server",
	["Đổi server (Public)"] = "Server Hop (Public)",
}

local function tr(text)
	if State.lang == "en" and EN_MAP[text] then
		return EN_MAP[text]
	end
	return text
end

local function L(vi, en)
	return State.lang == "en" and en or vi
end

local langRegistry = {}

local function regLang(obj, viText, prop)
	table.insert(langRegistry, {
		obj = obj,
		vi = viText,
		prop = prop or "Text",
	})
	obj[prop or "Text"] = tr(viText)
end

local function setLanguage(newLang)
	State.lang = newLang
	for _, item in ipairs(langRegistry) do
		if item.obj and item.obj.Parent then
			item.obj[item.prop] = tr(item.vi)
		end
	end
end

----------------------------------------------------------------------
-- Capture hit authentication token from RE/RegisterHit
----------------------------------------------------------------------

pcall(function()
	local mt = getrawmetatable(game)
	local oldNamecall = mt.__namecall
	setreadonly(mt, false)
	mt.__namecall = newcclosure(function(self, ...)
		local method = getnamecallmethod()
		if not State.suppressCapture and method == "FireServer"
			and (self.Name == "RE/RegisterHit" or string.find(self.Name, "RegisterHit", 1, true)) then
			local n = select("#", ...)
			for i = n, 1, -1 do
				local v = select(i, ...)
				if type(v) == "string" and #v >= 6 then
					State.capturedHitHash = v
					break
				end
			end
		end
		return oldNamecall(self, ...)
	end)
	setreadonly(mt, true)
end)

----------------------------------------------------------------------
-- Character Helpers & Quest Data
----------------------------------------------------------------------

local function myRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function myHumanoid()
	local char = LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function dataValue(player, name)
	local data = player:FindFirstChild("Data")
	local v = data and data:FindFirstChild(name)
	return v and v.Value or nil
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

local function invokeCommF(...)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local cf = remotes and (remotes:FindFirstChild("CommF_") or remotes:FindFirstChild("CommF"))
	if not cf then
		return nil
	end
	State.suppressCapture = true
	local ok, res = pcall(cf.InvokeServer, cf, ...)
	State.suppressCapture = false
	return ok and res or nil
end

local function fireCommE(...)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local ce = remotes and remotes:FindFirstChild("CommE")
	if ce then
		State.suppressCapture = true
		pcall(ce.FireServer, ce, ...)
		State.suppressCapture = false
	end
end

local questCacheText, questCacheTime = nil, 0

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
			and not string.find(obj:GetFullName(), "NexusBloxPanel", 1, true) then
			local cur, total = string.match(obj.Text, "%((%d+)/(%d+)%)")
			if cur and total and tonumber(total) <= 30
				and not string.find(string.lower(obj.Text), "title", 1, true) then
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
	return questTitle() or L("Chua nhan", "None")
end

----------------------------------------------------------------------
-- Movement / Tween / Combat
----------------------------------------------------------------------

local function setSwimmingEnabled(enabled)
	local hum = myHumanoid()
	if hum then
		pcall(function()
			hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, enabled)
		end)
		if not enabled and hum:GetState() == Enum.HumanoidStateType.Swimming then
			hum:ChangeState(Enum.HumanoidStateType.Physics)
		end
	end
end

local function restoreCollision()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if part.Name == "HumanoidRootPart" or part.Name == "Torso"
				or part.Name == "UpperTorso" or part.Name == "LowerTorso" then
				part.CanCollide = true
			end
		end
	end
end

local function teleportTo(targetCFrame, force)
	local hrp = myRoot()
	if not hrp then
		return
	end
	if force then
		State.currentTarget = nil
	end
	local dest = targetCFrame + Vector3.new(0, 5, 0)
	if (hrp.Position - dest.Position).Magnitude < 40 then
		State.teleportTarget = nil
		hrp.CFrame = dest
		hrp.AssemblyLinearVelocity = Vector3.zero
		return
	end
	State.teleportTarget = dest
	if State.isTweening then
		return
	end
	State.isTweening = true
	task.spawn(function()
		local cruiseY = math.max(hrp.Position.Y, dest.Position.Y) + 18
		while State.teleportTarget do
			local root = myRoot()
			if not root then
				break
			end
			if State.autoFarm and State.currentTarget and not force then
				State.teleportTarget = nil
				break
			end
			root.Anchored = false
			setSwimmingEnabled(false)
			local delta = State.teleportTarget.Position - root.Position
			local dist = delta.Magnitude
			if dist < 8 then
				root.CFrame = State.teleportTarget
				root.AssemblyLinearVelocity = Vector3.zero
				State.teleportTarget = nil
				break
			end
			local dt = RunService.Heartbeat:Wait()
			local step = math.min(dist, math.max(State.tweenSpeed, 50) * dt)
			local newPos = root.Position + delta.Unit * step
			if dist > 60 and newPos.Y < cruiseY then
				newPos = Vector3.new(newPos.X, math.min(cruiseY, newPos.Y + step), newPos.Z)
			end
			local flatDir = Vector3.new(delta.X, 0, delta.Z)
			if flatDir.Magnitude > 0.5 then
				root.CFrame = CFrame.lookAt(newPos, newPos + flatDir.Unit)
			else
				root.CFrame = CFrame.new(newPos) * (root.CFrame - root.CFrame.Position)
			end
			root.AssemblyLinearVelocity = Vector3.zero
		end
		State.isTweening = false
		if not State.autoFarm and not State.noclip then
			setSwimmingEnabled(true)
			restoreCollision()
		end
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
	return part and part.CFrame or nil
end

local function equipTool()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local equipped = char:FindFirstChildOfClass("Tool")
	if equipped and (equipped.ToolTip == State.weaponCategory
		or string.find(string.lower(equipped.Name), string.lower(State.weaponCategory), 1, true)) then
		return equipped
	end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not backpack or not hum then
		return equipped
	end
	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") and (item.ToolTip == State.weaponCategory
			or string.find(string.lower(item.Name), string.lower(State.weaponCategory), 1, true)) then
			hum:EquipTool(item)
			return item
		end
	end
	if equipped then
		return equipped
	end
	local fallback = backpack:FindFirstChild("Combat") or backpack:FindFirstChildOfClass("Tool")
	if fallback then
		hum:EquipTool(fallback)
		return fallback
	end
	return nil
end

local cachedRegAttack, cachedRegHit = nil, nil
local function getNetCombatRemotes()
	if cachedRegAttack and cachedRegAttack.Parent and cachedRegHit and cachedRegHit.Parent then
		return cachedRegAttack, cachedRegHit
	end
	local modules = ReplicatedStorage:FindFirstChild("Modules")
	local net = modules and modules:FindFirstChild("Net")
	cachedRegAttack = net and net:FindFirstChild("RE/RegisterAttack")
	cachedRegHit = net and net:FindFirstChild("RE/RegisterHit")
	return cachedRegAttack, cachedRegHit
end

local lastToolActivate = 0

local function attackOnce(tool, mob)
	local now = os.clock()
	if tool and (now - lastToolActivate >= 0.35) then
		lastToolActivate = now
		pcall(function()
			tool:Activate()
		end)
	end
	if State.fastAttack and mob then
		local regAttack, regHit = getNetCombatRemotes()
		local hitPart = mob:FindFirstChild("Head") or mob:FindFirstChild("HumanoidRootPart")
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
			if #hitList == 0 then
				table.insert(hitList, { mob, hitPart })
			end
			State.suppressCapture = true
			pcall(regAttack.FireServer, regAttack, 0)
			if State.capturedHitHash then
				pcall(regHit.FireServer, regHit, hitPart, hitList, nil, State.capturedHitHash)
			else
				pcall(regHit.FireServer, regHit, hitPart, hitList)
			end
			State.suppressCapture = false
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	if not State.autoFarm or not State.currentTarget or not State.currentTarget.Parent then
		return
	end
	local hrp = myRoot()
	local mHrp = State.currentTarget:FindFirstChild("HumanoidRootPart")
	local hum = State.currentTarget:FindFirstChildOfClass("Humanoid")
	if hrp and mHrp and hum and hum.Health > 0 then
		setSwimmingEnabled(false)
		local yOffset = State.capturedHitHash and State.hoverDist or math.min(State.hoverDist, 2.5)
		local targetPos = mHrp.Position + Vector3.new(0, yOffset, 0)
		local delta = targetPos - hrp.Position
		local dist = delta.Magnitude
		local pos
		if dist <= 6 then
			pos = targetPos
		else
			local step = math.min(dist, math.max(State.tweenSpeed, 50) * dt)
			pos = hrp.Position + delta.Unit * step
		end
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
		local mob = State.currentTarget
		if State.autoFarm and mob and mob.Parent then
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local hrp = myRoot()
			local mHrp = mob:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and hrp and mHrp
				and (mHrp.Position - hrp.Position).Magnitude <= 45 then
				attackOnce(equipTool(), mob)
				local waitTime = (State.fastAttack and State.capturedHitHash)
					and math.max(State.attackDelay, 0.05)
					or 0.15
				task.wait(waitTime)
			else
				task.wait(0.1)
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
		if mob.Name == name or string.sub(mob.Name, 1, #name + 1) == (name .. " ") then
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

local function findEnemySpawn(mobName)
	local wo = Workspace:FindFirstChild("_WorldOrigin")
	local spawns = wo and wo:FindFirstChild("EnemySpawns")
	if not spawns then
		return nil
	end
	local root = myRoot()
	local best, bestDist = nil, math.huge
	for _, sp in ipairs(spawns:GetChildren()) do
		if sp:IsA("BasePart") and (sp.Name == mobName or string.sub(sp.Name, 1, #mobName + 1) == (mobName .. " ")
			or string.find(sp.Name, mobName, 1, true)) then
			local d = root and (sp.Position - root.Position).Magnitude or 0
			if d < bestDist then
				best, bestDist = sp, d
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
	if not State.bringMobs then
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
				mHrp.AssemblyLinearVelocity = Vector3.zero
				mHum.WalkSpeed = 0
			end
		end
	end
end

local function findFruitHandle()
	local root = myRoot()
	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj:IsA("Tool") and string.find(obj.Name, "Fruit", 1, true) then
			local handle = obj:FindFirstChild("Handle")
			if handle and root and (handle.Position - root.Position).Magnitude <= 1500 then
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

	if State.autoGrabFruit then
		local handle = findFruitHandle()
		if handle then
			State.currentTarget = nil
			State.farmStatus = L("Nhat trai roi", "Grabbing fruit")
			teleportTo(handle.CFrame)
			task.wait(0.4)
			return
		end
	end

	if State.autoChests then
		local chestPart = findChestPart()
		if chestPart then
			State.currentTarget = nil
			State.farmStatus = L("Nhat ruong", "Collecting chest")
			teleportTo(chestPart.CFrame)
			task.wait(0.4)
			return
		end
	end

	if not State.autoFarm then
		return
	end

	local mob = State.farmBosses and findBoss() or nil
	if not mob then
		mob = findMob(mobName)
	end

	if mob then
		local mhrp = mob:FindFirstChild("HumanoidRootPart")
		local hum = mob:FindFirstChildOfClass("Humanoid")
		if mhrp and hum and hum.Health > 0 then
			if State.autoQuest and not questActive()
				and os.clock() - State.lastQuestTry > 4 then
				State.lastQuestTry = os.clock()
				State.farmStatus = L("Nhan nhiem vu ", "Accepting quest ") .. questName
				invokeCommF("StartQuest", questName, part)
			end
			State.farmStatus = string.format(
				L("Danh %s (HP %d/%d)", "Fighting %s (HP %d/%d)"),
				mob.Name, math.floor(hum.Health), math.floor(hum.MaxHealth)
			)
			if mhrp.Size.X < 10 then
				mhrp.Size = Vector3.new(12, 12, 12)
				mhrp.CanCollide = false
			end
			bringNearbyMobs(mhrp.CFrame)
			State.teleportTarget = nil
			State.currentTarget = mob
			equipTool()
			return
		end
	end

	State.currentTarget = nil
	-- If quest is not active yet, fly to NPC and accept it first
	if State.autoQuest and not questActive() then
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
		if npcPos and (hrp.Position - npcPos).Magnitude > 15 then
			State.farmStatus = L("Bay toi NPC ", "Flying to NPC ") .. questName
			teleportTo(CFrame.new(npcPos + Vector3.new(0, 10, 0)))
			task.wait(0.4)
			return
		end
		if os.clock() - State.lastQuestTry > 3 then
			State.lastQuestTry = os.clock()
			State.farmStatus = L("Nhan nhiem vu ", "Accepting quest ") .. questName
			invokeCommF("StartQuest", questName, part)
			questCacheTime = 0
			task.wait(0.4)
			return
		end
	end

	-- Quest is active (or autoQuest off) and no mob in range: fly to enemy spawn area!
	local sp = findEnemySpawn(mobName)
	if sp and (hrp.Position - sp.Position).Magnitude > 25 then
		State.farmStatus = L("Bay toi bai quai ", "Flying to ") .. mobName
		teleportTo(sp.CFrame + Vector3.new(0, 15, 0))
		task.wait(0.4)
		return
	end

	State.farmStatus = L("Cho ", "Waiting for ") .. mobName .. L(" o ", " at ") .. island
end

----------------------------------------------------------------------
-- Giftcodes / Server Hop / FPS Boost
----------------------------------------------------------------------

local REDEEM_CODES = {
	"EASTEREXP", "Sub2CaptainMaui",
	"Sub2Fer999", "Enyu_is_Pro", "Magicbus", "JCWK", "kittgaming",
	"Bluxxy", "Starcodeheo", "StrawHatMaine", "Sub2Daigrock",
	"Sub2NoobMaster123", "Sub2OfficialNoobie", "TantaiGaming",
	"TheGreatAce", "Axiore", "SUB2GAMERROBOT_EXP1",
	"KITT_RESET", "SUB2GAMERROBOT_RESET1", "Sub2UncleKizaru",
	"BIGNEWS", "FUDD10", "fudd10_v2", "CHANDLER",
}

local setStatus = function(_) end

local function redeemAllCodes()
	if State.redeeming then
		return
	end
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local redeem = remotes and remotes:FindFirstChild("Redeem")
	if not redeem then
		setStatus(L("Khong tim thay Remote Redeem", "Redeem remote not found"))
		return
	end
	State.redeeming = true
	task.spawn(function()
		local okCount = 0
		for _, code in ipairs(REDEEM_CODES) do
			State.suppressCapture = true
			local ok = pcall(redeem.InvokeServer, redeem, code)
			State.suppressCapture = false
			if ok then
				okCount = okCount + 1
			end
			task.wait(0.25)
		end
		State.redeeming = false
		setStatus(string.format(
			L("Da nhap xong %d/%d giftcode", "Redeemed %d/%d giftcodes"),
			okCount, #REDEEM_CODES
		))
	end)
end

local function serverHop()
	task.spawn(function()
		local url = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",
			game.PlaceId
		)
		local ok, raw = pcall(game.HttpGet, game, url)
		if not ok or not raw then
			setStatus(L("Khong lay duoc danh sach server", "Failed to fetch servers"))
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
		setStatus(L("Khong tim thay server trong", "No open server found"))
	end)
end

local function fpsBoost()
	task.spawn(function()
		Lighting.FogEnd = 9e9
		Lighting.GlobalShadows = false
		local desc = Workspace:GetDescendants()
		for i, v in ipairs(desc) do
			if v:IsA("ParticleEmitter") or v:IsA("Trail") then
				v.Enabled = false
			elseif v:IsA("BasePart") then
				v.Material = Enum.Material.SmoothPlastic
				v.CastShadow = false
			end
			if i % 2000 == 0 then
				task.wait()
			end
		end
		setStatus(L("Da giam do hoa tang FPS", "FPS boost applied"))
	end)
end

----------------------------------------------------------------------
-- Background Loops: Noclip / WalkSpeed / Jump / Fly / ESP / Buffs
----------------------------------------------------------------------

RunService.Stepped:Connect(function()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	if State.noclip or State.autoFarm or State.autoChests or State.autoGrabFruit or State.isTweening then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	local hum = myHumanoid()
	local hrp = myRoot()
	if not hum or not hrp then
		return
	end
	if State.walkSpeedOn then
		hum.WalkSpeed = State.walkSpeedVal
		-- Fallback CFrame speed boost if game script resets WalkSpeed
		if hum.MoveDirection.Magnitude > 0 and not State.autoFarm and not State.isTweening and not State.flyOn then
			local extra = math.max(0, State.walkSpeedVal - 20)
			if extra > 0 then
				hrp.CFrame = hrp.CFrame + (hum.MoveDirection * extra * dt)
			end
		end
	end
	if State.jumpPowerOn then
		hum.UseJumpPower = true
		hum.JumpPower = State.jumpPowerVal
	end
end)

UserInputService.JumpRequest:Connect(function()
	local hum = myHumanoid()
	local hrp = myRoot()
	if not hum then
		return
	end
	if State.infJump then
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
	if State.jumpPowerOn and hrp then
		local st = hum:GetState()
		if State.infJump or st ~= Enum.HumanoidStateType.Freefall then
			task.defer(function()
				if hrp and hrp.Parent then
					local v = hrp.AssemblyLinearVelocity
					hrp.AssemblyLinearVelocity = Vector3.new(v.X, State.jumpPowerVal, v.Z)
				end
			end)
		end
	end
end)

LocalPlayer.Idled:Connect(function()
	if State.antiAfk then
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
	if not State.flyOn or not hrp or not hum then
		if flyBV then
			flyBV:Destroy()
			flyBV = nil
		end
		if flyBG then
			flyBG:Destroy()
			flyBG = nil
		end
		if hum and hum.PlatformStand and not State.autoFarm then
			hum.PlatformStand = false
		end
		return
	end
	hum.PlatformStand = true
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
		vel = moveDir * State.flySpeed
		vel = Vector3.new(vel.X, camCF.LookVector.Y * State.flySpeed, vel.Z)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		vel = vel + Vector3.new(0, State.flySpeed, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		vel = vel - Vector3.new(0, State.flySpeed, 0)
	end
	flyBV.Velocity = vel
	flyBG.CFrame = camCF
end)

-- ESP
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
	bb.Size = UDim2.new(0, 180, 0, 34)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Parent = guiRef
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = color
	lbl.TextStrokeTransparency = 0.25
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

		if State.espPlayer and hrp then
			local items = {}
			for _, plr in ipairs(Players:GetPlayers()) do
				local char = plr.Character
				local pHrp = char and char:FindFirstChild("HumanoidRootPart")
				if plr ~= LocalPlayer and pHrp then
					table.insert(items, {
						part = pHrp,
						key = "PLR_" .. plr.Name,
						text = string.format("%s [%dm]", plr.DisplayName,
							math.floor((hrp.Position - pHrp.Position).Magnitude)),
						color = Color3.fromRGB(90, 210, 255),
					})
				end
			end
			espScan("PLR_", items)
		else
			clearEsp("PLR_")
		end

		if State.espFruit and hrp then
			local items = {}
			for _, obj in ipairs(Workspace:GetChildren()) do
				if obj:IsA("Tool") and string.find(obj.Name, "Fruit", 1, true) then
					local handle = obj:FindFirstChild("Handle")
					if handle then
						table.insert(items, {
							part = handle,
							key = "FRT_" .. obj:GetDebugId(),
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

		if State.espChest and hrp then
			local items = {}
			local folder = Workspace:FindFirstChild("ChestModels")
			if folder then
				for _, chest in ipairs(folder:GetChildren()) do
					local part = chest:IsA("BasePart") and chest or chest.PrimaryPart
						or chest:FindFirstChildWhichIsA("BasePart")
					if part then
						table.insert(items, {
							part = part,
							key = "CHS_" .. chest:GetDebugId(),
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

		if State.espBoss and hrp then
			local items = {}
			local folder = Workspace:FindFirstChild("Enemies")
			if folder then
				for _, mob in ipairs(folder:GetChildren()) do
					if SEA1_BOSSES[mob.Name] then
						local mHrp = mob:FindFirstChild("HumanoidRootPart")
						local mHum = mob:FindFirstChildOfClass("Humanoid")
						if mHrp and mHum and mHum.Health > 0 then
							table.insert(items, {
								part = mHrp,
								key = "BOS_" .. mob:GetDebugId(),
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

		if State.autoStats then
			local pts = dataValue(LocalPlayer, "Points")
			if pts and pts > 0 then
				invokeCommF("AddPoint", State.selectedStat, math.min(pts, 5))
			end
		end
		if State.autoHaki and LocalPlayer.Character
			and not LocalPlayer.Character:FindFirstChild("HasBuso") then
			invokeCommF("Buso")
		end
		if State.autoKen then
			fireCommE("Ken", true)
		end
		if State.autoStoreFruit then
			local containers = { LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character }
			for _, cont in ipairs(containers) do
				if cont then
					for _, item in ipairs(cont:GetChildren()) do
						if item:IsA("Tool") and string.find(item.Name, "Fruit", 1, true) then
							local fruitKey = string.gsub(item.Name, " Fruit", "")
							invokeCommF("StoreFruit", fruitKey .. "-" .. fruitKey, item)
						end
					end
				end
			end
		end
	end
end)

----------------------------------------------------------------------
-- UI System (Banana-style Clean Functional Tabs)
----------------------------------------------------------------------

local okUI, errUI = xpcall(function()
	local GUI_NAME = "NexusBloxPanel"

	local THEME = {
		bg = Color3.fromRGB(13, 15, 22),
		header = Color3.fromRGB(18, 21, 31),
		sidebar = Color3.fromRGB(17, 20, 29),
		content = Color3.fromRGB(17, 20, 29),
		card = Color3.fromRGB(25, 29, 42),
		stroke = Color3.fromRGB(45, 53, 74),
		accent = Color3.fromRGB(250, 204, 21),
		accentDark = Color3.fromRGB(37, 99, 235),
		success = Color3.fromRGB(34, 197, 94),
		text = Color3.fromRGB(241, 245, 249),
		subtext = Color3.fromRGB(148, 163, 184),
		muted = Color3.fromRGB(71, 85, 105),
	}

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

	local gui = Instance.new("ScreenGui")
	gui.Name = GUI_NAME
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local parent = getParent()
	local old = parent:FindFirstChild(GUI_NAME)
	if old then
		old:Destroy()
	end
	local mounted = pcall(function()
		gui.Parent = parent
	end)
	if not mounted or not gui.Parent then
		local pg = LocalPlayer:WaitForChild("PlayerGui")
		local oldPg = pg:FindFirstChild(GUI_NAME)
		if oldPg then
			oldPg:Destroy()
		end
		gui.Parent = pg
	end
	guiRef = gui

	local function corner(obj, r)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r or 8)
		c.Parent = obj
		return c
	end

	local function stroke(obj, color, thickness)
		local s = Instance.new("UIStroke")
		s.Color = color or THEME.stroke
		s.Thickness = thickness or 1
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = obj
		return s
	end

	local function tween(obj, dur, props)
		pcall(function()
			TweenService:Create(obj, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
		end)
	end

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.BackgroundColor3 = THEME.bg
	MainFrame.BorderSizePixel = 0
	MainFrame.Active = true
	MainFrame.ClipsDescendants = true
	MainFrame.Parent = gui
	corner(MainFrame, 12)
	stroke(MainFrame, THEME.stroke, 1.5)

	local Sidebar, ContentHolder, StatusBar, StatusLabel

	local function fitPanel()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1000, 650)
		local w = math.clamp(vp.X * 0.90, 360, 620)
		local h = math.clamp(vp.Y * 0.86, 320, 440)
		MainFrame.Size = UDim2.new(0, w, 0, h)
		MainFrame.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
		local sideW = math.clamp(w * 0.27, 112, 152)
		if Sidebar then
			Sidebar.Size = UDim2.new(0, sideW, 1, -84)
			Sidebar.Position = UDim2.new(0, 10, 0, 52)
		end
		if ContentHolder then
			ContentHolder.Size = UDim2.new(1, -sideW - 28, 1, -84)
			ContentHolder.Position = UDim2.new(0, sideW + 18, 0, 52)
		end
	end
	fitPanel()
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitPanel)
	end

	-- Header
	local Header = Instance.new("Frame")
	Header.Size = UDim2.new(1, 0, 0, 44)
	Header.BackgroundColor3 = THEME.header
	Header.BorderSizePixel = 0
	Header.Parent = MainFrame

	local HeaderLine = Instance.new("Frame")
	HeaderLine.Size = UDim2.new(1, 0, 0, 1)
	HeaderLine.Position = UDim2.new(0, 0, 1, -1)
	HeaderLine.BackgroundColor3 = THEME.stroke
	HeaderLine.BorderSizePixel = 0
	HeaderLine.Parent = Header

	local BrandDot = Instance.new("Frame")
	BrandDot.Size = UDim2.new(0, 10, 0, 10)
	BrandDot.Position = UDim2.new(0, 14, 0.5, -5)
	BrandDot.BackgroundColor3 = THEME.accent
	BrandDot.BorderSizePixel = 0
	BrandDot.Parent = Header
	corner(BrandDot, 5)

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(0, 120, 1, 0)
	TitleLabel.Position = UDim2.new(0, 32, 0, 0)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = "NEXUS HUB"
	TitleLabel.TextColor3 = THEME.text
	TitleLabel.Font = Enum.Font.GothamBold
	TitleLabel.TextSize = 15
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.Parent = Header

	local SubBadge = Instance.new("TextLabel")
	SubBadge.Size = UDim2.new(0, 104, 0, 20)
	SubBadge.Position = UDim2.new(0, 134, 0.5, -10)
	SubBadge.BackgroundColor3 = Color3.fromRGB(32, 34, 48)
	SubBadge.Text = "Blox Fruits | S1"
	SubBadge.TextColor3 = THEME.accent
	SubBadge.Font = Enum.Font.GothamSemibold
	SubBadge.TextSize = 11
	SubBadge.BorderSizePixel = 0
	SubBadge.Parent = Header
	corner(SubBadge, 6)

	local LangPill = Instance.new("TextButton")
	LangPill.Size = UDim2.new(0, 38, 0, 24)
	LangPill.Position = UDim2.new(1, -110, 0.5, -12)
	LangPill.BackgroundColor3 = THEME.card
	LangPill.Text = "VI"
	LangPill.TextColor3 = THEME.accent
	LangPill.Font = Enum.Font.GothamBold
	LangPill.TextSize = 11
	LangPill.BorderSizePixel = 0
	LangPill.Parent = Header
	corner(LangPill, 6)
	stroke(LangPill, THEME.stroke, 1)
	LangPill.MouseButton1Click:Connect(function()
		local nextLang = State.lang == "vi" and "en" or "vi"
		setLanguage(nextLang)
		LangPill.Text = string.upper(nextLang)
	end)

	local MinBtn = Instance.new("TextButton")
	MinBtn.Size = UDim2.new(0, 26, 0, 26)
	MinBtn.Position = UDim2.new(1, -66, 0.5, -13)
	MinBtn.BackgroundColor3 = THEME.card
	MinBtn.Text = "-"
	MinBtn.TextColor3 = THEME.text
	MinBtn.Font = Enum.Font.GothamBold
	MinBtn.TextSize = 13
	MinBtn.BorderSizePixel = 0
	MinBtn.Parent = Header
	corner(MinBtn, 6)

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(0, 26, 0, 26)
	CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
	CloseBtn.BackgroundColor3 = Color3.fromRGB(160, 45, 55)
	CloseBtn.Text = "X"
	CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.TextSize = 12
	CloseBtn.BorderSizePixel = 0
	CloseBtn.Parent = Header
	corner(CloseBtn, 6)

	CloseBtn.MouseButton1Click:Connect(function()
		MainFrame.Visible = false
	end)

	local minimized = false
	local fullHeight = 440
	MinBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		Sidebar.Visible = not minimized
		ContentHolder.Visible = not minimized
		StatusBar.Visible = not minimized
		if minimized then
			fullHeight = MainFrame.Size.Y.Offset
			tween(MainFrame, 0.16, { Size = UDim2.new(0, MainFrame.Size.X.Offset, 0, 44) })
		else
			tween(MainFrame, 0.16, { Size = UDim2.new(0, MainFrame.Size.X.Offset, 0, fullHeight) })
		end
		MinBtn.Text = minimized and "+" or "-"
	end)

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
			MainFrame.Position = UDim2.new(
				frameStart.X.Scale, frameStart.X.Offset + d.X,
				frameStart.Y.Scale, frameStart.Y.Offset + d.Y
			)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	-- Sidebar & Content
	Sidebar = Instance.new("ScrollingFrame")
	Sidebar.BackgroundColor3 = THEME.sidebar
	Sidebar.BorderSizePixel = 0
	Sidebar.ScrollBarThickness = 2
	Sidebar.ScrollBarImageColor3 = THEME.muted
	Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
	Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Sidebar.Parent = MainFrame
	corner(Sidebar, 10)
	stroke(Sidebar, THEME.stroke, 1)

	local SideLayout = Instance.new("UIListLayout")
	SideLayout.Padding = UDim.new(0, 5)
	SideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
	SideLayout.Parent = Sidebar

	local SidePad = Instance.new("UIPadding")
	SidePad.PaddingTop = UDim.new(0, 8)
	SidePad.PaddingBottom = UDim.new(0, 8)
	SidePad.Parent = Sidebar

	ContentHolder = Instance.new("Frame")
	ContentHolder.BackgroundColor3 = THEME.content
	ContentHolder.BorderSizePixel = 0
	ContentHolder.Parent = MainFrame
	corner(ContentHolder, 10)
	stroke(ContentHolder, THEME.stroke, 1)

	StatusBar = Instance.new("Frame")
	StatusBar.Size = UDim2.new(1, -20, 0, 22)
	StatusBar.Position = UDim2.new(0, 10, 1, -26)
	StatusBar.BackgroundTransparency = 1
	StatusBar.Parent = MainFrame

	local StatusDot = Instance.new("Frame")
	StatusDot.Size = UDim2.new(0, 7, 0, 7)
	StatusDot.Position = UDim2.new(0, 4, 0.5, -3)
	StatusDot.BackgroundColor3 = THEME.success
	StatusDot.BorderSizePixel = 0
	StatusDot.Parent = StatusBar
	corner(StatusDot, 4)

	StatusLabel = Instance.new("TextLabel")
	StatusLabel.Size = UDim2.new(1, -54, 1, 0)
	StatusLabel.Position = UDim2.new(0, 16, 0, 0)
	StatusLabel.BackgroundTransparency = 1
	StatusLabel.Text = ""
	StatusLabel.TextColor3 = THEME.subtext
	StatusLabel.Font = Enum.Font.Gotham
	StatusLabel.TextSize = 11
	StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
	StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
	StatusLabel.Parent = StatusBar

	local VerLabel = Instance.new("TextLabel")
	VerLabel.Size = UDim2.new(0, 34, 1, 0)
	VerLabel.Position = UDim2.new(1, -34, 0, 0)
	VerLabel.BackgroundTransparency = 1
	VerLabel.Text = "v29"
	VerLabel.TextColor3 = THEME.muted
	VerLabel.Font = Enum.Font.GothamBold
	VerLabel.TextSize = 11
	VerLabel.TextXAlignment = Enum.TextXAlignment.Right
	VerLabel.Parent = StatusBar

	setStatus = function(text)
		StatusLabel.Text = text
	end

	fitPanel()

	local Tabs = {}
	local TabButtons = {}
	local TabIndicators = {}
	local currentTabName = nil
	local onTabSelect = {}
	local sideOrder = 0

	local function selectTab(name)
		currentTabName = name
		for tName, tPage in pairs(Tabs) do
			tPage.Visible = (tName == name)
		end
		for tName, tBtn in pairs(TabButtons) do
			local active = (tName == name)
			tween(tBtn, 0.14, {
				BackgroundColor3 = active and Color3.fromRGB(32, 36, 52) or THEME.sidebar,
				TextColor3 = active and THEME.text or THEME.subtext,
			})
			if TabIndicators[tName] then
				TabIndicators[tName].Visible = active
			end
		end
		if onTabSelect[name] then
			onTabSelect[name]()
		end
	end

	local function createTab(name, displayVi)
		sideOrder = sideOrder + 1
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -12, 0, 34)
		btn.BackgroundColor3 = THEME.sidebar
		btn.Text = "  " .. tr(displayVi)
		btn.TextColor3 = THEME.subtext
		btn.Font = Enum.Font.GothamSemibold
		btn.TextSize = 12
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.TextTruncate = Enum.TextTruncate.AtEnd
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.LayoutOrder = sideOrder
		btn.Parent = Sidebar
		corner(btn, 7)

		local ind = Instance.new("Frame")
		ind.Size = UDim2.new(0, 3, 0, 18)
		ind.Position = UDim2.new(0, 2, 0.5, -9)
		ind.BackgroundColor3 = THEME.accent
		ind.BorderSizePixel = 0
		ind.Visible = false
		ind.Parent = btn
		corner(ind, 2)

		regLang(btn, displayVi)
		TabButtons[name] = btn
		TabIndicators[name] = ind
		btn.MouseButton1Click:Connect(function()
			selectTab(name)
		end)

		local page = Instance.new("ScrollingFrame")
		page.Size = UDim2.new(1, -16, 1, -16)
		page.Position = UDim2.new(0, 8, 0, 8)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.ScrollBarImageColor3 = THEME.muted
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Visible = false
		page.Parent = ContentHolder
		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 7)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page
		local pad = Instance.new("UIPadding")
		pad.PaddingRight = UDim.new(0, 6)
		pad.PaddingBottom = UDim.new(0, 6)
		pad.Parent = page
		Tabs[name] = page
		return page
	end

	-- UI Components
	local UI = {}

	function UI.toggle(parentFrame, labelText, defaultVal, callback)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = THEME.card
		row.BorderSizePixel = 0
		row.Parent = parentFrame
		corner(row, 8)
		stroke(row, THEME.stroke, 1)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -68, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = tr(labelText)
		lbl.TextColor3 = THEME.text
		lbl.Font = Enum.Font.Gotham
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row
		regLang(lbl, labelText)

		local state = defaultVal
		local track = Instance.new("TextButton")
		track.Size = UDim2.new(0, 44, 0, 22)
		track.Position = UDim2.new(1, -56, 0.5, -11)
		track.BackgroundColor3 = state and THEME.success or THEME.muted
		track.Text = ""
		track.BorderSizePixel = 0
		track.AutoButtonColor = false
		track.Parent = row
		corner(track, 11)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 16, 0, 16)
		knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.BorderSizePixel = 0
		knob.Parent = track
		corner(knob, 8)

		track.MouseButton1Click:Connect(function()
			state = not state
			tween(track, 0.14, { BackgroundColor3 = state and THEME.success or THEME.muted })
			tween(knob, 0.14, {
				Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
			})
			callback(state)
		end)
	end

	function UI.slider(parentFrame, labelText, minVal, maxVal, defaultVal, callback)
		local box = Instance.new("Frame")
		box.Size = UDim2.new(1, 0, 0, 54)
		box.BackgroundColor3 = THEME.card
		box.BorderSizePixel = 0
		box.Parent = parentFrame
		corner(box, 8)
		stroke(box, THEME.stroke, 1)

		local val = defaultVal
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -70, 0, 24)
		lbl.Position = UDim2.new(0, 12, 0, 4)
		lbl.BackgroundTransparency = 1
		lbl.Text = tr(labelText)
		lbl.TextColor3 = THEME.text
		lbl.Font = Enum.Font.Gotham
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = box
		regLang(lbl, labelText)

		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.new(0, 48, 0, 20)
		badge.Position = UDim2.new(1, -58, 0, 6)
		badge.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
		badge.Text = tostring(val)
		badge.TextColor3 = THEME.accent
		badge.Font = Enum.Font.GothamBold
		badge.TextSize = 11
		badge.BorderSizePixel = 0
		badge.Parent = box
		corner(badge, 5)

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -24, 0, 6)
		track.Position = UDim2.new(0, 12, 0, 37)
		track.BackgroundColor3 = Color3.fromRGB(40, 46, 64)
		track.BorderSizePixel = 0
		track.Parent = box
		corner(track, 3)

		local initRel = math.clamp((val - minVal) / (maxVal - minVal), 0, 1)
		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(initRel, 0, 1, 0)
		fill.BackgroundColor3 = THEME.accent
		fill.BorderSizePixel = 0
		fill.Parent = track
		corner(fill, 3)

		local thumb = Instance.new("Frame")
		thumb.Size = UDim2.new(0, 14, 0, 14)
		thumb.AnchorPoint = Vector2.new(0.5, 0.5)
		thumb.Position = UDim2.new(initRel, 0, 0.5, 0)
		thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		thumb.BorderSizePixel = 0
		thumb.Parent = track
		corner(thumb, 7)

		local draggingSlider = false
		local function updateFromInput(inputPos)
			local rel = math.clamp((inputPos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
			val = math.floor(minVal + (maxVal - minVal) * rel)
			fill.Size = UDim2.new(rel, 0, 1, 0)
			thumb.Position = UDim2.new(rel, 0, 0.5, 0)
			badge.Text = tostring(val)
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

	function UI.button(parentFrame, labelText, callback)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 36)
		btn.BackgroundColor3 = THEME.accentDark
		btn.Text = tr(labelText)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.GothamSemibold
		btn.TextSize = 13
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Parent = parentFrame
		corner(btn, 8)
		regLang(btn, labelText)
		btn.MouseEnter:Connect(function()
			tween(btn, 0.12, { BackgroundColor3 = Color3.fromRGB(52, 118, 245) })
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, 0.12, { BackgroundColor3 = THEME.accentDark })
		end)
		btn.MouseButton1Click:Connect(callback)
	end

	function UI.cycle(parentFrame, labelText, options, defaultIdx, callback)
		local idx = defaultIdx or 1
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, 0, 0, 38)
		row.BackgroundColor3 = THEME.card
		row.Text = ""
		row.BorderSizePixel = 0
		row.AutoButtonColor = false
		row.Parent = parentFrame
		corner(row, 8)
		stroke(row, THEME.stroke, 1)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -135, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = tr(labelText)
		lbl.TextColor3 = THEME.text
		lbl.Font = Enum.Font.Gotham
		lbl.TextSize = 13
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = row
		regLang(lbl, labelText)

		local pill = Instance.new("TextLabel")
		pill.Size = UDim2.new(0, 116, 0, 24)
		pill.Position = UDim2.new(1, -126, 0.5, -12)
		pill.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
		pill.Text = options[idx] .. " >"
		pill.TextColor3 = THEME.accent
		pill.Font = Enum.Font.GothamSemibold
		pill.TextSize = 11
		pill.BorderSizePixel = 0
		pill.Parent = row
		corner(pill, 6)

		row.MouseButton1Click:Connect(function()
			idx = (idx % #options) + 1
			pill.Text = options[idx] .. " >"
			callback(options[idx])
		end)
	end

	function UI.header(parentFrame, text)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 22)
		lbl.BackgroundTransparency = 1
		lbl.Text = tr(text)
		lbl.TextColor3 = THEME.accent
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = parentFrame
		regLang(lbl, text)
		return lbl
	end

	function UI.infoCard(parentFrame)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(1, 0, 0, 74)
		card.BackgroundColor3 = Color3.fromRGB(20, 24, 36)
		card.BorderSizePixel = 0
		card.Parent = parentFrame
		corner(card, 8)
		stroke(card, THEME.stroke, 1)

		local lines = {}
		for i = 1, 3 do
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -20, 0, 20)
			lbl.Position = UDim2.new(0, 10, 0, 6 + (i - 1) * 21)
			lbl.BackgroundTransparency = 1
			lbl.Text = ""
			lbl.TextColor3 = (i == 3) and THEME.accent or THEME.text
			lbl.Font = (i == 3) and Enum.Font.GothamSemibold or Enum.Font.Gotham
			lbl.TextSize = 12
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.Parent = card
			lines[i] = lbl
		end
		return lines[1], lines[2], lines[3]
	end

	----------------------------------------------------------------------
	-- Build 5 Clean Functional Tabs (Banana-style)
	----------------------------------------------------------------------

	local FarmTab = createTab("Farm", "Farm")
	local PlayerTab = createTab("Player", "Nhân vật")
	local WorldTab = createTab("World", "Dịch chuyển & Trái")
	local VisualTab = createTab("Visuals", "Hiển thị")
	local MiscTab = createTab("Misc", "Tiện ích")

	-- 1. Farm Tab
	UI.header(FarmTab, "Cài đặt Farm")
	UI.toggle(FarmTab, "Tự farm quái", false, function(v)
		State.autoFarm = v
		if not v then
			State.currentTarget = nil
			State.teleportTarget = nil
			local hrp = myRoot()
			if hrp then
				hrp.Anchored = false
				hrp.AssemblyLinearVelocity = Vector3.zero
			end
			setSwimmingEnabled(true)
			restoreCollision()
			State.farmStatus = L("Tat", "Off")
		end
	end)
	UI.toggle(FarmTab, "Tự nhận nhiệm vụ (Sea 1)", true, function(v) State.autoQuest = v end)
	UI.toggle(FarmTab, "Ưu tiên đánh Boss", false, function(v) State.farmBosses = v end)
	UI.toggle(FarmTab, "Đánh nhanh (Net Remote)", true, function(v) State.fastAttack = v end)
	UI.toggle(FarmTab, "Kéo quái lại gần", false, function(v) State.bringMobs = v end)
	UI.cycle(FarmTab, "Loại vũ khí", { "Melee", "Sword", "Blox Fruit", "Gun" }, 1, function(v)
		State.weaponCategory = v
	end)
	UI.slider(FarmTab, "Độ cao trên đầu địch", 3, 25, 5, function(v) State.hoverDist = v end)
	UI.slider(FarmTab, "Độ trễ đánh (ms)", 0, 200, 0, function(v) State.attackDelay = v / 1000 end)
	UI.slider(FarmTab, "Tốc độ bay", 100, 500, 220, function(v) State.tweenSpeed = v end)

	UI.header(FarmTab, "Trạng thái farm")
	local farmInfo1, farmInfo2, farmInfo3 = UI.infoCard(FarmTab)

	-- 2. Player Tab
	UI.header(PlayerTab, "Haki & Chỉ số")
	UI.toggle(PlayerTab, "Tự bật Buso Haki", false, function(v) State.autoHaki = v end)
	UI.toggle(PlayerTab, "Tự bật Ken (Quan sát)", false, function(v) State.autoKen = v end)
	UI.toggle(PlayerTab, "Tự cộng điểm chỉ số", false, function(v) State.autoStats = v end)
	UI.cycle(PlayerTab, "Chỉ số ưu tiên", { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, 1, function(v)
		State.selectedStat = v
	end)

	UI.header(PlayerTab, "Di chuyển")
	UI.toggle(PlayerTab, "Tốc độ chạy tùy chỉnh", false, function(v)
		State.walkSpeedOn = v
		if not v then
			local hum = myHumanoid()
			if hum then
				hum.WalkSpeed = 16
			end
		end
	end)
	UI.slider(PlayerTab, "Tốc độ chạy", 16, 200, 32, function(v) State.walkSpeedVal = v end)
	UI.toggle(PlayerTab, "Lực nhảy tùy chỉnh", false, function(v)
		State.jumpPowerOn = v
		if not v then
			local hum = myHumanoid()
			if hum then
				hum.JumpPower = 50
			end
		end
	end)
	UI.slider(PlayerTab, "Lực nhảy", 50, 250, 75, function(v) State.jumpPowerVal = v end)
	UI.toggle(PlayerTab, "Nhảy vô hạn", false, function(v) State.infJump = v end)
	UI.toggle(PlayerTab, "Xuyên tường", false, function(v)
		State.noclip = v
		if not v and not State.autoFarm then
			restoreCollision()
		end
	end)
	UI.toggle(PlayerTab, "Bay (Fly)", false, function(v) State.flyOn = v end)
	UI.slider(PlayerTab, "Tốc độ Fly", 30, 250, 80, function(v) State.flySpeed = v end)

	-- 3. World & Fruit Tab (Fruits + Clean Island/NPC Teleport)
	UI.header(WorldTab, "Rương & Trái ác quỷ")
	UI.toggle(WorldTab, "Tự nhặt rương", false, function(v) State.autoChests = v end)
	UI.toggle(WorldTab, "Tự nhặt trái rơi", false, function(v) State.autoGrabFruit = v end)
	UI.toggle(WorldTab, "Tự cất trái vào kho", false, function(v) State.autoStoreFruit = v end)
	UI.button(WorldTab, "Mua trái ngẫu nhiên (Gacha)", function()
		invokeCommF("Cousin", "Buy")
		setStatus(L("Da gui lenh mua trai ngau nhien", "Requested Random Fruit"))
	end)
	UI.button(WorldTab, "Mở shop trái ác quỷ", function()
		invokeCommF("GetFruits")
		setStatus(L("Da gui lenh mo shop trai", "Requested Fruit Shop"))
	end)

	UI.header(WorldTab, "Dịch chuyển đảo / NPC")
	local teleSearch = Instance.new("TextBox")
	teleSearch.Size = UDim2.new(1, 0, 0, 32)
	teleSearch.BackgroundColor3 = THEME.card
	teleSearch.PlaceholderText = tr("Tìm đảo hoặc NPC...")
	teleSearch.Text = ""
	teleSearch.TextColor3 = THEME.text
	teleSearch.PlaceholderColor3 = THEME.subtext
	teleSearch.Font = Enum.Font.Gotham
	teleSearch.TextSize = 12
	teleSearch.BorderSizePixel = 0
	teleSearch.ClearTextOnFocus = false
	teleSearch.Parent = WorldTab
	corner(teleSearch, 8)
	stroke(teleSearch, THEME.stroke, 1)
	local sp = Instance.new("UIPadding")
	sp.PaddingLeft = UDim.new(0, 10)
	sp.PaddingRight = UDim.new(0, 10)
	sp.Parent = teleSearch
	regLang(teleSearch, "Tìm đảo hoặc NPC...", "PlaceholderText")

	local teleContainer = Instance.new("Frame")
	teleContainer.Size = UDim2.new(1, 0, 0, 0)
	teleContainer.AutomaticSize = Enum.AutomaticSize.Y
	teleContainer.BackgroundTransparency = 1
	teleContainer.Parent = WorldTab
	local teleLayout = Instance.new("UIListLayout")
	teleLayout.Padding = UDim.new(0, 6)
	teleLayout.SortOrder = Enum.SortOrder.LayoutOrder
	teleLayout.Parent = teleContainer

	local function refreshTeleports()
		for _, c in ipairs(teleContainer:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
		local q = string.lower(teleSearch.Text)
		local root = myRoot()
		local items, seen = {}, {}
		local wo = Workspace:FindFirstChild("_WorldOrigin")
		local locs = wo and wo:FindFirstChild("Locations")
		if locs then
			for _, loc in ipairs(locs:GetChildren()) do
				if loc:IsA("BasePart") and loc.Name ~= "Sea" and not seen[loc.Name] then
					seen[loc.Name] = true
					local d = root and (loc.Position - root.Position).Magnitude or 999999
					table.insert(items, { name = loc.Name, kind = "Island", cf = loc.CFrame + Vector3.new(0, 15, 0), dist = d })
				end
			end
		end
		local npcs = Workspace:FindFirstChild("NPCs")
		if npcs then
			for _, npc in ipairs(npcs:GetChildren()) do
				if npc:IsA("Model") and not seen["NPC:" .. npc.Name] then
					seen["NPC:" .. npc.Name] = true
					local cf = modelCFrame(npc)
					if cf then
						local d = root and (cf.Position - root.Position).Magnitude or 999999
						table.insert(items, { name = npc.Name, kind = "NPC", cf = cf, dist = d })
					end
				end
			end
		end
		table.sort(items, function(a, b) return a.dist < b.dist end)
		local order = 0
		for _, item in ipairs(items) do
			if q == "" or string.find(string.lower(item.name), q, 1, true) then
				order = order + 1
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.new(1, 0, 0, 36)
				btn.BackgroundColor3 = THEME.card
				btn.Text = ""
				btn.BorderSizePixel = 0
				btn.AutoButtonColor = false
				btn.LayoutOrder = order
				btn.Parent = teleContainer
				corner(btn, 8)
				stroke(btn, THEME.stroke, 1)

				local nLbl = Instance.new("TextLabel")
				nLbl.Size = UDim2.new(1, -90, 1, 0)
				nLbl.Position = UDim2.new(0, 12, 0, 0)
				nLbl.BackgroundTransparency = 1
				nLbl.Text = string.format("[%s] %s", item.kind, item.name)
				nLbl.TextColor3 = THEME.text
				nLbl.Font = Enum.Font.Gotham
				nLbl.TextSize = 12
				nLbl.TextXAlignment = Enum.TextXAlignment.Left
				nLbl.TextTruncate = Enum.TextTruncate.AtEnd
				nLbl.Parent = btn

				local dLbl = Instance.new("TextLabel")
				dLbl.Size = UDim2.new(0, 72, 1, 0)
				dLbl.Position = UDim2.new(1, -80, 0, 0)
				dLbl.BackgroundTransparency = 1
				dLbl.Text = string.format("%.0fm", item.dist)
				dLbl.TextColor3 = THEME.accent
				dLbl.Font = Enum.Font.GothamBold
				dLbl.TextSize = 11
				dLbl.TextXAlignment = Enum.TextXAlignment.Right
				dLbl.Parent = btn

				btn.MouseButton1Click:Connect(function()
					teleportTo(item.cf, true)
					setStatus(L("Dang bay toi ", "Flying to ") .. item.name)
				end)
			end
		end
	end
	onTabSelect["World"] = refreshTeleports
	teleSearch:GetPropertyChangedSignal("Text"):Connect(refreshTeleports)

	-- 4. Visuals Tab
	UI.header(VisualTab, "ESP & Hiệu năng")
	UI.toggle(VisualTab, "ESP người chơi", false, function(v) State.espPlayer = v end)
	UI.toggle(VisualTab, "ESP trái ác quỷ", false, function(v) State.espFruit = v end)
	UI.toggle(VisualTab, "ESP rương", false, function(v) State.espChest = v end)
	UI.toggle(VisualTab, "ESP Boss", false, function(v) State.espBoss = v end)
	UI.button(VisualTab, "Tăng FPS (giảm đồ họa)", fpsBoost)

	-- 5. Misc Tab
	UI.cycle(MiscTab, "Ngôn ngữ / Language", { "Tiếng Việt", "English" }, 1, function(v)
		local nextLang = (v == "English") and "en" or "vi"
		setLanguage(nextLang)
		LangPill.Text = string.upper(nextLang)
	end)
	UI.header(MiscTab, "Giftcode x2 EXP")
	UI.toggle(MiscTab, "Tự nhập giftcode khi chạy", true, function(v) State.autoRedeem = v end)
	UI.button(MiscTab, "Nhập toàn bộ giftcode", function()
		redeemAllCodes()
		setStatus(L("Dang nhap toan bo giftcode...", "Redeeming all giftcodes..."))
	end)
	UI.header(MiscTab, "Server & Hệ thống")
	UI.toggle(MiscTab, "Anti-AFK", true, function(v) State.antiAfk = v end)
	UI.button(MiscTab, "Vào lại server này", function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end)
	UI.button(MiscTab, "Đổi server (Public)", function()
		serverHop()
		setStatus(L("Dang tim server khac...", "Searching public servers..."))
	end)

	----------------------------------------------------------------------
	-- Floating Toggle Button + Keybind
	----------------------------------------------------------------------

	local iconBtn = Instance.new("TextButton")
	iconBtn.Name = "NexusIcon"
	iconBtn.Size = UDim2.new(0, 48, 0, 48)
	iconBtn.Position = UDim2.new(0, 16, 0.5, -24)
	iconBtn.BackgroundColor3 = THEME.header
	iconBtn.Text = "N"
	iconBtn.TextColor3 = THEME.accent
	iconBtn.Font = Enum.Font.GothamBold
	iconBtn.TextSize = 22
	iconBtn.BorderSizePixel = 0
	iconBtn.AutoButtonColor = true
	iconBtn.ZIndex = 100
	iconBtn.Parent = gui
	corner(iconBtn, 14)
	stroke(iconBtn, THEME.accent, 1.5)

	local function togglePanel()
		MainFrame.Visible = not MainFrame.Visible
		if MainFrame.Visible and onTabSelect[currentTabName] then
			onTabSelect[currentTabName]()
		end
	end

	local iconDrag, iconStart, iconPosStart, iconMoved = false, nil, nil, false

	-- Use MouseButton1Click only (never both Activated + InputEnded) to prevent double-toggle or missed Touch InputEnded
	iconBtn.MouseButton1Click:Connect(function()
		if not iconMoved then
			togglePanel()
		end
	end)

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
			if d.Magnitude > 20 then
				iconMoved = true
			end
			if iconMoved then
				iconBtn.Position = UDim2.new(
					iconPosStart.X.Scale, iconPosStart.X.Offset + d.X,
					iconPosStart.Y.Scale, iconPosStart.Y.Offset + d.Y
				)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if iconDrag and (input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch) then
			iconDrag = false
			task.delay(0.15, function()
				iconMoved = false
			end)
		end
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.RightShift then
			togglePanel()
		end
	end)

	----------------------------------------------------------------------
	-- Runtime Loops
	----------------------------------------------------------------------

	MainFrame.Visible = true
	selectTab("Farm")
	setStatus(L("San sang - bat Auto Farm o tab Farm", "Ready - enable Auto Farm in Farm tab"))

	task.spawn(function()
		while gui.Parent do
			if State.autoFarm or State.autoChests or State.autoGrabFruit then
				local ok, err = pcall(farmStep)
				if not ok then
					State.farmStatus = "Error: " .. tostring(err)
				end
			end
			task.wait(0.15)
		end
	end)

	task.spawn(function()
		while gui.Parent do
			task.wait(1.0)
			if MainFrame.Visible and currentTabName == "Farm" then
				local level = dataValue(LocalPlayer, "Level") or 1
				local q = questForLevel(level)
				farmInfo1.Text = string.format("Lv %s  |  Quest: %s (%s)",
					tostring(level), q[2], tostring(q[4]))
				farmInfo2.Text = string.format("Target: %s  |  Island: %s  |  In-Game: %s",
					q[3], q[5], questInGameText())
				farmInfo3.Text = "Status: " .. State.farmStatus
			end
		end
	end)

	task.spawn(function()
		task.wait(3)
		if State.autoRedeem then
			redeemAllCodes()
		end
	end)

	print("[Nexus Hub v29] Loaded. Click N or press RightShift to toggle.")
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Nexus Hub v29",
			Text = "Loaded! Click N or RightShift",
			Duration = 5,
		})
	end)
end, function(err)
	warn("[Nexus Hub v29 ERROR] " .. tostring(err))
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Nexus Hub v29 Error",
			Text = tostring(err),
			Duration = 12,
		})
	end)
end)
