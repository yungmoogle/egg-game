--[[
	StationBuilder - Reusable station/structure builder

	Creates interactive stations like skin selectors, teleport gateways, etc.
	Stations use attributes to store configuration, and a centralized handler script
	processes all interactions.

	Usage:
		local StationBuilder = require(game.ServerScriptService.StationBuilder)

		-- Create a skin station
		local skinStation = StationBuilder.createSkinStation({
			position = Vector3.new(0, 0, 0),
			parent = workspace,
			signText = "SKINS"
		})

		-- Create a return-to-spawn gateway
		local gateway = StationBuilder.createReturnGateway({
			position = Vector3.new(0, 0, 0),
			parent = workspace,
			destination = Vector3.new(-60, 5, 0),
			signText = "RETURN TO LOBBY"
		})
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local StationBuilder = {}

-- Default colors
local COLORS = {
	BASE = Color3.fromRGB(80, 80, 80),
	PEDESTAL = Color3.fromRGB(60, 60, 60),
	SIGN_POST = Color3.fromRGB(100, 80, 60),
	SIGN_BOARD = Color3.fromRGB(50, 40, 30),
	GATEWAY_FRAME = Color3.fromRGB(80, 60, 100),
	GATEWAY_PORTAL = Color3.fromRGB(150, 100, 255),
}

--[[
	Helper: Create a basic part with common properties
]]
local function createPart(config)
	local part = Instance.new("Part")
	part.Name = config.name or "Part"
	part.Size = config.size or Vector3.new(4, 1, 4)
	part.Position = config.position or Vector3.new(0, 0, 0)
	part.Color = config.color or Color3.fromRGB(128, 128, 128)
	part.Material = config.material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = config.canCollide ~= false
	part.Transparency = config.transparency or 0
	part.Parent = config.parent
	return part
end

--[[
	Helper: Create a sign with SurfaceGui
]]
local function createSign(config)
	local signPost = createPart({
		name = "SignPost",
		size = Vector3.new(0.4, config.postHeight or 4, 0.4),
		position = config.postPosition,
		color = COLORS.SIGN_POST,
		material = Enum.Material.Wood,
		parent = config.parent
	})

	local signBoard = createPart({
		name = "SignBoard",
		size = config.boardSize or Vector3.new(6, 2, 0.3),
		position = config.boardPosition,
		color = COLORS.SIGN_BOARD,
		material = Enum.Material.Wood,
		parent = config.parent
	})

	local signGui = Instance.new("SurfaceGui")
	signGui.Name = "SignGui"
	signGui.Face = config.face or Enum.NormalId.Front
	signGui.Parent = signBoard

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 1, 0)
	title.BackgroundTransparency = 1
	title.Text = config.text or "SIGN"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextScaled = true
	title.Font = Enum.Font.FredokaOne
	title.Parent = signGui

	return signPost, signBoard
end

--[[
	Create a Skin Station
	Uses CollectionService tag "SkinStation" for centralized handling
]]
function StationBuilder.createSkinStation(config)
	local position = config.position or Vector3.new(0, 0, 0)
	local parent = config.parent or workspace
	local signText = config.signText or "SKINS"

	-- Create model container
	local model = Instance.new("Model")
	model.Name = "SkinStation"

	-- Base platform
	local base = createPart({
		name = "Base",
		size = Vector3.new(8, 0.5, 8),
		position = position + Vector3.new(0, 0.25, 0),
		color = COLORS.BASE,
		material = Enum.Material.SmoothPlastic,
		parent = model
	})

	-- Tag for centralized handling
	CollectionService:AddTag(base, "SkinStation")

	-- Pedestal
	local pedestal = createPart({
		name = "Pedestal",
		size = Vector3.new(2, 2, 2),
		position = position + Vector3.new(0, 1.5, 0),
		color = COLORS.PEDESTAL,
		material = Enum.Material.SmoothPlastic,
		parent = model
	})

	-- Display egg
	local displayEgg = createPart({
		name = "DisplayEgg",
		size = Vector3.new(2, 2, 2),
		position = position + Vector3.new(0, 3.5, 0),
		color = Color3.fromRGB(255, 255, 240),
		material = Enum.Material.SmoothPlastic,
		parent = model
	})
	displayEgg.Shape = Enum.PartType.Ball

	-- Add sparkle to display egg
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Name = "Sparkle"
	sparkle.Texture = "rbxassetid://243098098"
	sparkle.Rate = 5
	sparkle.Lifetime = NumberRange.new(1, 2)
	sparkle.Speed = NumberRange.new(1, 2)
	sparkle.SpreadAngle = Vector2.new(360, 360)
	sparkle.Size = NumberSequence.new(0.3)
	sparkle.Parent = displayEgg

	-- Sign
	createSign({
		postPosition = position + Vector3.new(0, 2.5, -4.5),
		postHeight = 5,
		boardPosition = position + Vector3.new(0, 5.5, -4.5),
		boardSize = Vector3.new(5, 1.5, 0.3),
		text = signText,
		face = Enum.NormalId.Back,
		parent = model
	})

	-- Proximity prompt (generous activation range)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SkinPrompt"
	prompt.ActionText = "Customize"
	prompt.ObjectText = "Skins"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 20
	prompt.RequiresLineOfSight = false
	prompt.Parent = base

	model.Parent = parent
	model.PrimaryPart = base

	print("[StationBuilder] Created SkinStation at", position)
	return model
end

--[[
	Create a Return-to-Spawn Gateway
	Uses CollectionService tag "ReturnGateway" for centralized handling
]]
function StationBuilder.createReturnGateway(config)
	local position = config.position or Vector3.new(0, 0, 0)
	local parent = config.parent or workspace
	local destination = config.destination or Vector3.new(-60, 5, 0)
	local signText = config.signText or "RETURN TO LOBBY"
	local portalColor = config.portalColor or COLORS.GATEWAY_PORTAL

	-- Create model container
	local model = Instance.new("Model")
	model.Name = "ReturnGateway"

	-- Base platform
	local base = createPart({
		name = "Base",
		size = Vector3.new(10, 0.5, 6),
		position = position + Vector3.new(0, 0.25, 0),
		color = COLORS.GATEWAY_FRAME,
		material = Enum.Material.SmoothPlastic,
		parent = model
	})

	-- Left pillar
	createPart({
		name = "LeftPillar",
		size = Vector3.new(1.5, 10, 1.5),
		position = position + Vector3.new(-4, 5.5, 0),
		color = COLORS.GATEWAY_FRAME,
		material = Enum.Material.SmoothPlastic,
		parent = model
	})

	-- Right pillar
	createPart({
		name = "RightPillar",
		size = Vector3.new(1.5, 10, 1.5),
		position = position + Vector3.new(4, 5.5, 0),
		color = COLORS.GATEWAY_FRAME,
		material = Enum.Material.SmoothPlastic,
		parent = model
	})

	-- Top bar
	createPart({
		name = "TopBar",
		size = Vector3.new(10, 1.5, 1.5),
		position = position + Vector3.new(0, 11, 0),
		color = COLORS.GATEWAY_FRAME,
		material = Enum.Material.SmoothPlastic,
		parent = model
	})

	-- Portal (the teleport zone)
	local portal = createPart({
		name = "Portal",
		size = Vector3.new(6.5, 9, 1),
		position = position + Vector3.new(0, 5.5, 0),
		color = portalColor,
		material = Enum.Material.Neon,
		transparency = 0.3,
		canCollide = false,
		parent = model
	})

	-- Tag for centralized handling and store destination
	CollectionService:AddTag(portal, "ReturnGateway")
	portal:SetAttribute("DestinationX", destination.X)
	portal:SetAttribute("DestinationY", destination.Y)
	portal:SetAttribute("DestinationZ", destination.Z)

	-- Portal particles
	local particles = Instance.new("ParticleEmitter")
	particles.Name = "PortalParticles"
	particles.Texture = "rbxassetid://243098098"
	particles.Color = ColorSequence.new(portalColor)
	particles.Rate = 20
	particles.Lifetime = NumberRange.new(1, 2)
	particles.Speed = NumberRange.new(2, 4)
	particles.SpreadAngle = Vector2.new(180, 180)
	particles.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 0)
	})
	particles.Parent = portal

	-- Sign on top
	local signBoard = createPart({
		name = "SignBoard",
		size = Vector3.new(8, 1.5, 0.3),
		position = position + Vector3.new(0, 12.5, 0),
		color = COLORS.SIGN_BOARD,
		material = Enum.Material.Wood,
		parent = model
	})

	local signGui = Instance.new("SurfaceGui")
	signGui.Name = "SignGui"
	signGui.Face = Enum.NormalId.Front
	signGui.Parent = signBoard

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, 0, 1, 0)
	title.BackgroundTransparency = 1
	title.Text = signText
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.TextScaled = true
	title.Font = Enum.Font.FredokaOne
	title.Parent = signGui

	-- Back sign (same text)
	local backSignGui = Instance.new("SurfaceGui")
	backSignGui.Name = "BackSignGui"
	backSignGui.Face = Enum.NormalId.Back
	backSignGui.Parent = signBoard

	local backTitle = title:Clone()
	backTitle.Parent = backSignGui

	model.Parent = parent
	model.PrimaryPart = base

	print("[StationBuilder] Created ReturnGateway at", position, "-> destination:", destination)
	return model
end

return StationBuilder
