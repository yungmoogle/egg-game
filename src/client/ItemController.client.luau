--[[
	ItemController - Client-side controller for equippable items

	Manages equipped items, routes input, and displays hotbar UI.

	Controls:
		- Number keys (1-9) to equip items
		- Q or left-click to use equipped item
		- Tab to unequip current item
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera

-- Item modules
local Items = ReplicatedStorage:WaitForChild("Items")
local HotbarState = require(ReplicatedStorage.HotbarState)

-- Grapple Hook
local GrappleHook = Items:WaitForChild("GrappleHook")
local GrappleConfig = require(GrappleHook.GrappleConfig)
local GrappleController = require(GrappleHook.GrappleController)

-- Jetpack
local Jetpack = Items:WaitForChild("Jetpack")
local JetpackConfig = require(Jetpack.JetpackConfig)
local JetpackController = require(Jetpack.JetpackController)

-- Available items (add more here as you create them)
local ITEMS = {
	{
		id = "grapple_hook",
		name = "Grapple",
		slot = 1,
		icon = "🏹",
		controller = GrappleController,
		config = GrappleConfig,
		needsUpdate = false,
	},
	{
		id = "jetpack",
		name = "Jetpack",
		slot = 2,
		icon = "🚀",
		controller = JetpackController,
		config = JetpackConfig,
		needsUpdate = true,  -- Jetpack needs per-frame updates
	},
}

-- State
local character = nil
local equippedItem = nil
local isHoldingActivate = false

-- Movement keys state (for jetpack directional control)
local moveKeys = {W = false, A = false, S = false, D = false}

-- Forward declare functions that are called before their definition
local unequipItem

-- Get item by slot number
local function getItemBySlot(slot)
	for _, item in ipairs(ITEMS) do
		if item.slot == slot then
			return item
		end
	end
	return nil
end

-- Get movement direction from WASD keys relative to camera
local function getMoveDirection()
	local direction = Vector3.new()

	if moveKeys.W then direction = direction + Vector3.new(0, 0, -1) end
	if moveKeys.S then direction = direction + Vector3.new(0, 0, 1) end
	if moveKeys.A then direction = direction + Vector3.new(-1, 0, 0) end
	if moveKeys.D then direction = direction + Vector3.new(1, 0, 0) end

	if direction.Magnitude > 0 then
		-- Transform to world space based on camera
		local camCF = camera.CFrame
		local camLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z).Unit
		local camRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z).Unit

		direction = (camLook * -direction.Z) + (camRight * direction.X)
		if direction.Magnitude > 0 then
			direction = direction.Unit
		end
	end

	return direction
end

-- Initialize all item controllers for current character
local function initializeItems()
	for _, item in ipairs(ITEMS) do
		if item.controller and item.controller.init then
			item.controller.init(character)
		end
	end
end

-- Cleanup all item controllers
local function cleanupItems()
	for _, item in ipairs(ITEMS) do
		if item.controller and item.controller.cleanup then
			item.controller.cleanup()
		end
	end
end

-- Unequip current item (defined before equipItem so it can be called)
unequipItem = function()
	if not equippedItem then return end

	-- Release any active action
	if equippedItem.controller and equippedItem.controller.release then
		equippedItem.controller.release()
	end

	print("[ItemController] Unequipped:", equippedItem.name)
	equippedItem = nil
	HotbarState.clearEquipped()
end

-- Equip an item
local function equipItem(item)
	if not item then return end
	if equippedItem == item then return end

	-- Check if item is implemented
	if not item.controller then
		print("[ItemController]", item.name, "is not available yet!")
		return
	end

	-- Unequip current item first
	if equippedItem then
		unequipItem()
	end

	equippedItem = item
	HotbarState.setEquipped(item.slot)
	print("[ItemController] Equipped:", item.name, "(Hold Q to use, Tab to unequip)")
end

-- Use the equipped item
local function useEquippedItem()
	if not equippedItem then return end
	if not equippedItem.controller then return end

	local controller = equippedItem.controller
	local config = equippedItem.config

	if controller then
		if config and config.USE_MOUSE_AIM then
			controller.fireAtMouse(mouse, camera)
		elseif controller.fireForward then
			controller.fireForward(camera)
		elseif controller.fire then
			controller.fire()
		elseif controller.use then
			controller.use()
		end
	end
end

-- Release the equipped item's action
local function releaseEquippedItem()
	if not equippedItem then return end
	if not equippedItem.controller then return end

	local controller = equippedItem.controller
	if controller and controller.release then
		controller.release()
	end
end

-- Update loop for items that need per-frame updates
local function onUpdate(dt)
	if not equippedItem then return end
	if not equippedItem.needsUpdate then return end
	if not equippedItem.controller then return end

	local controller = equippedItem.controller
	if controller.update then
		local moveDir = getMoveDirection()
		controller.update(dt, moveDir, camera)
	end
end

-- Character added handler
local function onCharacterAdded(newCharacter)
	character = newCharacter

	-- Wait for character to load
	character:WaitForChild("HumanoidRootPart")

	-- Initialize all items
	initializeItems()

	-- Update hotbar state for React UI
	HotbarState.setItems(ITEMS)
end

-- Character removing handler
local function onCharacterRemoving()
	cleanupItems()
	equippedItem = nil
	character = nil
end

-- Input handling
-- Map number KeyCodes to slot numbers
local NUMBER_KEYS = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
	[Enum.KeyCode.Nine] = 9,
}

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	-- Track WASD even if game processed (for movement while using items)
	local keyName = input.KeyCode.Name
	if moveKeys[keyName] ~= nil then
		moveKeys[keyName] = true
	end

	if gameProcessed then return end

	-- Number keys to equip items (1-9)
	local slotNumber = NUMBER_KEYS[input.KeyCode]
	if slotNumber then
		local item = getItemBySlot(slotNumber)
		if item then
			equipItem(item)
		end
		return
	end

	-- Tab to unequip
	if input.KeyCode == Enum.KeyCode.Tab then
		unequipItem()
		return
	end

	-- Q key to use equipped item
	if input.KeyCode == Enum.KeyCode.Q then
		if equippedItem then
			isHoldingActivate = true
			useEquippedItem()
		end
		return
	end

	-- Left-Click to use (only if item is equipped and supports mouse)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if equippedItem and equippedItem.config and equippedItem.config.ACTIVATE_MOUSE then
			isHoldingActivate = true
			useEquippedItem()
		end
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	-- Track WASD release
	local keyName = input.KeyCode.Name
	if moveKeys[keyName] ~= nil then
		moveKeys[keyName] = false
	end

	-- Q key released
	if input.KeyCode == Enum.KeyCode.Q then
		if isHoldingActivate then
			isHoldingActivate = false
			releaseEquippedItem()
		end
		return
	end

	-- Left-Click released
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if isHoldingActivate then
			isHoldingActivate = false
			releaseEquippedItem()
		end
	end
end)

-- Connect update loop
RunService.Heartbeat:Connect(onUpdate)

-- Connect character events
player.CharacterAdded:Connect(onCharacterAdded)
player.CharacterRemoving:Connect(onCharacterRemoving)

-- Handle existing character (if script loads after spawn)
if player.Character then
	onCharacterAdded(player.Character)
end

-- Initialize hotbar state for React UI
HotbarState.setItems(ITEMS)

print("[ItemController] Ready! Press 1-2 to equip items")
