-- Kleinkram auf beiden Karten: Straßenschäden, Gullys, Ampeln, Bänke, Strommasten, Zelte, Fässer, Schutt, Landeplätze.
local STAHL, DUNKEL, HOLZ = C3(92, 96, 100), C3(44, 46, 50), C3(116, 88, 60)
local desert = map.desert == true
local R = Random.new(90210)
local W = workspace
-- Boden unter einem Punkt; nil, wenn dort ein Haus steht oder es zu tief ist
local function boden(x, z, tol)
	local h = W:Raycast(V3(x, Y + 160, z), V3(0, -260, 0))
	if h and math.abs(h.Position.Y - Y) < (tol or 3) and h.Material ~= M.Water then
		return h.Position.Y, h
	end
	return nil
end
local function frei(x, y, z, r)
	return #W:GetPartBoundsInBox(CF(x, y + 3.4, z), V3(r * 2, 5, r * 2)) == 0
end
local function zyl(at, l, d, mat, col, o)
	o = o or {}
	o.Shape = Enum.PartType.Cylinder
	return q(at, V3(l, d, d), mat, col, o)
end
local STEH = CFrame.Angles(0, 0, rad(90))
local function deko(o)
	return { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = o == true }
end
local function schild(at, w, h, text, col, tcol)
	local s = q(at, V3(w, h, 0.2), M.SmoothPlastic, col, deko())
	for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = f, Enum.SurfaceGuiSizingMode.PixelsPerStud, 30, 1, 220
		local t = Instance.new("TextLabel", g)
		t.Size, t.Position, t.BackgroundTransparency, t.Text, t.TextColor3, t.TextScaled = UDim2.fromScale(0.9, 0.8), UDim2.fromScale(0.05, 0.1), 1, text, tcol or C3(244, 242, 232), true
		t.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
		g.Parent = s
	end
	return s
end

---------------------------------------------------------------- Bausteine
local FASS = { C3(58, 86, 116), C3(148, 60, 44), C3(76, 86, 60), C3(188, 142, 52) }
local function fass(x, z, liegt)
	local y = boden(x, z)
	if not y then return end
	local c = FASS[R:NextInteger(1, 4)]
	local at = liegt and CF(x, y + 1.05, z) * CFrame.Angles(0, R:NextNumber(0, 6), 0) or CF(x, y + 1.7, z) * STEH
	zyl(at, 3.4, 2.1, M.Metal, c)
	for i = -1, 1 do
		zyl(at * CF(i * 1.2, 0, 0), 0.16, 2.22, M.Metal, c:Lerp(Color3.new(), 0.25), deko())
	end
end
local function fasser(x, z, n)
	for i = 0, n - 1 do
		fass(x + (i % 3) * 2.3, z + math.floor(i / 3) * 2.3, i == n - 1)
	end
end
local function reifen(x, z, n)
	local y = boden(x, z)
	if not y then return end
	for i = 0, n - 1 do
		zyl(CF(x + R:NextNumber(-0.2, 0.2), y + 0.5 + i * 0.95, z + R:NextNumber(-0.2, 0.2)) * STEH, 0.95, 3.2, M.Rubber, C3(30, 30, 32))
	end
	zyl(CF(x, y + n * 0.95 + 0.04, z) * STEH, 0.06, 1.6, M.Metal, C3(16, 16, 17), deko())
end
local function palette(x, z, yaw, voll)
	local y = boden(x, z)
	if not y then return end
	local b = CF(x, y, z) * CFrame.Angles(0, rad(yaw), 0)
	for i = -2, 2 do
		q(b * CF(i * 1.1, 0.75, 0), V3(0.9, 0.16, 5), M.WoodPlanks, C3(158, 128, 88), deko())
	end
	for i = -1, 1 do
		q(b * CF(0, 0.34, i * 2.2), V3(5.4, 0.66, 0.5), M.Wood, HOLZ, deko())
	end
	if voll then
		q(b * CF(0, 2.5, 0), V3(4.8, 3.4, 4.4), M.SmoothPlastic, desert and C3(150, 128, 92) or C3(88, 96, 70))
		for i = -1, 1, 2 do
			q(b * CF(i * 1.4, 2.5, 0), V3(0.24, 3.5, 4.5), M.SmoothPlastic, DUNKEL, deko())
		end
	end
