-- EggConfig: All egg physics and ability settings
local EggConfig = {}

-- Physics
EggConfig.PHYSICS = {
	DENSITY = 0.7,
	FRICTION = 0.6,
	ELASTICITY = 0.2,
	FRICTION_WEIGHT = 1,
	ELASTICITY_WEIGHT = 1,
}

-- Movement
EggConfig.MOVEMENT = {
	ROLL_SPEED = 12,
	MOVE_FORCE = 30,
	MAX_SPEED = 160, -- High cap so boost feels snappy (natural rolling won't reach this)
	AIR_CONTROL = 0.15,
}

-- Jump
EggConfig.JUMP = {
	MIN_POWER = 50,
	MAX_POWER = 120,
	CHARGE_TIME = 1.2,
}

-- Boost ability
EggConfig.BOOST = {
	POWER = 100, -- Strong snap of momentum
	UPWARD_BOOST = 5, -- Small Y boost
	OVERRIDE_VELOCITY = true, -- Replace velocity instead of adding to it

	-- Mode: "cooldown" = unlimited with cooldown meter, "consumable" = limited uses (purchasable item)
	MODE = "consumable", -- Change to "cooldown" for unlimited boost with meter

	-- Cooldown mode settings
	COOLDOWN = 2.5,

	-- Consumable mode settings
	START_COUNT = 3, -- How many boosts players start with (for testing)
}

-- Fall damage
EggConfig.FALL_DAMAGE = {
	VELOCITY_THRESHOLD = 150,
}

-- Squash animation (visual only)
EggConfig.SQUASH = {
	MAX_SQUASH = 0.55, -- Vertical compression (55%)
	MAX_STRETCH = 0.4, -- Horizontal expansion (40%)
}

-- Ground detection
EggConfig.GROUND = {
	RAY_DISTANCE = 4,
}

-- Sound IDs
EggConfig.SOUNDS = {
	BOUNCE = "rbxassetid://9114074034",
	CRACK = "rbxassetid://138199573",
	BOOST = "rbxassetid://5945430883",
}

return EggConfig
