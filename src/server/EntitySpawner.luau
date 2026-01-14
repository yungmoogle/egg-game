--[[
	EntitySpawner - Generic entity spawning system

	Usage:
		local EntitySpawner = require(game.ServerScriptService.EntitySpawner)

		-- Spawn a single entity
		local pad = EntitySpawner.spawn("SquareBouncePad", Vector3.new(0, 5, 0))

		-- Spawn a grid of entities
		local pads = EntitySpawner.spawnGrid("SquareBouncePad", {
			origin = Vector3.new(0, 5, 0),
			columns = 7,
			rows = 2,
			spacing = 30,
			parent = workspace.Stages.Stage3
		})

		-- Spawn to cover a floor area
		local pads = EntitySpawner.spawnToFill("SquareBouncePad", {
			floor = workspace.Stages.Stage3.PitFloor,
			entitySize = 30,
			yOffset = 1,
			parent = workspace.Stages.Stage3
		})
]]

local ServerStorage = game:GetService("ServerStorage")

local EntitySpawner = {}

-- Cache for entity templates
local EntitiesFolder = ServerStorage:WaitForChild("Entities")

--[[
	Get an entity template by name
	@param entityName string - Name of the entity in ServerStorage.Entities
	@return Model|nil - The template or nil if not found
]]
function EntitySpawner.getTemplate(entityName: string)
	local template = EntitiesFolder:FindFirstChild(entityName)
	if not template then
		warn("[EntitySpawner] Template not found:", entityName)
		return nil
	end
	return template
end

--[[
	Spawn a single entity at a position
	@param entityName string - Name of the entity template
	@param position Vector3 - Where to spawn the entity
	@param parent Instance? - Parent for the spawned entity (default: workspace)
	@return Model|nil - The spawned entity
]]
function EntitySpawner.spawn(entityName: string, position: Vector3, parent: Instance?)
	local template = EntitySpawner.getTemplate(entityName)
	if not template then return nil end

	local entity = template:Clone()
	entity:PivotTo(CFrame.new(position))
	entity.Parent = parent or workspace

	return entity
end

--[[
	Spawn a grid of entities
	@param entityName string - Name of the entity template
	@param config table - Configuration:
		- origin: Vector3 - Center position of the grid
		- columns: number - Number of columns (X direction)
		- rows: number - Number of rows (Z direction)
		- spacing: number - Distance between entity centers
		- parent: Instance? - Parent for spawned entities
		- folderName: string? - Name for container folder
	@return {Model} - Array of spawned entities
]]
function EntitySpawner.spawnGrid(entityName: string, config: {})
	local template = EntitySpawner.getTemplate(entityName)
	if not template then return {} end

	local origin = config.origin or Vector3.new(0, 0, 0)
	local columns = config.columns or 1
	local rows = config.rows or 1
	local spacing = config.spacing or 10
	local parent = config.parent or workspace
	local folderName = config.folderName or (entityName .. "s")

	-- Create container folder
	local folder = Instance.new("Folder")
	folder.Name = folderName
	folder.Parent = parent

	-- Calculate grid start position (centered on origin)
	local totalWidth = (columns - 1) * spacing
	local totalDepth = (rows - 1) * spacing
	local startX = origin.X - totalWidth / 2
	local startZ = origin.Z - totalDepth / 2

	local entities = {}
	local count = 0

	for col = 0, columns - 1 do
		for row = 0, rows - 1 do
			count = count + 1
			local entity = template:Clone()
			entity.Name = entityName .. count

			local posX = startX + col * spacing
			local posZ = startZ + row * spacing

			entity:PivotTo(CFrame.new(posX, origin.Y, posZ))
			entity.Parent = folder

			table.insert(entities, entity)
		end
	end

	print("[EntitySpawner] Spawned", count, entityName, "in", columns, "x", rows, "grid")
	return entities
end

--[[
	Spawn entities to fill/cover a floor part
	@param entityName string - Name of the entity template
	@param config table - Configuration:
		- floor: BasePart - The floor to cover
		- entitySize: number - Size of each entity (assumes square)
		- yOffset: number? - Height above floor (default: 1)
		- parent: Instance? - Parent for spawned entities
		- folderName: string? - Name for container folder
	@return {Model} - Array of spawned entities
]]
function EntitySpawner.spawnToFill(entityName: string, config: {})
	local floor = config.floor
	if not floor then
		warn("[EntitySpawner] No floor specified for spawnToFill")
		return {}
	end

	local entitySize = config.entitySize or 30
	local yOffset = config.yOffset or 1
	local parent = config.parent or floor.Parent
	local folderName = config.folderName or (entityName .. "s")

	-- Calculate grid dimensions from floor size
	local floorPos = floor.Position
	local floorSize = floor.Size

	local columns = math.ceil(floorSize.X / entitySize)
	local rows = math.ceil(floorSize.Z / entitySize)

	-- Calculate Y position (on top of floor)
	local floorTop = floorPos.Y + floorSize.Y / 2
	local spawnY = floorTop + yOffset

	-- Use spawnGrid with calculated values
	return EntitySpawner.spawnGrid(entityName, {
		origin = Vector3.new(floorPos.X, spawnY, floorPos.Z),
		columns = columns,
		rows = rows,
		spacing = entitySize,
		parent = parent,
		folderName = folderName
	})
end

--[[
	Spawn entities at marker positions (replaces markers with entities)
	@param entityName string - Name of the entity template
	@param config table - Configuration:
		- markerName: string - Name of marker parts to find
		- searchIn: Instance - Where to search for markers
		- parent: Instance? - Parent for spawned entities
		- destroyMarkers: boolean? - Whether to destroy markers (default: true)
	@return {Model} - Array of spawned entities
]]
function EntitySpawner.spawnAtMarkers(entityName: string, config: {})
	local template = EntitySpawner.getTemplate(entityName)
	if not template then return {} end

	local markerName = config.markerName or (entityName .. "Marker")
	local searchIn = config.searchIn or workspace
	local parent = config.parent or searchIn
	local destroyMarkers = config.destroyMarkers ~= false

	local entities = {}
	local count = 0

	for _, child in ipairs(searchIn:GetDescendants()) do
		if child:IsA("BasePart") and child.Name == markerName then
			count = count + 1
			local entity = template:Clone()
			entity.Name = entityName .. count
			entity:PivotTo(CFrame.new(child.Position))
			entity.Parent = parent

			table.insert(entities, entity)

			if destroyMarkers then
				child:Destroy()
			end
		end
	end

	print("[EntitySpawner] Spawned", count, entityName, "from markers")
	return entities
end

return EntitySpawner
