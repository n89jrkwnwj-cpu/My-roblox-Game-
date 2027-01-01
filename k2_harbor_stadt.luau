-- PORT MERIDIAN, Teil 1: Straßennetz und Innenstadt mit Punkt B
bereich("Strassen")
strasse(-815, -30, 815, -30, 32)
strasse(-350, -100, -350, -46, 24)
strasse(-350, -14, -350, 100, 24)
strasse(-226, 210, 520, 210, 26)
strasse(390, -100, 390, -46, 24)
strasse(390, -14, 390, 64, 24)
for _, x in { -190, -64, 64, 190 } do
	strasse(x, -150, x, -46, 26)
	strasse(x, -14, x, 197, 26)
end
strasse(-203, -150, 203, -150, 26, { lift = 0.02 })
strasse(-203, 90, 203, 90, 26, { lift = 0.02 })
-- Zebrastreifen an der Hauptstraße
for _, x in { -190, -64, 64, 190 } do
	for _, z in { -51, -9 } do
		for i = -4, 4 do
			q(V3(x + i * 2.7, Y + 0.2, z), V3(1.3, 0.06, 6), M.SmoothPlastic, LINE, DECO)
		end
	end
end
-- Häuserblöcke: Gehweg als Platte
bereich("Gehwege")
local X = { { -177, -77 }, { -51, 51 }, { 77, 177 } }
local Z = { { -137, -46 }, { -14, 77 }, { 103, 197 } }
for i, a in X do
	for k, b in Z do
		if not (i == 2 and k == 2) then
			platte(a[1], b[1], a[2], b[2], 0.75)
		end
	end
end
platte(-51, -14, 51, 77, 0.75, M.Cobblestone, C3(150, 142, 130)) -- Stadtplatz

bereich("Stadt Nord")
haus(-150, -92, 46, 62, 4, { mat = M.Brick, wall = C3(146, 88, 70), shop = "HOTEL MERIDIAN", front = 0, open = true, sign = C3(34, 70, 110) })
haus(-101, -92, 40, 62, 6, { mat = M.Concrete, wall = C3(166, 166, 164), trim = C3(120, 124, 130), front = 2, shop = "PHARMACY", sign = C3(48, 120, 78) })
haus(-26, -96, 42, 56, 5, { mat = M.Plaster, wall = C3(212, 190, 152), open = true, front = 2, shop = "GRAND CAFE", sign = C3(150, 56, 44) })
haus(26, -90, 44, 68, 8, { mat = M.Concrete, wall = C3(120, 130, 140), trim = C3(88, 96, 106), glas = C3(56, 84, 102) })
haus(104, -92, 42, 62, 3, { mat = M.Brick, wall = C3(168, 120, 92), open = true, front = 2, shop = "MARKET", sign = C3(196, 120, 40) })
haus(153, -92, 40, 62, 5, { mat = M.Plaster, wall = C3(178, 192, 190), front = 2, shop = "BAKERY", sign = C3(170, 84, 50) })

bereich("Stadt Mitte")
haus(-146, 10, 50, 40, 3, { mat = M.Plaster, wall = C3(204, 172, 146), open = true, front = 0, shop = "POST OFFICE", sign = C3(196, 156, 40) })
haus(-104, 54, 44, 38, 4, { mat = M.Brick, wall = C3(132, 82, 66), open = true, front = 3 })
haus(-153, 55, 38, 36, 2, { mat = M.Concrete, wall = C3(174, 170, 160), front = 1, shop = "GARAGE", sign = C3(60, 70, 84) })
haus(146, 10, 50, 40, 4, { mat = M.Brick, wall = C3(158, 100, 78), open = true, front = 0, shop = "CITY BANK", sign = C3(40, 76, 60) })
haus(104, 54, 44, 38, 3, { mat = M.Plaster, wall = C3(196, 200, 188), open = true, front = 1 })
haus(153, 55, 38, 36, 5, { mat = M.Concrete, wall = C3(150, 146, 140), trim = C3(100, 104, 110) })

