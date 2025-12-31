local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local remote = ReplicatedStorage:WaitForChild("StartV3")

local NPC_NAME = "V3_NPC"
local BOSS_NAME = "RaidBoss"
local ISLAND_REGION = workspace:WaitForChild("SK_Race_V3_Island")

local npc = workspace:FindFirstChild(NPC_NAME)
local raidZone = workspace:FindFirstChild(BOSS_NAME)
local puzzleFolder = workspace:WaitForChild("Puzzle")
local npcClick = npc and npc:FindFirstChildOfClass("ClickDetector")

local systemEnabled = false
local correctOrder = {"1","2","3","4","5","6","7","8","9"}
local puzzleInputs = {}
local activeRaid = {}
local RAID_TIME = 30
local currentQuest = "None"

local Rayfield = require(ReplicatedStorage:WaitForChild("Rayfield"))

local Window = Rayfield:CreateWindow({
	Name = "V3 Race Quest",
	LoadingTitle = "V3 Quest System",
	LoadingSubtitle = "by YourName",
	ConfigurationSaving = {Enabled = true, FolderName = nil, FileName = "V3QuestConfig"},
	KeySystem = false
})

local Tab = Window:CreateTab("Main")

local QuestLabel = Tab:CreateLabel({Name = "Current Quest: "..currentQuest})

local Toggle = Tab:CreateToggle({
	Name = "Start / Stop V3",
	CurrentValue = false,
	Flag = "V3Toggle",
	Callback = function(value)
		systemEnabled = value
		remote:FireServer(systemEnabled)
		if not systemEnabled then
			player:SetAttribute("V3Quest","None")
			currentQuest = "None"
			QuestLabel:Set("Current Quest: "..currentQuest)
		end
	end
})

Players.PlayerAdded:Connect(function(plr)
	if plr == player then
		local leaderstats = Instance.new("Folder", plr)
		leaderstats.Name = "leaderstats"
		local Race = Instance.new("StringValue", leaderstats)
		Race.Name = "Race"
		Race.Value = "Human"
		local V3 = Instance.new("BoolValue", leaderstats)
		V3.Name = "V3Unlocked"
		V3.Value = false
		plr:SetAttribute("V3Quest","None")
	end
end)

local function isOnSKIsland(pos)
	local regionCFrame = ISLAND_REGION.CFrame
	local size = ISLAND_REGION.Size
	local minX = regionCFrame.Position.X - size.X/2
	local maxX = regionCFrame.Position.X + size.X/2
	local minY = regionCFrame.Position.Y - size.Y/2
	local maxY = regionCFrame.Position.Y + size.Y/2
	local minZ = regionCFrame.Position.Z - size.Z/2
	local maxZ = regionCFrame.Position.Z + size.Z/2
	return pos.X >= minX and pos.X <= maxX
	   and pos.Y >= minY and pos.Y <= maxY
	   and pos.Z >= minZ and pos.Z <= maxZ
end

if npcClick then
	npcClick.MouseClick:Connect(function(plr)
		if plr ~= player then return end
		if not systemEnabled then return end
		if player:GetAttribute("V3Quest") ~= "None" then return end
		if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
		local hrp = player.Character.HumanoidRootPart.Position
		if not isOnSKIsland(hrp) then return end
		player:SetAttribute("V3Quest","Puzzle")
		currentQuest = "Puzzle"
		QuestLabel:Set("Current Quest: "..currentQuest)
	end)
end

local function checkPuzzle()
	for i,v in ipairs(correctOrder) do
		if puzzleInputs[i] ~= v then
			return false
		end
	end
	return true
end

for _,btn in pairs(puzzleFolder:GetChildren()) do
	if btn:FindFirstChildOfClass("ClickDetector") then
		btn.ClickDetector.MouseClick:Connect(function(plr)
			if plr ~= player then return end
			if not systemEnabled then return end
			if player:GetAttribute("V3Quest") ~= "Puzzle" then return end
			puzzleInputs[#puzzleInputs+1] = btn.Name
			if #puzzleInputs == 9 then
				if checkPuzzle() then
					player:SetAttribute("V3Quest","Raid")
					currentQuest = "Raid"
					QuestLabel:Set("Current Quest: "..currentQuest)
				end
				puzzleInputs = {}
			end
		end)
	end
end

if raidZone then
	raidZone.Touched:Connect(function(hit)
		local character = hit.Parent
		if character ~= player.Character then return end
		if not systemEnabled then return end
		if player:GetAttribute("V3Quest") ~= "Raid" then return end
		if activeRaid[player] then return end
		activeRaid[player] = true
		task.delay(RAID_TIME,function()
			if player and player.Parent then
				player.leaderstats.V3Unlocked.Value = true
				player:SetAttribute("V3Quest","Complete")
				currentQuest = "Complete"
				QuestLabel:Set("Current Quest: "..currentQuest)
			end
			activeRaid[player] = nil
		end)
	end)
end
