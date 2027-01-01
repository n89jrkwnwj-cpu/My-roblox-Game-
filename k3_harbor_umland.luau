-- PORT MERIDIAN, Teil 2: Flugplatz (A), Hafen (C), Basen, Dorf, Industrie
local TAR = C3(82, 83, 86)
bereich("Flugplatz")
grund("r", -393, -238, 390, 44)
q(V3(-393, Y - 0.35, -238), V3(390, 1, 44), M.Asphalt, C3(62, 63, 66))
for i = 0, 11 do
	q(V3(-570 + i * 32, Y + 0.17, -238), V3(16, 0.06, 1.2), M.SmoothPlastic, LINE, DECO)
end
for i = -3, 3 do
	for _, x in { -578, -208 } do
		q(V3(x, Y + 0.17, -238 + i * 5), V3(18, 0.06, 2.2), M.SmoothPlastic, LINE, DECO)
	end
end
platte(-560, -216, -210, -108, 0.2, M.Concrete, C3(150, 149, 145)) -- Vorfeld
for i = 0, 8 do
	q(V3(-385, Y + 0.23, -212 + i * 12), V3(348, 0.05, 0.25), M.SmoothPlastic, C3(110, 109, 106), DECO)
end
q(V3(-385, Y + 0.24, -200), V3(340, 0.05, 0.8), M.SmoothPlastic, C3(226, 186, 60), DECO)
halle(-500, -140, 84, 56, 34, 0, { tor = 56, torh = 26, wall = C3(142, 152, 158), acc = C3(214, 170, 50) })
halle(-250, -140, 74, 52, 30, 0, { tor = 46, torh = 23, wall = C3(166, 160, 148), trim = C3(96, 74, 58) })
modell("Tower", V3(-424, Y, -128), 0, V3(24, 78, 24), { fit = EXAKT })
modell("FighterJet", V3(-500, Y + 0.3, -142), 180, V3(38, 14, 54), { fit = EXAKT })
modell("FighterJet", V3(-300, Y + 0.3, -190), 215, V3(38, 14, 54), { fit = EXAKT })
modell("FighterJet", V3(-456, Y + 0.3, -196), 150, V3(38, 14, 54), { fit = EXAKT })
modell("CargoPlane", V3(-300, Y + 0.3, -246), 78, V3(104, 32, 92), { fit = EXAKT })
modell("ArmyTruck", V3(-396, Y + 0.2, -196), 60, V3(9.5, 11, 25))
modell("ArmyTruck", V3(-330, Y + 0.2, -132), 10, V3(9.5, 11, 25))
modell("Radar", V3(-560, Y, -120), 40, V3(18, 25, 18))
for i = 0, 6 do
	local a = rad(i * 360 / 7)
	modell(({ "Sandbags", "Crate2", "Barrier" })[i % 3 + 1], V3(-350 + math.cos(a) * 26, Y + 0.2, -170 + math.sin(a) * 24), i * 53, ({ V3(12, 4.4, 4), V3(6, 5.4, 6), V3(12, 4.2, 3) })[i % 3 + 1])
end
container(-372, Y + 0.2, -150, 20, 6)
container(-324, Y + 0.2, -166, 84, 3, true)

bereich("Hafen")
platte(226, 60, 560, 236, 0.1, M.Concrete, C3(142, 140, 134))
q(V3(393, -8, 236), V3(334, 32, 3), M.Concrete, C3(126, 124, 118)) -- Kaimauer
q(V3(393, Y + 0.7, 236), V3(334, 1.4, 2.4), M.Metal, C3(206, 166, 50))
for i = 0, 12 do
	q(V3(236 + i * 26, Y + 1.4, 232.4), V3(2, 2.8, 2), M.Metal, C3(52, 54, 58), { Shape = Enum.PartType.Cylinder, CFrame = CF(236 + i * 26, Y + 1.6, 232.2) * CFrame.Angles(0, 0, rad(90)) })
