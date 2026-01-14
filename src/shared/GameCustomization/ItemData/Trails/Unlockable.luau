--[[
	Unlockable Trails - Must be earned through gameplay
]]

return {
	{
		Id = "fire_trail",
		Name = "Fire Trail",
		Description = "Blaze a fiery path wherever you roll!",
		Rarity = "Rare",
		TrailType = "Both",
		UnlockCondition = "complete_stage_2",
		Trail = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 0)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 0)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0.3),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = 0.8,
			MinLength = 0.1,
			WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.3),
			}),
			LightEmission = 1,
		},
		Particles = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 50)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 0)),
			}),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.5),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = NumberRange.new(0.3, 0.6),
			Rate = 30,
			Speed = NumberRange.new(2, 4),
			SpreadAngle = Vector2.new(30, 30),
			Acceleration = Vector3.new(0, 5, 0),
			LightEmission = 1,
			LockedToPart = false,
		},
	},

	{
		Id = "rainbow_trail",
		Name = "Rainbow Trail",
		Description = "Paint the world with colors!",
		Rarity = "Epic",
		TrailType = "Trail",
		UnlockCondition = "complete_3_stages",
		Trail = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 127, 0)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(0.83, Color3.fromRGB(75, 0, 130)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(148, 0, 211)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = 1.2,
			MinLength = 0.1,
			WidthScale = NumberSequence.new(1),
			LightEmission = 0.5,
		},
	},

	{
		Id = "stardust_trail",
		Name = "Stardust Trail",
		Description = "Leave cosmic dust in your wake.",
		Rarity = "Legendary",
		TrailType = "Both",
		UnlockCondition = "complete_all_stages",
		Trail = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 150, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 100, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 0, 100)),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = 1.5,
			MinLength = 0.05,
			WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1.2),
				NumberSequenceKeypoint.new(1, 0.5),
			}),
			LightEmission = 0.8,
		},
		Particles = {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 150, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 50, 200)),
			}),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(0.5, 0.4),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.8, 0.5),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Lifetime = NumberRange.new(1, 2),
			Rate = 25,
			Speed = NumberRange.new(0.5, 2),
			SpreadAngle = Vector2.new(180, 180),
			RotSpeed = NumberRange.new(-180, 180),
			LightEmission = 1,
			LockedToPart = false,
		},
	},
}
