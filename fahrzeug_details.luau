-- Anbauteile für die vier Fahrzeuge: Lampen, Antennen, Kanister, Seilwinde, Kettenschürzen, Raketenbehälter ...
-- Läuft nach fahrzeuge.luau, mehrfach ausführbar. Höhen (y) zählen ab dem Boden, vorn ist -Z.
-- Namen steuern, was sich im Spiel bewegt: "turret" dreht mit dem Turm, "gun with shield" / "nose gun" mit dem Geschütz,
-- "main rotor" mit dem Rotor. "Lampe" vorn, "Bremse" hinten, "Team" in Teamfarbe, "Antenne" federt, "Blinker" blinkt.
local V3, CF, C3, rad = Vector3.new, CFrame.new, Color3.fromRGB, math.rad
local M = Enum.Material
local F = game.ReplicatedStorage.Models.Fahrzeuge
local m, ride, n
local STEEL, DARK, RUST, TAN = C3(74, 78, 78), C3(34, 36, 37), C3(92, 70, 54), C3(168, 150, 112)
local function start(name, h)
	m, ride = F[name], h
	for _, d in m:GetChildren() do
		if d:GetAttribute("Detail") then
			d:Destroy()
		end
	end
end
local function p(name, x, y, z, sx, sy, sz, mat, col, rot, o)
	local d = Instance.new("Part")
	d.Name, d.Size, d.Material, d.Color = name, V3(sx, sy, sz), mat, col
	d.TopSurface, d.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	d.CFrame = CF(x, y - ride, z) * (rot or CF())
	d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
	d.CastShadow = sx * sy + sy * sz + sx * sz > 4
	for k, v in o or {} do
		d[k] = v
	end
	d:SetAttribute("Detail", true)
	d.Parent = m
	n += 1
	return d
end
n = 0
-- Rohr oder Scheibe: Länge l entlang der Achse "x", "y" oder "z"
local AX = { x = CF(), y = CFrame.Angles(0, 0, rad(90)), z = CFrame.Angles(0, rad(90), 0) }
local function rohr(name, x, y, z, l, d, ax, mat, col, rot)
	return p(name, x, y, z, l, d, d, mat, col, (rot or CF()) * AX[ax], { Shape = Enum.PartType.Cylinder })
end
local function lampe(x, y, z, d, hell)
	rohr("Lampenring", x, y, z + 0.12, 0.3, d + 0.3, "z", M.Metal, DARK)
	local l = rohr("Lampe", x, y, z, 0.24, d, "z", M.Glass, C3(255, 244, 214))
	if hell then
		local a = Instance.new("Attachment", l)
		a.Name = "Kegel"
		a.WorldCFrame = CF(l.Position) * CFrame.Angles(rad(-7), 0, 0)
		local s = Instance.new("SpotLight", a)
		s.Face, s.Angle, s.Range, s.Brightness, s.Color, s.Shadows, s.Enabled = Enum.NormalId.Front, 62, 60, 2.6, C3(255, 238, 205), false, false
	end
end
local function bremse(x, y, z, w, h)
	p("Rahmen", x, y, z - 0.05, w + 0.2, h + 0.2, 0.2, M.Metal, DARK)
	p("Bremse", x, y, z + 0.06, w, h, 0.16, M.SmoothPlastic, C3(120, 24, 20))
end
-- Antenne mit Wimpel: federt um ihren Fuß
local function antenne(name, x, y, z, h, flag)
	local fuss = V3(x, y - ride, z)
	rohr(name .. "sockel", x, y + 0.2, z, 0.5, 0.4, "y", M.Metal, DARK)
	local a = rohr(name, x, y + h / 2, z, h, 0.1, "y", M.Metal, DARK)
	a:SetAttribute("Fuss", fuss)
	if flag then
		local w = p(name .. " Team", x, y + h - 0.7, z + 1.05, 0.06, 1.1, 2, M.SmoothPlastic, C3(104, 106, 88))
		w:SetAttribute("Fuss", fuss)
	end
end
local function nummer(name, x, y, z, w, h, side, t, yaw)
	-- side: 1 rechts, -1 links
	local d = p(name, x, y, z, 0.08, h, w, M.SmoothPlastic, C3(104, 106, 88), CFrame.Angles(0, rad(yaw or 0), 0))
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = side > 0 and Enum.NormalId.Right or Enum.NormalId.Left, Enum.SurfaceGuiSizingMode.PixelsPerStud, 40, 1, 160
	local l = Instance.new("TextLabel", g)
	l.Size, l.BackgroundTransparency, l.Text, l.TextScaled, l.TextColor3 = UDim2.fromScale(1, 1), 1, t, true, C3(250, 248, 240)
	l.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
	g.Parent = d
	return d