end
modell("CargoShip", V3(400, -12, 266), 90, V3(44, 62, 210), { fit = EXAKT })
modell("Crane", V3(300, Y, 214), 0, V3(62, 98, 44), { fit = EXAKT })
modell("Crane", V3(480, Y, 214), 0, V3(62, 98, 44), { fit = EXAKT })
halle(268, 96, 66, 56, 26, 90, { wall = C3(120, 140, 150), trim = C3(60, 72, 84) })
halle(516, 104, 70, 60, 28, 90, { wall = C3(160, 128, 104), trim = C3(82, 62, 52), acc = C3(200, 90, 50) })
-- Containergassen rund um Punkt C, dazwischen immer Durchgänge
local seedC = 0
for _, r in { { 316, 92 }, { 316, 122 }, { 314, 182 }, { 342, 200 }, { 384, 196 }, { 388, 104 }, { 352, 96 }, { 420, 126 }, { 424, 176 }, { 448, 92 }, { 452, 150 }, { 456, 196 }, { 250, 160 }, { 282, 196 }, { 520, 170 }, { 494, 200 } } do
	seedC += 1
	local yaw = seedC % 2 == 0 and 90 or 0
	local n = seedC % 3 == 0 and 3 or seedC % 3 == 1 and 2 or 1
	for l = 0, n - 1 do
		container(r[1] + (l == 1 and 1 or 0), Y + 0.1 + l * 8.9, r[2], yaw + (l == 2 and 4 or 0), (seedC + l * 2) % 7 + 1, l == 0 and seedC % 5 == 0)
	end
	if seedC % 2 == 1 then
		container(r[1] + 9.4, Y + 0.1, r[2], yaw, (seedC + 3) % 7 + 1)
	end
end
modell("Forklift", V3(330, Y + 0.1, 146), 50, V3(6, 9, 13))
modell("Forklift", V3(290, Y + 0.1, 140), 200, V3(6, 9, 13))
for i = 0, 5 do
	local a = rad(i * 60 + 20)
	modell(i % 2 == 0 and "Barrier" or "Sandbags", V3(350 + math.cos(a) * 24, Y + 0.1, 150 + math.sin(a) * 24), i * 60 + 100, i % 2 == 0 and V3(12, 4.2, 3) or V3(12, 4.4, 4))
end

bereich("Industrie")
platte(270, -262, 512, -104, 0.1, M.Asphalt, TAR)
halle(320, -210, 80, 62, 30, 0, { wall = C3(130, 122, 116), trim = C3(70, 62, 58), acc = C3(200, 90, 50) })
for i = 0, 2 do
	modell("Tank", V3(424 + i * 34, Y, -224), 0, V3(28, 32, 28))
end
for i = 0, 1 do
	modell("Tank", V3(440 + i * 36, Y, -180), 0, V3(26, 28, 26))
end
q(V3(448, Y + 10, -202), V3(96, 2, 2), M.Metal, C3(170, 172, 170))
q(V3(448, Y + 13, -202), V3(96, 1.6, 1.6), M.Metal, C3(196, 120, 50))
for i = 0, 4 do
	q(V3(404 + i * 22, Y + 6.5, -202), V3(1.2, 13, 1.2), M.Metal, C3(90, 94, 98))
end
modell("WaterTower", V3(292, Y, -136), 0, V3(26, 64, 26), { fit = EXAKT })
haus(478, -128, 44, 34, 2, { y = 0.2, mat = M.Concrete, wall = C3(170, 164, 152), open = true })
modell("ArmyTruck", V3(396, Y + 0.1, -160), 30, V3(9.5, 11, 25))
modell("Pickup", V3(360, Y + 0.1, -128), 80, V3(8, 7, 19))
for i, s in { { 350, -150, 0 }, { 412, -128, 90 }, { 300, -168, 90 } } do
	container(s[1], Y + 0.1, s[2], s[3], i + 1, i == 2)
end

