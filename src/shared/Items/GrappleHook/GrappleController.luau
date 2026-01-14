--[[
	GrappleController - Handles grappling hook mechanics

	Usage:
		local GrappleController = require(path.to.GrappleController)

		-- Initialize with player's character
		GrappleController.init(character)

		-- Fire grapple at target position
		GrappleController.fire(targetPosition)

		-- Release current grapple
		GrappleController.release()

		-- Check if currently grappling
		local isGrappling = GrappleController.isGrappling()
]]

local GrappleConfig = require(script.Parent.GrappleConfig)

local GrappleController = {}

-- State
local character = nil
local rootPart = nil
local isActive = false
local onCooldown = false

-- Active grapple objects
local anchorPart = nil
local anchorAttachment = nil
local playerAttachment = nil
local ropeConstraint = nil
local launchSound = nil
local attachSound = nil

-- Initialize the controller with a character
function GrappleController.init(playerCharacter)
	character = playerCharacter
	rootPart = character:WaitForChild("HumanoidRootPart")

	-- Create sounds on rootPart
	if GrappleConfig.SOUNDS.LAUNCH ~= "" then
		launchSound = Instance.new("Sound")
		launchSound.SoundId = GrappleConfig.SOUNDS.LAUNCH
		launchSound.Volume = 0.8
		launchSound.Parent = rootPart
	end

	if GrappleConfig.SOUNDS.ATTACH ~= "" then
		attachSound = Instance.new("Sound")
		attachSound.SoundId = GrappleConfig.SOUNDS.ATTACH
		attachSound.Volume = 1
		attachSound.Parent = rootPart
	end

	print("[GrappleController] Initialized for", character.Name)
end

-- Clean up when character is removed
function GrappleController.cleanup()
	GrappleController.release()

	if launchSound then launchSound:Destroy() end
	if attachSound then attachSound:Destroy() end

	character = nil
	rootPart = nil
	launchSound = nil
	attachSound = nil
end

-- Calculate distance between two positions
local function getDistance(pos1, pos2)
	return (pos1 - pos2).Magnitude
end

-- Create impact particles at grapple point
local function createImpactEffect(position)
	if not GrappleConfig.SHOW_IMPACT_EFFECT then return end

	local effect = Instance.new("Part")
	effect.Name = "GrappleImpact"
	effect.Size = Vector3.new(0.5, 0.5, 0.5)
	effect.Position = position
	effect.Anchored = true
	effect.CanCollide = false
	effect.Transparency = 1
	effect.Parent = workspace

	local particles = Instance.new("ParticleEmitter")
	particles.Texture = "rbxassetid://243098098"
	particles.Color = ColorSequence.new(Color3.fromRGB(255, 255, 200))
	particles.Rate = 0
	particles.Lifetime = NumberRange.new(0.3, 0.5)
	particles.Speed = NumberRange.new(5, 10)
	particles.SpreadAngle = Vector2.new(360, 360)
	particles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 0)
	})
	particles.Parent = effect
	particles:Emit(15)

	-- Clean up after effect
	task.delay(1, function()
		effect:Destroy()
	end)
end

-- Fire the grappling hook at a target position
function GrappleController.fire(targetPosition)
	if not rootPart then
		warn("[GrappleController] Not initialized - call init() first")
		return false
	end

	if isActive then
		-- Already grappling, release first
		GrappleController.release()
		return false
	end

	if onCooldown then
		return false
	end

	-- Check distance
	local distance = getDistance(rootPart.Position, targetPosition)

	if distance < GrappleConfig.MIN_DISTANCE then
		print("[GrappleController] Target too close")
		return false
	end

	if distance > GrappleConfig.MAX_DISTANCE then
		print("[GrappleController] Target too far:", math.floor(distance), "studs")
		return false
	end

	-- Play launch sound
	if launchSound then
		launchSound:Play()
	end

	-- Create anchor point at target
	anchorPart = Instance.new("Part")
	anchorPart.Name = "GrappleAnchor"
	anchorPart.Size = Vector3.new(1, 1, 1)
	anchorPart.Position = targetPosition
	anchorPart.Anchored = true
	anchorPart.CanCollide = false
	anchorPart.Transparency = 1
	anchorPart.Parent = workspace

	-- Create attachments
	anchorAttachment = Instance.new("Attachment")
	anchorAttachment.Name = "GrappleAttachment"
	anchorAttachment.Parent = anchorPart

	playerAttachment = Instance.new("Attachment")
	playerAttachment.Name = "GrappleAttachment"
	playerAttachment.Parent = rootPart

	-- Create rope constraint
	ropeConstraint = Instance.new("RopeConstraint")
	ropeConstraint.Name = "GrappleRope"
	ropeConstraint.Attachment0 = anchorAttachment
	ropeConstraint.Attachment1 = playerAttachment
	ropeConstraint.Visible = GrappleConfig.ROPE_VISIBLE
	ropeConstraint.Color = GrappleConfig.ROPE_COLOR
	ropeConstraint.Thickness = GrappleConfig.ROPE_THICKNESS
	ropeConstraint.Length = distance
	ropeConstraint.Restitution = GrappleConfig.RESTITUTION

	-- Enable winch to pull player
	ropeConstraint.WinchEnabled = true
	ropeConstraint.WinchSpeed = GrappleConfig.WINCH_SPEED
	ropeConstraint.WinchForce = GrappleConfig.WINCH_FORCE
	ropeConstraint.WinchTarget = GrappleConfig.WINCH_TARGET

	ropeConstraint.Parent = anchorPart

	-- Play attach sound and show impact
	if attachSound then
		attachSound:Play()
	end
	createImpactEffect(targetPosition)

	isActive = true
	print("[GrappleController] Grapple attached! Distance:", math.floor(distance))

	return true
end

-- Fire grapple using raycast from camera through mouse position
function GrappleController.fireAtMouse(mouse, camera)
	if not mouse or not camera then return false end

	local mousePos = mouse.Hit.Position
	return GrappleController.fire(mousePos)
end

-- Fire grapple in camera look direction
function GrappleController.fireForward(camera)
	if not camera or not rootPart then return false end

	local origin = rootPart.Position
	local direction = camera.CFrame.LookVector * GrappleConfig.MAX_DISTANCE

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {character}
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Raycast(origin, direction, raycastParams)

	if result then
		return GrappleController.fire(result.Position)
	else
		print("[GrappleController] No valid target in front")
		return false
	end
end

-- Release the current grapple
function GrappleController.release()
	if not isActive then return end

	-- Clean up objects
	if ropeConstraint then
		ropeConstraint:Destroy()
		ropeConstraint = nil
	end

	if anchorAttachment then
		anchorAttachment:Destroy()
		anchorAttachment = nil
	end

	if playerAttachment then
		playerAttachment:Destroy()
		playerAttachment = nil
	end

	if anchorPart then
		anchorPart:Destroy()
		anchorPart = nil
	end

	isActive = false

	-- Start cooldown
	onCooldown = true
	task.delay(GrappleConfig.COOLDOWN, function()
		onCooldown = false
	end)

	print("[GrappleController] Grapple released")
end

-- Check if currently grappling
function GrappleController.isGrappling()
	return isActive
end

-- Check if on cooldown
function GrappleController.isOnCooldown()
	return onCooldown
end

-- Get current rope length (for UI)
function GrappleController.getRopeLength()
	if ropeConstraint then
		return ropeConstraint.CurrentDistance
	end
	return 0
end

return GrappleController