end
local function kanister(x, y, z, col, rot)
	p("Kanister", x, y, z, 1.5, 1.9, 0.75, M.Metal, col, rot)
	p("Kanister", x, y + 1.02, z, 0.9, 0.14, 0.3, M.Metal, DARK, rot)
	p("Kanister", x, y, z, 1.2, 0.2, 0.82, M.Metal, col:Lerp(Color3.new(), 0.3), rot)
end
local function auspuff(x, y, z)
	local d = rohr("Auspuff", x, y, z, 1.4, 0.45, "z", M.Metal, C3(66, 52, 44))
	local a = Instance.new("Attachment", d)
	a.Name = "Abgas"
	a.WorldCFrame = CF(x, y - ride, z + 0.75) * CFrame.Angles(rad(70), 0, 0)
end
local function spiegel(x, y, z)
	local s = math.sign(x)
	p("Spiegelarm", x - s * 0.35, y - 0.25, z, 0.8, 0.12, 0.12, M.Metal, DARK)
	p("Spiegel", x, y, z, 0.55, 1, 0.22, M.Metal, DARK)
	p("Spiegelglas", x, y, z + 0.12, 0.42, 0.84, 0.04, M.Glass, C3(150, 170, 180), nil, { Reflectance = 0.35 })
end

-- gefüllter Sack: Ellipsoid statt Rolle
local function sack(x, y, z, sx, sy, sz, col, rot)
	local d = p("Sandsack", x, y, z, sx, sy, sz, M.Plaster, col, rot)
	local s = Instance.new("SpecialMesh")
	s.MeshType = Enum.MeshType.Sphere
	s.Parent = d
	p("Naht", x, y, z, sx * 0.3, sy * 0.16, sz * 1.01, M.Plaster, col:Lerp(Color3.new(), 0.35), rot)
end
local function gitter(name, x, y, z, w, l, k, col)
	-- Lüftungsgitter: Rahmen, dunkler Schacht, schräge Lamellen
	p(name, x, y, z, w, 0.14, l, M.Metal, col)
	p(name, x, y + 0.05, z, w - 0.3, 0.1, l - 0.3, M.Metal, C3(18, 19, 19))
	for i = 1, k do
		p(name, x, y + 0.12, z - l / 2 + 0.15 + (l - 0.3) * (i - 0.5) / k, w - 0.3, 0.05, (l - 0.3) / k * 0.62, M.Metal, col:Lerp(Color3.new(), 0.15), CFrame.Angles(rad(24), 0, 0))
	end
end

---------------------------------------------------------------- Jeep
start("Jeep", 2.7)
for s = -1, 1, 2 do
	lampe(s * 2.3, 4.55, -6.3, 0.95, true)
	-- Blinker, Haubenriegel, Türgriff, Abschleppösen, Scheibenrahmen
	p("Blinkglas", s * 3.05, 4.55, -6.12, 0.4, 0.3, 0.2, M.Glass, C3(226, 128, 40))
	p("Riegel", s * 2.72, 5.55, -3.6, 0.14, 0.4, 0.22, M.Metal, DARK)
	rohr("Oese", s * 1.9, 3, -6.52, 0.5, 0.34, "x", M.Metal, STEEL)
	p("Scheibenrahmen", s * 2.62, 7.05, -2.42, 0.2, 1.95, 0.2, M.Metal, C3(70, 86, 60), CFrame.Angles(rad(12), 0, 0))
	p("Scheibe", s * 1.3, 7.05, -2.42, 2.4, 1.6, 0.06, M.Glass, C3(150, 176, 184), CFrame.Angles(rad(12), 0, 0), { Transparency = 0.72, Reflectance = 0.12 })
	p("Wischer", s * 1.1, 6.45, -2.42, 1.3, 0.06, 0.08, M.Metal, DARK, CFrame.Angles(rad(12), 0, rad(s * 14)))
	bremse(s * 3, 4.6, 6.2, 0.5, 0.9)
	spiegel(s * 3.95, 6.9, -2.1)
	nummer("Team Schild", s * 3.42, 3.85, 0.35, 1.9, 0.95, s, "07")
	p("Schmutzfaenger", s * 3.1, 1.95, 5.95, 1.3, 1, 0.12, M.Rubber, DARK)
	rohr("Trittrohr", s * 3.75, 2.05, 0, 4.6, 0.32, "z", M.Metal, DARK)
