--[[
	CustomizationSystem/Constants

	REUSABLE: Shared constants for the customization system.
	Copy this module to any game without modification.
]]

local Constants = {}

--[[ RARITY ]]--

Constants.RarityColors = {
	Common = Color3.fromRGB(180, 180, 180),
	Uncommon = Color3.fromRGB(100, 200, 100),
	Rare = Color3.fromRGB(100, 150, 255),
	Epic = Color3.fromRGB(180, 100, 255),
	Legendary = Color3.fromRGB(255, 180, 50),
}

Constants.RarityOrder = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
}

-- Get rarity sort order (lower = more common)
function Constants.GetRarityOrder(rarity)
	for i, r in ipairs(Constants.RarityOrder) do
		if r == rarity then
			return i
		end
	end
	return 0
end

--[[ ACQUISITION ]]--

Constants.AcquisitionTypes = {
	FREE = "free",
	UNLOCK = "unlock",
	PURCHASE = "purchase",  -- Future use
}

--[[ UI DEFAULTS ]]--

Constants.UIDefaults = {
	MenuWidth = 500,
	MenuHeight = 400,
	ButtonSize = 80,
	ButtonPadding = 10,

	Colors = {
		Background = Color3.fromRGB(40, 40, 50),
		Panel = Color3.fromRGB(30, 30, 38),
		Title = Color3.fromRGB(30, 30, 40),
		Button = Color3.fromRGB(50, 150, 80),
		ButtonDisabled = Color3.fromRGB(80, 80, 90),
		ButtonLocked = Color3.fromRGB(100, 50, 50),
		CloseButton = Color3.fromRGB(200, 60, 60),
		Text = Color3.fromRGB(255, 255, 255),
		TextSecondary = Color3.fromRGB(200, 200, 200),
		TextMuted = Color3.fromRGB(150, 150, 150),
	},
}

--[[ EVENTS ]]--

Constants.RemoteNames = {
	GetPlayerCustomization = "GetPlayerCustomization",
	EquipItem = "EquipItem",
	ItemUnlocked = "ItemUnlocked",
	OpenMenu = "OpenCustomizationMenu",
}

return Constants
