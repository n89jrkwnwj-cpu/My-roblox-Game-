-- Richtet das Spiel im offenen Fenster ein: Ordner, Fernrufe, Modelle, Kollisionsgruppen, Spieleinstellungen. Mehrfach ausführbar.
local RS = game:GetService("ReplicatedStorage")
local PS = game:GetService("PhysicsService")
local SP = game:GetService("StarterPlayer")
local function ensure(p, class, name)
	local x = p:FindFirstChild(name)
	if x and x.ClassName ~= class then
		x:Destroy()
		x = nil
	end
	if not x then
		x = Instance.new(class)
		x.Name = name
		x.Parent = p
	end
	return x
end
local v = workspace:FindFirstChild("Vorschau")
if v then
	v:Destroy()
end
local r = ensure(RS, "Folder", "Remotes")
ensure(r, "RemoteEvent", "Event")
ensure(r, "RemoteEvent", "Act")
ensure(r, "UnreliableRemoteEvent", "Snap")
ensure(r, "UnreliableRemoteEvent", "FX")
ensure(RS, "Configuration", "State")
ensure(RS, "Folder", "Shared")
ensure(game.ServerScriptService, "Folder", "Server")
ensure(SP.StarterPlayerScripts, "Folder", "Client")
local M = ensure(RS, "Folder", "Models")
-- alte Roboter-Modelle raus
for _, n in { "Trooper", "Walker", "Drone", "Tick", "Brute", "Pod" } do
	local o = M:FindFirstChild(n)
	if o then
		o:Destroy()
	end
end
-- Waffen: das realistische Modell heißt in der Werkstatt <Name>2, im Spiel bleibt der alte Name (Spielstände!)
local GUN = { Rifle = 1, Shotgun = 1, Marksman = 1, Pistol = 1, SMG = 1, Burst = 1, AutoShotgun = 1, LMG = 1, Beam = 1, Cannon = 1, Magnum = 1, Wasp = 1 }
local names = { "ArmR", "Dropship", "Helmet", "Vest", "FighterJet", "Jeep" }
for n in GUN do
	table.insert(names, n)
end
for _, n in names do
	local s = game.ServerStorage.Modelle:FindFirstChild(GUN[n] and n .. "2" or n)
	if s then
		local old = M:FindFirstChild(n)
		if old then
			old:Destroy()
		end
		local c = s:Clone()
		c.Name = n
		for _, d in c:GetDescendants() do
			if d:IsA("MeshPart") then
				d.CollisionFidelity = Enum.CollisionFidelity.Hull
				d.Massless = true
			end
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanTouch = true, false, false
			end
		end
		c.Parent = M
	else
		warn("fehlt", n)
	end
end
for _, g in { "Crew", "Debris" } do
	if not PS:IsCollisionGroupRegistered(g) then
		PS:RegisterCollisionGroup(g)
	end
end
PS:CollisionGroupSetCollidable("Crew", "Crew", false)
PS:CollisionGroupSetCollidable("Crew", "Debris", false)
workspace.StreamingEnabled = false
workspace.Gravity = 130
game.Players.CharacterAutoLoads = false
SP.DevTouchMovementMode = Enum.DevTouchMovementMode.Scriptable
SP.DevComputerMovementMode = Enum.DevComputerMovementMode.Scriptable
-- der Hörpunkt ist die Kamera, den setzt Sound.luau selbst
game:GetService("SoundService").DefaultListenerLocation = Enum.ListenerLocation.None
SP.EnableMouseLockOption = false
SP.CharacterUseJumpPower = true
game.StarterGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
local o = {}
for _, m in M:GetChildren() do
	table.insert(o, m.Name)
end
return table.concat(o, "\n")
