-- DUST CANYON, Teil 2: Raffinerie (C), Ölfeld, Außenposten, Basen
local STAHL, ROHR, GELB = C3(164, 162, 156), C3(188, 178, 160), C3(214, 166, 52)
local function rohr(a, b, r, col)
	local d = b - a
	q(CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, rad(90), 0), V3(d.Magnitude, r * 2, r * 2), M.Metal, col or ROHR, { Shape = Enum.PartType.Cylinder })
end
bereich("Raffinerie")
platte(98, 118, 336, 306, 0.1, M.Concrete, C3(168, 152, 130))
for _, t in { { 128, 150 }, { 128, 192 }, { 298, 270 }, { 256, 276 } } do
	modell("StorageTank", V3(t[1], Y + 0.1, t[2]), t[1] * 3, V3(34, 25, 34), { fit = EXAKT })
	grund("h", t[1], t[2], 32, 32)
end
modell("Refinery", V3(176, Y + 0.1, 262), 0, V3(28, 66, 28), { fit = EXAKT })
modell("Refinery", V3(238, Y + 0.1, 154), 90, V3(24, 52, 24), { fit = EXAKT })
grund("h", 176, 262, 28, 28)
grund("h", 238, 154, 24, 24)
halle(296, 212, 64, 50, 28, 90, { tor = 34, torh = 20, wall = C3(172, 150, 118), trim = C3(112, 78, 54) })
halle(134, 270, 48, 40, 24, 0, { tor = 24, torh = 16, wall = C3(150, 158, 160), trim = C3(86, 92, 100) })
haus(296, 150, 46, 34, 2, { y = 0.2, mat = M.Concrete, wall = C3(196, 176, 146), trim = C3(150, 128, 104), open = true, front = 0, shop = "CONTROL ROOM", sign = C3(52, 92, 120) })
-- Rohrbrücken: man läuft darunter durch
for _, z in { 176, 236 } do
	for x = 150, 270, 24 do
		for s = -1, 1, 2 do q(V3(x, Y + 8, z + s * 4), V3(1, 16, 1), M.Metal, C3(110, 90, 72)) end
		q(V3(x, Y + 15.4, z), V3(1, 0.9, 10), M.Metal, C3(110, 90, 72))
	end
	for k = -1, 1 do rohr(V3(146, Y + 17, z + k * 3), V3(274, Y + 17, z + k * 3), k == 0 and 1.4 or 0.9, k == 0 and GELB or ROHR) end
end
rohr(V3(176, Y + 17, 176), V3(176, Y + 17, 250), 1.2)
rohr(V3(238, Y + 17, 166), V3(238, Y + 17, 236), 1.2)
-- Fackel
rohr(V3(322, Y, 294), V3(322, Y + 62, 294), 1.5, C3(150, 110, 84))
do
	local p = q(V3(322, Y + 63, 294), V3(2, 2, 2), M.Neon, C3(255, 170, 70), DECO)
	local f = Instance.new("Fire", p)
	f.Size, f.Heat, f.Color = 14, 18, C3(255, 160, 60)
	local l = Instance.new("PointLight", p)
	l.Range, l.Color, l.Brightness = 40, C3(255, 170, 90), 2
end
for i = 0, 6 do
	local a = rad(i * 360 / 7 + 12)
	modell(({ "Sandbags", "Crate2", "Barrier" })[i % 3 + 1], V3(205 + math.cos(a) * 25, Y + 0.2, 205 + math.sin(a) * 24), i * 53, ({ V3(12, 4.4, 4), V3(5.6, 5, 5.6), V3(12, 4.2, 3) })[i % 3 + 1])
end
container(182, Y + 0.2, 196, 14, 4)
container(230, Y + 0.2, 218, 78, 1, true)
container(156, Y + 0.2, 218, 90, 5)
container(262, Y + 0.2, 190, 4, 6)
modell("ArmyTruck", V3(210, Y + 0.2, 142), 6, V3(9.5, 11, 25))
modell("Forklift", V3(270, Y + 0.2, 232), 130, V3(6, 9, 11))