end
-- Lampenleiste auf dem Überrollbügel
p("Leiste", 0, 10.15, -0.9, 5.4, 0.22, 0.4, M.Metal, DARK)
for i = -1.5, 1.5 do
	lampe(i * 1.3, 10.55, -1.15, 0.75, false)
end
p("Scheibenrahmen", 0, 7.98, -2.22, 5.4, 0.2, 0.2, M.Metal, C3(70, 86, 60))
p("Scheibenrahmen", 0, 6.16, -2.6, 5.4, 0.2, 0.2, M.Metal, C3(70, 86, 60))
p("Scheibenrahmen", 0, 7.05, -2.42, 0.14, 1.8, 0.14, M.Metal, C3(70, 86, 60), CFrame.Angles(rad(12), 0, 0))
-- Seilwinde
p("Winde", 0, 2.75, -6.75, 2.6, 0.9, 0.7, M.Metal, STEEL)
rohr("Winde", 0, 2.8, -7.05, 1.7, 0.62, "x", M.Metal, C3(150, 146, 138))
p("Haken", 0, 2.35, -7.2, 0.22, 0.36, 0.2, M.Metal, C3(196, 60, 44))
-- Heck: Kanister, Plane, Auspuff
p("Halter", 0, 3.3, 6.65, 3.6, 0.16, 1, M.Metal, DARK)
kanister(-0.9, 4.35, 6.65, C3(86, 98, 66))
kanister(0.9, 4.35, 6.65, C3(104, 96, 62))
rohr("Plane", 0, 6.45, 5.75, 5.2, 0.85, "x", M.Plaster, TAN)
for s = -1, 1, 2 do
	rohr("Gurt", s * 1.6, 6.45, 5.75, 0.24, 0.92, "x", M.Plaster, DARK)
end
auspuff(2.1, 1.9, 6)
antenne("Antenne", -3.25, 6, 5.5, 6.5, true)
-- Schaufel an der Seite
p("Schaufel", 3.86, 5, 3.6, 0.14, 0.22, 3.2, M.Wood, C3(128, 96, 62))
p("Schaufel", 3.84, 5, 1.7, 0.12, 0.85, 1, M.Metal, STEEL)

---------------------------------------------------------------- Geschützwagen
start("Gun", 3.2)
for s = -1, 1, 2 do
	lampe(s * 2.7, 4.75, -8, 0.95, true)
	bremse(s * 3.2, 4.7, 8.28, 0.6, 1)
	spiegel(s * 4.3, 7.3, -3)
	nummer("Team Schild", s * 3.55, 5.05, -0.75, 2.3, 1.15, s, "21")
	p("Tuergriff", s * 3.45, 5.95, 0.5, 0.12, 0.14, 0.6, M.Metal, DARK)
	p("Trittbrett", s * 3.95, 2.35, 0, 0.9, 0.16, 5, M.DiamondPlate, DARK)
	p("Schmutzfaenger", s * 3.3, 2.1, 7.5, 1.8, 1.2, 0.12, M.Rubber, DARK)
	-- Sandsäcke auf der Bordwand, zwei Lagen, leicht verdreht
	for i = 0, 3 do
		sack(s * 3.42, 6.62, 2.7 + i * 1.42, 1.3, 0.8, 1.62, i % 2 == 0 and TAN or C3(150, 134, 100), CFrame.Angles(0, rad((i * 37 % 19) - 9), rad(s * 4)))
	end
	for i = 0, 2 do
		sack(s * 3.36, 7.22, 3.4 + i * 1.42, 1.2, 0.74, 1.55, i % 2 == 0 and C3(158, 141, 106) or C3(142, 127, 95), CFrame.Angles(0, rad((i * 53 % 21) - 10), rad(-s * 5)))
	end
	-- Rammschutz
	rohr("Buegel", s * 1.7, 4.6, -8.6, 2.7, 0.3, "y", M.Metal, DARK)
	for i = 0, 1 do
		rohr("Buegel", s * 1.7, 3.7 + i * 0.75, -8.25, 0.75, 0.24, "z", M.Metal, DARK) -- Halter zur Stoßstange
	end
	p("Abschlepphaken", s * 2.6, 3.85, -8.18, 0.28, 0.36, 0.5, M.Metal, C3(196, 60, 44))
