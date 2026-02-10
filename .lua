if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Root = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

local WAIT_TIME = 1
local currentTarget = nil
local waiting = false

-- noclip
local function setNoclip(state)
	for _, v in ipairs(Character:GetDescendants()) do
		if v:IsA("BasePart") then
			v.CanCollide = not state
		end
	end
end

-- buscar jugador vivo
local function getPlayerTarget()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local root = plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and root and hum.Health > 0 then
				return root
			end
		end
	end
end

RunService.Heartbeat:Connect(function()
	local targetRoot = getPlayerTarget()

	if not targetRoot then return end

	-- cambio / muerte
	if currentTarget ~= targetRoot then
		if not waiting then
			waiting = true
			task.delay(WAIT_TIME, function()
				currentTarget = targetRoot
				waiting = false
			end)
		end
		return
	end

	setNoclip(true)
	Humanoid.AutoRotate = false

	-- teleport (misma Y)
	Root.CFrame = CFrame.new(
		targetRoot.Position.X,
		Root.Position.Y,
		targetRoot.Position.Z
	)

	-- mirar al jugador
	Root.CFrame = CFrame.new(Root.Position, targetRoot.Position)
end)
