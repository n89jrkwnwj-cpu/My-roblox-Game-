-- DUST CANYON, Teil 1: Straßen, große Brücke (B) und Altstadt (A)
bereich("Strassen")
strasse(-790, 0, -58, 0, 30)
strasse(58, 0, 790, 0, 30)
for s = -1, 1, 2 do
	strasse(s * 210, -122, s * 210, -15, 22, { plain = true })
	strasse(s * 210, 15, s * 210, 122, 22, { plain = true })
end

bereich("Bruecke")
local STEEL, CON = C3(150, 70, 48), C3(176, 160, 140)
grund("r", 0, 0, 124, 44)
q(V3(0, Y - 1.35, 0), V3(132, 3, 46), M.Concrete, CON)
q(V3(0, Y + 0.12, 0), V3(132, 0.1, 30), M.Asphalt, ROAD)
for i = -2, 2 do q(V3(i * 24, Y + 0.2, 0), V3(10, 0.06, 0.6), M.SmoothPlastic, LINE, DECO) end
for s = -1, 1, 2 do
	q(V3(0, Y + 0.55, s * 18.8), V3(132, 0.9, 7.2), M.Concrete, C3(188, 174, 154))
	q(V3(0, Y + 2.2, s * 22.6), V3(132, 3.6, 0.8), M.Metal, STEEL)
	-- Fachwerkbogen über der Fahrbahn
	local last
	for i = -6, 6 do
		local x = i * 10
		local h = 34 * (1 - (i / 6) ^ 2) + 3
		local p = V3(x, Y + h, s * 23.6)
		if last then
			local d = p - last
			q(CFrame.lookAt((p + last) / 2, p), V3(2.2, 2.6, d.Magnitude + 1), M.Metal, STEEL)
		end
		last = p
		if math.abs(i) < 6 then
			q(V3(x, Y + h / 2, s * 23.6), V3(0.8, h, 0.8), M.Metal, STEEL)
		end
	end
	-- Pfeiler mit schrägen Streben bis zum Grund
	for t = -1, 1, 2 do
		q(V3(t * 42, Y - 21, s * 16), V3(7, 40, 7), M.Concrete, CON)
		q(CFrame.lookAt(V3(t * 27, Y - 11, s * 16), V3(t * 6, Y - 3, s * 16)), V3(2.2, 2.2, 42), M.Metal, STEEL)
	end
end
for i = -2, 2 do
	local h = 34 * (1 - (i / 3) ^ 2 / 4) - 4
	q(V3(i * 20, Y + math.max(20, h), 0), V3(1.4, 1.4, 47), M.Metal, STEEL)
end
q(V3(-42, Y - 21, 0), V3(4, 30, 26), M.Concrete, CON)
q(V3(42, Y - 21, 0), V3(4, 30, 26), M.Concrete, CON)
-- Deckung auf der Brücke: liegen gebliebene Wagen und Sandsäcke
modell("ArmyTruck", V3(-15, Y + 0.2, 7), 74, V3(9.5, 11, 25))
modell("WreckCar", V3(20, Y + 0.2, -6), 118, V3(7.4, 5.6, 16))
modell("Bus", V3(38, Y + 0.2, 8), 96, V3(10, 12, 38))
modell("WreckCar", V3(-40, Y + 0.2, -8), 20, V3(7.4, 5.6, 16))
for _, b in { { -28, -9, 90 }, { 4, 10, 90 }, { 8, -12, 90 }, { -4, -4, 0 }, { 52, -9, 90 }, { -54, 9, 90 } } do
	modell("Sandbags", V3(b[1], Y + 0.15, b[2]), b[3], V3(12, 4.4, 4))
end
for _, b in { { -14, -18 }, { 16, 18 }, { 30, -18.5 }, { -34, 18.5 } } do
	modell("Crate2", V3(b[1], Y + 1, b[2]), b[1] * 9, V3(5.6, 5, 5.6))
end

bereich("Altstadt")
local LEHM = { C3(206, 170, 124), C3(190, 148, 104), C3(216, 186, 146), C3(182, 136, 96), C3(222, 200, 166) }
local HOLZ = C3(104, 76, 52)
local function lehm(x, z, w, d, fl, i, o)
	o = o or {}
	o.mat, o.wall, o.trim, o.tmat, o.frame, o.y = M.Plaster, LEHM[i], LEHM[i]:Lerp(HOLZ, 0.35), M.Sandstone, HOLZ, 0.3
	if o.open == nil then o.open = true end
	haus(x, z, w, d, fl, o)
	-- Balkenköpfe unter dem Dach
	for k = 0, math.floor(w / 6) do
		for s = -1, 1, 2 do
			q(V3(x - w / 2 + 2 + k * 6, Y + fl * 13 - 1.4, z + s * (d / 2 + 0.6)), V3(0.8, 0.8, 2.4), M.Wood, HOLZ, DECO)
		end
	end