end
rohr("Buegel", 0, 5.9, -8.6, 3.7, 0.3, "x", M.Metal, DARK)
rohr("Buegel", 0, 4.7, -8.6, 3.4, 0.26, "x", M.Metal, DARK)
p("Leiste", 0, 8.45, -2, 5, 0.2, 0.4, M.Metal, DARK)
for i = -1.5, 1.5 do
	lampe(i * 1.2, 8.8, -2.2, 0.7, false)
end
rohr("Luke", 1.2, 8.38, 0, 0.16, 1.9, "y", M.Metal, C3(78, 80, 62))
-- Ersatzrad am Heck
local rad0 = m:FindFirstChild("back left wheel")
if rad0 then
	local w = rad0:Clone()
	w.Name = "Reserve"
	w.Size *= 0.82
	w.CanQuery = false
	w.CFrame = CF(0, 5 - ride, 9.1) * CFrame.Angles(0, rad(90), 0) * rad0.CFrame.Rotation
	w:SetAttribute("Detail", true)
	w.Parent = m
	n += 1
end
p("Munitionskiste", -2.2, 4.75, 2.8, 1.5, 1.2, 1.1, M.Metal, C3(74, 84, 56))
p("Munitionskiste", -2.2, 5.4, 2.8, 1.56, 0.16, 1.16, M.Metal, C3(96, 106, 72))
kanister(2.2, 5.05, 2.0, C3(104, 96, 62))
kanister(0.55, 5.05, 2.0, C3(86, 98, 66))
-- Haube: Lüfter und Halteriemen, Scheibenwischer sitzt schon am Modell
gitter("Haube", 0, 6.16, -5.1, 2.6, 1.3, 5, C3(92, 88, 62))
for s = -1, 1, 2 do
	p("Haubenriegel", s * 2.7, 5.86, -6.9, 0.3, 0.16, 0.5, M.Metal, DARK)
end
p("Gurtkasten", -2.2, 4.75, 5.6, 1.5, 1.2, 1.1, M.Metal, C3(74, 84, 56))
p("Gurtkasten", -2.2, 5.4, 5.6, 1.56, 0.16, 1.16, M.Metal, C3(96, 106, 72))
antenne("Antenne", -3.4, 6.3, 1.9, 7, true)
antenne("Antenne", 3.4, 6.3, 1.9, 5)
auspuff(-2.4, 2.1, 7.8)

---------------------------------------------------------------- Panzer
local Kette = require(game.ReplicatedStorage.Shared.Kette:Clone())
start("Tank", 3.6)
for s = -1, 1, 2 do
	lampe(s * 4.6, 5.5, -8.3, 0.8, true)
	bremse(s * 4.4, 4.6, 9.4, 0.8, 0.5)
	-- Kettenschürzen, hinten links fehlt eine
	for i = 0, 5 do
		if not (s < 0 and i == 4) then
			p("Schuerze", s * 6.1, 4.35, -6.1 + i * 2.42, 0.16, 1.9, 2.3, M.Metal, i % 2 == 0 and C3(98, 100, 70) or C3(88, 90, 62), CFrame.Angles(0, 0, rad(s * 3)))
			p("Bolzen", s * 6.2, 5.05, -6.1 + i * 2.42, 0.12, 0.2, 1.6, M.Metal, DARK)
		end
	end
	-- Staukisten und Abschleppseil
	p("Staukiste", s * 5, 6.7, 3.2, 1.5, 1, 3.4, M.Metal, C3(104, 104, 72))
	p("Staukiste", s * 5, 7.24, 3.2, 1.6, 0.12, 3.5, M.Metal, C3(118, 118, 84))
	for i = -1, 1, 2 do
		p("Riegel", s * 5.8, 6.95, 3.2 + i, 0.12, 0.4, 0.3, M.Metal, DARK)
	end
	auspuff(s * 2.4, 5.35, 9.5)
	p("Hitzeblech", s * 2.4, 5.35, 9.2, 1.1, 0.9, 0.3, M.Metal, C3(74, 58, 48))
	-- Motordeck mit Lüftungsgittern
	gitter("Motordeck", s * 1.65, 6.22, 7.2, 2.7, 3, 8, C3(104, 104, 72))
	-- Kette: Glieder laufen im Spiel um
	for i = 0, Kette.n - 1 do
		local g = p("Glied", 0, 0, 0, 2.62, 0.16, 0.86, M.Metal, i % 2 == 0 and C3(58, 54, 50) or C3(48, 46, 43), nil, { CastShadow = false })
		g.CFrame = Kette.at(i / Kette.n * Kette.length, s * Kette.x, ride)
		g:SetAttribute("Nr", i)
		g:SetAttribute("Seite", s)
	end
	-- Winkelspiegel vor den Luken, Hebeösen
	for i = -1, 1 do
		p("turret Spiegel", s * 1.45 + i * 0.62, 9.22, -0.95 + math.abs(i) * 0.22, 0.42, 0.34, 0.3, M.Metal, C3(70, 74, 58), CFrame.Angles(0, rad(-i * 22), 0))
		p("turret Spiegelglas", s * 1.45 + i * 0.62, 9.26, -1.11 + math.abs(i) * 0.22, 0.32, 0.18, 0.04, M.Glass, C3(84, 128, 140), CFrame.Angles(0, rad(-i * 22), 0), { Reflectance = 0.3 })
	end
	rohr("turret Oese", s * 2.3, 9.12, 2.4, 0.5, 0.36, "x", M.Metal, DARK)
	-- Nebelwerfer am Turm
	for i = 0, 2 do
		rohr("turret Nebel", s * (2.75 + i * 0.42), 8.05 + i * 0.12, -1.5 + i * 0.5, 1.3, 0.42, "z", M.Metal, STEEL, CFrame.Angles(rad(28), rad(-s * (14 + i * 12)), 0))
	end
	nummer("Team Schild", s * 6.24, 4.25, -3.68, 1.9, 1.05, s, "104")
