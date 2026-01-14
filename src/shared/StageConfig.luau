--[[
	StageConfig - Central configuration for all stages

	To add a new stage:
	1. Create a Model in Workspace.Stages with the stage name
	2. Add a "SpawnPlatform" part where players teleport in
	3. Add a "FinishZone" part that triggers completion
	4. Add the stage to the Stages table below
]]

local StageConfig = {}

-- Stage definitions
-- Order matters - this determines portal order in lobby
StageConfig.Stages = {
	{
		Name = "Stage1",
		DisplayName = "Rolling Hills",
		Difficulty = "Easy",
		Color = Color3.fromRGB(100, 255, 100), -- Green for easy
		Description = "Learn the basics of egg rolling!",
	},
	{
		Name = "Stage2",
		DisplayName = "Frozen Slopes",
		Difficulty = "Medium",
		Color = Color3.fromRGB(135, 206, 250), -- Light blue for ice theme
		Description = "Slippery ice awaits!",
	},
	{
		Name = "Stage3",
		DisplayName = "Trampoline Canyon",
		Difficulty = "Medium",
		Color = Color3.fromRGB(255, 100, 150), -- Pink/magenta for bouncy theme
		Description = "Bounce your way across the pit!",
	},
	{
		Name = "Stage4",
		DisplayName = "Fun Room",
		Difficulty = "Free Play",
		Color = Color3.fromRGB(255, 220, 100), -- Yellow/gold for fun
		Description = "No rules! Just bounce around and have fun!",
	},
}

-- Get stage by name
function StageConfig.GetStage(name)
	for _, stage in ipairs(StageConfig.Stages) do
		if stage.Name == name then
			return stage
		end
	end
	return nil
end

-- Get stage by index
function StageConfig.GetStageByIndex(index)
	return StageConfig.Stages[index]
end

-- Get total number of stages
function StageConfig.GetStageCount()
	return #StageConfig.Stages
end

return StageConfig