end
lehm(-300, -272, 48, 38, 2, 1)
lehm(-240, -276, 40, 34, 3, 3, { shop = "CARAVAN HOTEL", front = 2, sign = C3(150, 70, 40) })
lehm(-182, -278, 44, 34, 2, 4)
lehm(-126, -270, 40, 40, 2, 2)
lehm(-308, -216, 36, 46, 2, 5)
lehm(-306, -154, 40, 40, 3, 2, { shop = "SPICE HOUSE", front = 3, sign = C3(170, 90, 30) })
lehm(-122, -214, 34, 44, 3, 1)
lehm(-126, -154, 38, 38, 2, 5, { shop = "TEA ROOM", front = 1, sign = C3(60, 110, 96) })
lehm(-256, -142, 34, 30, 1, 3)
lehm(-166, -142, 30, 28, 1, 4)
-- Marktplatz mit Ständen unter Stoffdächern
platte(-262, -248, -150, -164, 0.25, M.Cobblestone, C3(186, 156, 118))
modell("Fountain", V3(-205, Y + 0.25, -205), 0, V3(20, 13, 20), { fit = EXAKT })
local TUCH = { C3(170, 58, 44), C3(222, 178, 92), C3(52, 104, 120), C3(226, 214, 190) }
for i, s in { { -246, -232, 0 }, { -224, -240, 0 }, { -180, -238, 0 }, { -160, -216, 90 }, { -164, -186, 90 }, { -190, -172, 0 }, { -228, -172, 0 }, { -252, -196, 90 } } do
	local b = CF(s[1], Y + 0.25, s[2]) * CFrame.Angles(0, rad(s[3]), 0)
	for a = -1, 1, 2 do
		for c = -1, 1, 2 do q(b * CF(a * 5.4, 4.4, c * 3.4), V3(0.5, 8.8, 0.5), M.Wood, HOLZ) end
	end
	q(b * CF(0, 9, 0) * CFrame.Angles(rad(7), 0, 0), V3(12.6, 0.25, 9), M.SmoothPlastic, TUCH[i % 4 + 1], { CanCollide = false })
	q(b * CF(0, 1.7, 0), V3(10, 3.4, 3.2), M.WoodPlanks, C3(134, 98, 66))
	for k = -1, 1 do q(b * CF(k * 3, 3.8, 0), V3(2.4, 0.9, 2.4), M.SmoothPlastic, TUCH[(i + k) % 4 + 1], DECO) end
end
-- Stoffbahnen zwischen den Häusern
for i, s in { { -270, -246, 24 }, { -150, -252, 24 }, { -282, -186, 30 }, { -146, -184, 22 } } do
	q(CF(s[1], Y + 15, s[2]) * CFrame.Angles(0, rad(i * 50), rad(6)), V3(s[3], 0.2, 7), M.SmoothPlastic, TUCH[i], { CanCollide = false })
end
-- Stadtmauer mit offenen Toren
for _, w in { { -340, -308, -340, -230 }, { -340, -200, -340, -118 }, { -340, -308, -120, -308 }, { -340, -116, -232, -116 }, { -190, -116, -100, -116 } } do
	mauer(w[1], w[2], w[3], w[4], 11, M.Sandstone, C3(196, 152, 108))
end
for _, t in { { -340, -196 }, { -340, -234 }, { -230, -116 }, { -192, -116 } } do
	q(V3(t[1], Y + 9, t[2]), V3(7, 18, 7), M.Sandstone, C3(186, 142, 100))
	q(V3(t[1], Y + 18.6, t[2]), V3(8.6, 1.4, 8.6), M.Sandstone, C3(206, 168, 124))
end
modell("Pickup", V3(-216, Y + 0.3, -152), 12, V3(7.6, 7, 18))
modell("WreckCar", V3(-272, Y + 0.3, -180), 70, V3(7.4, 5.6, 16))
modell("Van", V3(-150, Y + 0.3, -246), 100, V3(8, 9, 18))
for i = 0, 5 do
	modell("Crate2", V3(-270 + i * 24, Y + 0.3, -256 + (i % 3) * 5), i * 31, V3(5.2, 4.6, 5.2))
end
return schluss()
