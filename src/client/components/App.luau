--[[
	App - Main React application component
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local CustomizationMenu = require(script.Parent.CustomizationMenu)
local Hotbar = require(script.Parent.Hotbar)
local LeftMenu = require(script.Parent.LeftMenu)
local SpinWheel = require(script.Parent.SpinWheel)

local function App()
	local showCustomization, setShowCustomization = React.useState(false)
	local showSpinWheel, setShowSpinWheel = React.useState(false)

	-- Listen for OpenCustomizationMenu event from server
	React.useEffect(function()
		local remotes = ReplicatedStorage:WaitForChild("CustomizationRemotes", 10)
		if not remotes then
			warn("[App] CustomizationRemotes not found")
			return function() end
		end

		local openMenuEvent = remotes:FindFirstChild("OpenCustomizationMenu")
		if not openMenuEvent then
			warn("[App] OpenCustomizationMenu event not found")
			return function() end
		end

		local connection = openMenuEvent.OnClientEvent:Connect(function()
			print("[App] Opening customization menu")
			setShowCustomization(true)
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	local function handleLeftMenuClick(buttonId: string)
		if buttonId == "skins" then
			setShowCustomization(true)
		elseif buttonId == "spinWheel" then
			setShowSpinWheel(true)
		elseif buttonId == "shop" then
			print("[App] Shop clicked - not implemented yet")
		elseif buttonId == "codes" then
			print("[App] Codes clicked - not implemented yet")
		end
	end

	local function handleSpinComplete(prize)
		print("[App] Won prize:", prize.name)
		-- TODO: Award the prize to the player
	end

	return React.createElement("ScreenGui", {
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, {
		LeftMenu = React.createElement(LeftMenu, {
			onButtonClick = handleLeftMenuClick,
		}),

		Hotbar = React.createElement(Hotbar),

		CustomizationMenu = React.createElement(CustomizationMenu, {
			visible = showCustomization,
			onClose = function()
				setShowCustomization(false)
			end,
		}),

		SpinWheel = React.createElement(SpinWheel, {
			visible = showSpinWheel,
			onClose = function()
				setShowSpinWheel(false)
			end,
			onSpinComplete = handleSpinComplete,
		}),
	})
end

return App
