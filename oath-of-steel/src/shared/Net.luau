--!strict
-- Cria (server) ou espera (client) os RemoteEvents em ReplicatedStorage/Remotes.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NAMES = {
	"SelectClass", -- client -> server (classId)
	"Buy", -- client -> server (itemId)
	"Attack", -- client -> server (targetChar?, hitPos?)
	"ObjectiveAction", -- client -> server ("plant"|"defuse"|"cancel")
	"PhaseChanged", -- server -> clients (phase, endsAt, score)
	"StatSync", -- server -> client (gold, armor, hp)
	"Toast", -- server -> client (mensagem curta de feedback)
}

local Net = {}

function Net.get(name: string): RemoteEvent
	assert(table.find(NAMES, name), "Remote desconhecido: " .. name)
	local folder: Folder
	if RunService:IsServer() then
		folder = (ReplicatedStorage:FindFirstChild("Remotes") :: Folder?) or Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
		local ev = folder:FindFirstChild(name) :: RemoteEvent?
		if not ev then
			ev = Instance.new("RemoteEvent")
			assert(ev)
			ev.Name = name
			ev.Parent = folder
		end
		return ev :: RemoteEvent
	else
		folder = ReplicatedStorage:WaitForChild("Remotes") :: Folder
		return folder:WaitForChild(name) :: RemoteEvent
	end
end

return Net