end
local function schutt(x, z, r, n, col)
	for _ = 1, n do
		local a, d = R:NextNumber(0, 6.28), math.sqrt(R:NextNumber()) * r
		local px, pz = x + math.cos(a) * d, z + math.sin(a) * d
		local y = boden(px, pz)
		if y then
			local s = R:NextNumber(0.5, 2.2) * (1.2 - d / r * 0.6)
			q(CF(px, y + s * 0.18, pz) * CFrame.Angles(R:NextNumber(-0.5, 0.5), a, R:NextNumber(-0.5, 0.5)), V3(s * 1.4, s * 0.7, s), R:NextNumber() < 0.4 and M.Brick or M.Concrete, R:NextNumber() < 0.4 and C3(140, 90, 70) or col or C3(142, 138, 130), deko(s > 1.4))
		end
	end
end
local function muelleimer(x, z)
	local y = boden(x, z)
	if not y then return end
	zyl(CF(x, y + 1.6, z) * STEH, 3.2, 1.9, M.Metal, C3(58, 74, 66))
	zyl(CF(x, y + 3.3, z) * STEH, 0.24, 2.1, M.Metal, DUNKEL, deko())
end
local function bank(x, z, yaw)
	local y = boden(x, z)
	if not y or not frei(x, y, z, 2) then return end
	local b = CF(x, y, z) * CFrame.Angles(0, rad(yaw), 0)
	for i = -1, 1 do
		q(b * CF(0, 1.7, i * 0.6), V3(6, 0.2, 0.5), M.WoodPlanks, HOLZ, i == 0 and {} or deko())
	end
	for i = 0, 1 do
		q(b * CF(0, 2.5 + i * 0.7, 1.15), V3(6, 0.5, 0.2), M.WoodPlanks, HOLZ, deko())
	end
	for i = -1, 1, 2 do
		q(b * CF(i * 2.4, 0.85, 0.1), V3(0.3, 1.7, 1.8), M.Metal, DUNKEL, deko())
		q(b * CF(i * 2.4, 2.4, 1.3), V3(0.3, 1.8, 0.2), M.Metal, DUNKEL, deko())
	end
end
local function hydrant(x, z)
	local y = boden(x, z)
	if not y then return end
	zyl(CF(x, y + 1.1, z) * STEH, 2.2, 1, M.Metal, C3(176, 52, 40))
	zyl(CF(x, y + 1.5, z), 1.8, 0.55, M.Metal, C3(196, 172, 70), deko())
	q(V3(x, y + 2.4, z), V3(0.9, 0.9, 0.9), M.Metal, C3(176, 52, 40), { Shape = Enum.PartType.Ball, CanCollide = false, CanQuery = false })
end
local function ampel(x, z, yaw)
	local y = boden(x, z)
	if not y then return end
	local b = CF(x, y, z) * CFrame.Angles(0, rad(yaw), 0)
	zyl(b * CF(0, 8, 0) * STEH, 16, 0.55, M.Metal, DUNKEL)
	zyl(b * CF(-4, 15.4, 0), 8, 0.4, M.Metal, DUNKEL, deko())
	for _, p in { { -7.4, 14.2 }, { 0, 9 } } do
		q(b * CF(p[1], p[2], -0.6), V3(1.5, 3.8, 0.9), M.Metal, C3(36, 40, 38), deko(true))
		for i, c in { C3(255, 60, 44), C3(90, 66, 20), C3(20, 66, 34) } do
			zyl(b * CF(p[1], p[2] + 2.35 - i * 1.18, -1.08) * CFrame.Angles(0, rad(90), 0), 0.12, 0.9, i == 1 and M.Neon or M.SmoothPlastic, c, deko())
		end
	end