bereich("Oelfeld")
for i, p in { { 160, -170 }, { 222, -200 }, { 286, -160 }, { 176, -254 }, { 272, -258 } } do
	modell("OilPump", V3(p[1], Y, p[2]), i * 67, V3(11, 24, 32), { fit = EXAKT })
	grund("h", p[1], p[2], 12, 24, i * 67)
end
haus(312, -214, 34, 40, 2, { y = 0.2, mat = M.Concrete, wall = C3(190, 166, 132), trim = C3(132, 106, 82), open = true })
halle(146, -212, 40, 32, 20, 90, { tor = 20, torh = 14, wall = C3(166, 122, 84), trim = C3(96, 70, 52) })
for i = 0, 5 do container(244 + (i % 2) * 11, Y, -240 + math.floor(i / 2) * 34, 0, nil, i % 3 == 0) end
modell("WreckCar", V3(206, Y, -150), 40, V3(7.4, 5.6, 16))
modell("Pickup", V3(250, Y, -140), 200, V3(7.6, 7, 18))

bereich("Aussenposten")
halle(-286, 204, 62, 54, 28, 90, { tor = 40, torh = 21, wall = C3(150, 140, 112), trim = C3(92, 82, 60) })
haus(-160, 252, 44, 36, 2, { y = 0.2, mat = M.Concrete, wall = C3(180, 158, 126), trim = C3(120, 100, 78), open = true })
haus(-156, 166, 36, 32, 1, { y = 0.2, mat = M.Concrete, wall = C3(180, 158, 126), trim = C3(120, 100, 78), open = true })
modell("Helicopter", V3(-222, Y - 0.6, 214), 30, V3(13, 16, 46), { fit = EXAKT, wrack = true, roll = 0.12 })
modell("Radar", V3(-226, Y, 276), 40, V3(18, 25, 18))
modell("Tank2", V3(-248, Y - 0.4, 154), 70, V3(13, 9.5, 27), { wrack = true })
modell("ArmyTruck", V3(-190, Y + 0.2, 180), 140, V3(9.5, 11, 25))
for i = 0, 7 do modell("Hesco", V3(-326, Y, 134 + i * 8.6), 0, V3(8, 8, 8)) end
for i = 0, 7 do modell("Hesco", V3(-134 , Y, 196 + i * 8.6), 0, V3(8, 8, 8)) end

for s = -1, 1, 2 do
	local col = s < 0 and TEAM.Blue or TEAM.Red
	bereich(s < 0 and "Basis Blau" or "Basis Rot")
	local function at(x, z) return V3(s * (846 - x), Y, z * -s) end
	platte(math.min(s * 778, s * 914), -78, math.max(s * 778, s * 914), 78, 0.1, M.Concrete, C3(172, 152, 124))
	local h = at(-36, 44)
	halle(h.X, h.Z, 56, 60, 28, 90, { tor = 38, torh = 21, wall = C3(178, 156, 120), trim = C3(108, 88, 64), acc = col })
	h = at(-40, -46)
	haus(h.X, h.Z, 44, 34, 2, { y = 0.2, mat = M.Concrete, wall = C3(192, 170, 136), trim = col:Lerp(C3(140, 120, 100), 0.5), open = true })
	modell("ArmyTruck", at(2, -70), 90, V3(9.5, 11, 25))
	modell("Radar", at(-60, 0), s * 90, V3(18, 25, 18))
	for _, z in { -24, 24 } do
		q(at(66, z) + V3(0, 9, 0), V3(6, 18, 6), M.Sandstone, C3(190, 146, 104))
		q(at(66, z) + V3(0, 16, 0), V3(6.3, 1.2, 6.3), M.Neon, col, DECO)
		flagge(at(60, z * 1.6).X, at(60, z * 1.6).Z, 26, col)
	end
	for i = 0, 5 do modell("Hesco", at(66, (i < 3 and -36 - i * 9 or 36 + (i - 3) * 9)), 0, V3(8, 8, 8)) end
	for i = 0, 3 do modell("Crate2", at(-12 + i * 7, -26), i * 20, V3(5.6, 5, 5.6)) end
end
return schluss()
