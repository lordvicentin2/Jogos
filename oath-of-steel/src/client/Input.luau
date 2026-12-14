--!strict
-- Controles celular primeiro: botão de ataque e botão contextual de objetivo.
-- PC usa clique/E com as mesmas ações. Protótipo cinza: sem animações ainda.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local function findTarget(): (Model?, boolean)
	-- Mira simples do protótipo: raycast do centro da tela.
	local ray = camera:ViewportPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character :: Instance }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 300, params)
	if hit and hit.Instance then
		local model = hit.Instance:FindFirstAncestorOfClass("Model")
		if model and model:FindFirstChildOfClass("Humanoid") then
			return model, hit.Instance.Name == "Head"
		end
	end
	return nil, false
end

local function attack(_name: string, state: Enum.UserInputState)
	if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
	local target, head = findTarget()
	if target then Net.get("Attack"):FireServer(target, head) end
	return Enum.ContextActionResult.Sink
end

-- Canalização do objetivo: enquanto o botão está pressionado, manda tick 4x/s.
local channeling = false
local function objective(_name: string, state: Enum.UserInputState)
	if state == Enum.UserInputState.Begin then
		channeling = true
		task.spawn(function()
			local isAttacker = player.Team and player.Team.Name == "Attackers"
			local action = if isAttacker then "plant" else "defuse"
			while channeling do
				Net.get("ObjectiveAction"):FireServer(action)
				task.wait(0.25)
			end
			Net.get("ObjectiveAction"):FireServer("cancel")
		end)
	elseif state == Enum.UserInputState.End then
		channeling = false
	end
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction("OOS_Attack", attack, true, Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)
ContextActionService:SetTitle("OOS_Attack", "Attack")
ContextActionService:SetPosition("OOS_Attack", UDim2.fromScale(0.72, 0.55))

ContextActionService:BindAction("OOS_Objective", objective, true, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
ContextActionService:SetTitle("OOS_Objective", "Use")
ContextActionService:SetPosition("OOS_Objective", UDim2.fromScale(0.58, 0.7))

return nil
