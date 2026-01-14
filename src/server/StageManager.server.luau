--[[
	StageManager - Handles all stage teleportation and completion

	This script:
	- Creates portals in the lobby for each stage
	- Handles teleporting players to stages
	- Detects stage completion
	- Manages player progress
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StageConfig = require(ReplicatedStorage:WaitForChild("StageConfig"))

-- References
local Stages = workspace:WaitForChild("Stages")
local Lobby = workspace:WaitForChild("Lobby")

-- Player progress (in-memory, could be expanded to DataStore)
local PlayerProgress = {}

-- Teleport cooldowns
local TeleportCooldowns = {}
local COOLDOWN_TIME = 2

--[[ UTILITY FUNCTIONS ]]--

local function teleportToStage(player, stageName)
	if TeleportCooldowns[player] then return end
	TeleportCooldowns[player] = true

	local character = player.Character
	if not character then return end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	local stage = Stages:FindFirstChild(stageName)
	if not stage then
		warn("Stage not found:", stageName)
		return
	end

	local spawnPlatform = stage:FindFirstChild("SpawnPlatform")
	if not spawnPlatform then
		warn("SpawnPlatform not found in:", stageName)
		return
	end

	-- Teleport player above spawn platform
	local spawnPos = spawnPlatform.Position + Vector3.new(0, 5, 0)
	rootPart.CFrame = CFrame.new(spawnPos)
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero

	print(player.Name, "teleported to", stageName)

	task.wait(COOLDOWN_TIME)
	TeleportCooldowns[player] = nil
end

local function teleportToLobby(player)
	if TeleportCooldowns[player] then return end
	TeleportCooldowns[player] = true

	local character = player.Character
	if not character then return end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	local lobbySpawn = Lobby:FindFirstChild("LobbySpawn")
	if lobbySpawn then
		rootPart.CFrame = CFrame.new(lobbySpawn.Position + Vector3.new(0, 5, 0))
		rootPart.AssemblyLinearVelocity = Vector3.zero
		rootPart.AssemblyAngularVelocity = Vector3.zero
	end

	task.wait(COOLDOWN_TIME)
	TeleportCooldowns[player] = nil
end

local function onStageComplete(player, stageName)
	if not PlayerProgress[player] then
		PlayerProgress[player] = {}
	end

	if not PlayerProgress[player][stageName] then
		PlayerProgress[player][stageName] = true
		print(player.Name, "completed", stageName, "!")

		-- Check for skin unlocks based on progress
		if _G.CheckSkinUnlocks then
			_G.CheckSkinUnlocks(player, PlayerProgress[player])
		end
	end

	-- Teleport back to lobby after completion
	task.wait(1)
	teleportToLobby(player)
end

--[[ PORTAL CREATION ]]--

local function createStagePortal(stageData, index)
	local portalFolder = Instance.new("Folder")
	portalFolder.Name = stageData.Name .. "Portal"
	portalFolder.Parent = Lobby

	-- Calculate portal position (spread them out in lobby)
	local spacing = 25
	local startX = -30
	local portalX = startX
	local portalZ = -50 + (index - 1) * spacing

	-- Portal pillars
	local pillarLeft = Instance.new("Part")
	pillarLeft.Name = "PillarLeft"
	pillarLeft.Size = Vector3.new(3, 18, 3)
	pillarLeft.Position = Vector3.new(portalX, 9, portalZ - 6)
	pillarLeft.Anchored = true
	pillarLeft.BrickColor = BrickColor.new("Dark stone grey")
	pillarLeft.Material = Enum.Material.Cobblestone
	pillarLeft.Parent = portalFolder

	local pillarRight = Instance.new("Part")
	pillarRight.Name = "PillarRight"
	pillarRight.Size = Vector3.new(3, 18, 3)
	pillarRight.Position = Vector3.new(portalX, 9, portalZ + 6)
	pillarRight.Anchored = true
	pillarRight.BrickColor = BrickColor.new("Dark stone grey")
	pillarRight.Material = Enum.Material.Cobblestone
	pillarRight.Parent = portalFolder

	-- Portal arch
	local arch = Instance.new("Part")
	arch.Name = "Arch"
	arch.Size = Vector3.new(3, 3, 15)
	arch.Position = Vector3.new(portalX, 19.5, portalZ)
	arch.Anchored = true
	arch.BrickColor = BrickColor.new("Dark stone grey")
	arch.Material = Enum.Material.Cobblestone
	arch.Parent = portalFolder

	-- Portal glow (colored by difficulty)
	local glow = Instance.new("Part")
	glow.Name = "Glow"
	glow.Size = Vector3.new(2, 16, 10)
	glow.Position = Vector3.new(portalX, 9, portalZ)
	glow.Anchored = true
	glow.Color = stageData.Color
	glow.Material = Enum.Material.Neon
	glow.Transparency = 0.3
	glow.CanCollide = false
	glow.Parent = portalFolder

	-- Teleport zone (invisible trigger)
	local teleportZone = Instance.new("Part")
	teleportZone.Name = "TeleportZone"
	teleportZone.Size = Vector3.new(5, 16, 10)
	teleportZone.Position = Vector3.new(portalX, 9, portalZ)
	teleportZone.Anchored = true
	teleportZone.Transparency = 1
	teleportZone.CanCollide = false
	teleportZone.Parent = portalFolder

	-- Stage name label (using a Part with SurfaceGui would be better, but keeping simple)
	local label = Instance.new("Part")
	label.Name = "Label"
	label.Size = Vector3.new(1, 3, 10)
	label.Position = Vector3.new(portalX, 22, portalZ)
	label.Anchored = true
	label.Color = stageData.Color
	label.Material = Enum.Material.Neon
	label.Parent = portalFolder

	-- Connect teleport
	teleportZone.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local player = Players:GetPlayerFromCharacter(character)
			if player then
				teleportToStage(player, stageData.Name)
			end
		end
	end)

	return portalFolder
end

--[[ FINISH ZONE SETUP ]]--

local function setupFinishZones()
	for _, stage in ipairs(Stages:GetChildren()) do
		local finishZone = stage:FindFirstChild("FinishZone")
		if finishZone then
			finishZone.Touched:Connect(function(hit)
				local character = hit.Parent
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				if humanoid then
					local player = Players:GetPlayerFromCharacter(character)
					if player then
						onStageComplete(player, stage.Name)
					end
				end
			end)
			print("FinishZone connected for", stage.Name)
		end
	end
end

--[[ INITIALIZATION ]]--

local function init()
	print("StageManager initializing...")

	-- Create portals for each stage
	for index, stageData in ipairs(StageConfig.Stages) do
		-- Verify stage exists in workspace
		local stage = Stages:FindFirstChild(stageData.Name)
		if stage then
			createStagePortal(stageData, index)
			print("Created portal for", stageData.Name)
		else
			warn("Stage model not found:", stageData.Name)
		end
	end

	-- Setup finish zones
	setupFinishZones()

	-- Clean up player data when they leave
	Players.PlayerRemoving:Connect(function(player)
		PlayerProgress[player] = nil
		TeleportCooldowns[player] = nil
	end)

	print("StageManager ready!", StageConfig.GetStageCount(), "stages loaded")
end

init()
