--[[
	RespawnManager - Server-side respawn handling

	Listens for client respawn requests and handles LoadCharacter()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create respawn remote
local RespawnRemote = Instance.new("RemoteEvent")
RespawnRemote.Name = "RespawnRequest"
RespawnRemote.Parent = ReplicatedStorage

-- Handle respawn requests
RespawnRemote.OnServerEvent:Connect(function(player, respawnAtLobby)
	-- Set spawn location to lobby if requested
	if respawnAtLobby then
		local lobby = workspace:FindFirstChild("Lobby")
		if lobby then
			local lobbySpawn = lobby:FindFirstChild("LobbySpawn")
			if lobbySpawn and lobbySpawn:IsA("SpawnLocation") then
				player.RespawnLocation = lobbySpawn
			end
		end
	end

	-- Respawn the player
	player:LoadCharacter()
end)

print("[RespawnManager] Ready")