bereich("Stadt Sued")
haus(-146, 150, 52, 74, 5, { mat = M.Concrete, wall = C3(188, 182, 170), front = 0, shop = "TRANSIT", sign = C3(46, 92, 140) })
haus(-98, 135, 32, 44, 3, { mat = M.Plaster, wall = C3(216, 196, 160), open = true })
haus(0, 158, 78, 58, 3, { mat = M.Brick, wall = C3(150, 96, 76), open = true, front = 0, shop = "FISH MARKET", sign = C3(38, 110, 130) })
haus(100, 150, 36, 74, 6, { mat = M.Concrete, wall = C3(136, 146, 152), trim = C3(96, 104, 112), glas = C3(58, 86, 100) })
haus(148, 150, 46, 60, 4, { mat = M.Plaster, wall = C3(206, 184, 150), open = true, front = 0, shop = "HARBOR INN", sign = C3(130, 50, 60) })

bereich("Strassenmoebel")
modell("Fountain", V3(0, Y + 0.7, 30), 0, V3(24, 17, 24), { fit = EXAKT })
for i = 0, 7 do
	local a = rad(i * 45 + 22)
	modell(i % 2 == 0 and "Sandbags" or "Barrier", V3(math.cos(a) * 31, Y + 0.7, 30 + math.sin(a) * 31), -i * 45 + 68, i % 2 == 0 and V3(12, 4.4, 4) or V3(11, 4.2, 3))
end
for _, x in { -190, -64, 64, 190 } do
	for _, z in { -120, -80, 10, 60, 120, 165 } do
		local s = (z // 1) % 40 == 0 and 1 or -1
		laterne(x + s * 14.8, z, s * 90)
	end
end
local cars = { "Sedan", "Pickup", "Van", "WreckCar", "Sedan", "WreckCar" }
local DIM = { Sedan = V3(7.4, 5.4, 17), Pickup = V3(8, 7, 19), Van = V3(8, 9, 19), WreckCar = V3(7.6, 5, 17) }
for i, s in {
	{ -180, -112, 4 }, { -180, -70, -3 }, { -200, 30, 2 }, { -181, 128, 186 }, { -55, -118, 0 }, { -72, -74, 178 }, { -54, 116, 12 }, { -73, 160, 180 }, { 55, -100, 176 }, { 73, -68, 0 }, { 56, 24, 22 },
	{ 73, 126, 180 }, { 180, -96, 178 }, { 199, 44, 0 }, { 181, 150, 6 }, { -120, -158, 92 }, { 20, -141, 88 }, { 130, -158, 90 }, { -20, 98, 84 }, { 120, 82, 92 }, { -130, -22, 95 }, { -30, -38, 80 }, { 110, -20, 96 }, { 30, -22, 60 },
} do
	local n = cars[(i - 1) % #cars + 1]
	modell(n, V3(s[1], Y + 0.15, s[2]), s[3], DIM[n], i % 3 == 0 and n == "Sedan" and { tint = Color3.fromHSV(rng:NextNumber(), 0.4, 0.8) } or nil)
end
modell("Bus", V3(-12, Y + 0.15, -36), 74, V3(10.5, 12, 42))
modell("Bus", V3(150, Y + 0.15, 212), 96, V3(10.5, 12, 42))
for _, s in { { -130, -60, 0 }, { -60, 40, 90 }, { 62, 70, 90 }, { 128, -58, 0 }, { -84, 190, 0 }, { 48, 192, 0 } } do
	modell("Dumpster", V3(s[1], Y + 0.7, s[2]), s[3], V3(9, 6, 6))
end
for _, s in { { -230, -40, 90 }, { 230, -20, 90 }, { -100, -34, 30 }, { 96, -28, -28 }, { -64, 20, 0 }, { 66, 50, 0 } } do
	modell("Barrier", V3(s[1], Y + 0.1, s[2]), s[3], V3(12, 4.2, 3))
end
return schluss()
