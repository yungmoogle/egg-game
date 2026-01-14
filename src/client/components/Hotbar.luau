--[[
	Hotbar - React component for item hotbar at bottom of screen
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local HotbarState = require(ReplicatedStorage.HotbarState)

-- Config
local SLOT_SIZE = 70
local SLOT_PADDING = 8
local CORNER_RADIUS = 10

-- Colors
local COLORS = {
	SLOT_BG = Color3.fromRGB(30, 30, 35),
	SLOT_BORDER = Color3.fromRGB(60, 60, 70),
	SLOT_EQUIPPED_BG = Color3.fromRGB(40, 80, 120),
	SLOT_EQUIPPED_BORDER = Color3.fromRGB(80, 180, 255),
	TEXT_NORMAL = Color3.fromRGB(150, 150, 150),
	TEXT_EQUIPPED = Color3.fromRGB(255, 255, 255),
	KEY_BG = Color3.fromRGB(50, 50, 55),
	KEY_EQUIPPED = Color3.fromRGB(80, 180, 255),
}

-- Single slot component
local function HotbarSlot(props)
	local item = props.item
	local isEquipped = props.isEquipped
	local index = props.index

	local backgroundColor = isEquipped and COLORS.SLOT_EQUIPPED_BG or COLORS.SLOT_BG
	local borderColor = isEquipped and COLORS.SLOT_EQUIPPED_BORDER or COLORS.SLOT_BORDER
	local textColor = isEquipped and COLORS.TEXT_EQUIPPED or COLORS.TEXT_NORMAL
	local keyBgColor = isEquipped and COLORS.KEY_EQUIPPED or COLORS.KEY_BG

	return React.createElement("Frame", {
		Size = UDim2.new(0, SLOT_SIZE, 0, SLOT_SIZE),
		Position = UDim2.new(0, SLOT_PADDING + (index - 1) * (SLOT_SIZE + SLOT_PADDING), 0, SLOT_PADDING),
		BackgroundColor3 = backgroundColor,
		BorderSizePixel = 0,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Stroke = React.createElement("UIStroke", {
			Color = borderColor,
			Thickness = isEquipped and 3 or 2,
		}),

		-- Glow effect when equipped
		Glow = isEquipped and React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, 10, 1, 10),
			BackgroundColor3 = COLORS.SLOT_EQUIPPED_BORDER,
			BackgroundTransparency = 0.8,
			ZIndex = 0,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
		}),

		-- Key number badge
		KeyBadge = React.createElement("Frame", {
			Position = UDim2.new(0, 4, 0, 4),
			Size = UDim2.new(0, 22, 0, 22),
			BackgroundColor3 = keyBgColor,
			BorderSizePixel = 0,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			Label = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = tostring(item.slot),
				TextColor3 = isEquipped and Color3.new(1, 1, 1) or COLORS.TEXT_NORMAL,
				TextSize = 14,
				Font = Enum.Font.GothamBold,
			}),
		}),

		-- Item icon
		Icon = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.45, 0),
			Size = UDim2.new(0, 40, 0, 40),
			BackgroundTransparency = 1,
			Text = item.icon or "?",
			TextSize = 28,
		}),

		-- Item name
		Name = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -4),
			Size = UDim2.new(1, -8, 0, 16),
			BackgroundTransparency = 1,
			Text = item.name or "Item",
			TextColor3 = textColor,
			TextSize = 11,
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
	})
end

local function Hotbar()
	local items, setItems = React.useState(HotbarState.items)
	local equippedSlot, setEquippedSlot = React.useState(HotbarState.equippedSlot)

	-- Subscribe to state changes
	React.useEffect(function()
		local unsubscribe = HotbarState.subscribe(function()
			setItems(HotbarState.items)
			setEquippedSlot(HotbarState.equippedSlot)
		end)

		-- Initial sync
		setItems(HotbarState.items)
		setEquippedSlot(HotbarState.equippedSlot)

		return unsubscribe
	end, {})

	-- Don't render if no items
	if #items == 0 then
		return nil
	end

	local numSlots = #items
	local hotbarWidth = (SLOT_SIZE * numSlots) + (SLOT_PADDING * (numSlots + 1))

	local slotElements = {}
	for i, item in ipairs(items) do
		slotElements["Slot" .. i] = React.createElement(HotbarSlot, {
			item = item,
			index = i,
			isEquipped = equippedSlot == item.slot,
		})
	end

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -20),
		Size = UDim2.new(0, hotbarWidth, 0, SLOT_SIZE + SLOT_PADDING * 2),
		BackgroundColor3 = Color3.fromRGB(15, 15, 20),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, CORNER_RADIUS) }),
		Slots = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, slotElements),
	})
end

return Hotbar
