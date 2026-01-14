--[[
	GameCustomization/Config

	GAME-SPECIFIC: This file contains all settings specific to YOUR game.
	Modify this when adapting the customization system to a new game.
]]

return {
	--[[ DATASTORE ]]--
	DataStoreKey = "EggrollCustomization",
	DataStoreVersion = 1,  -- Increment when making breaking changes

	--[[ DEV MODE ]]--
	-- Set to true to unlock all items for testing
	DevMode = true,

	--[[ ITEM TYPES ]]--
	-- Define what types of customization your game supports
	-- To add a new type (e.g., "Hats"), add an entry here and create the ItemData folder
	ItemTypes = {
		{
			id = "skins",           -- Internal ID (used in code)
			name = "Skins",         -- Display name
			folder = "Skins",       -- Folder name in ItemData/
			defaultEquipped = "classic",
			defaultOwned = {"classic", "cracked", "excited_face"},

			-- UI hints
			hasColor = true,        -- Items have a Color property (for button backgrounds)
			previewType = "color",  -- How to preview: "color", "image", "model"
		},
		{
			id = "trails",
			name = "Trails",
			folder = "Trails",
			defaultEquipped = "none",
			defaultOwned = {"none", "simple_white", "sparkle"},

			hasColor = false,
			previewType = "image",
		},
	},

	--[[ UI SETTINGS ]]--
	UI = {
		MenuTitle = "Customize Your Egg",
		Width = 600,
		Height = 450,
		ShowTabs = true,           -- Show tabs when multiple item types exist
		DefaultTab = "skins",      -- Which tab to show first

		-- Tab display names (override ItemType.name if needed)
		TabNames = {
			skins = "Skins",
			trails = "Trails",
		},
	},

	--[[ RARITY SETTINGS ]]--
	-- Moved to Constants.lua for reusability, but can override here
	RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary"},
}
