-- EggController: Main egg physics controller using modular architecture
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Load modules
local EggModules = ReplicatedStorage:WaitForChild("EggModules")
local EggConfig = require(EggModules.EggConfig)
local EggUI = require(EggModules.EggUI)
local EggEffects = require(EggModules.EggEffects)
local EggPhysics = require(EggModules.EggPhysics)
local GameConfig = require(ReplicatedStorage.GameCustomization.Config)

-- References
local player = Players.LocalPlayer
local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local camera = workspace.CurrentCamera
local eggMesh = rootPart:WaitForChild("Mesh")
local BASE_SCALE = eggMesh.Scale

-- Release humanoid physics control
humanoid.PlatformStand = true

-- Disable footstep sounds (not needed for rolling egg)
local animate = character:FindFirstChild("Animate")
if animate then
	animate.Disabled = true
end

-- Mute all humanoid sounds
for _, sound in ipairs(rootPart:GetChildren()) do
	if sound:IsA("Sound") then
		sound.Volume = 0
	end
end

-- Setup physics
local physConfig = EggConfig.PHYSICS
rootPart.CustomPhysicalProperties = PhysicalProperties.new(
	physConfig.DENSITY, physConfig.FRICTION, physConfig.ELASTICITY,
	physConfig.FRICTION_WEIGHT, physConfig.ELASTICITY_WEIGHT
)

-- Create sounds
local bounceSound = Instance.new("Sound")
bounceSound.SoundId = EggConfig.SOUNDS.BOUNCE
bounceSound.Volume = 2
bounceSound.Parent = rootPart

local crackSound = Instance.new("Sound")
crackSound.SoundId = EggConfig.SOUNDS.CRACK
crackSound.Volume = 2
crackSound.Parent = rootPart

local boostSound = Instance.new("Sound")
boostSound.SoundId = EggConfig.SOUNDS.BOOST
boostSound.Volume = 1.5
boostSound.Parent = rootPart

-- State
local keys = {W = false, A = false, S = false, D = false}
local isCharging = false
local chargeStart = 0
local isDead = false
local wasInAir = false
local lastVelocityY = 0
local spawnProtection = true
local lastBoostTime = 0
local boostCount = EggConfig.BOOST.START_COUNT or 3 -- For consumable mode
local boostMode = EggConfig.BOOST.MODE or "cooldown"

-- Check if in a "free play" stage (like Stage4 Fun Room) - use cooldown mode there
local function getEffectiveBoostMode()
	-- Check if we're in Stage4 (Fun Room) - always use cooldown there
	local stage4 = workspace:FindFirstChild("Stages") and workspace.Stages:FindFirstChild("Stage4")
	if stage4 then
		local floor = stage4:FindFirstChild("Floor")
		if floor then
			-- Check if player is within Stage4 bounds (X: 375-625, Z: -125 to 125)
			local pos = rootPart.Position
			if pos.X > 375 and pos.X < 625 and pos.Z > -130 and pos.Z < 130 then
				return "cooldown"
			end
		end
	end
	return boostMode
end

-- Create UI
local playerGui = player:WaitForChild("PlayerGui")
EggUI.createUI(playerGui)

-- Spawn protection: disable after first landing
task.spawn(function()
	task.wait(1)
	while spawnProtection do
		if rootPart and rootPart.AssemblyLinearVelocity.Y > -5 then
			local groundInfo = EggPhysics.getGroundInfo(rootPart, character)
			if groundInfo then
				task.wait(0.2)
				spawnProtection = false
				print("Spawn protection off - fall damage enabled")
				break
			end
		end
		task.wait(0.1)
	end
end)

-- Check if boost is available
local function canBoost()
	if isDead then return false end

	-- DevMode: unlimited boost
	if GameConfig.DevMode then
		return true
	end

	local effectiveMode = getEffectiveBoostMode()
	if effectiveMode == "consumable" then
		return boostCount > 0
	else
		-- Cooldown mode
		return (tick() - lastBoostTime) >= EggConfig.BOOST.COOLDOWN
	end
end

-- Execute boost ability
local function doBoost()
	if not canBoost() then return end

	-- Handle mode-specific logic
	local effectiveMode = getEffectiveBoostMode()
	if effectiveMode == "consumable" then
		boostCount = boostCount - 1
		EggUI.updateBoostCount(boostCount)
	else
		lastBoostTime = tick()
	end

	boostSound:Play()

	local vel = rootPart.AssemblyLinearVelocity
	local moveDir = EggPhysics.getMoveDirection(camera, keys)

	local boostDir
	if moveDir.Magnitude > 0.001 then
		boostDir = moveDir
	else
		local hVel = Vector3.new(vel.X, 0, vel.Z)
		if hVel.Magnitude > 1 then
			boostDir = hVel.Unit
		else
			local camCF = camera.CFrame
			boostDir = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z).Unit
		end
	end

	-- Apply boost - SNAP to new velocity for that sudden momentum feel
	local boostConfig = EggConfig.BOOST
	local newVelX, newVelZ

	if boostConfig.OVERRIDE_VELOCITY then
		-- Override: snap to boost direction (more dramatic)
		newVelX = boostDir.X * boostConfig.POWER
		newVelZ = boostDir.Z * boostConfig.POWER
	else
		-- Additive: add to current velocity
		newVelX = vel.X + boostDir.X * boostConfig.POWER
		newVelZ = vel.Z + boostDir.Z * boostConfig.POWER
	end

	rootPart.AssemblyLinearVelocity = Vector3.new(
		newVelX,
		vel.Y + boostConfig.UPWARD_BOOST,
		newVelZ
	)
	-- Spawn particles
	EggEffects.spawnBoostParticles(rootPart.Position, boostDir)
