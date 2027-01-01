-- Fahrzeuge fahrbereit machen: Maße, Tarnfarbe, Nullpunkt = Mitte des Fahrkörpers, Blick nach -Z. Mehrfach ausführbar.
-- Rohmodelle liegen in ServerStorage.Modelle, das Ergebnis in ReplicatedStorage.Models.Fahrzeuge.
local V3, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local L = game.ServerStorage.Modelle
local prev = workspace:FindFirstChild("Vorschau")
for _, n in { "GunTruck", "Mount" } do
	local m = prev and prev:FindFirstChild(n)
	if m then
		if L:FindFirstChild(n) then L[n]:Destroy() end
		m.Parent = L
	end
end
local RM = game.ReplicatedStorage.Models
local old = RM:FindFirstChild("Fahrzeuge")
if old then old:Destroy() end
local F = Instance.new("Folder")
F.Name = "Fahrzeuge"
-- k: Streckung, low: Höhe des Nullpunkts über dem Boden, tint: Tarnfarbe
local function take(into, name, k, at, tint, only)
	local m = L[name]
	local c, s = m:GetBoundingBox()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and (not only or d.Name:find(only)) then
			local p = d:Clone()
			local l = c:ToObjectSpace(d.CFrame)
			p.Size = d.Size * k
			p.CFrame = CF(at) * CF(l.X * k.X, (l.Y + s.Y / 2) * k.Y, l.Z * k.Z) * l.Rotation
			p.Name = d.Name:gsub("_geom$", "")
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, true
			if p:IsA("MeshPart") then
				p.CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition
				if tint and p.TextureID ~= "" then
					local sa = Instance.new("SurfaceAppearance")
					sa.ColorMapContent = p.TextureContent
					sa.Color = tint
					sa.Parent = p
				end
			end
			p.Parent = into
		end
	end
end
local function model(n)
	local m = Instance.new("Model")
	m.Name = n
	m.Parent = F
	return m
end
local jeep = model("Jeep")
take(jeep, "Jeep", V3(1, 1, 1) * 13 / 9.1, V3(0, -2.7, 0))
local gun = model("Gun")
take(gun, "GunTruck", V3(1, 1, 1) * 1.34, V3(0, -3.2, 0), C3(214, 206, 180))
take(gun, "Mount", V3(1.12, 1.12, 1.12), V3(0, GUNY or 0.95, 4.6))
local tank = model("Tank")
take(tank, "Tank2", V3(1.06, 1.16, 1.3), V3(0, -3.6, -2), C3(158, 170, 140))
local heli = model("Heli")
take(heli, "Helicopter", V3(1.15, 1.15, 1.15), V3(0, -4, 1))
-- Rotorblätter: vier dunkle Blätter, drehen sich im Spiel mit
local hub = heli["main rotor"]
for i = 0, 3 do
	local b = Instance.new("Part")
	b.Name = "main rotor blade" .. i
	b.Size, b.Material, b.Color = V3(1.5, 0.16, 16.5), Enum.Material.Metal, C3(44, 47, 46)
	b.TopSurface, b.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	b.CFrame = CF(hub.Position) * CFrame.Angles(0, math.rad(i * 90 + 45), 0) * CF(0, 0.25, -8.6) * CFrame.Angles(math.rad(2), 0, math.rad(5))
	b.Anchored, b.CanCollide, b.CanTouch, b.CanQuery = true, false, false, false
	b.Parent = heli
end
F.Parent = RM
-- Maße melden: Ladefläche des Geschützwagens und Kabinenboden des Helikopters
local W = Instance.new("Folder", workspace)
W.Name = "Messen"
local o = {}
local function probe(n, x, z, y)
	local r = workspace:Raycast(V3(x, 900 + y, z), V3(0, -30, 0))
	table.insert(o, ("%s x%.1f z%.1f -> y %.2f"):format(n, x, z, r and r.Position.Y - 900 or -99))
end
for _, m in { gun, heli, tank } do
	local c = m:Clone()
	c:PivotTo(c:GetPivot() + V3(0, 900, 0))
	c.Parent = W
	task.wait(0.4)
	for _, q in m == gun and { { 0, 7 }, { 0, 3 }, { 2, 5 }, { -2, 6 }, { 0, -2 }, { 0, -6 } } or m == heli and { { 0, 0 }, { 0, 3 }, { 0, -10 }, { 2, 1 }, { 3, 1 }, { 4, 1 }, { 5, 1 } } or { { 0, -4 }, { 0, 3 } } do
		probe(m.Name, q[1], q[2], m == heli and 3 or 12)
	end
	c:Destroy()
end
W:Destroy()
for _, m in F:GetChildren() do
	local c, s = m:GetBoundingBox()
	table.insert(o, m.Name .. " Groesse " .. tostring(s) .. " Mitte " .. tostring(c.Position))
end
return table.concat(o, "\n")
