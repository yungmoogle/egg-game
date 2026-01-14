--[[
	ItemUI - Hotbar UI for equippable items

	Shows a row of item slots at the bottom of the screen.
	Highlights the currently equipped item with a glowing effect.
]]

local TweenService = game:GetService("TweenService")

local ItemUI = {}

-- UI References
local screenGui = nil
local hotbarFrame = nil
local slots = {}

-- Colors
local COLORS = {
	SLOT_BG = Color3.fromRGB(30, 30, 35),
	SLOT_BORDER = Color3.fromRGB(60, 60, 70),
	SLOT_EQUIPPED_BG = Color3.fromRGB(40, 80, 120),
	SLOT_EQUIPPED_BORDER = Color3.fromRGB(80, 180, 255),
	SLOT_GLOW = Color3.fromRGB(100, 200, 255),
	TEXT_NORMAL = Color3.fromRGB(150, 150, 150),
	TEXT_EQUIPPED = Color3.fromRGB(255, 255, 255),
	KEY_BG = Color3.fromRGB(50, 50, 55),
	KEY_EQUIPPED = Color3.fromRGB(80, 180, 255),
}

-- Config
local SLOT_SIZE = 70
local SLOT_PADDING = 8
local CORNER_RADIUS = 10

--[[
	Create the hotbar UI
]]
function ItemUI.create(playerGui, items)
	if screenGui then
		screenGui:Destroy()
	end
	slots = {}

	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ItemHotbar"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui

	local numSlots = #items
	local hotbarWidth = (SLOT_SIZE * numSlots) + (SLOT_PADDING * (numSlots + 1))

	hotbarFrame = Instance.new("Frame")
	hotbarFrame.Name = "Hotbar"
	hotbarFrame.AnchorPoint = Vector2.new(0.5, 1)
	hotbarFrame.Position = UDim2.new(0.5, 0, 1, -20)
	hotbarFrame.Size = UDim2.new(0, hotbarWidth, 0, SLOT_SIZE + SLOT_PADDING * 2)
	hotbarFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	hotbarFrame.BackgroundTransparency = 0.2
	hotbarFrame.BorderSizePixel = 0
	hotbarFrame.Parent = screenGui

	local hotbarCorner = Instance.new("UICorner")
	hotbarCorner.CornerRadius = UDim.new(0, CORNER_RADIUS)
	hotbarCorner.Parent = hotbarFrame

	for i, item in ipairs(items) do
		local slot = ItemUI._createSlot(item, i)
		slot.Parent = hotbarFrame
		slots[item.slot] = slot
	end

	print("[ItemUI] Created hotbar with", numSlots, "slots")
end

--[[
	Create a single item slot
]]
function ItemUI._createSlot(item, index)
	local xPos = SLOT_PADDING + (index - 1) * (SLOT_SIZE + SLOT_PADDING)

	-- Slot container
	local slotFrame = Instance.new("Frame")
	slotFrame.Name = "Slot_" .. item.slot
	slotFrame.Position = UDim2.new(0, xPos, 0, SLOT_PADDING)
	slotFrame.Size = UDim2.new(0, SLOT_SIZE, 0, SLOT_SIZE)
	slotFrame.BackgroundColor3 = COLORS.SLOT_BG
	slotFrame.BorderSizePixel = 0

	local slotCorner = Instance.new("UICorner")
	slotCorner.CornerRadius = UDim.new(0, 8)
	slotCorner.Parent = slotFrame

	local slotStroke = Instance.new("UIStroke")
	slotStroke.Name = "Border"
	slotStroke.Color = COLORS.SLOT_BORDER
	slotStroke.Thickness = 2
	slotStroke.Parent = slotFrame

	-- Glow effect (hidden by default)
	local glowFrame = Instance.new("Frame")
	glowFrame.Name = "Glow"
	glowFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	glowFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	glowFrame.Size = UDim2.new(1, 10, 1, 10)
	glowFrame.BackgroundColor3 = COLORS.SLOT_GLOW
	glowFrame.BackgroundTransparency = 1
	glowFrame.BorderSizePixel = 0
	glowFrame.ZIndex = 0
	glowFrame.Parent = slotFrame

	local glowCorner = Instance.new("UICorner")
	glowCorner.CornerRadius = UDim.new(0, 12)
	glowCorner.Parent = glowFrame

	-- Key number badge (top-left)
	local keyBadge = Instance.new("Frame")
	keyBadge.Name = "KeyBadge"
	keyBadge.Position = UDim2.new(0, 4, 0, 4)
	keyBadge.Size = UDim2.new(0, 22, 0, 22)
	keyBadge.BackgroundColor3 = COLORS.KEY_BG
	keyBadge.BorderSizePixel = 0
	keyBadge.Parent = slotFrame

	local keyCorner = Instance.new("UICorner")
	keyCorner.CornerRadius = UDim.new(0, 6)
	keyCorner.Parent = keyBadge

	local keyLabel = Instance.new("TextLabel")
	keyLabel.Name = "KeyLabel"
	keyLabel.Size = UDim2.new(1, 0, 1, 0)
	keyLabel.BackgroundTransparency = 1
	keyLabel.Text = tostring(item.slot)
	keyLabel.TextColor3 = COLORS.TEXT_NORMAL
	keyLabel.TextSize = 14
	keyLabel.Font = Enum.Font.GothamBold
	keyLabel.Parent = keyBadge

	-- Item icon (center)
	local iconLabel = Instance.new("TextLabel")
	iconLabel.Name = "Icon"
	iconLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	iconLabel.Position = UDim2.new(0.5, 0, 0.45, 0)
	iconLabel.Size = UDim2.new(0, 40, 0, 40)
	iconLabel.BackgroundTransparency = 1
	iconLabel.Text = item.icon or "🪝"
	iconLabel.TextSize = 28
	iconLabel.Parent = slotFrame

	if item.iconImage then
		iconLabel.Text = ""
		local iconImage = Instance.new("ImageLabel")
		iconImage.Name = "IconImage"
		iconImage.AnchorPoint = Vector2.new(0.5, 0.5)
		iconImage.Position = UDim2.new(0.5, 0, 0.45, 0)
		iconImage.Size = UDim2.new(0, 36, 0, 36)
		iconImage.BackgroundTransparency = 1
		iconImage.Image = item.iconImage
		iconImage.Parent = slotFrame
	end

	-- Item name (bottom)
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "ItemName"
	nameLabel.AnchorPoint = Vector2.new(0.5, 1)
	nameLabel.Position = UDim2.new(0.5, 0, 1, -4)
	nameLabel.Size = UDim2.new(1, -8, 0, 16)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = item.name or "Item"
	nameLabel.TextColor3 = COLORS.TEXT_NORMAL
	nameLabel.TextSize = 11
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	nameLabel.Parent = slotFrame

	return slotFrame