end
local function wegweiser(x, z, yaw, zeilen)
	local y = boden(x, z)
	if not y then return end
	local b = CF(x, y, z) * CFrame.Angles(0, rad(yaw), 0)
	for i = -1, 1, 2 do
		q(b * CF(i * 4, 4.6, 0), V3(0.4, 9.2, 0.4), M.Metal, STAHL)
	end
	for i, t in zeilen do
		schild(b * CF(0, 9.6 - i * 2.2, -0.35), 11, 2, t, desert and C3(112, 74, 44) or C3(34, 84, 66))
	end
end
-- Strommasten mit durchhängenden Leitungen
local function leitung(punkte)
	local last
	for _, p in punkte do
		local y = boden(p[1], p[2], 14)
		local now
		if y then
			local t = CF(p[1], y, p[2]) * CFrame.Angles(0, rad(p[3] or 0), rad(R:NextNumber(-2, 2)))
			q(t * CF(0, 14, 0), V3(1, 30, 1), M.Wood, C3(98, 78, 60))
			q(t * CF(0, 27, 0), V3(0.5, 0.6, 9), M.Wood, C3(98, 78, 60), deko(true))
			now = {}
			for i = -1, 1 do
				zyl(t * CF(0, 27.7, i * 3.8) * STEH, 0.8, 0.4, M.Glass, C3(110, 140, 130), deko())
				table.insert(now, (t * CF(0, 28.1, i * 3.8)).Position)
			end
			if last then
				for i = 1, 3 do
					local a, b = last[i], now[i]
					local prev = a
					for k = 1, 4 do
						local u = k / 4
						local c = a:Lerp(b, u) - V3(0, 4 * u * (1 - u) * 3, 0)
						q(CFrame.lookAt((prev + c) / 2, c), V3(0.12, 0.12, (c - prev).Magnitude), M.SmoothPlastic, C3(24, 24, 26), deko())
						prev = c
					end
				end
			end
		end
		last = now
	end
end
local function zelt(x, z, yaw, col)
	local y = boden(x, z)
	if not y then return end
	local b = CF(x, y, z) * CFrame.Angles(0, rad(yaw), 0)
	local c = desert and C3(166, 142, 104) or C3(92, 98, 74)
	for s = -1, 1, 2 do
		q(b * CF(s * 3.6, 8, 0) * CFrame.Angles(0, 0, rad(-s * 27)), V3(8.4, 0.25, 19), M.SmoothPlastic, c)
		q(b * CF(s * 7.1, 3.2, 0), V3(0.25, 6.4, 19), M.SmoothPlastic, c:Lerp(Color3.new(), 0.1))
		for t = -1, 1 do
			q(b * CF(s * 7, 3.2, t * 9), V3(0.4, 6.6, 0.4), M.Metal, STAHL, deko())
		end
		q(b * CF(s * 4.6, 1.2, -4), V3(3, 0.6, 6.6), M.SmoothPlastic, C3(110, 112, 92))
		q(b * CF(s * 4.6, 1.8, -6.6), V3(2.4, 0.6, 1.2), M.SmoothPlastic, C3(206, 200, 184), deko())
	end
	q(b * CF(0, 10, 0), V3(0.5, 0.4, 19.4), M.Metal, STAHL, deko())
	q(b * CF(0, 9.2, 9.6), V3(3, 3, 0.1), M.SmoothPlastic, col, deko())
	q(b * CF(0, 3, 5.6), V3(6, 0.25, 3), M.WoodPlanks, HOLZ)
	q(b * CF(-1.4, 3.7, 5.6), V3(2, 1.2, 1.2), M.Metal, C3(66, 76, 58), deko())
	q(b * CF(1.4, 3.18, 5.6), V3(2.6, 0.06, 2), M.SmoothPlastic, C3(206, 192, 150), deko())
	for i = -1, 1, 2 do
		q(b * CF(i * 2.6, 1.5, 5.6), V3(0.3, 3, 2.6), M.Metal, STAHL, deko())
	end
