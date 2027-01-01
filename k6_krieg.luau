-- Frontabschnitte für beide Karten: Bunker, Ruinen, Krater, Panzersperren, Stacheldraht, ausgebrannte Wracks mit Rauch.
-- Läuft nach k3 und vor k4, damit Bäume Abstand halten.
bereich("Krieg")
local T = workspace.Terrain
local rp = RaycastParams.new()
rp.FilterType, rp.FilterDescendantsInstances, rp.IgnoreWater = Enum.RaycastFilterType.Include, { T }, true
local wueste = map.desert == true
local BETON, HOLZ, STAHL2 = wueste and C3(150, 132, 108) or C3(128, 126, 120), C3(92, 72, 54), C3(74, 66, 60)
local PUTZ = wueste and { C3(172, 144, 110), C3(154, 126, 96) } or { C3(150, 142, 128), C3(132, 124, 114) }
local function hoch(x, z)
	local r = workspace:Raycast(V3(x, 300, z), V3(0, -330, 0), rp)
	return r and r.Position.Y or Y
end
local function an(x, z)
	return V3(x, hoch(x, z), z)
end
local function feuer(at, k, rauch)
	local p = q(at, V3(1, 1, 1), M.Neon, C3(255, 140, 60), { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
	local function e(t)
		local x = Instance.new("ParticleEmitter")
		for a, b in t do x[a] = b end
		x.Parent = p
	end
	local function s(...)
		local l = {}
		for _, v in { ... } do table.insert(l, NumberSequenceKeypoint.new(v[1], v[2])) end
		return NumberSequence.new(l)
	end
	local P = "rbxasset://textures/particles/"
	e({ Texture = P .. "fire_main.dds", Rate = 14, Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(22, 22), Size = s({ 0, 3 * k }, { 1, 0.4 }), LightEmission = 1, Rotation = NumberRange.new(0, 360), Color = ColorSequence.new(C3(255, 190, 110), C3(255, 80, 30)) })
	-- hohe Rauchsäule: wenige große Wolken, die lange leben
	e({ Texture = P .. "smoke_main.dds", Rate = rauch and 2.2 or 3, Lifetime = rauch and NumberRange.new(9, 13) or NumberRange.new(2, 3.5), Speed = rauch and NumberRange.new(10, 14) or NumberRange.new(5, 8), SpreadAngle = Vector2.new(6, 6), Size = rauch and s({ 0, 5 }, { 0.4, 22 }, { 1, 44 }) or s({ 0, 2.4 }, { 1, 11 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-14, 14), Color = ColorSequence.new(C3(34, 32, 32), C3(74, 70, 70)), Transparency = s({ 0, 1 }, { 0.08, 0.35 }, { 0.6, 0.6 }, { 1, 1 }), Acceleration = V3(1.2, 0, 0.4), LightInfluence = 1 })
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Shadows = 26 * k, 1.8, C3(255, 140, 60), false
	l.Parent = p
end
local function krater(x, z, r)
	local g = an(x, z)
	T:FillBall(g + V3(0, r * 0.62, 0), r, M.Air)
	T:FillBall(g - V3(0, r * 0.95, 0), r * 0.72, wueste and M.Ground or M.Mud)
end
-- Panzersperre aus drei gekreuzten Stahlträgern
local function igel(x, z, yaw)
	local b = CF(an(x, z) + V3(0, 2.1, 0)) * CFrame.Angles(0, rad(yaw), 0)
	for i = 0, 2 do
		q(b * CFrame.Angles(0, rad(i * 120), 0) * CFrame.Angles(rad(48), 0, 0), V3(0.9, 0.9, 7.4), M.Metal, STAHL2)
	end
end
local function draht(x0, z0, x1, z1)
	local a, b = V3(x0, 0, z0), V3(x1, 0, z1)
	local n = math.max(1, math.floor((b - a).Magnitude / 9))
	local last
	for i = 0, n do
		local p = a:Lerp(b, i / n)
		local g = an(p.X, p.Z)
		q(g + V3(0, 1.8, 0), V3(0.35, 3.8, 0.35), M.Wood, HOLZ, { CanCollide = false })
		if last then
			for _, h in { { 0.7, 3.2 }, { 3.2, 0.7 }, { 2, 2 } } do
				local u, v = last + V3(0, h[1], 0), g + V3(0, h[2], 0)
				q(CFrame.lookAt((u + v) / 2, v), V3(0.09, 0.09, (v - u).Magnitude), M.Metal, C3(96, 92, 88), DECO)
			end
		end
		last = g
	end
end
local function saecke(x, z, yaw, n)
	for i = 0, n - 1 do
		local o = CFrame.Angles(0, rad(yaw), 0) * V3((i - (n - 1) / 2) * 11, 0, 0)
		modell("Sandbags", an(x + o.X, z + o.Z) - V3(0, 0.2, 0), yaw, V3(12, 4.6, 4))
	end
end
-- Bunker: flach, Schlitz nach vorn, hinten offen, aufs Dach führt eine Rampe
local function bunker(x, z, yaw)
	local g = an(x, z)
	local b = CF(g) * CFrame.Angles(0, rad(yaw), 0)
	grund("h", x, z, 26, 18, yaw)
	local function p(cx, cy, cz, sx, sy, sz, c) return q(b * CF(cx, cy, cz), V3(sx, sy, sz), M.Concrete, c or BETON) end
	p(0, -0.6, 0, 26, 2, 18)
	p(0, 1.6, -8, 26, 3.4, 2.4)
	p(0, 8.4, -8, 26, 2.6, 2.4)
	for s = -1, 1, 2 do
		p(s * 11.8, 4.6, 0, 2.4, 9.4, 18)
		p(s * 4.2, 5.2, -8, 1.4, 4, 2.4)
		p(s * 8.8, 4.6, 8, 6, 9.4, 2)
	end
	p(0, 10.3, 0, 28, 1.6, 20, BETON:Lerp(Color3.new(), 0.12))
	p(0, 11.8, -9, 28, 1.6, 1.6)
	q(b * CF(0, 4.6, 19.5) * CFrame.Angles(rad(27), 0, 0), V3(9, 1, 25), M.WoodPlanks, HOLZ)
	saecke(x + (b.LookVector * 15).X, z + (b.LookVector * 15).Z, yaw, 2)
end
-- Ruine: Wände brechen unterschiedlich hoch ab, innen Schutt und ein Rest vom Obergeschoss
local function ruine(x, z, w, d, yaw, brennt)
	local b = CF(an(x, z)) * CFrame.Angles(0, rad(yaw), 0)
	local col = PUTZ[rng:NextInteger(1, 2)]
	grund("h", x, z, w, d, yaw)
	q(b * CF(0, -0.4, 0), V3(w, 1.6, d), M.Concrete, BETON)
	for side = 0, 3 do
		local L, D = side % 2 == 0 and w or d, side % 2 == 0 and d or w
		local n = math.floor(L / 5.5)
		local s = L / n
		local tuer = rng:NextInteger(2, n - 1)
		local h = rng:NextNumber(8, 20)
		for i = 1, n do
			h = math.clamp(h + rng:NextNumber(-6, 6), 3, 24)
			if i ~= tuer then
				local f = b * CFrame.Angles(0, rad(side * 90), 0) * CF(-L / 2 + (i - 0.5) * s, 0, -D / 2 + 0.7)
				if h > 9 and i % 2 == 0 then
					q(f * CF(0, 1.9, 0), V3(s, 3.8, 1.3), M.Brick, col:Lerp(C3(110, 70, 56), 0.5))
					q(f * CF(0, (h + 8) / 2, 0), V3(s, h - 8, 1.3), M.Plaster, col)
				else
					q(f * CF(0, h / 2, 0), V3(s, h, 1.3), h < 7 and M.Brick or M.Plaster, h < 7 and col:Lerp(C3(110, 70, 56), 0.5) or col)
				end
			end
		end
	end
	q(b * CF(-w / 4 + 0.6, 12, -d / 4 + 0.6) * CFrame.Angles(rad(3), 0, rad(-5)), V3(w / 2 - 2, 1, d / 2 - 2), M.Concrete, BETON)
	q(b * CF(-w / 4 + w / 4 - 1, 6, -d / 4), V3(1.6, 12, 1.6), M.Concrete, BETON)
	for _ = 1, 7 do
		local s = rng:NextNumber(1.4, 4)
		q(b * CF(rng:NextNumber(-w / 2 + 4, w / 2 - 4), s * 0.3, rng:NextNumber(-d / 2 + 4, d / 2 - 4)) * CFrame.Angles(rng:NextNumber(0, 3), rng:NextNumber(0, 3), rng:NextNumber(0, 3)), V3(s, s * 0.7, s * 1.2), M.Concrete, BETON)
	end
	if brennt then feuer((b * CF(w / 4, 1.6, d / 5)).Position, 1.1, false) end
end
local WR = { WreckCar = V3(7.6, 5, 17), ArmyTruck = V3(9.5, 11, 25), Tank2 = V3(13, 9.5, 27), Pickup = V3(8, 7, 19), Helicopter = V3(13, 16, 46), Bus = V3(9, 11, 34) }
local function wrack(name, x, z, yaw, brennt, rauch)
	modell(name, an(x, z) - V3(0, 0.5, 0), yaw, WR[name], { wrack = true, roll = rng:NextNumber(-0.06, 0.06), fit = EXAKT })
	if brennt then feuer(an(x, z) + V3(0, 4, 0), 1.3, rauch) end
end
local function stumpf(x, z)
	local h = rng:NextNumber(8, 19)
	q(CF(an(x, z) + V3(0, h / 2 - 1, 0)) * CFrame.Angles(rng:NextNumber(-0.14, 0.14), 0, rng:NextNumber(-0.14, 0.14)), V3(1.5, h, 1.5), M.Wood, C3(42, 36, 32))
end

-- Frontabschnitt vor jeder Basis. m = Mitte (x), s = Seite, rz = Lage der Straße
local rz = wueste and 0 or -30
local m = wueste and 655 or 705
for s = -1, 1, 2 do
	local function X(x) return s * (m + x) end
	for _, c in { { -60, -78, 9 }, { 40, -90, 11 }, { -20, 62, 10 }, { 66, 58, 8 }, { -78, 40, 7 }, { 12, -58, 7 }, { 80, -62, 9 }, { -44, 96, 9 } } do krater(X(c[1]), rz + c[2] * 0.95, c[3]) end
	bunker(X(-64), rz - 50, s * 90)
	bunker(X(-58), rz + 58, s * 90)
	ruine(X(20), rz - 92, 34, 28, 8 * s, true)
	ruine(X(28), rz + 92, 36, 30, -6 * s, false)
	ruine(X(72), rz - 40, 28, 26, 0, false)
	for i = -3, 3 do
		if math.abs(i) > 1 then igel(X(-88), rz + i * 14, i * 31) end
	end
	for _, c in { { -30, 25 }, { -10, -24 }, { 46, 24 }, { 58, 30 } } do igel(X(c[1]), rz + c[2], c[1] * 7) end
	draht(X(-92), rz - 100, X(-92), rz - 58)
	draht(X(-92), rz + 48, X(-92), rz + 110)
	saecke(X(4), rz + 40, 90, 3)
	saecke(X(4), rz - 44, 90, 2)
	saecke(X(52), rz + 56, 70, 2)
	for i = 0, 3 do modell("Hesco", an(X(-14), rz + 72 + i * 8.6), 90, V3(8, 8, 8)) end
	for i = 0, 2 do modell("Hesco", an(X(-24), rz - 72 - i * 8.6), 90, V3(8, 8, 8)) end
	wrack("Tank2", X(-34), rz + 27, 62 * s, true, true)
	wrack("ArmyTruck", X(44), rz - 25, 74 * s, false)
	wrack("WreckCar", X(-6), rz + 21, 100 * s, true, false)
	wrack("Pickup", X(82), rz + 24, 40 * s, false)
	for i = 1, 12 do
		local x, z = rng:NextNumber(-84, 84), rng:NextNumber(34, 104) * (i % 2 == 0 and 1 or -1)
		stumpf(X(x), rz + z)
	end
end
if wueste then
	-- Wracks an den Rändern der Schlucht und auf den Verbindungswegen
	for _, w in { { "WreckCar", -96, 24, 30, true, true }, { "ArmyTruck", 104, -26, 110, false }, { "Tank2", 380, 60, 200, true, true }, { "ArmyTruck", -400, -58, 40, true, false }, { "Pickup", -420, 130, 70 }, { "WreckCar", 430, -140, 10 } } do wrack(table.unpack(w)) end
	for _, c in { { -380, -40, 9 }, { -430, 44, 11 }, { 392, 40, 10 }, { 440, -52, 9 }, { -90, -70, 7 }, { 96, 76, 7 }, { -400, 220, 10 }, { 400, -220, 10 } } do krater(c[1], c[2], c[3]) end
	ruine(-430, -150, 34, 30, 20, false)
	ruine(430, 150, 34, 30, 20, true)
	ruine(-440, 210, 30, 28, -14, false)
	ruine(440, -210, 30, 28, -14, false)
	bunker(-390, 90, -90)
	bunker(390, -90, 90)
else
	bunker(-46, -344, 180)
	bunker(46, -344, 180)
	saecke(0, -322, 0, 3)
	draht(-84, -306, 84, -306)
	wrack("Tank2", -238, -62, 20, true, true)
	wrack("ArmyTruck", 238, -64, 100, true, false)
	wrack("Bus", -96, -29, 118, true, true)
	wrack("WreckCar", 150, -40, 30, false)
	wrack("Pickup", 540, -62, 70, true, true)
	wrack("Helicopter", -540, 40, 40, true, false)
	for _, c in { { -280, 20, 9 }, { -520, -70, 10 }, { 260, 20, 9 }, { 560, 16, 10 }, { 520, -70, 8 }, { -540, 90, 9 }, { -160, -260, 11 }, { 170, -270, 11 }, { 60, -270, 9 }, { -40, -250, 8 } } do krater(c[1], c[2], c[3]) end
	ruine(-150, -290, 34, 30, 12, false)
	ruine(160, -300, 36, 30, -10, true)
end
return schluss()
