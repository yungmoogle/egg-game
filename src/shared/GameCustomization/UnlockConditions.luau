--[[
	GameCustomization/UnlockConditions

	GAME-SPECIFIC: Contains the logic for checking unlock conditions.
	Modify this to match your game's progression system.
]]

local UnlockConditions = {}

--[[ GET GAME STATE ]]--
-- Returns the current game state for a player (used for unlock checking)

function UnlockConditions.GetGameState(player)
	-- Get stages info
	local stagesFolder = workspace:FindFirstChild("Stages")
	local totalStages = stagesFolder and #stagesFolder:GetChildren() or 0

	-- TODO: Get completed stages from your progression system
	-- This is a placeholder - replace with your actual progression data
	local completedStages = {}
	local stagesCompleted = 0

	-- Example: If you have a StageManager that tracks completion:
	-- local StageManager = require(game.ServerScriptService.StageManager)
	-- completedStages = StageManager.GetCompletedStages(player)

	for _ in pairs(completedStages) do
		stagesCompleted = stagesCompleted + 1
	end

	return {
		totalStages = totalStages,
		stagesCompleted = stagesCompleted,
		completedStages = completedStages,
		player = player,
	}
end

--[[ CHECK CONDITION ]]--
-- Returns true if the condition is met for the given game state

function UnlockConditions.Check(condition, gameState)
	-- No condition means always unlocked
	if not condition then
		return true
	end

	-- Complete X stages
	if condition == "complete_3_stages" then
		return gameState.stagesCompleted >= 3
	end

	-- Complete all stages
	if condition == "complete_all_stages" then
		if gameState.totalStages == 0 then
			return false -- No stages exist
		end
		return gameState.stagesCompleted >= gameState.totalStages
	end

	-- Complete specific stage (e.g., "complete_stage_2")
	local stageNum = string.match(condition, "complete_stage_(%d+)")
	if stageNum then
		local stageName = "Stage" .. stageNum
		-- Check various naming conventions
		for completedStage in pairs(gameState.completedStages) do
			if string.lower(completedStage) == string.lower(stageName) or
			   string.match(string.lower(completedStage), "stage" .. stageNum) then
				return true
			end
		end
		return false
	end

	-- Unknown condition
	warn("[UnlockConditions] Unknown condition:", condition)
	return false
end

--[[ CHECK ALL UNLOCKS FOR PLAYER ]]--
-- Returns a list of item IDs that should be unlocked

function UnlockConditions.CheckAllUnlocks(player, items, ownedItems)
	local gameState = UnlockConditions.GetGameState(player)
	local newUnlocks = {}

	for _, item in ipairs(items) do
		-- Skip if already owned
		if table.find(ownedItems, item.Id) then
			continue
		end

		-- Skip if no unlock condition (free items)
		if not item.UnlockCondition then
			continue
		end

		-- Check if condition is now met
		if UnlockConditions.Check(item.UnlockCondition, gameState) then
			table.insert(newUnlocks, item.Id)
		end
	end

	return newUnlocks
end

return UnlockConditions