end

--[[
	Highlight the equipped slot with glow effect
]]
function ItemUI.setEquipped(slotNumber)
	ItemUI.clearEquipped()

	local slot = slots[slotNumber]
	if not slot then return end

	-- Highlight background
	slot.BackgroundColor3 = COLORS.SLOT_EQUIPPED_BG

	-- Bright border
	local border = slot:FindFirstChild("Border")
	if border then
		border.Color = COLORS.SLOT_EQUIPPED_BORDER
		border.Thickness = 3
	end

	-- Show glow effect
	local glow = slot:FindFirstChild("Glow")
	if glow then
		glow.BackgroundTransparency = 0.7
		-- Pulse animation
		local tweenInfo = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
		local tween = TweenService:Create(glow, tweenInfo, {BackgroundTransparency = 0.9})
		tween:Play()
		glow:SetAttribute("Tween", true)
	end

	-- Highlight key badge
	local keyBadge = slot:FindFirstChild("KeyBadge")
	if keyBadge then
		keyBadge.BackgroundColor3 = COLORS.KEY_EQUIPPED
	end

	-- Bright text
	local nameLabel = slot:FindFirstChild("ItemName")
	if nameLabel then
		nameLabel.TextColor3 = COLORS.TEXT_EQUIPPED
	end

	local keyLabel = keyBadge and keyBadge:FindFirstChild("KeyLabel")
	if keyLabel then
		keyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	end
end

--[[
	Clear all equipped highlights
]]
function ItemUI.clearEquipped()
	for _, slot in pairs(slots) do
		slot.BackgroundColor3 = COLORS.SLOT_BG

		local border = slot:FindFirstChild("Border")
		if border then
			border.Color = COLORS.SLOT_BORDER
			border.Thickness = 2
		end

		-- Hide glow
		local glow = slot:FindFirstChild("Glow")
		if glow then
			glow.BackgroundTransparency = 1
		end

		-- Reset key badge
		local keyBadge = slot:FindFirstChild("KeyBadge")
		if keyBadge then
			keyBadge.BackgroundColor3 = COLORS.KEY_BG
			local keyLabel = keyBadge:FindFirstChild("KeyLabel")
			if keyLabel then
				keyLabel.TextColor3 = COLORS.TEXT_NORMAL
			end
		end

		local nameLabel = slot:FindFirstChild("ItemName")
		if nameLabel then
			nameLabel.TextColor3 = COLORS.TEXT_NORMAL
		end
	end
end

--[[
	Show/hide the hotbar
]]
function ItemUI.setVisible(visible)
	if screenGui then
		screenGui.Enabled = visible
	end
end

--[[
	Destroy the UI
]]
function ItemUI.destroy()
	if screenGui then
		screenGui:Destroy()
		screenGui = nil
		hotbarFrame = nil
		slots = {}
	end
end

return ItemUI
