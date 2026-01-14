-- EggUI: UI creation and update functions for egg abilities
local EggUI = {}

local EggConfig = require(script.Parent.EggConfig)

-- Private references (set during init)
local meterFill = nil
local boostFill = nil
local boostCountLabel = nil
local boostContainer = nil
local boostBg = nil
local countBadge = nil
local shiftHint = nil

-- Create the main ScreenGui and return references
function EggUI.createUI(playerGui)
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "JumpChargeUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Jump meter container
	local container = Instance.new("Frame")
	container.Name = "Container"
	container.AnchorPoint = Vector2.new(0, 1)
	container.Position = UDim2.new(0, 20, 1, -20)
	container.Size = UDim2.new(0, 200, 0, 40)
	container.BackgroundTransparency = 1
	container.Parent = screenGui

	-- "JUMP" label
	local jumpLabel = Instance.new("TextLabel")
	jumpLabel.Name = "JumpLabel"
	jumpLabel.AnchorPoint = Vector2.new(0, 0.5)
	jumpLabel.Position = UDim2.new(0, 0, 0.5, 0)
	jumpLabel.Size = UDim2.new(0, 55, 0, 30)
	jumpLabel.BackgroundTransparency = 1
	jumpLabel.Text = "JUMP"
	jumpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	jumpLabel.TextStrokeTransparency = 0.3
	jumpLabel.Font = Enum.Font.FredokaOne
	jumpLabel.TextSize = 22
	jumpLabel.TextXAlignment = Enum.TextXAlignment.Left
	jumpLabel.Parent = container

	-- Jump meter background
	local meterBg = Instance.new("Frame")
	meterBg.Name = "MeterBackground"
	meterBg.AnchorPoint = Vector2.new(0, 0.5)
	meterBg.Position = UDim2.new(0, 60, 0.5, 0)
	meterBg.Size = UDim2.new(0, 130, 0, 28)
	meterBg.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	meterBg.BorderSizePixel = 0
	meterBg.Parent = container

	local bgCorner = Instance.new("UICorner")
	bgCorner.CornerRadius = UDim.new(0, 14)
	bgCorner.Parent = meterBg

	local bgStroke = Instance.new("UIStroke")
	bgStroke.Color = Color3.fromRGB(255, 255, 255)
	bgStroke.Thickness = 3
	bgStroke.Parent = meterBg

	-- Jump meter fill
	meterFill = Instance.new("Frame")
	meterFill.Name = "MeterFill"
	meterFill.AnchorPoint = Vector2.new(0, 0.5)
	meterFill.Position = UDim2.new(0, 4, 0.5, 0)
	meterFill.Size = UDim2.new(0, 0, 0, 20)
	meterFill.BackgroundColor3 = Color3.fromRGB(255, 220, 100)
	meterFill.BorderSizePixel = 0
	meterFill.Parent = meterBg

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 10)
	fillCorner.Parent = meterFill

	-- Boost container
	boostContainer = Instance.new("Frame")
	boostContainer.Name = "BoostContainer"
	boostContainer.AnchorPoint = Vector2.new(0, 1)
	boostContainer.Position = UDim2.new(0, 20, 1, -65)
	boostContainer.Size = UDim2.new(0, 250, 0, 35)
	boostContainer.BackgroundTransparency = 1
	boostContainer.Parent = screenGui

	-- "BOOST" label
	local boostLabel = Instance.new("TextLabel")
	boostLabel.Name = "BoostLabel"
	boostLabel.AnchorPoint = Vector2.new(0, 0.5)
	boostLabel.Position = UDim2.new(0, 0, 0.5, 0)
	boostLabel.Size = UDim2.new(0, 55, 0, 30)
	boostLabel.BackgroundTransparency = 1
	boostLabel.Text = "BOOST"
	boostLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	boostLabel.TextStrokeTransparency = 0.3
	boostLabel.Font = Enum.Font.FredokaOne
	boostLabel.TextSize = 18
	boostLabel.TextXAlignment = Enum.TextXAlignment.Left
	boostLabel.Parent = boostContainer

	-- Create BOTH UI elements (meter and count badge) for dynamic switching

	-- COOLDOWN MODE: Meter bar
	boostBg = Instance.new("Frame")
	boostBg.Name = "BoostBackground"
	boostBg.AnchorPoint = Vector2.new(0, 0.5)
	boostBg.Position = UDim2.new(0, 60, 0.5, 0)
	boostBg.Size = UDim2.new(0, 130, 0, 22)
	boostBg.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	boostBg.BorderSizePixel = 0
	boostBg.Parent = boostContainer

	local boostBgCorner = Instance.new("UICorner")
	boostBgCorner.CornerRadius = UDim.new(0, 11)
	boostBgCorner.Parent = boostBg

	local boostBgStroke = Instance.new("UIStroke")
	boostBgStroke.Color = Color3.fromRGB(255, 255, 255)
	boostBgStroke.Thickness = 2
	boostBgStroke.Parent = boostBg

	boostFill = Instance.new("Frame")
	boostFill.Name = "BoostFill"
	boostFill.AnchorPoint = Vector2.new(0, 0.5)
	boostFill.Position = UDim2.new(0, 3, 0.5, 0)
	boostFill.Size = UDim2.new(0, 124, 0, 16)
	boostFill.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
	boostFill.BorderSizePixel = 0
	boostFill.Parent = boostBg

	local boostFillCorner = Instance.new("UICorner")
	boostFillCorner.CornerRadius = UDim.new(0, 8)
	boostFillCorner.Parent = boostFill

	-- CONSUMABLE MODE: Count badge
	countBadge = Instance.new("Frame")
	countBadge.Name = "CountBadge"
	countBadge.AnchorPoint = Vector2.new(0, 0.5)
	countBadge.Position = UDim2.new(0, 60, 0.5, 0)
	countBadge.Size = UDim2.new(0, 45, 0, 30)
	countBadge.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
	countBadge.BorderSizePixel = 0
	countBadge.Parent = boostContainer

	local badgeCorner = Instance.new("UICorner")
	badgeCorner.CornerRadius = UDim.new(0, 8)
	badgeCorner.Parent = countBadge

	local badgeStroke = Instance.new("UIStroke")
	badgeStroke.Color = Color3.fromRGB(255, 255, 255)
	badgeStroke.Thickness = 2
	badgeStroke.Parent = countBadge

	boostCountLabel = Instance.new("TextLabel")
	boostCountLabel.Name = "CountLabel"
	boostCountLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	boostCountLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
	boostCountLabel.Size = UDim2.new(1, 0, 1, 0)
	boostCountLabel.BackgroundTransparency = 1
	boostCountLabel.Text = "x" .. (EggConfig.BOOST.START_COUNT or 3)
	boostCountLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	boostCountLabel.TextStrokeTransparency = 0.5
	boostCountLabel.Font = Enum.Font.FredokaOne
	boostCountLabel.TextSize = 20
	boostCountLabel.Parent = countBadge

	-- Shift key hint
	shiftHint = Instance.new("TextLabel")
	shiftHint.Name = "ShiftHint"
	shiftHint.AnchorPoint = Vector2.new(0, 0.5)
	shiftHint.Position = UDim2.new(0, 195, 0.5, 0)
	shiftHint.Size = UDim2.new(0, 50, 0, 20)
	shiftHint.BackgroundTransparency = 1
	shiftHint.Text = "[SHIFT]"
	shiftHint.TextColor3 = Color3.fromRGB(180, 180, 180)
	shiftHint.Font = Enum.Font.FredokaOne
	shiftHint.TextSize = 12
	shiftHint.TextXAlignment = Enum.TextXAlignment.Left
	shiftHint.Parent = boostContainer

	-- Set initial visibility based on config
	local initialMode = EggConfig.BOOST.MODE or "cooldown"
	EggUI.showBoostMeter(initialMode == "cooldown")

	return screenGui
