-- Stage2 Track Builder
-- Clones HalfPipe template to create a winding downhill course
-- Run once then disable this script

local ServerStorage = game:GetService("ServerStorage")
local template = ServerStorage.TrackPieces.HalfPipe
local trackFolder = game.Workspace.Stages.Stage2.Track

-- Track piece definitions: {position, rotation, name}
-- HalfPipe is 23 wide, 10 tall, 50 long
local trackPieces = {
	-- Starting straight section (going +Z direction)
	{pos = Vector3.new(0, 95, 1025), rot = Vector3.new(-5, 0, 0), name = "Track1"},
	{pos = Vector3.new(0, 88, 1073), rot = Vector3.new(-8, 0, 0), name = "Track2"},

	-- Left curve (turning to face -X)
	{pos = Vector3.new(-8, 80, 1118), rot = Vector3.new(-8, 25, 0), name = "Curve1"},
	{pos = Vector3.new(-28, 72, 1152), rot = Vector3.new(-8, 55, 0), name = "Curve2"},
	{pos = Vector3.new(-58, 64, 1168), rot = Vector3.new(-8, 85, 0), name = "Curve3"},

	-- Straight section going -X
	{pos = Vector3.new(-105, 56, 1168), rot = Vector3.new(0, 90, -8), name = "Track3"},
	{pos = Vector3.new(-152, 48, 1168), rot = Vector3.new(0, 90, -8), name = "Track4"},

	-- Right curve (turning back to +Z)
	{pos = Vector3.new(-192, 40, 1180), rot = Vector3.new(-8, 115, 0), name = "Curve4"},
	{pos = Vector3.new(-215, 32, 1210), rot = Vector3.new(-8, 145, 0), name = "Curve5"},
	{pos = Vector3.new(-222, 24, 1250), rot = Vector3.new(-8, 175, 0), name = "Curve6"},

	-- Final approach
	{pos = Vector3.new(-222, 18, 1298), rot = Vector3.new(-3, 180, 0), name = "Track5"},
}

-- Build the track
for _, piece in ipairs(trackPieces) do
	local clone = template:Clone()
	clone.Name = piece.name
	clone.Position = piece.pos
	clone.Orientation = piece.rot
	clone.Parent = trackFolder
end

print("Stage2 track built with " .. #trackPieces .. " pieces!")

-- Disable script after running
script.Disabled = true
