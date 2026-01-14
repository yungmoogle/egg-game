--[[
	Unlockable Skins - Must be earned through gameplay

	UnlockCondition options:
	- "complete_stage_2" = Complete Stage 2
	- "complete_3_stages" = Complete any 3 stages
	- "complete_all_stages" = Complete all stages
]]

return {
	{
		Id = "golden",
		Name = "Golden Egg",
		Description = "A prestigious egg for accomplished rollers.",
		Rarity = "Rare",
		Color = Color3.fromRGB(255, 200, 50),
		Material = Enum.Material.Neon,
		ShellColor = Color3.fromRGB(255, 200, 50),
		YolkColor = Color3.fromRGB(255, 150, 0),
		UnlockCondition = "complete_3_stages",
	},

	{
		Id = "lava",
		Name = "Lava Egg",
		Description = "Forged in the heat of Stage 2's challenges.",
		Rarity = "Epic",
		Color = Color3.fromRGB(255, 100, 0),
		Material = Enum.Material.Neon,
		ShellColor = Color3.fromRGB(255, 50, 0),
		YolkColor = Color3.fromRGB(255, 200, 0),
		UnlockCondition = "complete_stage_2",
		Effects = {
			{
				Type = "ParticleEmitter",
				Properties = {
					Color = ColorSequence.new(Color3.fromRGB(255, 100, 0)),
					Size = NumberSequence.new(0.3),
					Lifetime = NumberRange.new(0.5, 1),
					Rate = 10,
					Speed = NumberRange.new(1, 2),
					SpreadAngle = Vector2.new(180, 180),
				},
			},
		},
	},

	{
		Id = "galaxy",
		Name = "Galaxy Egg",
		Description = "A cosmic treasure for true masters.",
		Rarity = "Legendary",
		Color = Color3.fromRGB(100, 50, 150),
		Material = Enum.Material.Neon,
		ShellColor = Color3.fromRGB(75, 0, 130),
		YolkColor = Color3.fromRGB(200, 150, 255),
		UnlockCondition = "complete_all_stages",
		Effects = {
			{
				Type = "ParticleEmitter",
				Properties = {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 50, 255)),
						ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 200)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255)),
					}),
					Size = NumberSequence.new(0.2),
					Lifetime = NumberRange.new(1, 2),
					Rate = 15,
					Speed = NumberRange.new(0.5, 1),
					SpreadAngle = Vector2.new(180, 180),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				},
			},
		},
	},
}
