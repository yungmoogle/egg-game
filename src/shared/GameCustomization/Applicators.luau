--[[
	GameCustomization/Applicators

	GAME-SPECIFIC: Contains the logic for applying customizations to YOUR character.
	This is where you define HOW items affect your game's character model.

	Modify this when adapting to a new game with different character structure.
]]

local Applicators = {}

--[[ HELPER FUNCTIONS ]]--

-- Clear all children with a name pattern
local function clearEffects(parent, namePattern)
	for _, child in ipairs(parent:GetChildren()) do
		if child.Name == namePattern or string.find(child.Name, namePattern) then
			child:Destroy()
		end
	end
end

-- Apply properties from a table to an instance
local function applyProperties(instance, props)
	if not props then return end
	for propName, propValue in pairs(props) do
		pcall(function()
			instance[propName] = propValue
		end)
	end
end

--[[ SKIN APPLICATOR ]]--
-- Called when a player equips a skin

function Applicators.ApplySkin(player, character, skinData)
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		warn("[Applicators] No HumanoidRootPart found")
		return false
	end

	-- Apply base appearance
	if skinData.Color then
		rootPart.Color = skinData.Color
	end
	if skinData.Material then
		rootPart.Material = skinData.Material
	end
	rootPart.Transparency = skinData.Transparency or 0

	-- Set attributes for other systems (e.g., death effects in ChargedJump)
	rootPart:SetAttribute("SkinId", skinData.Id)
	rootPart:SetAttribute("SkinColor", skinData.ShellColor or skinData.Color)
	rootPart:SetAttribute("YolkColor", skinData.YolkColor or Color3.fromRGB(255, 255, 0))

	-- Clear old skin effects
	clearEffects(rootPart, "SkinDecal")
	clearEffects(rootPart, "SkinEffect")

	-- Apply decals
	if skinData.Decals then
		for face, textureId in pairs(skinData.Decals) do
			local decal = Instance.new("Decal")
			decal.Name = "SkinDecal"
			decal.Face = Enum.NormalId[face]
			decal.Texture = textureId
			decal.Parent = rootPart
		end
	end

	-- Apply particle effects
	if skinData.Effects then
		for _, effectConfig in ipairs(skinData.Effects) do
			if effectConfig.Type == "ParticleEmitter" then
				local emitter = Instance.new("ParticleEmitter")
				emitter.Name = "SkinEffect"
				applyProperties(emitter, effectConfig.Properties)
				emitter.Parent = rootPart
			end
		end
	end

	return true
end

--[[ TRAIL APPLICATOR ]]--
-- Called when a player equips a trail

function Applicators.ApplyTrail(player, character, trailData)
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		warn("[Applicators] No HumanoidRootPart found")
		return false
	end

	-- Set attribute
	rootPart:SetAttribute("TrailId", trailData.Id)

	-- Clear old trail effects
	clearEffects(rootPart, "TrailEffect")
	clearEffects(rootPart, "TrailAttachment")

	-- If "None" type, just clear and return
	if trailData.TrailType == "None" or not trailData.TrailType then
		return true
	end

	-- Create ribbon trail
	if trailData.TrailType == "Trail" or trailData.TrailType == "Both" then
		if trailData.Trail then
			-- Create attachments
			local att0 = Instance.new("Attachment")
			att0.Name = "TrailAttachment"
			att0.Position = Vector3.new(0, 1.5, 0)
			att0.Parent = rootPart

			local att1 = Instance.new("Attachment")
			att1.Name = "TrailAttachment"
			att1.Position = Vector3.new(0, -1.5, 0)
			att1.Parent = rootPart

			-- Create trail
			local trail = Instance.new("Trail")
			trail.Name = "TrailEffect"
			trail.Attachment0 = att0
			trail.Attachment1 = att1
			trail.FaceCamera = true
			applyProperties(trail, trailData.Trail)
			trail.Parent = rootPart
		end
	end

	-- Create particle trail
	if trailData.TrailType == "Particles" or trailData.TrailType == "Both" then
		if trailData.Particles then
			local emitter = Instance.new("ParticleEmitter")
			emitter.Name = "TrailEffect"
			applyProperties(emitter, trailData.Particles)
			emitter.Parent = rootPart
		end
	end

	return true
end

--[[ MAIN APPLY FUNCTION ]]--
-- Routes to the correct applicator based on item type

function Applicators.Apply(player, character, itemType, itemData)
	if itemType == "skins" then
		return Applicators.ApplySkin(player, character, itemData)
	elseif itemType == "trails" then
		return Applicators.ApplyTrail(player, character, itemData)
	else
		warn("[Applicators] Unknown item type:", itemType)
		return false
	end
end

--[[ CLEANUP FUNCTION ]]--
-- Called when character is removed (optional)

function Applicators.Cleanup(player, character)
	-- Add any cleanup logic here if needed
end

return Applicators