end
p("Abschleppseil", 3.6, 6.35, -1.6, 0.22, 0.22, 4.2, M.Metal, C3(120, 112, 100), CFrame.Angles(0, rad(8), 0))
-- Zieloptik neben dem Rohr, Heckkiste, Teamnummer hinten
p("turret Optik", 1.75, 8.95, -2.15, 0.95, 0.85, 1.1, M.Metal, C3(78, 80, 58))
p("turret Optikglas", 1.75, 8.98, -2.72, 0.68, 0.52, 0.06, M.Glass, C3(120, 52, 44), nil, { Reflectance = 0.25 })
p("turret Optikdach", 1.75, 9.42, -2.25, 1.1, 0.1, 1.4, M.Metal, C3(66, 68, 50))
-- Ersatz-Kettenglieder auf dem Bug
for i = -2, 2 do
	p("Kettenglied", i * 1.02, 5.95, -5.5, 0.9, 0.36, 1.3, M.Metal, C3(74, 64, 56), CFrame.Angles(rad(-31), 0, 0))
end
rohr("turret Rolle", 0, 9.3, 7.9, 4.6, 0.95, "x", M.Plaster, TAN)
for s = -1, 1, 2 do
	rohr("turret Gurt", s * 1.5, 9.3, 7.9, 0.24, 1.02, "x", M.Plaster, DARK)
end
rohr("turret Funk", -2, 11, 4.6, 6.6, 0.1, "y", M.Metal, DARK)
p("turret Team Wimpel", -2, 13.6, 5.7, 0.06, 1.2, 2.2, M.SmoothPlastic, C3(104, 106, 88))
rohr("turret Funk", 2, 10, 4.6, 4.6, 0.1, "y", M.Metal, DARK)