end

-- Toggle between meter bar (cooldown) and count badge (consumable)
function EggUI.showBoostMeter(showMeter)
	if boostBg then
		boostBg.Visible = showMeter
	end
	if countBadge then
		countBadge.Visible = not showMeter
	end
	if shiftHint then
		-- Adjust hint position based on which UI is showing
		shiftHint.Position = UDim2.new(0, showMeter and 195 or 115, 0.5, 0)
	end
end

-- Update jump charge meter (call every frame while charging)
function EggUI.updateChargeMeter(chargePercent)
	if not meterFill then return end

	-- Animate fill width (max width is 122 to fit inside with padding)
	meterFill.Size = UDim2.new(0, 122 * chargePercent, 0, 20)

	-- Color goes from yellow to bright green as it charges
	local r = 255 - (155 * chargePercent)
	local g = 220 + (35 * chargePercent)
	local b = 100 - (100 * chargePercent)
	meterFill.BackgroundColor3 = Color3.fromRGB(r, g, b)
end

-- Update boost cooldown meter (cooldown mode only)
function EggUI.updateBoostMeter(cooldownPercent)
	if not boostFill then return end

	-- Animate fill width (max width is 124)
	boostFill.Size = UDim2.new(0, 124 * cooldownPercent, 0, 16)

	-- Color: gray when cooling down, cyan when ready
	if cooldownPercent >= 1 then
		boostFill.BackgroundColor3 = Color3.fromRGB(100, 220, 255)
	else
		boostFill.BackgroundColor3 = Color3.fromRGB(80, 80, 100)
	end
end

-- Update boost count (consumable mode only)
function EggUI.updateBoostCount(count)
	if not boostCountLabel then return end

	boostCountLabel.Text = "x" .. count

	-- Color feedback
	if count > 0 then
		boostCountLabel.Parent.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
	else
		boostCountLabel.Parent.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
	end
end

return EggUI
