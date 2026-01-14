--[[
	CustomizationMenu - Main customization UI with tabs for skins and trails
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local ItemButton = require(script.Parent.ItemButton)
local EggPreview = require(script.Parent.EggPreview)

local GameConfig = require(ReplicatedStorage.GameCustomization.Config)
local Loader = require(ReplicatedStorage.CustomizationSystem.Loader)
local Constants = require(ReplicatedStorage.CustomizationSystem.Constants)

-- Initialize loader
local ItemDataFolder = ReplicatedStorage.GameCustomization.ItemData
Loader.Init(GameConfig, ItemDataFolder)

export type Props = {
	visible: boolean,
	onClose: (() -> ())?,
}

local function CustomizationMenu(props: Props)
	local currentTab, setCurrentTab = React.useState(GameConfig.UI.DefaultTab or "skins")
	local playerData, setPlayerData = React.useState({ equipped = {}, owned = {} })
	local hoveredItem, setHoveredItem = React.useState(nil)

	-- Fetch player data when menu opens
	React.useEffect(function()
		if not props.visible then return function() end end
		local remotes = ReplicatedStorage:FindFirstChild("CustomizationRemotes")
		if remotes then
			local getDataRemote = remotes:FindFirstChild("GetPlayerCustomization")
			if getDataRemote then
				local success, data = pcall(function()
					return getDataRemote:InvokeServer()
				end)
				if success and data then
					setPlayerData(data)
				end
			end
		end
		return function() end
	end, {props.visible})

	local function handleEquip(itemType: string, itemId: string)
		local remotes = ReplicatedStorage:FindFirstChild("CustomizationRemotes")
		if remotes then
			local equipRemote = remotes:FindFirstChild("EquipItem")
			if equipRemote then
				equipRemote:FireServer(itemType, itemId)
				setPlayerData(function(prev)
					local newEquipped = if prev.equipped then table.clone(prev.equipped) else {}
					newEquipped[itemType] = itemId
					return { equipped = newEquipped, owned = prev.owned or {} }
				end)
			end
		end
	end

	if not props.visible then return nil end

	local items = Loader.GetAllItems(currentTab)

	local function isOwned(itemId)
		if GameConfig.DevMode then return true end
		if not playerData.owned then return false end
		local ownedItems = playerData.owned[currentTab]
		if not ownedItems then return false end
		for _, id in ipairs(ownedItems) do
			if id == itemId then return true end
		end
		return false
	end

	local function isEquipped(itemId)
		if not playerData.equipped then return false end
		return playerData.equipped[currentTab] == itemId
	end

	-- Get preview skin/trail
	local previewSkin = hoveredItem and hoveredItem.ItemType == "skins" and hoveredItem
		or Loader.GetItem("skins", playerData.equipped and playerData.equipped.skins or "classic")
	local previewTrail = hoveredItem and hoveredItem.ItemType == "trails" and hoveredItem
		or Loader.GetItem("trails", playerData.equipped and playerData.equipped.trails or "none")

	-- Build tabs
	local tabChildren = {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
		}),
	}
	for i, typeConfig in ipairs(GameConfig.ItemTypes) do
		tabChildren["Tab_" .. typeConfig.id] = React.createElement("TextButton", {
			Size = UDim2.new(0, 100, 0, 36),
			LayoutOrder = i,
			BackgroundColor3 = currentTab == typeConfig.id and Color3.fromRGB(80, 140, 200) or Color3.fromRGB(60, 60, 70),
			Text = typeConfig.name,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 18,
			Font = Enum.Font.GothamBold,
			[React.Event.Activated] = function() setCurrentTab(typeConfig.id) end,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		})
	end

	-- Build item buttons
	local itemChildren = {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Padding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
		}),
		GridLayout = React.createElement("UIGridLayout", {
			CellSize = UDim2.new(0, 85, 0, 100),
			CellPadding = UDim2.new(0, 8, 0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
	for i, item in ipairs(items) do
		itemChildren["Item_" .. item.Id] = React.createElement(ItemButton, {
			item = item,
			owned = isOwned(item.Id),
			equipped = isEquipped(item.Id),
			layoutOrder = i,
			onEquip = function() if isOwned(item.Id) then handleEquip(currentTab, item.Id) end end,
			onHover = function() setHoveredItem(item) end,
			onHoverEnd = function() setHoveredItem(nil) end,
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.5,
		ZIndex = 100,
	}, {
		CloseOverlay = React.createElement("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 100,
			[React.Event.Activated] = props.onClose,
		}),

		Container = React.createElement("Frame", {
			Size = UDim2.new(0, 750, 0, 450),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Constants.UIDefaults.Colors.Background,
			ZIndex = 101,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 16) }),
			Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 3 }),

			Title = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 50),
				BackgroundTransparency = 1,
				Text = GameConfig.UI.MenuTitle or "Customize",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 28,
				Font = Enum.Font.FredokaOne,
				ZIndex = 102,
			}),

			CloseButton = React.createElement("TextButton", {
				Size = UDim2.new(0, 40, 0, 40),
				Position = UDim2.new(1, -10, 0, 10),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Constants.UIDefaults.Colors.CloseButton,
				Text = "X",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 24,
				Font = Enum.Font.GothamBold,
				ZIndex = 103,
				[React.Event.Activated] = props.onClose,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),

			TabBar = React.createElement("Frame", {
				Size = UDim2.new(0, 500, 0, 40),
				Position = UDim2.new(0, 10, 0, 55),
				BackgroundTransparency = 1,
				ZIndex = 102,
			}, tabChildren),

			ItemsContainer = React.createElement("ScrollingFrame", {
				Size = UDim2.new(0, 500, 0, 330),
				Position = UDim2.new(0, 10, 0, 105),
				BackgroundColor3 = Constants.UIDefaults.Colors.Panel,
				ScrollBarThickness = 6,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ZIndex = 102,
			}, itemChildren),

			-- Preview Panel
			PreviewPanel = React.createElement("Frame", {
				Size = UDim2.new(0, 210, 0, 380),
				Position = UDim2.new(1, -10, 0, 55),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Constants.UIDefaults.Colors.Panel,
				ZIndex = 102,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				Padding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
				}),
				Preview = React.createElement(EggPreview, {
					skin = previewSkin,
					trail = previewTrail,
					size = UDim2.new(1, 0, 1, 0),
				}),
			}),
		}),
	})
end

return CustomizationMenu
