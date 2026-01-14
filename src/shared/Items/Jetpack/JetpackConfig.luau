--[[
	JetpackConfig - Configuration settings for the Jetpack

	Tweak these values to adjust jetpack behavior.
]]

local JetpackConfig = {}

-- Flight physics
JetpackConfig.THRUST_FORCE = 80            -- Upward force when thrusting
JetpackConfig.HOVER_FORCE = 50             -- Force to maintain altitude (counteracts gravity)
JetpackConfig.HORIZONTAL_SPEED = 40        -- Movement speed while flying
JetpackConfig.MAX_VERTICAL_SPEED = 60      -- Maximum upward velocity
JetpackConfig.AIR_CONTROL = 0.8            -- How responsive controls are in air (0-1)

-- Fuel system
JetpackConfig.MAX_FUEL = 100               -- Maximum fuel capacity
JetpackConfig.FUEL_CONSUMPTION = 25        -- Fuel used per second while thrusting
JetpackConfig.FUEL_REGEN = 15              -- Fuel regenerated per second when grounded
JetpackConfig.FUEL_REGEN_DELAY = 1         -- Seconds after releasing thrust before regen starts
JetpackConfig.MIN_FUEL_TO_START = 10       -- Minimum fuel needed to activate

-- Visual effects
JetpackConfig.SHOW_FLAMES = true           -- Show thrust flame particles
JetpackConfig.FLAME_COLOR = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 50)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 20)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 50, 50)),
})
JetpackConfig.FLAME_SIZE = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1.5),
	NumberSequenceKeypoint.new(1, 0),
})

-- Sound effects
JetpackConfig.SOUNDS = {
	THRUST_LOOP = "rbxassetid://5890279095",  -- Jet engine loop
	START = "rbxassetid://5890279095",         -- Ignition sound
	STOP = "",                                  -- Shutdown sound
	LOW_FUEL = "",                              -- Warning beep
}
JetpackConfig.THRUST_VOLUME = 0.6

-- Input (used by ItemController)
JetpackConfig.ACTIVATE_KEY = Enum.KeyCode.Q
JetpackConfig.ACTIVATE_MOUSE = Enum.UserInputType.MouseButton1
JetpackConfig.USE_MOUSE_AIM = false        -- Jetpack doesn't use mouse aim

-- Cooldown
JetpackConfig.COOLDOWN = 0.2               -- Brief cooldown after releasing

return JetpackConfig
