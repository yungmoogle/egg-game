--[[
	Free Trails - Available to all players by default

	TrailType options:
	- "None" = No trail
	- "Trail" = Ribbon trail
	- "Particles" = Particle emitter
	- "Both" = Both trail and particles
]]

return {
	{
		Id = "none",
		Name = "No Trail",
		Description = "Roll without any trail effects.",
		Rarity = "Common",
		TrailType = "None",
	},

	{
		Id = "simple_white",
		Name = "Simple Trail",
		Description = "A clean white trail behind your egg.",
		Rarity = "Common",
		TrailType = "Trail",
		Trail = {
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = 0.5,
			MinLength = 0.1,
			WidthScale = NumberSequence.new(1),
		},
	},

	{
		Id = "sparkle",
		Name = "Sparkle Trail",
		Description = "Leave a trail of tiny sparkles.",
		Rarity = "Common",
		TrailType = "Particles",
		Particles = {
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 200)),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = NumberRange.new(0.5, 1),
			Rate = 20,
			Speed = NumberRange.new(0, 1),
			SpreadAngle = Vector2.new(180, 180),
		LockedToPart = false,
		},
	},

	{
		Id = "custom_image",
		Name = "Custom Trail",
		Description = "A trail with your custom image pattern!",
		Rarity = "Common",
		TrailType = "Trail",
		Trail = {
			Texture = "rbxassetid://131908745893346",
			Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.8, 0.3),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = 1,
			MinLength = 0.05,
			WidthScale = NumberSequence.new(1),
			TextureMode = Enum.TextureMode.Stretch,
			TextureLength = 2,
		},
	},
}
