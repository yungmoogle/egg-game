--[[
	SpinWheel - Spin wheel for prizes
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

export type Prize = {
	id: string,
	name: string,
	color: Color3,
	icon: string,
}

local PRIZES: { Prize } = {
	{ id = "coins100", name = "100", color = Color3.fromRGB(255, 215, 0), icon = "🪙" },
	{ id = "boost", name = "Boost", color = Color3.fromRGB(220, 60, 60), icon = "⚡" },
	{ id = "coins500", name = "500", color = Color3.fromRGB(100, 200, 100), icon = "💰" },
	{ id = "skin", name = "Skin!", color = Color3.fromRGB(150, 100, 255), icon = "🥚" },
	{ id = "coins1000", name = "1000", color = Color3.fromRGB(100, 180, 255), icon = "💎" },
	{ id = "trail", name = "Trail!", color = Color3.fromRGB(255, 150, 50), icon = "✨" },
	{ id = "jackpot", name = "JACKPOT", color = Color3.fromRGB(255, 50, 150), icon = "🎉" },
	{ id = "mystery", name = "Mystery", color = Color3.fromRGB(180, 100, 255), icon = "🎁" },
}

local SEGMENT_COUNT = #PRIZES
local SEGMENT_ANGLE = 360 / SEGMENT_COUNT

export type Props = {
	visible: boolean?,
	onClose: (() -> ())?,
	onSpinComplete: ((prize: Prize) -> ())?,
}

local function SpinWheel(props: Props)
	local wheelRotation, setWheelRotation = React.useState(0)
	local isSpinning, setIsSpinning = React.useState(false)
	local wonPrize, setWonPrize = React.useState(nil :: Prize?)

	if props.visible == false then return nil end

	local function spin()
		if isSpinning then return end
		setIsSpinning(true)
		setWonPrize(nil)

		local prizeIndex = math.random(1, SEGMENT_COUNT)
		local prize = PRIZES[prizeIndex]

		local fullSpins = math.random(4, 6) * 360
		local prizeAngle = (prizeIndex - 1) * SEGMENT_ANGLE + SEGMENT_ANGLE / 2
		local finalRotation = wheelRotation + fullSpins + (360 - prizeAngle)

		local startRotation = wheelRotation
		local startTime = tick()

		task.spawn(function()
			while true do
				local elapsed = tick() - startTime
				local progress = math.min(elapsed / 4, 1)
				local eased = 1 - math.pow(1 - progress, 3)
				setWheelRotation(startRotation + (finalRotation - startRotation) * eased)
				if progress >= 1 then break end
				task.wait()
			end
			setIsSpinning(false)
			setWonPrize(prize)
			if props.onSpinComplete then props.onSpinComplete(prize) end
		end)
	end

	local prizeCards: { [string]: any } = {}
	for i, prize in ipairs(PRIZES) do
		local angle = (i - 1) * SEGMENT_ANGLE
		local angleRad = math.rad(angle - 90)
		local radius = 100
		local x = math.cos(angleRad) * radius
		local y = math.sin(angleRad) * radius

		prizeCards["prize" .. i] = React.createElement("Frame", {
			Size = UDim2.new(0, 55, 0, 55),
			Position = UDim2.new(0.5, x, 0.5, y),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = prize.color,
			Rotation = angle,
			BorderSizePixel = 0,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 3 }),
			Icon = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 28),
				Position = UDim2.new(0, 0, 0, 2),
				BackgroundTransparency = 1,
				Text = prize.icon,
				TextSize = 22,
			}),
			Label = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 20),
				Position = UDim2.new(0, 0, 1, -22),
				BackgroundTransparency = 1,
				Text = prize.name,
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 11,
				Font = Enum.Font.FredokaOne,
				TextStrokeColor3 = Color3.new(0, 0, 0),
				TextStrokeTransparency = 0,
			}),
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.5,
		ZIndex = 200,
	}, {
		CloseOverlay = React.createElement("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 200,
			[React.Event.Activated] = props.onClose,
		}),

		Container = React.createElement("Frame", {
			Size = UDim2.new(0, 320, 0, 420),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(40, 40, 50),
			ZIndex = 201,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 16) }),
			Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 4 }),

			Title = React.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundTransparency = 1,
				Text = "🎰 Lucky Spin!",
				TextColor3 = Color3.fromRGB(255, 220, 50),
				TextSize = 28,
				Font = Enum.Font.FredokaOne,
				TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
				TextStrokeTransparency = 0,
				ZIndex = 202,
			}),

			CloseBtn = React.createElement("TextButton", {
				Size = UDim2.new(0, 36, 0, 36),
				Position = UDim2.new(1, -8, 0, 8),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Color3.fromRGB(200, 60, 60),
				Text = "X",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 20,
				Font = Enum.Font.GothamBold,
				ZIndex = 203,
				[React.Event.Activated] = props.onClose,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			}),

			WheelContainer = React.createElement("Frame", {
				Size = UDim2.new(0, 280, 0, 280),
				Position = UDim2.new(0.5, 0, 0, 180),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Rotation = wheelRotation,
				ZIndex = 202,
			}, {
				CenterBg = React.createElement("Frame", {
					Size = UDim2.new(0, 120, 0, 120),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(50, 50, 60),
				}, {
					Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
					Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 4 }),
				}),
				Hub = React.createElement("Frame", {
					Size = UDim2.new(0, 50, 0, 50),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 200, 50),
					ZIndex = 10,
				}, {
					Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
					Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 3 }),
					Icon = React.createElement("TextLabel", {
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
						Text = "🥚",
						TextSize = 24,
						ZIndex = 11,
					}),
				}),
				Cards = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
				}, prizeCards),
			}),

			Pointer = React.createElement("Frame", {
				Size = UDim2.new(0, 30, 0, 40),
				Position = UDim2.new(0.5, 0, 0, 50),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 70, 70),
				ZIndex = 250,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
				Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 3 }),
				Arrow = React.createElement("TextLabel", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Text = "▼",
					TextColor3 = Color3.new(1, 1, 1),
					TextSize = 18,
					ZIndex = 251,
				}),
			}),

			SpinBtn = React.createElement("TextButton", {
				Size = UDim2.new(0, 170, 0, 50),
				Position = UDim2.new(0.5, 0, 1, -55),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = isSpinning and Color3.fromRGB(100, 100, 100) or Color3.fromRGB(50, 200, 50),
				Text = isSpinning and "Spinning..." or "🎰 SPIN!",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 24,
				Font = Enum.Font.FredokaOne,
				AutoButtonColor = not isSpinning,
				ZIndex = 202,
				[React.Event.Activated] = spin,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
				Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 4 }),
			}),

			Result = wonPrize and React.createElement("Frame", {
				Size = UDim2.new(0, 190, 0, 42),
				Position = UDim2.new(0.5, 0, 1, -15),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = wonPrize.color,
				ZIndex = 250,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Stroke = React.createElement("UIStroke", { Color = Color3.fromRGB(20, 20, 20), Thickness = 3 }),
				Label = React.createElement("TextLabel", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Text = "Won: " .. wonPrize.icon .. " " .. wonPrize.name .. "!",
					TextColor3 = Color3.new(1, 1, 1),
					TextSize = 16,
					Font = Enum.Font.FredokaOne,
					TextStrokeColor3 = Color3.new(0, 0, 0),
					TextStrokeTransparency = 0,
				}),
			}),
		}),
	})
end

return SpinWheel