end

-- Death handler
local function crackEgg()
	if isDead then return end
	isDead = true
	isCharging = false
	eggMesh.Scale = BASE_SCALE

	local pos = rootPart.Position
	crackSound:Play()

	rootPart.Transparency = 1
	rootPart.CanCollide = false
	rootPart.Anchored = true

	-- Hide decals
	for _, child in ipairs(rootPart:GetChildren()) do
		if child:IsA("Decal") then
			child.Transparency = 1
		end
	end

	-- Get skin colors from attributes
	local skinColor = rootPart:GetAttribute("SkinColor")
	local yolkColor = rootPart:GetAttribute("YolkColor")

	EggEffects.crackEgg(pos, skinColor, yolkColor)

	-- Wait 5 seconds before respawning at lobby
	task.wait(5)

	-- Request respawn from server (at lobby)
	local RespawnRemote = ReplicatedStorage:WaitForChild("RespawnRequest", 5)
	if RespawnRemote then
		RespawnRemote:FireServer(true) -- true = respawn at lobby
	end
end

-- Update squash animation during charge
local function updateSquash(chargePercent)
	local squashConfig = EggConfig.SQUASH
	local squashAmount = chargePercent * squashConfig.MAX_SQUASH
	local stretchAmount = chargePercent * squashConfig.MAX_STRETCH

	eggMesh.Scale = Vector3.new(
		BASE_SCALE.X * (1 + stretchAmount),
		BASE_SCALE.Y * (1 - squashAmount),
		BASE_SCALE.Z * (1 + stretchAmount)
	)
end

-- Physics step (called every frame)
local function onPhysicsStep(dt)
	if isDead then return end

	local grounded = EggPhysics.isGrounded(rootPart, character)
	local vel = rootPart.AssemblyLinearVelocity

	-- Fall damage check
	if not spawnProtection and grounded and wasInAir and lastVelocityY < -EggConfig.FALL_DAMAGE.VELOCITY_THRESHOLD then
		if not EggPhysics.isOnSafeSurface(rootPart, character) then
			crackEgg()
			return
		end
	end

	wasInAir = not grounded
	lastVelocityY = vel.Y

	-- Movement
	local dir = EggPhysics.getMoveDirection(camera, keys)
	EggPhysics.applyMovement(rootPart, dir, grounded, dt)

	-- Update UI
	local chargePercent = 0
	if isCharging then
		local chargeTime = math.min(tick() - chargeStart, EggConfig.JUMP.CHARGE_TIME)
		chargePercent = chargeTime / EggConfig.JUMP.CHARGE_TIME
	end
	EggUI.updateChargeMeter(chargePercent)
	updateSquash(chargePercent)

	-- Update boost UI based on effective mode (switches dynamically per stage)
	local effectiveMode = getEffectiveBoostMode()
	if effectiveMode == "cooldown" then
		local boostCooldownPercent = math.min((tick() - lastBoostTime) / EggConfig.BOOST.COOLDOWN, 1)
		EggUI.updateBoostMeter(boostCooldownPercent)
		EggUI.showBoostMeter(true)
	else
		EggUI.updateBoostCount(boostCount)
		EggUI.showBoostMeter(false)
	end
end

-- Input handling
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or isDead then return end

	local key = input.KeyCode.Name
	if keys[key] ~= nil then
		keys[key] = true
	elseif input.KeyCode == Enum.KeyCode.Space and EggPhysics.isGrounded(rootPart, character) then
		isCharging = true
		chargeStart = tick()
	elseif input.KeyCode == Enum.KeyCode.R then
		crackEgg()
	elseif input.KeyCode == Enum.KeyCode.LeftShift then
		doBoost()
	end
end)

UserInputService.InputEnded:Connect(function(input, processed)
	if isDead then return end

	local key = input.KeyCode.Name
	if keys[key] ~= nil then
		keys[key] = false
	elseif input.KeyCode == Enum.KeyCode.Space and isCharging then
		isCharging = false
		eggMesh.Scale = BASE_SCALE

		if EggPhysics.isGrounded(rootPart, character) then
			local jumpConfig = EggConfig.JUMP
			local chargeTime = math.min(tick() - chargeStart, jumpConfig.CHARGE_TIME)
			local jumpPower = jumpConfig.MIN_POWER + (jumpConfig.MAX_POWER - jumpConfig.MIN_POWER) * (chargeTime / jumpConfig.CHARGE_TIME)

			bounceSound.PlaybackSpeed = 0.7 + (chargeTime / jumpConfig.CHARGE_TIME) * 0.6
			bounceSound:Play()

			local dir = EggPhysics.getMoveDirection(camera, keys)
			local forwardBoost = jumpPower * 0.6

			rootPart.AssemblyLinearVelocity = Vector3.new(
				dir.X * forwardBoost,
				jumpPower,
				dir.Z * forwardBoost
			)
		end
	end
end)

RunService.Heartbeat:Connect(onPhysicsStep)

print("Egg ready! WASD=roll, SPACE=jump, SHIFT=boost, R=crack")
