--[[
	LeftMenu - Vertical stack of power buttons on the left side
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local PowerButton = require(script.Parent.PowerButton)

local BUTTONS = {
	{
		id = "skins",
		text = "Skins!",
		icon = "🥚",
		backgroundColor = Color3.fromRGB(255, 255, 255),
		gradient = "rainbow",
		badge = "NEW!",
		badgeColor = Color3.fromRGB(50, 205, 50),
	},
	{
		id = "spinWheel",
		text = "Spin!",
		icon = "🎰",
		backgroundColor = Color3.fromRGB(255, 180, 0),
		gradient = "gold",
		badge = "FREE",
		badgeColor = Color3.fromRGB(50, 200, 255),
	},
	-- {
	-- 	id = "shop",
	-- 	text = "Shop!",
	-- 	icon = "🛒",
	-- 	backgroundColor = Color3.fromRGB(100, 200, 100),
	-- },
	{
		id = "codes",
		text = "Codes!",
		icon = "🎁",
		backgroundColor = Color3.fromRGB(200, 100, 255),
		badge = "1 NEW",
		badgeColor = Color3.fromRGB(255, 100, 100),
	},
}

export type Props = {
	onButtonClick: ((buttonId: string) -> ())?,
}

local function LeftMenu(props: Props)
	local children: { [string]: any } = {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
	}

	for i, buttonConfig in ipairs(BUTTONS) do
		children[buttonConfig.id] = React.createElement(PowerButton, {
			text = buttonConfig.text,
			icon = buttonConfig.icon,
			backgroundColor = buttonConfig.backgroundColor,
			gradient = buttonConfig.gradient,
			badge = buttonConfig.badge,
			badgeColor = buttonConfig.badgeColor,
			onClick = function()
				if props.onButtonClick then
					props.onButtonClick(buttonConfig.id)
				end
			end,
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(0, 180, 0, 250),
		Position = UDim2.new(0, 20, 0.5, -125),
		BackgroundTransparency = 1,
	}, children)
end

return LeftMenu
