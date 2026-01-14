--[[
	EggPreview - 3D preview of egg with current skin/trail in a ViewportFrame

	Props:
		skin: SkinData? - The skin to preview (color, material, decals)
		trail: TrailData? - The trail to preview
		size: UDim2 - Size of the preview
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local React = require(ReplicatedStorage.Packages.React)

export type Props = {
	skin: any?,
	trail: any?,
	size: UDim2?,
}

local function EggPreview(props: Props)
	local viewportRef = React.useRef(nil)
	local worldModelRef = React.useRef(nil)
	local eggPartRef = React.useRef(nil)
	local cameraRef = React.useRef(nil)
	local rotationRef = React.useRef(0)

	-- Set up the viewport contents
	React.useEffect(function()
		local viewport = viewportRef.current
		if not viewport then return function() end end

		-- Create WorldModel
		local worldModel = Instance.new("WorldModel")
		worldModel.Parent = viewport
		worldModelRef.current = worldModel

		-- Create Camera
		local camera = Instance.new("Camera")
		camera.CFrame = CFrame.new(0, 0, 5) * CFrame.Angles(0, 0, 0)
		camera.Parent = viewport
		viewport.CurrentCamera = camera
		cameraRef.current = camera

		-- Create egg part
		local eggPart = Instance.new("Part")
		eggPart.Name = "EggPreview"
		eggPart.Size = Vector3.new(2, 2.5, 2)
		eggPart.Position = Vector3.new(0, 0, 0)
		eggPart.Anchored = true
		eggPart.CanCollide = false
		eggPart.Color = Color3.fromRGB(248, 248, 248)
		eggPart.Material = Enum.Material.SmoothPlastic
		eggPart.Parent = worldModel

		-- Add mesh to make it egg-shaped
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Scale = Vector3.new(1, 1.25, 1)
		mesh.Parent = eggPart

		eggPartRef.current = eggPart

		-- Rotation animation
		local connection = RunService.RenderStepped:Connect(function(dt)
			rotationRef.current = rotationRef.current + dt * 0.5
			if eggPartRef.current then
				eggPartRef.current.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, rotationRef.current, 0)
			end
		end)

		return function()
			connection:Disconnect()
			if worldModel then
				worldModel:Destroy()
			end
		end
	end, {})

	-- Update egg appearance when skin changes
	React.useEffect(function()
		local eggPart = eggPartRef.current
		if not eggPart then return function() end end

		local skin = props.skin
		if skin then
			-- Apply skin color
			eggPart.Color = skin.Color or Color3.fromRGB(248, 248, 248)
			eggPart.Material = skin.Material or Enum.Material.SmoothPlastic

			-- Handle decals
			-- First remove existing decals
			for _, child in ipairs(eggPart:GetChildren()) do
				if child:IsA("Decal") or child:IsA("Texture") then
					child:Destroy()
				end
			end

			-- Add new decals if skin has them
			if skin.Decals then
				local faces = {
					Front = Enum.NormalId.Front,
					Back = Enum.NormalId.Back,
					Left = Enum.NormalId.Left,
					Right = Enum.NormalId.Right,
					Top = Enum.NormalId.Top,
					Bottom = Enum.NormalId.Bottom,
				}

				for faceName, faceEnum in pairs(faces) do
					if skin.Decals[faceName] then
						local decal = Instance.new("Decal")
						decal.Face = faceEnum
						decal.Texture = skin.Decals[faceName]
						decal.Parent = eggPart
					end
				end
			end
		else
			-- Default appearance
			eggPart.Color = Color3.fromRGB(248, 248, 248)
			eggPart.Material = Enum.Material.SmoothPlastic
		end

		return function() end
	end, {props.skin})

	return React.createElement("Frame", {
		Size = props.size or UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		-- Egg viewport
		EggViewport = React.createElement("ViewportFrame", {
			ref = viewportRef,
			Size = UDim2.new(1, 0, 0.7, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundColor3 = Color3.fromRGB(25, 25, 35),
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -1, -1),
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
		}),

		-- Skin name label
		SkinLabel = React.createElement("TextLabel", {
			Size = UDim2.new(1, 0, 0, 24),
			Position = UDim2.new(0, 0, 0.7, 5),
			BackgroundTransparency = 1,
			Text = props.skin and props.skin.Name or "Classic",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			Font = Enum.Font.GothamBold,
		}),

		-- Trail preview section
		TrailSection = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0.25, -10),
			Position = UDim2.new(0, 0, 0.75, 10),
			BackgroundColor3 = Color3.fromRGB(35, 35, 45),
			BorderSizePixel = 0,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),

			TrailLabel = React.createElement("TextLabel", {
				Size = UDim2.new(1, -10, 0, 20),
				Position = UDim2.new(0, 5, 0, 5),
				BackgroundTransparency = 1,
				Text = "Trail: " .. (props.trail and props.trail.Name or "None"),
				TextColor3 = Color3.fromRGB(200, 200, 200),
				TextSize = 12,
				Font = Enum.Font.GothamMedium,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),

			-- Trail preview image if available
			TrailImage = props.trail and props.trail.PreviewImage and React.createElement("ImageLabel", {
				Size = UDim2.new(0, 40, 0, 40),
				Position = UDim2.new(0.5, 0, 0.6, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = props.trail.PreviewImage,
				ScaleType = Enum.ScaleType.Fit,
			}) or React.createElement("TextLabel", {
				Size = UDim2.new(1, -10, 0, 20),
				Position = UDim2.new(0, 5, 0, 30),
				BackgroundTransparency = 1,
				Text = props.trail and props.trail.Description or "No trail effect",
				TextColor3 = Color3.fromRGB(150, 150, 150),
				TextSize = 10,
				Font = Enum.Font.Gotham,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
			}),
		}),
	})
end

return EggPreview
