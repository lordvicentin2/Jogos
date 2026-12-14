--!strict
-- HUD mínimo do protótipo: fase/relógio, placar, ouro, vida. Em inglês (GDD §11).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "OOS_HUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function label(name: string, pos: UDim2, size: UDim2): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.Position = pos
	l.Size = size
	l.BackgroundTransparency = 0.4
	l.BackgroundColor3 = Color3.new(0, 0, 0)
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = true
	l.Font = Enum.Font.GothamBold
	l.Parent = gui
	return l
end

local top = label("Top", UDim2.fromScale(0.35, 0.02), UDim2.fromScale(0.3, 0.06))
local stats = label("Stats", UDim2.fromScale(0.02, 0.02), UDim2.fromScale(0.22, 0.06))
local toast = label("Toast", UDim2.fromScale(0.3, 0.86), UDim2.fromScale(0.4, 0.05))
toast.Visible = false

local phase, endsAt, sa, sd, round = "Lobby", 0, 0, 0, 0

Net.get("PhaseChanged").OnClientEvent:Connect(function(p, e, a, d, r)
	phase, endsAt, sa, sd, round = p, e, a, d, r
end)

local gold, armor = 0, 0
Net.get("StatSync").OnClientEvent:Connect(function(g, ar, _hp)
	gold, armor = g, ar
end)

Net.get("Toast").OnClientEvent:Connect(function(msg: string)
	toast.Text = msg
	toast.Visible = true
	task.delay(2, function() toast.Visible = false end)
end)

RunService.Heartbeat:Connect(function()
	local remaining = math.max(0, endsAt - workspace:GetServerTimeNow())
	top.Text = string.format("%s  %d:%02d  |  %d - %d  (R%d)", phase, remaining // 60, remaining % 60, sa, sd, round)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local hp = if hum then math.ceil(hum.Health) else 0
	stats.Text = string.format("HP %d  ARM %d  GOLD %d", hp, armor, gold)
end)

return nil
