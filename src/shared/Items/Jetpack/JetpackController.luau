--[[
	JetpackController - Handles jetpack flight mechanics

	Usage:
		local JetpackController = require(path.to.JetpackController)

		-- Initialize with player's character
		JetpackController.init(character)

		-- Start thrusting (call when button pressed)
		JetpackController.startThrust()

		-- Stop thrusting (call when button released)
		JetpackController.stopThrust()

		-- Update every frame (handles physics and fuel)
		JetpackController.update(dt, moveDirection)

		-- Get current fuel level (0-100)
		local fuel = JetpackController.getFuel()
]]

local RunService = game:GetService("RunService")
local JetpackConfig = require(script.Parent.JetpackConfig)

local JetpackController = {}

-- State
local character = nil
local rootPart = nil
local humanoid = nil
local isInitialized = false
local isThrusting = false
local fuel = JetpackConfig.MAX_FUEL
local lastThrustTime = 0
local onCooldown = false

-- Physics objects
local bodyVelocity = nil
local bodyGyro = nil

-- Effects
local flameEmitterLeft = nil
local flameEmitterRight = nil
local thrustSound = nil

-- Update connection
local updateConnection = nil

-- Initialize the controller with a character
function JetpackController.init(playerCharacter)
	character = playerCharacter
	rootPart = character:WaitForChild("HumanoidRootPart")
	humanoid = character:WaitForChild("Humanoid")
	fuel = JetpackConfig.MAX_FUEL
	isInitialized = true

	-- Create thrust sound
	if JetpackConfig.SOUNDS.THRUST_LOOP ~= "" then
		thrustSound = Instance.new("Sound")
		thrustSound.SoundId = JetpackConfig.SOUNDS.THRUST_LOOP
		thrustSound.Volume = JetpackConfig.THRUST_VOLUME
		thrustSound.Looped = true
		thrustSound.Parent = rootPart
	end

	-- Create flame emitters (attached to lower back area)
	if JetpackConfig.SHOW_FLAMES then
		flameEmitterLeft = JetpackController._createFlameEmitter()
		flameEmitterLeft.Name = "JetpackFlameLeft"

		local attachLeft = Instance.new("Attachment")
		attachLeft.Name = "FlameAttachLeft"
		attachLeft.Position = Vector3.new(-0.5, -1, 0.5)
		attachLeft.Parent = rootPart
		flameEmitterLeft.Parent = attachLeft

		flameEmitterRight = JetpackController._createFlameEmitter()
		flameEmitterRight.Name = "JetpackFlameRight"

		local attachRight = Instance.new("Attachment")
		attachRight.Name = "FlameAttachRight"
		attachRight.Position = Vector3.new(0.5, -1, 0.5)
		attachRight.Parent = rootPart
		flameEmitterRight.Parent = attachRight
	end

	print("[JetpackController] Initialized for", character.Name)
end

-- Create a flame particle emitter
function JetpackController._createFlameEmitter()
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = JetpackConfig.FLAME_COLOR
	emitter.Size = JetpackConfig.FLAME_SIZE
	emitter.Texture = "rbxassetid://243098098"
	emitter.Lifetime = NumberRange.new(0.2, 0.4)
	emitter.Rate = 50
	emitter.Speed = NumberRange.new(15, 25)
	emitter.SpreadAngle = Vector2.new(10, 10)
	emitter.Acceleration = Vector3.new(0, -20, 0)
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Enabled = false
	return emitter
end

-- Clean up when character is removed
function JetpackController.cleanup()
	JetpackController.stopThrust()

	if updateConnection then
		updateConnection:Disconnect()
		updateConnection = nil
	end

	if thrustSound then thrustSound:Destroy() end

	-- Clean up attachments and emitters
	if rootPart then
		local attachLeft = rootPart:FindFirstChild("FlameAttachLeft")
		if attachLeft then attachLeft:Destroy() end

		local attachRight = rootPart:FindFirstChild("FlameAttachRight")
		if attachRight then attachRight:Destroy() end
	end

	character = nil
	rootPart = nil
	humanoid = nil
	flameEmitterLeft = nil
	flameEmitterRight = nil
	thrustSound = nil
	isInitialized = false
	isThrusting = false
end

-- Check if player is on ground
local function isGrounded()
	if not rootPart then return true end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {character}
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Raycast(rootPart.Position, Vector3.new(0, -4, 0), raycastParams)
	return result ~= nil
end

