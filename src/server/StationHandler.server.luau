--[[
	StationHandler - Centralized handler for all interactive stations

	Listens for CollectionService tags and handles:
	- SkinStation: Opens customization menu when proximity prompt triggered
	- ReturnGateway: Teleports players when they touch the portal
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Get customization remotes
local Remotes = ReplicatedStorage:WaitForChild("CustomizationRemotes")
local OpenCustomizationMenu = Remotes:WaitForChild("OpenCustomizationMenu")

-- Debounce table for gateway teleports
local teleportDebounce = {}

-- Handle SkinStation proximity prompts
local function setupSkinStation(basePart)
	local prompt = basePart:FindFirstChild("SkinPrompt")
	if not prompt then
		prompt = basePart:FindFirstChildWhichIsA("ProximityPrompt")
	end

	if prompt then
		prompt.Triggered:Connect(function(player)
			print(player.Name, "triggered skin station")
			OpenCustomizationMenu:FireClient(player)
		end)
		print("[StationHandler] SkinStation connected:", basePart:GetFullName())
	end
end

-- Handle ReturnGateway touch teleports
local function setupReturnGateway(portal)
	local destX = portal:GetAttribute("DestinationX") or -60
	local destY = portal:GetAttribute("DestinationY") or 5
	local destZ = portal:GetAttribute("DestinationZ") or 0
	local destination = Vector3.new(destX, destY, destZ)

	portal.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid = character:FindFirstChild("Humanoid")
		if not humanoid then return end

		local player = Players:GetPlayerFromCharacter(character)
		if not player then return end

		-- Debounce per player
		if teleportDebounce[player.UserId] then return end
		teleportDebounce[player.UserId] = true

		-- Teleport the character
		local rootPart = character:FindFirstChild("HumanoidRootPart")
		if rootPart then
			rootPart.CFrame = CFrame.new(destination)
			print(player.Name, "teleported to lobby via gateway")
		end

		-- Reset debounce after delay
		task.delay(2, function()
			teleportDebounce[player.UserId] = nil
		end)
	end)

	print("[StationHandler] ReturnGateway connected:", portal:GetFullName(), "-> destination:", destination)
end

-- Setup existing tagged objects
for _, basePart in ipairs(CollectionService:GetTagged("SkinStation")) do
	setupSkinStation(basePart)
end

for _, portal in ipairs(CollectionService:GetTagged("ReturnGateway")) do
	setupReturnGateway(portal)
end

-- Listen for new tagged objects (created at runtime)
CollectionService:GetInstanceAddedSignal("SkinStation"):Connect(setupSkinStation)
CollectionService:GetInstanceAddedSignal("ReturnGateway"):Connect(setupReturnGateway)

print("[StationHandler] Ready! Listening for SkinStation and ReturnGateway tags")