end
local function flutlicht(x, z, zx, zz)
	local y = boden(x, z)
	if not y then return end
	q(V3(x, y + 13, z), V3(1, 26, 1), M.Metal, STAHL)
	local b = CFrame.lookAt(V3(x, y + 26, z), V3(zx, y + 4, zz))
	q(b, V3(7, 3.6, 0.7), M.Metal, DUNKEL, deko(true))
	for i = -1, 1 do
		for k = -1, 1, 2 do
			q(b * CF(i * 2.2, k * 0.85, -0.4), V3(1.9, 1.4, 0.12), M.Neon, C3(255, 242, 214), deko())
		end
	end
end
local function flecken(x, z, w, d, n)
	for _ = 1, n do
		local px, pz = x + R:NextNumber(-w / 2, w / 2), z + R:NextNumber(-d / 2, d / 2)
		local y = boden(px, pz, 1.4)
		if y then
			local s = R:NextNumber(1.5, 5)
			zyl(CF(px, y + 0.015, pz) * STEH, 0.05, s, M.Slate, C3(74, 68, 60), { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 0.72 })
		end
	end
end

---------------------------------------------------------------- Straßen: Flicken, Risse, Gullys, Ölflecken
bereich("Details")
local roads = {}
for _, p in Map.Strassen:GetChildren() do
	if p:IsA("BasePart") and p.Material == M.Asphalt and p.Size.Y == 1 then
		table.insert(roads, p)
	end
end
for _, p in roads do
	local w, len = p.Size.X, p.Size.Z
	for i = 1, math.floor(len / 24) do
		local t = -len / 2 + (i - R:NextNumber(0.1, 0.9)) * 24
		local x = R:NextNumber(-w / 2 + 4, w / 2 - 4)
		local a = R:NextNumber()
		if a < 0.42 then
			q(p.CFrame * CF(x, 0.505, t), V3(R:NextNumber(3, 7), 0.03, R:NextNumber(4, 11)), M.Asphalt, a < 0.2 and C3(88, 88, 92) or C3(150, 149, 148), deko())
		elseif a < 0.72 then
			-- Riss aus ein paar kurzen Strichen
			local c = p.CFrame * CF(x, 0.515, t) * CFrame.Angles(0, R:NextNumber(0, 6), 0)
			for _ = 1, 4 do
				local l = R:NextNumber(1.6, 3.6)
				q(c * CF(0, 0, l / 2), V3(0.14, 0.03, l), M.Slate, C3(34, 34, 36), deko())
				c = c * CF(0, 0, l) * CFrame.Angles(0, R:NextNumber(-0.9, 0.9), 0)
			end
		elseif a < 0.86 then
			zyl(p.CFrame * CF(x, 0.51, t) * STEH, 0.08, 3.2, M.DiamondPlate, C3(84, 82, 80), deko())
			zyl(p.CFrame * CF(x, 0.505, t) * STEH, 0.05, 3.8, M.Concrete, C3(120, 118, 114), deko())
		else
			zyl(p.CFrame * CF(x, 0.5, t) * STEH, 0.04, R:NextNumber(2, 5), M.Slate, C3(40, 39, 42), { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 0.3 })
		end
	end
	task.wait()
end

---------------------------------------------------------------- Stellplätze der Fahrzeuge und Basen
for _, c in map.cars do
	local y = boden(c[1], c[2])
	if y then
		local b = CF(c[1], y + 0.03, c[2]) * CFrame.Angles(0, rad(c[3]), 0)
		local gelb = C3(214, 176, 62)
		if c[4] == "Heli" then
			for i = 0, 23 do
				q(b * CFrame.Angles(0, rad(i * 15), 0) * CF(0, 0, -20), V3(5.4, 0.05, 0.9), M.SmoothPlastic, gelb, deko())
			end
			for s = -1, 1, 2 do
				q(b * CF(s * 5, 0, 0), V3(2, 0.05, 15), M.SmoothPlastic, C3(226, 224, 214), deko())
				for i = 0, 3 do
					q(b * CFrame.Angles(0, rad(i * 90 + 45), 0) * CF(0, 0.2, -22.4), V3(1, 0.4, 1), M.Neon, C3(120, 220, 255), deko())
				end
			end
			q(b, V3(8, 0.05, 2), M.SmoothPlastic, C3(226, 224, 214), deko())
		else
			local w, l = c[4] == "Tank" and 15 or 11, c[4] == "Tank" and 24 or 19
			for s = -1, 1, 2 do
				q(b * CF(s * w / 2, 0, 0), V3(0.5, 0.05, l), M.SmoothPlastic, gelb, deko())
				for t = -1, 1, 2 do
					q(b * CF(s * (w / 2 - 1.2), 0, t * l / 2), V3(2.8, 0.05, 0.5), M.SmoothPlastic, gelb, deko())
				end
			end
			flecken(c[1], c[2], 7, 9, 2)
		end
	end
