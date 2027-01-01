-- Gemeinsamer Zustand der Client-Module. Hält nur Daten, keine Logik.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local Ctx = {
	player = Players.LocalPlayer,
	cam = workspace.CurrentCamera,
	State = ReplicatedStorage:WaitForChild("State"),
	Remotes = ReplicatedStorage:WaitForChild("Remotes"),
	Models = ReplicatedStorage:WaitForChild("Models"),
	set = { sens = 1, aimSens = 1, auto = true, assist = true, shake = 1, music = 0.6, fx = true },
	profile = nil,
	mode = "load", -- load, cabin, deploy, fall, play, dead, results
	menu = false, -- Einstellungen offen
	dt = 1 / 60,
	handlers = {},
}
function Ctx.device()
	local p = UIS.PreferredInput
	if p == Enum.PreferredInput.Touch then
		return "touch"
	elseif p == Enum.PreferredInput.Gamepad then
		return "pad"
	end
	return "pc"
end
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
function Ctx.team()
	return Ctx.player:GetAttribute("Team") or "Blue"
end
function Ctx.other(t)
	return t == "Blue" and "Red" or "Blue"
end
function Ctx.col(t)
	return Config.TeamColor[t] or Config.Colors.text
end
-- einfache Signale zwischen Modulen
function Ctx.on(name, f)
	Ctx.handlers[name] = Ctx.handlers[name] or {}
	table.insert(Ctx.handlers[name], f)
end
function Ctx.fire(name, ...)
	for _, f in Ctx.handlers[name] or {} do
		local ok, err = pcall(f, ...)
		if not ok then
			warn("[" .. name .. "]", err)
		end
	end
end
function Ctx.act(...)
	Ctx.Remotes.Act:FireServer(...)
end
function Ctx.root()
	local c = Ctx.player.Character
	return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end
Ctx.map = RaycastParams.new()
Ctx.map.FilterType = Enum.RaycastFilterType.Include
Ctx.map.IgnoreWater = true
Ctx.map.FilterDescendantsInstances = { workspace:WaitForChild("Map"), workspace.Terrain }
function Ctx.ground(p, up, down)
	local r = workspace:Raycast(p + Vector3.new(0, up or 5, 0), Vector3.new(0, -(up or 5) - (down or 60), 0), Ctx.map)
	return r and r.Position, r and r.Normal, r
end
return Ctx
