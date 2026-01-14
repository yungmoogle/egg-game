--[[
	ItemButton - Individual item button for customization grid

	Props:
		item: ItemData (Id, Name, Rarity, Color, PreviewImage, etc.)
		owned: boolean
		equipped: boolean
		layoutOrder: number
		onEquip: () -> ()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local Constants = require(ReplicatedStorage.CustomizationSystem.Constants)

export type Props = {
	item: any,
	owned: boolean,
	equipped: boolean,
	layoutOrder: number,
	onEquip: (() -> ())?,
	onHover: (() -> ())?,
	onHoverEnd: (() -> ())?,
}

local function ItemButton(props: Props)
	local isHovered, setIsHovered = React.useState(false)

	local item = props.item
	local owned = props.owned
	local equipped = props.equipped

	-- Get rarity color for border
	local borderColor = Constants.RarityColors[item.Rarity] or Constants.RarityColors.Common

	-- Determine background color based on state
	local backgroundColor
	if equipped then
		backgroundColor = Color3.fromRGB(60, 120, 80) -- Green tint for equipped
	elseif owned then
		backgroundColor = isHovered and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(50, 50, 60)
	else
		backgroundColor = Color3.fromRGB(35, 35, 40) -- Darker for locked
	end

	-- Build preview element based on item properties
	local previewElement = nil

	if item.Color then
		-- Color preview (for skins) - show as an egg-shaped oval
		previewElement = React.createElement("Frame", {
			Size = UDim2.new(0, 50, 0, 60),
			Position = UDim2.new(0.5, 0, 0.45, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = item.Color,
			BorderSizePixel = 0,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0.5, 0),
			}),
			-- Add a subtle gradient for depth
			Gradient = React.createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 180, 180)),
				}),
				Rotation = 45,
			}),
			-- Show decal icon if item has decals
			DecalIndicator = item.Decals and React.createElement("ImageLabel", {
				Size = UDim2.new(0, 20, 0, 20),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = item.Decals.Front or "",
				ImageTransparency = 0.3,
			}) or nil,
		})
	elseif item.PreviewImage then
		-- Image preview (for trails or other items)
		previewElement = React.createElement("ImageLabel", {
			Size = UDim2.new(0, 50, 0, 50),
			Position = UDim2.new(0.5, 0, 0.45, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = item.PreviewImage,
			ImageColor3 = owned and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150),
			ScaleType = Enum.ScaleType.Fit,
		})
	else
		-- Fallback: show item type icon or colored square
		previewElement = React.createElement("Frame", {
			Size = UDim2.new(0, 40, 0, 40),
			Position = UDim2.new(0.5, 0, 0.45, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = borderColor,
			BorderSizePixel = 0,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0.2, 0),
			}),
		})
	end

	return React.createElement("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = backgroundColor,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		AutoButtonColor = false,
		Text = "",
		[React.Event.Activated] = function()
			if owned and props.onEquip then
				props.onEquip()
			end
		end,
		[React.Event.MouseEnter] = function()
			setIsHovered(true)
			if props.onHover then props.onHover() end
		end,
		[React.Event.MouseLeave] = function()
			setIsHovered(false)
			if props.onHoverEnd then props.onHoverEnd() end
		end,
	}, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),

		-- Rarity border
		Stroke = React.createElement("UIStroke", {
			Color = borderColor,
			Thickness = equipped and 3 or 2,
			Transparency = owned and 0 or 0.5,
		}),

		-- Preview area
		Preview = previewElement,

		-- Item name
		NameLabel = React.createElement("TextLabel", {
			Size = UDim2.new(1, -8, 0, 28),
			Position = UDim2.new(0, 4, 1, -32),
			BackgroundTransparency = 1,
			Text = item.Name,
			TextColor3 = owned and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150),
			TextSize = 11,
			Font = Enum.Font.GothamBold,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Bottom,
		}),

		-- Equipped checkmark
		EquippedIcon = equipped and React.createElement("ImageLabel", {
			Size = UDim2.new(0, 20, 0, 20),
			Position = UDim2.new(1, -4, 0, 4),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = Color3.fromRGB(50, 180, 80),
			Image = "rbxassetid://6031094678", -- Checkmark icon
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ScaleType = Enum.ScaleType.Fit,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0.5, 0),
			}),
		}) or nil,

		-- Locked overlay
		LockedOverlay = not owned and React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
			LockIcon = React.createElement("ImageLabel", {
				Size = UDim2.new(0, 28, 0, 28),
				Position = UDim2.new(0.5, 0, 0.4, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://6031082533", -- Lock icon
				ImageColor3 = Color3.fromRGB(200, 200, 200),
				ScaleType = Enum.ScaleType.Fit,
			}),
		}) or nil,

		-- Rarity label
		RarityLabel = React.createElement("TextLabel", {
			Size = UDim2.new(1, -8, 0, 14),
			Position = UDim2.new(0, 4, 0, 4),
			BackgroundTransparency = 1,
			Text = item.Rarity or "Common",
			TextColor3 = borderColor,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
	})
end

return ItemButton
