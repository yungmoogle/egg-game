-- EggEffects: Visual effects for egg (death, boost particles, etc.)
local EggEffects = {}

local Debris = game:GetService("Debris")

-- Create a shell piece for death effect
function EggEffects.createShellPiece(position, velocity, skinColor)
	local piece = Instance.new("Part")
	piece.Size = Vector3.new(math.random(8, 15) / 10, math.random(8, 15) / 10, math.random(3, 6) / 10)
	piece.Position = position

	if skinColor then
		piece.Color = skinColor
	else
		piece.BrickColor = BrickColor.new("Institutional white")
	end

	piece.Material = Enum.Material.SmoothPlastic
	piece.CanCollide = true
	piece.Parent = workspace

	piece.AssemblyLinearVelocity = velocity
	piece.AssemblyAngularVelocity = Vector3.new(
		math.random(-20, 20),
		math.random(-20, 20),
		math.random(-20, 20)
	)

	Debris:AddItem(piece, 4)
	return piece
end

-- Create yolk puddle for death effect
function EggEffects.createYolk(position, yolkColor)
	local yolk = Instance.new("Part")
	yolk.Size = Vector3.new(4, 0.5, 4)
	yolk.Position = position + Vector3.new(0, 0.25, 0)

	if yolkColor then
		yolk.Color = yolkColor
	else
		yolk.BrickColor = BrickColor.new("Bright yellow")
	end

	yolk.Material = Enum.Material.SmoothPlastic
	yolk.Shape = Enum.PartType.Cylinder
	yolk.Orientation = Vector3.new(0, 0, 90)
	yolk.Anchored = true
	yolk.Parent = workspace

	Debris:AddItem(yolk, 4)
	return yolk
end

-- Full death effect (shell pieces + yolk)
function EggEffects.crackEgg(position, skinColor, yolkColor)
	-- Spawn shell pieces in a circle
	for i = 1, 12 do
		local angle = (i / 12) * math.pi * 2
		local outVel = Vector3.new(
			math.cos(angle) * math.random(20, 40),
			math.random(15, 35),
			math.sin(angle) * math.random(20, 40)
		)
		local piecePos = position + Vector3.new(math.cos(angle) * 1.5, 0, math.sin(angle) * 1.5)
		EggEffects.createShellPiece(piecePos, outVel, skinColor)
	end

	-- Create yolk puddle
	EggEffects.createYolk(position, yolkColor)
end

-- Spawn dramatic wind gust effect behind the egg
function EggEffects.spawnBoostParticles(position, boostDirection)
	task.spawn(function()
		-- Calculate perpendicular directions for spread
		local up = Vector3.new(0, 1, 0)
		local right = boostDirection:Cross(up)
		if right.Magnitude < 0.1 then
			right = Vector3.new(1, 0, 0)
		end
		right = right.Unit

		-- WIND STREAKS - Long thin trails shooting backward
		for i = 1, 12 do
			local streak = Instance.new("Part")
			streak.Name = "WindStreak"
			streak.Size = Vector3.new(0.3, 0.3, 4 + math.random() * 3) -- Long streaks
			streak.Material = Enum.Material.ForceField
			streak.Color = Color3.fromRGB(220, 240, 255)
			streak.Transparency = 0.4
			streak.CanCollide = false
			streak.Anchored = false
			streak.CastShadow = false

			-- Spread in a cone behind the egg
			local spread = (math.random() - 0.5) * 2
			local vertSpread = (math.random() - 0.5) * 1.5
			local offset = -boostDirection * 1.5 + right * spread + up * vertSpread
			streak.Position = position + offset

			-- Orient along movement direction
			streak.CFrame = CFrame.lookAt(streak.Position, streak.Position - boostDirection)

			-- Velocity shooting backward and outward
			local outwardVel = -boostDirection * (80 + math.random() * 40)
			outwardVel = outwardVel + right * spread * 20 + up * vertSpread * 15
			streak.AssemblyLinearVelocity = outwardVel

			streak.Parent = workspace

			-- Quick fade
			task.spawn(function()
				for t = 0, 1, 0.08 do
					task.wait(0.015)
					streak.Transparency = 0.4 + t * 0.6
					streak.Size = Vector3.new(0.3 * (1 - t * 0.5), 0.3 * (1 - t * 0.5), streak.Size.Z * (1 + t * 0.3))
				end
				streak:Destroy()
			end)
		end

		-- BURST RING - Expanding ring at boost origin
		local ring = Instance.new("Part")
		ring.Name = "BoostRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Size = Vector3.new(0.5, 4, 4)
		ring.Material = Enum.Material.ForceField
		ring.Color = Color3.fromRGB(200, 230, 255)
		ring.Transparency = 0.5
		ring.CanCollide = false
		ring.Anchored = true
		ring.CastShadow = false
		ring.Position = position - boostDirection * 1
		-- Orient ring perpendicular to boost direction
		ring.CFrame = CFrame.lookAt(ring.Position, ring.Position + boostDirection) * CFrame.Angles(0, 0, math.rad(90))
		ring.Parent = workspace

		-- Expand and fade ring
		task.spawn(function()
			for t = 0, 1, 0.06 do
				task.wait(0.015)
				local scale = 1 + t * 4
				ring.Size = Vector3.new(0.5 * (1 - t), 4 * scale, 4 * scale)
				ring.Transparency = 0.5 + t * 0.5
			end
			ring:Destroy()
		end)

		-- SPEED LINES - Quick flashes around the egg
		for i = 1, 6 do
			task.spawn(function()
				task.wait(i * 0.02)
				local line = Instance.new("Part")
				line.Name = "SpeedLine"
				line.Size = Vector3.new(0.15, 0.15, 2 + math.random() * 2)
				line.Material = Enum.Material.Neon
				line.Color = Color3.fromRGB(255, 255, 255)
				line.Transparency = 0.2
				line.CanCollide = false
				line.Anchored = true
				line.CastShadow = false

				local angle = (i / 6) * math.pi * 2
				local radius = 2 + math.random() * 1.5
				local lineOffset = right * math.cos(angle) * radius + up * math.sin(angle) * radius
				line.Position = position + lineOffset - boostDirection * 2
				line.CFrame = CFrame.lookAt(line.Position, line.Position - boostDirection)
				line.Parent = workspace

				-- Quick flash out
				task.spawn(function()
					for t = 0, 1, 0.15 do
						task.wait(0.01)
						line.Transparency = 0.2 + t * 0.8
					end
					line:Destroy()
				end)
			end)
		end
	end)
end

return EggEffects