-- Start thrusting
function JetpackController.startThrust()
	if not isInitialized then return false end
	if isThrusting then return true end
	if onCooldown then return false end

	-- Check minimum fuel
	if fuel < JetpackConfig.MIN_FUEL_TO_START then
		print("[JetpackController] Not enough fuel!")
		return false
	end

	isThrusting = true

	-- Create BodyVelocity for flight control
	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Name = "JetpackVelocity"
	bodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
	bodyVelocity.Velocity = Vector3.new(0, 0, 0)
	bodyVelocity.Parent = rootPart

	-- Create BodyGyro for stability
	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.Name = "JetpackGyro"
	bodyGyro.MaxTorque = Vector3.new(10000, 10000, 10000)
	bodyGyro.P = 5000
	bodyGyro.D = 500
	bodyGyro.Parent = rootPart

	-- Enable effects
	if flameEmitterLeft then flameEmitterLeft.Enabled = true end
	if flameEmitterRight then flameEmitterRight.Enabled = true end
	if thrustSound then thrustSound:Play() end

	print("[JetpackController] Thrust started")
	return true
end

-- Stop thrusting
function JetpackController.stopThrust()
	if not isThrusting then return end

	isThrusting = false
	lastThrustTime = tick()

	-- Remove physics objects
	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end

	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end

	-- Disable effects
	if flameEmitterLeft then flameEmitterLeft.Enabled = false end
	if flameEmitterRight then flameEmitterRight.Enabled = false end
	if thrustSound then thrustSound:Stop() end

	-- Brief cooldown
	onCooldown = true
	task.delay(JetpackConfig.COOLDOWN, function()
		onCooldown = false
	end)

	print("[JetpackController] Thrust stopped")
end

-- Update jetpack physics (call every frame)
function JetpackController.update(dt, moveDirection, camera)
	if not isInitialized then return end

	-- Fuel regeneration when grounded and not thrusting
	if not isThrusting and isGrounded() then
		local timeSinceThrust = tick() - lastThrustTime
		if timeSinceThrust >= JetpackConfig.FUEL_REGEN_DELAY then
			fuel = math.min(fuel + JetpackConfig.FUEL_REGEN * dt, JetpackConfig.MAX_FUEL)
		end
	end

	-- Handle thrusting
	if isThrusting then
		-- Consume fuel
		fuel = fuel - JetpackConfig.FUEL_CONSUMPTION * dt

		-- Stop if out of fuel
		if fuel <= 0 then
			fuel = 0
			JetpackController.stopThrust()
			return
		end

		-- Calculate target velocity
		local targetVelocity = Vector3.new(0, 0, 0)

		-- Upward thrust
		targetVelocity = targetVelocity + Vector3.new(0, JetpackConfig.THRUST_FORCE, 0)

		-- Horizontal movement based on input
		if moveDirection and moveDirection.Magnitude > 0.1 then
			local horizontalMove = Vector3.new(moveDirection.X, 0, moveDirection.Z).Unit
			targetVelocity = targetVelocity + horizontalMove * JetpackConfig.HORIZONTAL_SPEED
		end

		-- Clamp vertical speed
		local currentVel = rootPart.AssemblyLinearVelocity
		if currentVel.Y > JetpackConfig.MAX_VERTICAL_SPEED then
			targetVelocity = Vector3.new(targetVelocity.X, 0, targetVelocity.Z)
		end

		-- Apply velocity
		if bodyVelocity then
			bodyVelocity.Velocity = targetVelocity
		end

		-- Keep player upright
		if bodyGyro and camera then
			local lookVector = camera.CFrame.LookVector
			local flatLook = Vector3.new(lookVector.X, 0, lookVector.Z).Unit
			bodyGyro.CFrame = CFrame.new(Vector3.new(), flatLook)
		end
	end
end

-- Fire method (called by ItemController) - starts thrust
function JetpackController.fire()
	return JetpackController.startThrust()
end

-- Alias for ItemController
function JetpackController.fireAtMouse()
	return JetpackController.startThrust()
end

function JetpackController.fireForward()
	return JetpackController.startThrust()
end

-- Release method (called by ItemController) - stops thrust
function JetpackController.release()
	JetpackController.stopThrust()
end

-- Get current fuel level (0-100)
function JetpackController.getFuel()
	return fuel
end

-- Get fuel as percentage (0-1)
function JetpackController.getFuelPercent()
	return fuel / JetpackConfig.MAX_FUEL
end

-- Check if currently thrusting
function JetpackController.isThrusting()
	return isThrusting
end

-- Check if jetpack is ready to use
function JetpackController.isReady()
	return isInitialized and not onCooldown and fuel >= JetpackConfig.MIN_FUEL_TO_START
end

return JetpackController
