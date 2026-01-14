--[[
	PowerButton - Reusable button component for power-ups/abilities
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local GRADIENTS = {
	rainbow = {
		colors = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 100)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 200, 100)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(100, 255, 100)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(100, 200, 255)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(200, 100, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 200)),
		}),
		rotation = 0,
	},
	gold = {
		colors = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 180, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 220, 100)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 180, 0)),
		}),
		rotation = 0,
	},
}

export type Props = {
	text: string,
	icon: string,
	backgroundColor: Color3,
	gradient: (any | string)?,
	badge: string?,
	badgeColor: Color3?,
	onClick: (() -> ())?,
}

local function PowerButton(props: Props)
	local isHovered, setIsHovered = React.useState(false)

	local gradientConfig = nil
	if props.gradient then
		if type(props.gradient) == "string" then
			gradientConfig = GRADIENTS[props.gradient]
		else
			gradientConfig = props.gradient
		end
	end

	return React.createElement("TextButton", {
		Size = UDim2.new(0, 160, 0, 50),
		BackgroundColor3 = props.backgroundColor,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		[React.Event.Activated] = props.onClick,
		[React.Event.MouseEnter] = function() setIsHovered(true) end,
		[React.Event.MouseLeave] = function() setIsHovered(false) end,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 14) }),
		Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 4 }),
		Gradient = gradientConfig and React.createElement("UIGradient", {
			Color = gradientConfig.colors,
			Rotation = gradientConfig.rotation or 0,
		}),
		Scale = React.createElement("UIScale", { Scale = isHovered and 1.05 or 1 }),
		Icon = React.createElement("TextLabel", {
			Size = UDim2.new(0, 40, 0, 40),
			Position = UDim2.new(0, 8, 0.5, -20),
			BackgroundTransparency = 1,
			Text = props.icon,
			TextSize = 28,
		}),
		Label = React.createElement("TextLabel", {
			Size = UDim2.new(1, -60, 1, 0),
			Position = UDim2.new(0, 50, 0, 0),
			BackgroundTransparency = 1,
			Text = props.text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 26,
			Font = Enum.Font.FredokaOne,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0,
		}),
		Badge = props.badge and React.createElement("TextLabel", {
			Size = UDim2.new(0, 55, 0, 24),
			Position = UDim2.new(1, -5, 0, -10),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = props.badgeColor or Color3.fromRGB(50, 205, 50),
			Text = props.badge,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			Font = Enum.Font.FredokaOne,
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
			TextStrokeTransparency = 0,
			Rotation = 10,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 2 }),
		}),
	})
end

return PowerButton
