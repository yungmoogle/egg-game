-- EggPhysics: Ground detection and movement helpers
local EggPhysics = {}

local EggConfig = require(script.Parent.EggConfig)

-- Get ground raycast info (returns RaycastResult or nil)
function EggPhysics.getGroundInfo(rootPart, character)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {character}
	params.FilterType = Enum.RaycastFilterType.Exclude
	local result = workspace:Raycast(rootPart.Position, Vector3.new(0, -EggConfig.GROUND.RAY_DISTANCE, 0), params)
	return result
end

-- Check if egg is on the ground
function EggPhysics.isGrounded(rootPart, character)
	return EggPhysics.getGroundInfo(rootPart, character) ~= nil
end

-- Check if standing on a trampoline
function EggPhysics.isOnTrampoline(rootPart, character)
	local groundInfo = EggPhysics.getGroundInfo(rootPart, character)
	if not groundInfo then return false end

	-- Check if the surface or its ancestors contain "Trampoline" in the name
	local hit = groundInfo.Instance
	while hit do
		if hit.Name:lower():find("trampoline") then
			return true
		end
		hit = hit.Parent
	end
	return false
end

-- Check if on a safe surface (trampoline or SafeLanding attribute)
function EggPhysics.isOnSafeSurface(rootPart, character)
	local groundInfo = EggPhysics.getGroundInfo(rootPart, character)
	if not groundInfo then return false end

	-- Check if on trampoline
	if EggPhysics.isOnTrampoline(rootPart, character) then return true end

	-- Check for SafeLanding attribute on hit or ancestors
	local hit = groundInfo.Instance
	while hit do
		if hit:GetAttribute("SafeLanding") == true then
			return true
		end
		hit = hit.Parent
	end
	return false
end

-- Get movement direction based on camera and WASD keys
function EggPhysics.getMoveDirection(camera, keys)
	local camCF = camera.CFrame
	local forward = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
	local right = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)

	if forward.Magnitude > 0.001 then forward = forward.Unit else forward = Vector3.zero end
	if right.Magnitude > 0.001 then right = right.Unit else right = Vector3.zero end

	local dir = Vector3.zero
	if keys.W then dir = dir + forward end
	if keys.S then dir = dir - forward end
	if keys.D then dir = dir + right end
	if keys.A then dir = dir - right end

	return dir.Magnitude > 0.001 and dir.Unit or Vector3.zero
end

-- Apply rolling movement to the egg
function EggPhysics.applyMovement(rootPart, direction, grounded, dt)
	local config = EggConfig.MOVEMENT
	local control = grounded and 1 or config.AIR_CONTROL

	if direction.Magnitude > 0.001 then
		local rollAxis = Vector3.new(direction.Z, 0, -direction.X)
		local targetAngVel = rollAxis * config.ROLL_SPEED * control
		local currentAngVel = rootPart.AssemblyAngularVelocity
		rootPart.AssemblyAngularVelocity = currentAngVel:Lerp(targetAngVel, 0.2)

		rootPart:ApplyImpulse(direction * config.MOVE_FORCE * control * dt * rootPart.Mass)
	else
		rootPart.AssemblyAngularVelocity = rootPart.AssemblyAngularVelocity * 0.95
	end

	-- Clamp horizontal speed
	local vel = rootPart.AssemblyLinearVelocity
	local hVel = Vector3.new(vel.X, 0, vel.Z)
	if hVel.Magnitude > config.MAX_SPEED then
		local clamped = hVel.Unit * config.MAX_SPEED
		rootPart.AssemblyLinearVelocity = Vector3.new(clamped.X, vel.Y, clamped.Z)
	end
end

return EggPhysics
