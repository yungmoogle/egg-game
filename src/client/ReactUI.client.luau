--[[
	Client UI Entry Point
	Mounts React app to PlayerGui
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)

-- Components folder stays in StarterPlayerScripts (folders don't clone to PlayerScripts)
local StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts
local App = require(StarterPlayerScripts.components.App)

-- Mount to PlayerGui
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local root = ReactRoblox.createRoot(playerGui)
root:render(React.createElement(App))

print("[UI] React app mounted!")
