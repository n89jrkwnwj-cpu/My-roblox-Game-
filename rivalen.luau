-- Baut 10 Gegnerfiguren im Look echter Roblox-Spieler (nur kostenlose Sachen von Roblox selbst) und legt sie in ReplicatedStorage.Models.Rivals.
local Players = game:GetService("Players")
local M = game.ReplicatedStorage.Models
local old = M:FindFirstChild("Rivals")
if old then
	old:Destroy()
end
local F = Instance.new("Folder")
F.Name = "Rivals"
local skin = { Color3.fromRGB(234, 184, 146), Color3.fromRGB(204, 142, 105), Color3.fromRGB(124, 92, 70), Color3.fromRGB(255, 204, 153), Color3.fromRGB(86, 66, 54), Color3.fromRGB(245, 205, 48) }
-- { Hautton, Shirt, Hose, Haar, Hüte, Gesicht }
local L = {
	{ 1, 607785314, 398633812, 62234425, "", "rbxassetid://7074780" },
	{ 2, 398633584, 398635338, 1772336109, "376527500", "rbxasset://textures/face.png" },
	{ 3, 144076358, 144076760, 684304628, "", "rbxassetid://7699086" },
	{ 4, 398635081, 398634487, 376526888, "", "rbxassetid://7074780" },
	{ 5, 382538059, 382538503, 0, "417457461", "rbxassetid://7074749" },
	{ 6, 3670737444, 382537569, 0, "607702162", "rbxasset://textures/face.png" },
	{ 1, 4047884046, 382537569, 221175027, "", "rbxassetid://20418518" },
	{ 4, 398634295, 398633812, 1868172439, "", "rbxassetid://7699086" },
	{ 3, 4047884939, 398635338, 0, "48474313", "rbxassetid://7074780" },
	{ 2, 382537702, 382538503, 684304628, "376526673", "rbxassetid://7074749" },
}
local out = {}
for i, l in L do
	local d = Instance.new("HumanoidDescription")
	d.Shirt, d.Pants = l[2], l[3]
	d.HairAccessory = l[4] > 0 and tostring(l[4]) or ""
	if l[1] and (i == 2 or i == 10) then
		d.FaceAccessory = l[5]
	else
		d.HatAccessory = l[5]
	end
	for _, n in { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" } do
		d[n .. "Color"] = skin[l[1]]
	end
	local ok, m = pcall(Players.CreateHumanoidModelFromDescriptionAsync, Players, d, Enum.HumanoidRigType.R15)
	if not ok then
		table.insert(out, i .. " FEHLER " .. tostring(m))
		continue
	end
	m.Name = "Look" .. i
	for _, x in m:GetDescendants() do
		if x:IsA("LuaSourceContainer") or x:IsA("Sound") then
			x:Destroy()
		elseif x:IsA("BasePart") then
			x.CanCollide, x.CanTouch, x.CanQuery, x.Massless = false, false, x.Parent == m and x.Name ~= "HumanoidRootPart", true
			x.Anchored = x.Name == "HumanoidRootPart"
		end
	end
	local face = m.Head:FindFirstChildOfClass("Decal")
	if face then
		face.Texture = l[6]
	end
	local h = m.Humanoid
	h.DisplayDistanceType, h.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	h.EvaluateStateMachine, h.RequiresNeck, h.BreakJointsOnDeath = false, false, false
	m.Parent = F
	table.insert(out, string.format("%d ok Hüfte %.2f Höhe %.2f Zubehör %d Gelenk %s", i, h.HipHeight, m:GetExtentsSize().Y, #h:GetAccessories(), m.UpperTorso:FindFirstChildWhichIsA("Motor6D") and "Motor6D" or "neu"))
end
F.Parent = M
return table.concat(out, "\n")
