--[[
	CustomizationManager - Server-side customization management

	REUSABLE: This script handles all player customizations using
	injected dependencies from GameCustomization/.

	To use in a new game:
	1. Copy CustomizationSystem/ folder
	2. Copy CustomizationRemotes/ folder
	3. Copy this script
	4. Create your own GameCustomization/ with Config, Applicators, etc.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--[[ LOAD DEPENDENCIES ]]--

-- Reusable core
local CustomizationSystem = ReplicatedStorage:WaitForChild("CustomizationSystem")
local Loader = require(CustomizationSystem:WaitForChild("Loader"))

-- Game-specific modules
local GameCustomization = ReplicatedStorage:WaitForChild("GameCustomization")
local GameConfig = require(GameCustomization:WaitForChild("Config"))
local Applicators = require(GameCustomization:WaitForChild("Applicators"))
local UnlockConditions = require(GameCustomization:WaitForChild("UnlockConditions"))
local ItemDataFolder = GameCustomization:WaitForChild("ItemData")

-- Initialize the loader with game config
local Data = Loader.Init(GameConfig, ItemDataFolder)

-- Remotes
local Remotes = ReplicatedStorage:WaitForChild("CustomizationRemotes")
local GetPlayerCustomization = Remotes:WaitForChild("GetPlayerCustomization")
local EquipItem = Remotes:WaitForChild("EquipItem")
local ItemUnlocked = Remotes:WaitForChild("ItemUnlocked")

--[[ DATASTORE SETUP ]]--

local DataStoreKey = GameConfig.DataStoreKey .. "_v" .. (GameConfig.DataStoreVersion or 1)
local CustomizationDataStore = nil
local DataStoreAvailable = false

local success, result = pcall(function()
	return DataStoreService:GetDataStore(DataStoreKey)
end)

if success then
	CustomizationDataStore = result
	DataStoreAvailable = true
	print("[CustomizationManager] DataStore available:", DataStoreKey)
else
	warn("[CustomizationManager] DataStore not available - using in-memory storage")
end

--[[ PLAYER DATA ]]--

local PlayerData = {}

local function getDefaultPlayerData()
	local data = {}

	for _, typeInfo in ipairs(GameConfig.ItemTypes) do
		local typeId = typeInfo.id
		local defaults = Loader.GetDefaults(typeId)

		if GameConfig.DevMode then
			-- Dev mode: unlock all items
			local allIds = {}
			for _, item in ipairs(Loader.GetAllItems(typeId)) do
				table.insert(allIds, item.Id)
			end
			data[typeId] = {
				equipped = defaults.equipped,
				owned = allIds,
			}
		else
			-- Normal mode: only default items
			data[typeId] = {
				equipped = defaults.equipped,
				owned = table.clone(defaults.owned),
			}
		end
	end

	return data
end

local function loadPlayerData(player)
	if not DataStoreAvailable then
		PlayerData[player] = getDefaultPlayerData()
		print("[CustomizationManager] Using default data for", player.Name)
		return PlayerData[player]
	end

	local userId = player.UserId
	local success, data = pcall(function()
		return CustomizationDataStore:GetAsync(tostring(userId))
	end)

	if success and data then
		-- Validate and migrate data structure
		for _, typeInfo in ipairs(GameConfig.ItemTypes) do
			local typeId = typeInfo.id
			if not data[typeId] then
				local defaults = Loader.GetDefaults(typeId)
				data[typeId] = {
					equipped = defaults.equipped,
					owned = table.clone(defaults.owned),
				}
			end

			-- Ensure default items are always owned
			local defaults = Loader.GetDefaults(typeId)
			for _, itemId in ipairs(defaults.owned) do
				if not table.find(data[typeId].owned, itemId) then
					table.insert(data[typeId].owned, itemId)
				end
			end
		end

		PlayerData[player] = data
		print("[CustomizationManager] Loaded data for", player.Name)
	else
		PlayerData[player] = getDefaultPlayerData()
		print("[CustomizationManager] Created default data for", player.Name)
	end

	return PlayerData[player]
end

local function savePlayerData(player)
	if not DataStoreAvailable then return end

	local data = PlayerData[player]
	if not data then return end

	local userId = player.UserId
	local success, err = pcall(function()
		CustomizationDataStore:SetAsync(tostring(userId), data)
	end)

	if success then
		print("[CustomizationManager] Saved data for", player.Name)
	else
		warn("[CustomizationManager] Failed to save for", player.Name, ":", err)
	end
end

--[[ ITEM APPLICATION ]]--

local function applyItemToCharacter(player, typeId, itemId)
	local character = player.Character
	if not character then return false end

	local item = Loader.GetItem(typeId, itemId)
	if not item then
		warn("[CustomizationManager] Item not found:", typeId, itemId)
		return false
	end

	-- Use the game-specific applicator
	local success = Applicators.Apply(player, character, typeId, item)

	if success then
		print("[CustomizationManager]", player.Name, "equipped", typeId, ":", item.Name)
	end

	return success
end

local function applyAllCustomizations(player)
	local data = PlayerData[player]
	if not data then return end

	for _, typeInfo in ipairs(GameConfig.ItemTypes) do
		local typeId = typeInfo.id
		if data[typeId] and data[typeId].equipped then
			applyItemToCharacter(player, typeId, data[typeId].equipped)
		end
	end
end

--[[ OWNERSHIP ]]--

local function playerOwnsItem(player, typeId, itemId)
	local data = PlayerData[player]
	if not data or not data[typeId] then return false end
	return table.find(data[typeId].owned, itemId) ~= nil
end

local function unlockItem(player, typeId, itemId)
	local data = PlayerData[player]
	if not data or not data[typeId] then return false end

	if table.find(data[typeId].owned, itemId) then
		return false -- Already owned
	end

	local item = Loader.GetItem(typeId, itemId)
	if not item then return false end

	table.insert(data[typeId].owned, itemId)
	print("[CustomizationManager]", player.Name, "unlocked", typeId, ":", item.Name)

	ItemUnlocked:FireClient(player, typeId, itemId)
	savePlayerData(player)

	return true
end

--[[ UNLOCK CHECKING ]]--

local function checkUnlocksForPlayer(player)
	local data = PlayerData[player]
	if not data then return end

	for _, typeInfo in ipairs(GameConfig.ItemTypes) do
		local typeId = typeInfo.id
		local items = Loader.GetAllItems(typeId)
		local owned = data[typeId] and data[typeId].owned or {}

		local newUnlocks = UnlockConditions.CheckAllUnlocks(player, items, owned)

		for _, itemId in ipairs(newUnlocks) do
			unlockItem(player, typeId, itemId)
		end
	end
end

-- Global function for other scripts to trigger unlock checks
_G.CheckCustomizationUnlocks = function(player, gameState)
	checkUnlocksForPlayer(player)
end
_G.CheckSkinUnlocks = _G.CheckCustomizationUnlocks -- Backwards compat

--[[ REMOTE HANDLERS ]]--

GetPlayerCustomization.OnServerInvoke = function(player)
	local data = PlayerData[player]
	if not data then
		data = loadPlayerData(player)
	end

	local result = {}
	for _, typeInfo in ipairs(GameConfig.ItemTypes) do
		local typeId = typeInfo.id
		result[typeId] = {
			equipped = data[typeId] and data[typeId].equipped,
			owned = data[typeId] and data[typeId].owned or {},
			all = Loader.GetAllItems(typeId),
		}
	end

	return result
end

EquipItem.OnServerEvent:Connect(function(player, typeId, itemId)
	if not playerOwnsItem(player, typeId, itemId) then
		warn("[CustomizationManager]", player.Name, "tried to equip unowned:", typeId, itemId)
		return
	end

	local data = PlayerData[player]
	if data and data[typeId] then
		data[typeId].equipped = itemId
	end

	applyItemToCharacter(player, typeId, itemId)
	savePlayerData(player)
end)

--[[ BACKWARDS COMPATIBILITY ]]--
-- Support old SkinRemotes if they exist

local OldRemotes = ReplicatedStorage:FindFirstChild("SkinRemotes")
if OldRemotes then
	local oldEquipSkin = OldRemotes:FindFirstChild("EquipSkin")
	if oldEquipSkin then
		oldEquipSkin.OnServerEvent:Connect(function(player, skinId)
			if not playerOwnsItem(player, "skins", skinId) then return end
			local data = PlayerData[player]
			if data and data.skins then
				data.skins.equipped = skinId
			end
			applyItemToCharacter(player, "skins", skinId)
			savePlayerData(player)
		end)
	end

	local oldGetPlayerSkins = OldRemotes:FindFirstChild("GetPlayerSkins")
	if oldGetPlayerSkins then
		oldGetPlayerSkins.OnServerInvoke = function(player)
			local fullData = GetPlayerCustomization.OnServerInvoke(player)
			return {
				equipped = fullData.skins and fullData.skins.equipped,
				owned = fullData.skins and fullData.skins.owned or {},
				all = fullData.skins and fullData.skins.all or {},
			}
		end
	end
end

--[[ PLAYER LIFECYCLE ]]--

local function onPlayerAdded(player)
	loadPlayerData(player)

	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart")
		task.wait(0.1)
		applyAllCustomizations(player)
	end)

	if player.Character then
		applyAllCustomizations(player)
	end
end

local function onPlayerRemoving(player)
	savePlayerData(player)
	PlayerData[player] = nil
end

--[[ INITIALIZATION ]]--

local function init()
	print("[CustomizationManager] Initializing...")

	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(onPlayerAdded, player)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	-- Print summary
	local summary = {}
	for _, typeInfo in ipairs(GameConfig.ItemTypes) do
		local count = #Loader.GetAllItems(typeInfo.id)
		table.insert(summary, string.format("%d %s", count, typeInfo.name))
	end
	print("[CustomizationManager] Ready:", table.concat(summary, ", "))
end

init()
