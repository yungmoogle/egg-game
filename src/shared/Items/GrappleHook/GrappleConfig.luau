--[[
	GrappleConfig - Configuration settings for the Grappling Hook

	Tweak these values to adjust grapple behavior.
]]

local GrappleConfig = {}

-- Range and targeting
GrappleConfig.MAX_DISTANCE = 200          -- Maximum grapple range in studs
GrappleConfig.MIN_DISTANCE = 10           -- Minimum distance to grapple (avoid self-grapple)

-- Winch (pulling) settings
GrappleConfig.WINCH_SPEED = 80            -- How fast the rope pulls you (studs/sec)
GrappleConfig.WINCH_FORCE = 25000         -- Force applied by the winch
GrappleConfig.WINCH_TARGET = 5            -- Target distance from grapple point
GrappleConfig.RESTITUTION = 0             -- Rope bounciness (0 = no bounce)

-- Rope visuals
GrappleConfig.ROPE_VISIBLE = true
GrappleConfig.ROPE_COLOR = BrickColor.new("Institutional white")
GrappleConfig.ROPE_THICKNESS = 0.1        -- Visual thickness

-- Input
GrappleConfig.ACTIVATE_KEY = Enum.KeyCode.Q           -- Key to use grapple (when equipped)
GrappleConfig.ACTIVATE_MOUSE = Enum.UserInputType.MouseButton1  -- Or mouse button
GrappleConfig.USE_MOUSE_AIM = true        -- Aim with mouse (true) or camera direction (false)

-- Cooldown
GrappleConfig.COOLDOWN = 0.5              -- Seconds before can grapple again after releasing

-- Sound effects (optional - set to "" to disable)
GrappleConfig.SOUNDS = {
	LAUNCH = "rbxassetid://5761052716",   -- Whoosh sound when firing
	ATTACH = "rbxassetid://4612375395",   -- Thunk when hook attaches
	RELEASE = "",                          -- Sound when releasing
}

-- Particle effects
GrappleConfig.SHOW_IMPACT_EFFECT = true   -- Show particles where hook lands

return GrappleConfig