---------------------------------------------------------------- Helikopter
start("Heli", 4)
for s = -1, 1, 2 do
	-- Stummelflügel mit Raketenbehälter
	p("Fluegel", s * 5.4, 6, 5, 3.4, 0.36, 2.2, M.Metal, C3(82, 90, 66), CFrame.Angles(0, 0, rad(-s * 5)))
	p("Halterung", s * 6.6, 5.5, 5, 0.4, 0.9, 1.6, M.Metal, STEEL)
	rohr("Behaelter", s * 6.6, 4.3, 4.6, 5.2, 1.9, "z", M.Metal, C3(88, 94, 72))
	rohr("Behaelterring", s * 6.6, 4.3, 2.15, 0.4, 2.04, "z", M.Metal, DARK)
	for i = 0, 6 do
		local a = i * math.pi / 3
		local r = i == 6 and 0 or 0.62
		rohr("Rakete", s * 6.6 + math.cos(a) * r, 4.3 + math.sin(a) * r, 1.98, 0.14, 0.44, "z", M.Metal, i % 2 == 0 and C3(176, 70, 46) or C3(20, 20, 20))
	end
	p("Blinker", s * 7.2, 6, 5, 0.3, 0.3, 0.6, M.Neon, s < 0 and C3(255, 50, 40) or C3(60, 255, 110))
	nummer("Team Schild", s * 3.72, 7, 6.3, 2.4, 1.3, s, "55", s * 17)
	-- Triebwerk: Abgasrohr nach hinten, dunkler Einlass
	rohr("Abgasrohr", s * 3, 12.1, 3.1, 1.7, 1.25, "z", M.Metal, C3(78, 70, 62), CFrame.Angles(0, rad(s * 14), 0))
	rohr("Abgasrohr", s * 3.24, 12.1, 3.98, 0.1, 0.98, "z", M.Metal, C3(14, 14, 14), CFrame.Angles(0, rad(s * 14), 0))
	-- Trittstufe unter der Tür, Fanghaken und Leitungen am Rumpf
	p("Stufe", s * 4.75, 3.1, 0, 0.7, 0.14, 4.4, M.DiamondPlate, DARK)
	p("Stufenhalter", s * 4.45, 3.35, 1.6, 0.5, 0.5, 0.14, M.Metal, DARK)
	p("Stufenhalter", s * 4.45, 3.35, -1.6, 0.5, 0.5, 0.14, M.Metal, DARK)
	p("Hoehenflosse", s * 2.7, 8.2, 12, 3.6, 0.22, 1.7, M.Metal, C3(82, 90, 66))
	p("Hoehenflosse Team", s * 4.55, 8.2, 12, 0.16, 1.3, 1.8, M.Metal, C3(104, 106, 88))
	rohr("Griff", s * 4.55, 8.6, 0, 5.4, 0.16, "z", M.Metal, DARK)
end
p("Blinker", 0, 14.16, 14.9, 0.22, 0.24, 0.34, M.Neon, C3(255, 255, 255))
-- Drahtschneider über der Kanzel, Wärmebildkugel unter dem Bug
p("Drahtschneider", 0, 10.45, -8.6, 0.1, 0.35, 1.7, M.Metal, DARK, CFrame.Angles(rad(32), 0, 0))
p("Optik", 1.5, 2.35, -10.2, 1.3, 1.3, 1.3, M.Metal, STEEL, nil, { Shape = Enum.PartType.Ball })
rohr("Optikglas", 1.5, 2.3, -10.82, 0.12, 0.6, "z", M.Glass, C3(90, 40, 60))
p("Blinker", 0, 2, 2, 0.6, 0.35, 0.6, M.Neon, C3(255, 50, 40))
lampe(0, 3.6, -13.2, 0.8, true)
-- Bugkanone, dreht sich mit dem Ziel
p("nose gun", 0, 2.4, -11, 1.5, 1.4, 1.5, M.Metal, STEEL, nil, { Shape = Enum.PartType.Ball })
p("nose gun", 0, 2.4, -11.6, 0.8, 0.8, 1.6, M.Metal, DARK)
for i = 0, 2 do
	local a = i * math.pi * 2 / 3
	rohr("nose gun", math.cos(a) * 0.17, 2.4 + math.sin(a) * 0.17, -13.4, 3, 0.2, "z", M.Metal, DARK)
end
rohr("nose gun", 0, 2.4, -14.5, 0.3, 0.68, "z", M.Metal, STEEL)
antenne("Antenne", 0, 10.3, 9, 2.6)
p("Finne", 0, 11, 6.6, 0.16, 1.1, 1.5, M.Metal, C3(82, 90, 66), CFrame.Angles(rad(-14), 0, 0))
-- gelbe Blattspitzen und flimmernde Scheibe
for i = 0, 3 do
	local b = m:FindFirstChild("main rotor blade" .. i)
	if b then
		p("main rotor Spitze", 0, 0, 0, 1.54, 0.2, 1.4, M.Metal, C3(224, 178, 52), nil, { CFrame = b.CFrame * CF(0, 0, -7.55), CastShadow = false })
	end
end
local hub = m["main rotor"].Position
p("main rotor disc", 0, 0, 0, 0.06, 33, 33, M.SmoothPlastic, C3(40, 42, 44), nil, { Shape = Enum.PartType.Cylinder, CFrame = CF(hub + V3(0, 0.3, 0)) * AX.y, Transparency = 1, CastShadow = false })
return "Anbauteile " .. n