end
for team, b in map.bases do
	local s = team == "Blue" and 1 or -1
	local c = b.pos
	local col = TEAM[team]
	local function at(x, z)
		return c.X + x * s, c.Z + (desert and z * -s or z)
	end
	local function go(f, x, z, ...)
		local px, pz = at(x, z)
		f(px, pz, ...)
	end
	if desert then
		go(zelt, -14, 3, 90, col)
		go(fasser, 26, -68, 6)
		go(fasser, -66, 24, 4)
		go(palette, 34, -70, 10, true)
		go(palette, 42, -68, 80, true)
		go(palette, 50, 68, 20, true)
		go(reifen, 58, 66, 4)
		go(reifen, 16, 70, 3)
		for _, p in { { 62, 72 }, { 62, -72 }, { -66, -70 } } do
			local x, z = at(p[1], p[2])
			flutlicht(x, z, c.X, c.Z)
		end
	else
		go(zelt, -26, -16, 90, col)
		go(zelt, -26, 6, 90, col)
		go(fasser, 14, -74, 6)
		go(fasser, 60, 78, 5)
		go(palette, 64, 60, 10, true)
		go(palette, 64, 50, 86, true)
		go(palette, -4, -62, 40, true)
		go(reifen, 62, 88, 4)
		go(reifen, 56, 86, 2)
		for _, p in { { 68, 88 }, { 68, -88 }, { -68, -88 } } do
			local x, z = at(p[1], p[2])
			flutlicht(x, z, c.X, c.Z)
		end
	end
	flecken(c.X, c.Z, 110, 110, 14)
end

