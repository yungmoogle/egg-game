--[[
	CustomizationSystem/Loader

	REUSABLE: Generic item loader that works with any game's configuration.
	Copy this module to any game without modification.

	Usage:
		local Loader = require(path.to.Loader)
		local data = Loader.Init(GameConfigModule, ItemDataFolder)
]]

local Loader = {}

-- Internal data storage
local loadedData = nil

--[[ INITIALIZATION ]]--
-- Loads all items based on the game configuration

function Loader.Init(GameConfig, ItemDataFolder)
	local data = {
		Config = GameConfig,
		Items = {},      -- { skins = {...}, trails = {...} }
		Defaults = {},   -- { skins = {equipped=..., owned=...}, ... }
		ItemTypes = {},  -- Quick lookup of item type info by id
	}

	-- Build item type lookup
	for _, typeInfo in ipairs(GameConfig.ItemTypes) do
		data.ItemTypes[typeInfo.id] = typeInfo
	end

	-- Load each item type
	for _, typeInfo in ipairs(GameConfig.ItemTypes) do
		local typeId = typeInfo.id
		local folder = ItemDataFolder:FindFirstChild(typeInfo.folder)

		data.Items[typeId] = {}
		data.Defaults[typeId] = {
			equipped = typeInfo.defaultEquipped,
			owned = table.clone(typeInfo.defaultOwned),
		}

		if folder then
			-- Load Free items
			local freeModule = folder:FindFirstChild("Free")
			if freeModule then
				local success, items = pcall(require, freeModule)
				if success and items then
					for _, item in ipairs(items) do
						item.Acquisition = item.Acquisition or "free"
						item.ItemType = typeId
						table.insert(data.Items[typeId], item)
					end
					print(string.format("[Loader] Loaded %d free %s", #items, typeInfo.name))
				else
					warn("[Loader] Failed to load Free", typeInfo.name, ":", items)
				end
			end

			-- Load Unlockable items
			local unlockModule = folder:FindFirstChild("Unlockable")
			if unlockModule then
				local success, items = pcall(require, unlockModule)
				if success and items then
					for _, item in ipairs(items) do
						item.Acquisition = item.Acquisition or "unlock"
						item.ItemType = typeId
						table.insert(data.Items[typeId], item)
					end
					print(string.format("[Loader] Loaded %d unlockable %s", #items, typeInfo.name))
				else
					warn("[Loader] Failed to load Unlockable", typeInfo.name, ":", items)
				end
			end
		else
			warn("[Loader] Folder not found:", typeInfo.folder)
		end
	end

	loadedData = data

	-- Print summary
	local summary = {}
	for typeId, items in pairs(data.Items) do
		table.insert(summary, string.format("%d %s", #items, typeId))
	end
	print("[Loader] Ready:", table.concat(summary, ", "))

	return data
end

--[[ GETTERS ]]--

function Loader.GetData()
	return loadedData
end

function Loader.GetItem(typeId, itemId)
	if not loadedData then return nil end

	local items = loadedData.Items[typeId]
	if not items then return nil end

	for _, item in ipairs(items) do
		if item.Id == itemId then
			return item
		end
	end
	return nil
end

function Loader.GetAllItems(typeId)
	if not loadedData then return {} end
	return loadedData.Items[typeId] or {}
end

function Loader.GetDefaults(typeId)
	if not loadedData then return nil end
	return loadedData.Defaults[typeId]
end

function Loader.GetItemTypeInfo(typeId)
	if not loadedData then return nil end
	return loadedData.ItemTypes[typeId]
end

function Loader.GetConfig()
	if not loadedData then return nil end
	return loadedData.Config
end

--[[ UTILITY ]]--

function Loader.GetItemsByRarity(typeId, rarity)
	local items = Loader.GetAllItems(typeId)
	local result = {}
	for _, item in ipairs(items) do
		if item.Rarity == rarity then
			table.insert(result, item)
		end
	end
	return result
end

function Loader.GetUnlockableItems(typeId)
	local items = Loader.GetAllItems(typeId)
	local result = {}
	for _, item in ipairs(items) do
		if item.Acquisition == "unlock" then
			table.insert(result, item)
		end
	end
	return result
end

function Loader.GetFreeItemIds(typeId)
	local items = Loader.GetAllItems(typeId)
	local result = {}
	for _, item in ipairs(items) do
		if item.Acquisition == "free" then
			table.insert(result, item.Id)
		end
	end
	return result
end

return Loader
