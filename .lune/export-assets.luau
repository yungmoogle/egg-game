--[[
	Export Assets Script for Eggroll

	Reads a .rbxl/.rbxlx place file and exports assets to .rbxm files

	Usage: lune run export-assets <path-to-place.rbxl>
]]

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")

-- Get place file path from args
local placeFile = process.args[1]
if not placeFile then
	print("Usage: lune run export-assets <path-to-place.rbxl>")
	print("Example: lune run export-assets game.rbxl")
	process.exit(1)
end

-- Check file exists
if not fs.isFile(placeFile) then
	print("Error: File not found: " .. placeFile)
	process.exit(1)
end

print("Reading place file: " .. placeFile)
local placeContents = fs.readFile(placeFile)
local game = roblox.deserializePlace(placeContents)

-- Create asset directories
local dirs = { "assets", "assets/Workspace", "assets/ServerStorage", "assets/ReplicatedStorage" }
for _, dir in dirs do
	if not fs.isDir(dir) then
		fs.writeDir(dir)
	end
end

-- Helper to sanitize names for filesystem (replace / with _)
local function sanitizeName(name)
	return string.gsub(name, "/", "_")
end

-- Helper to export a single instance
local function exportInstance(instance, outputPath)
	if instance then
		print("  Exporting " .. instance.Name .. " -> " .. outputPath)
		fs.writeFile(outputPath, roblox.serializeModel({ instance }))
		return true
	end
	return false
end

-- Skip list for Workspace (these are handled separately or shouldn't be exported)
local workspaceSkip = {
	Camera = true,
	Terrain = true,
}

-- Export all Workspace children (except Camera/Terrain)
print("\nExporting Workspace assets...")
local workspace = game:FindFirstChild("Workspace")
if workspace then
	for _, child in workspace:GetChildren() do
		if not workspaceSkip[child.Name] then
			local safeName = sanitizeName(child.Name)
			exportInstance(child, "assets/Workspace/" .. safeName .. ".rbxm")
		end
	end
end

-- Export ServerStorage assets
print("\nExporting ServerStorage assets...")
local serverStorage = game:FindFirstChild("ServerStorage")
if serverStorage then
	for _, child in serverStorage:GetChildren() do
		-- Skip Rojo session lock
		if not string.match(child.Name, "^__Rojo") then
			local safeName = sanitizeName(child.Name)
			exportInstance(child, "assets/ServerStorage/" .. safeName .. ".rbxm")
		end
	end
end

-- Export ReplicatedStorage assets (only non-script folders like remotes)
print("\nExporting ReplicatedStorage assets...")
local replicatedStorage = game:FindFirstChild("ReplicatedStorage")
if replicatedStorage then
	-- Only export remote folders (scripts are in src/)
	local remoteFolders = { "SkinRemotes", "CustomizationRemotes" }
	for _, folderName in remoteFolders do
		local folder = replicatedStorage:FindFirstChild(folderName)
		if folder then
			exportInstance(folder, "assets/ReplicatedStorage/" .. folderName .. ".rbxm")
		end
	end
end

-- Export StarterCharacter
print("\nExporting StarterPlayer assets...")
local starterPlayer = game:FindFirstChild("StarterPlayer")
if starterPlayer then
	exportInstance(starterPlayer:FindFirstChild("StarterCharacter"), "assets/StarterCharacter.rbxm")
end

-- Export Terrain separately
print("\nExporting Terrain...")
local terrain = workspace and workspace:FindFirstChild("Terrain")
if terrain then
	exportInstance(terrain, "assets/Terrain.rbxm")
end

-- Export Lighting
print("\nExporting Lighting...")
local lighting = game:FindFirstChild("Lighting")
if lighting then
	exportInstance(lighting, "assets/Lighting.rbxm")
end

print("\nDone! Assets exported to ./assets/")