if not desert then
	---------------------------------------------------------------- Hafenstadt
	-- Bordsteine um die Blöcke
	for _, p in Map.Gehwege:GetChildren() do
		local w, d, y = p.Size.X, p.Size.Z, p.Position.Y + 1
		for s = -1, 1, 2 do
			q(V3(p.Position.X, y - 0.35, p.Position.Z + s * (d / 2 + 0.1)), V3(w + 1, 0.86, 0.9), M.Concrete, C3(176, 172, 164), { CanTouch = false })
			q(V3(p.Position.X + s * (w / 2 + 0.1), y - 0.35, p.Position.Z), V3(0.9, 0.86, d + 1), M.Concrete, C3(176, 172, 164), { CanTouch = false })
		end
	end
	for _, x in { -190, -64, 64, 190 } do
		ampel(x + 14.4, -47.6, 180)
		ampel(x - 14.4, -12.4, 0)
		for _, z in { -130, -60, 0, 66, 112, 186 } do
			if R:NextNumber() < 0.75 then
				hydrant(x + 14.6, z + 4)
			end
			if R:NextNumber() < 0.8 then
				muelleimer(x - 14.8, z - 3)
			end
		end
	end
	for _, b in { { -40, 6, 90 }, { 40, 6, -90 }, { -40, 54, 90 }, { 40, 54, -90 }, { -18, -8, 180 }, { 14, 70, 0 }, { -112, -50, 180 }, { 118, -50, 180 }, { -120, 101, 0 }, { 60, 192, 0 } } do
		bank(b[1], b[2], b[3])
	end
	-- Café mit Sonnenschirmen, Poller am Platz
	for i, p in { { -40, -58 }, { -30, -56 }, { -18, -58 }, { 44, 20 }, { 44, 34 }, { -44, 24 } } do
		local y = boden(p[1], p[2])
		if y and frei(p[1], y, p[2], 2.4) then
			local b = CF(p[1], y, p[2])
			zyl(b * CF(0, 2.8, 0) * STEH, 0.2, 3.4, M.Wood, HOLZ)
			zyl(b * CF(0, 4.6, 0) * STEH, 9.2, 0.24, M.Metal, STAHL, deko())
			for k = 0, 5 do
				q(b * CFrame.Angles(0, rad(k * 60), 0) * CF(0, 8.7, -2.3) * CFrame.Angles(rad(-20), 0, 0), V3(4.6, 0.14, 4.6), M.SmoothPlastic, (k + i) % 2 == 0 and C3(168, 60, 48) or C3(222, 214, 196), deko(true))
			end
			for k = 0, 2 do
				local e = b * CFrame.Angles(0, rad(k * 120 + i * 20), 0) * CF(0, 0, -3)
				q(e * CF(0, 1.6, 0), V3(1.6, 0.2, 1.6), M.Metal, C3(70, 74, 78), deko())
				q(e * CF(0, 2.7, -0.75), V3(1.6, 2, 0.15), M.Metal, C3(70, 74, 78), deko())
				q(e * CF(0, 0.8, 0), V3(0.9, 1.6, 0.9), M.Metal, C3(50, 52, 56), deko())
			end
		end
	end
	for i = 0, 11 do
		for s = -1, 1, 2 do
			local y = boden(-48 + i * 8.6, 31.5 + s * 43.5)
			if y then
				zyl(CF(-48 + i * 8.6, y + 1.4, 31.5 + s * 43.5) * STEH, 2.8, 0.8, M.Metal, DUNKEL)
				zyl(CF(-48 + i * 8.6, y + 2.5, 31.5 + s * 43.5) * STEH, 0.3, 0.86, M.SmoothPlastic, C3(214, 206, 186), deko())
			end
		end
	end
	-- Bushaltestellen
	for _, h in { { -122, -10.4, 0 }, { 122, -49.4, 180 } } do
		local y = boden(h[1], h[2])
		if y then
			local b = CF(h[1], y, h[2]) * CFrame.Angles(0, rad(h[3]), 0)
			q(b * CF(0, 9, 0.6), V3(15, 0.4, 5), M.Metal, STAHL)
			q(b * CF(0, 5, 2.8), V3(14.6, 7, 0.2), M.Glass, C3(150, 180, 190), { Transparency = 0.45 })
			for t = -1, 1, 2 do
				q(b * CF(t * 7, 4.5, 2.8), V3(0.4, 9, 0.4), M.Metal, DUNKEL)
			end
			q(b * CF(0, 2, 1.8), V3(9, 0.3, 1.6), M.WoodPlanks, HOLZ)
			schild(b * CF(0, 10.1, -1.6), 8, 1.6, "BUS 12 HARBOR", C3(38, 84, 140))
		end
	end
	wegweiser(-236, -56, 90, { "AIRFIELD", "CITY PLAZA", "VILLAGE" })
	wegweiser(236, -6, -90, { "CONTAINER PORT", "INDUSTRY", "CITY PLAZA" })
	wegweiser(-600, -56, 90, { "PORT MERIDIAN", "FRONT LINE AHEAD" })
	wegweiser(600, -6, -90, { "PORT MERIDIAN", "FRONT LINE AHEAD" })
	local L = {}
	for x = -780, -240, 60 do table.insert(L, { x, -4, 0 }) end
	leitung(L)
	L = {}
	for x = 240, 780, 60 do table.insert(L, { x, -56, 0 }) end
	leitung(L)
	-- Flugplatz und Hafen: Fässer, Paletten, Kegel, Bodenmarken
	for _, p in { { -520, -112, 5 }, { -466, -114, 3 }, { -282, -112, 6 }, { -218, -150, 4 }, { 238, 84, 6 }, { 300, 118, 4 }, { 470, 120, 5 }, { 548, 150, 3 }, { 366, -240, 6 }, { 500, -160, 4 } } do
		fasser(p[1], p[2], p[3])
	end
	for i, p in { { -440, -112 }, { -410, -214 }, { -360, -206 }, { -240, -178 }, { 262, 134 }, { 312, 212 }, { 406, 150 }, { 470, 178 }, { 536, 196 }, { 372, 220 }, { 380, -190 }, { 330, -168 } } do
		palette(p[1], p[2], i * 37, i % 3 ~= 0)
	end
	for _, p in { { 246, 120, 4 }, { 402, 88, 3 }, { -536, -108, 4 }, { 290, -250, 5 } } do
		reifen(p[1], p[2], p[3])
	end
	for i = 0, 15 do
		local x = -560 + i * 22
		local y = boden(x, -214)
		if y then
			q(V3(x, y + 0.1, -214), V3(1.8, 0.2, 1.8), M.SmoothPlastic, C3(40, 40, 42), deko())
			zyl(CF(x, y + 0.9, -214) * STEH, 1.6, 0.9, M.SmoothPlastic, C3(226, 98, 40), deko())
			zyl(CF(x, y + 1.1, -214) * STEH, 0.4, 0.94, M.SmoothPlastic, C3(236, 232, 224), deko())
		end
	end
	for _, z in { 78, 224 } do
		for i = 0, 26 do
			local x = 234 + i * 12
			local y = boden(x, z, 1)
			if y then
				q(CF(x, y + 0.03, z) * CFrame.Angles(0, rad(35), 0), V3(1.4, 0.05, 5), M.SmoothPlastic, C3(206, 166, 50), deko())
			end
		end
	end
	for _, p in { { -214, -40, 9 }, { -76, -40, 7 }, { 84, -18, 8 }, { 204, 60, 8 }, { -58, 84, 7 }, { 60, 98, 8 }, { -178, 100, 7 }, { 184, -140, 8 }, { 0, -146, 7 } } do
		schutt(p[1], p[2], p[3], 16)
	end
	flecken(-385, -160, 320, 90, 26)
	flecken(390, 150, 300, 150, 30)
	flecken(390, -180, 220, 140, 16)
	-- Lichterketten über dem Stadtplatz
	for i = 0, 3 do
		local a, b = V3(-46, Y + 17, -6 + i * 26), V3(46, Y + 17, -6 + i * 26)
		for _, e in { a, b } do
			local y = boden(e.X, e.Z)
			if y then
				q(V3(e.X, (y + e.Y) / 2, e.Z), V3(0.4, e.Y - y, 0.4), M.Metal, DUNKEL)
			end
		end
		local prev = a
		for k = 1, 10 do
			local u = k / 10
			local c = a:Lerp(b, u) - V3(0, 4 * u * (1 - u) * 3.4, 0)
			q(CFrame.lookAt((prev + c) / 2, c), V3(0.1, 0.1, (c - prev).Magnitude), M.SmoothPlastic, C3(24, 24, 26), deko())
			if k < 10 then
				q(c - V3(0, 0.45, 0), V3(0.6, 0.6, 0.6), M.Neon, C3(255, 214, 140), { Shape = Enum.PartType.Ball, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
			end
			prev = c
		end
	end
else
	---------------------------------------------------------------- Wüste
	local L = {}
	for x = -750, -90, 60 do table.insert(L, { x, 24, 0 }) end
	leitung(L)
	L = {}
	for x = 90, 750, 60 do table.insert(L, { x, -24, 0 }) end
	leitung(L)
	wegweiser(-250, -20, 90, { "OLD TOWN", "GORGE BRIDGE", "OUTPOST" })
	wegweiser(250, 20, -90, { "REFINERY", "GORGE BRIDGE", "OIL FIELD" })
	wegweiser(-540, -21, 90, { "DUST CANYON", "FRONT LINE AHEAD" })
	wegweiser(540, 21, -90, { "DUST CANYON", "FRONT LINE AHEAD" })
	-- Leitplanken an der Brückenauffahrt
	for s = -1, 1, 2 do
		for t = -1, 1, 2 do
			for i = 0, 5 do
				local x = s * (72 + i * 8)
				local y = boden(x, t * 18)
				if y then
					q(V3(x, y + 1.1, t * 18), V3(0.5, 2.2, 0.5), M.Metal, STAHL)
					q(V3(x + s * 4, y + 1.9, t * 18), V3(8, 0.9, 0.25), M.Metal, C3(172, 174, 172))
				end
			end
		end
	end
	-- Markt: Krüge, Säcke, Teppiche, Laternenketten
	for _ = 1, 34 do
		local x, z = R:NextNumber(-258, -154), R:NextNumber(-246, -166)
		local y = boden(x, z)
		if y and (V3(x, 0, z) - V3(-205, 0, -205)).Magnitude > 16 then
			local a = R:NextNumber()
			if a < 0.4 then
				local c = ({ C3(170, 96, 60), C3(196, 138, 92), C3(140, 78, 54) })[R:NextInteger(1, 3)]
				q(V3(x, y + 1, z), V3(1.9, 1.9, 1.9), M.Sandstone, c, { Shape = Enum.PartType.Ball, CanCollide = false })
				zyl(CF(x, y + 2.1, z) * STEH, 0.7, 0.9, M.Sandstone, c, deko())
			elseif a < 0.7 then
				q(CF(x, y + 0.05, z) * CFrame.Angles(0, R:NextNumber(0, 3), 0), V3(4.5, 0.08, 7), M.SmoothPlastic, ({ C3(150, 60, 50), C3(60, 92, 110), C3(190, 140, 62) })[R:NextInteger(1, 3)], deko())
			else
				q(CF(x, y + 0.7, z) * CFrame.Angles(0, R:NextNumber(0, 3), 0.1), V3(2.2, 1.4, 1.5), M.SmoothPlastic, C3(186, 160, 116), deko(true))
			end
		end
	end
	for _, p in { { -204, -122, 4 }, { 112, 126, 6 }, { 270, 158, 5 }, { 214, 250, 6 }, { 150, 232, 4 }, { 306, 296, 5 }, { 146, -188, 5 }, { 232, -160, 6 }, { 300, -280, 4 }, { -250, 236, 6 }, { -190, 150, 5 }, { -150, 286, 4 }, { -310, 176, 4 } } do
		fasser(p[1], p[2], p[3])
	end
	for i, p in { { 118, 236 }, { 214, 176 }, { 282, 248 }, { 318, 180 }, { -300, 152 }, { -240, 258 }, { -206, 236 }, { -146, 206 }, { 180, -140 }, { 236, -276 }, { 318, -176 }, { 192, -232 } } do
		palette(p[1], p[2], i * 41, i % 3 ~= 0)
	end
	for _, p in { { 232, -128, 4 }, { -170, 210, 3 }, { -318, 126, 4 }, { 326, 126, 4 } } do
		reifen(p[1], p[2], p[3])
	end
	for _, p in { { -226, -108, 8 }, { -290, -206, 7 }, { -140, -190, 7 }, { 190, 128, 8 }, { -240, 170, 9 }, { 300, -190, 8 }, { -70, 12, 8 }, { 72, -12, 8 } } do
		schutt(p[1], p[2], p[3], 16, C3(172, 140, 104))
	end
	flecken(216, 212, 220, 170, 26)
	flecken(228, -210, 180, 150, 20)
	flecken(-228, 210, 180, 150, 14)
	-- Knochen, Steine und trockenes Gras neben der Straße
	for _ = 1, 120 do
		local x, z = R:NextNumber(-740, 740), (R:NextNumber() < 0.5 and -1 or 1) * R:NextNumber(24, 110)
		local y = boden(x, z, 16)
		if y and math.abs(x) > 80 then
			local s = R:NextNumber(0.6, 2.4)
			q(CF(x, y + s * 0.2, z) * CFrame.Angles(R:NextNumber(0, 3), R:NextNumber(0, 6), 0), V3(s * 1.4, s, s * 1.1), M.Sandstone, C3(156, 116, 84), deko(s > 1.6))
		end
	end
end
return schluss()