bereich("Dorf")
for i, s in { { -430, 90, 26, 22, 0 }, { -430, 134, 28, 22, 90 }, { -396, 160, 26, 20, 0 }, { -304, 86, 28, 22, 90 }, { -300, 130, 26, 22, 0 }, { -270, 166, 26, 20, 90 }, { -388, 96, 24, 20, 90 }, { -330, 168, 26, 22, 0 }, { -462, 164, 26, 22, 90 } } do
	dorfhaus(s[1], s[2], s[3], s[4], s[5], { wall = ({ C3(216, 204, 182), C3(204, 184, 152), C3(190, 200, 196), C3(214, 178, 150) })[i % 4 + 1], roof = i % 3 == 0 and C3(124, 74, 58) or nil })
end
q(V3(-350, Y - 0.3, 128), V3(40, 1, 46), M.Cobblestone, C3(150, 142, 130))
for _, s in { { -412, 112, -396, 112 }, { -318, 108, -318, 90 }, { -300, 150, -284, 150 }, { -444, 112, -444, 146 } } do
	mauer(s[1], s[2], s[3], s[4], 4, M.Cobblestone, C3(168, 160, 146))
end
modell("Pickup", V3(-366, Y + 0.2, 118), 30, V3(8, 7, 19))
modell("WreckCar", V3(-334, Y + 0.2, 60), 12, V3(7.6, 5, 17))

for team, b in map.bases do
	bereich("Basis " .. team)
	local s = team == "Blue" and 1 or -1
	local c = b.pos
	local col = TEAM[team]
	local function at(x, z) return V3(c.X + x * s, Y, c.Z + z) end
	q(at(0, 0) + V3(0, -0.4, 0), V3(150, 1, 190), M.Concrete, C3(146, 142, 132))
	-- Schutzwall aus Drahtkörben, zwei Tore
	for z = -92, 92, 8.4 do
		if math.abs(z + 40) > 20 then
			modell("Hesco", at(74, z), 90, V3(8.6, 8, 8))
		end
	end
	for x = -70, 66, 8.4 do
		modell("Hesco", at(x, -94), 0, V3(8.6, 8, 8))
		if math.abs(x - 20) > 14 then
			modell("Hesco", at(x, 94), 0, V3(8.6, 8, 8))
		end
	end
	for _, z in { -62, -18 } do
		q(at(74, z) + V3(0, 9, 0), V3(5, 18, 5), M.Concrete, C3(150, 146, 136))
		q(at(74, z) + V3(0, 16, 0), V3(5.3, 1.2, 5.3), M.Neon, col, { CanCollide = false })
	end
	halle(at(-34, 54).X, at(-34, 54).Z, 70, 56, 30, 90, { tor = 40, torh = 22, wall = C3(136, 138, 120), trim = C3(82, 86, 70), acc = col })
	haus(at(-40, -58).X, at(-40, -58).Z, 46, 34, 2, { y = 0.2, mat = M.Concrete, wall = C3(172, 164, 144), trim = col:Lerp(C3(120, 120, 120), 0.5), open = true })
	q(at(36, 56) + V3(0, 0.12, 0), V3(0.2, 44, 44), M.SmoothPlastic, C3(92, 94, 96), { Shape = Enum.PartType.Cylinder, CFrame = CF(at(36, 56) + V3(0, 0.1, 0)) * CFrame.Angles(0, 0, rad(90)), CanCollide = false })
	modell("ArmyTruck", at(-2, -76), 90, V3(9.5, 11, 25))
	modell("Radar", at(-62, -10), s * 90, V3(18, 25, 18))
	flagge(at(8, 4).X, at(8, 4).Z, 40, col)
	flagge(at(66, -66).X, at(66, -66).Z, 26, col)
	flagge(at(66, -14).X, at(66, -14).Z, 26, col)
	for i = 0, 3 do
		modell("Sandbags", at(52, -4 + i * 13), 90, V3(12, 4.4, 4))
		modell("Crate2", at(24 + i * 7, -82), 0, V3(5.6, 5, 5.6))
	end
end
return schluss()
