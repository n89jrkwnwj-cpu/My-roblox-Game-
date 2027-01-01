-- Baukasten für alle Karten: Häuser, Hallen, Straßen, Container, Modelle. Wird vor jede Karten-Datei gesetzt.
local map = Maps.use(KARTE)
local SS = game:GetService("ServerStorage")
local V3, CF, rad, C3 = Vector3.new, CFrame.new, math.rad, Color3.fromRGB
local M = Enum.Material
local Map = workspace:FindFirstChild("Map") or Instance.new("Folder", workspace)
Map.Name = "Map"
-- Grundriss für die Karte auf dem Bildschirm: { Art (r Straße, p Platz, h Haus), x, z, Breite, Tiefe, Drehung }
local plan = Map:FindFirstChild("Plan") or Instance.new("StringValue", Map)
plan.Name = "Plan"
local HS = game:GetService("HttpService")
local plans = HS:JSONDecode(Map:GetAttribute("Plaene") or "{}")
local mine = {}
local function grund(art, x, z, w, d, yaw)
	table.insert(mine, { art, math.round(x), math.round(z), math.round(w), math.round(d), math.round(yaw or 0) })
end
local rng = Random.new(4711)
local G -- aktueller Ordner, liegt bis zum Schluss außerhalb der Welt
local count = 0
local function bereich(name)
	if G then
		G.Parent = Map
		task.wait()
	end
	if name then
		local o = Map:FindFirstChild(name)
		if o then
			o:Destroy()
		end
		G = Instance.new("Folder")
		G.Name = name
	end
end
-- ein Quader: Mitte (CFrame oder Vector3), Größe, Material, Farbe
local function q(at, size, mat, col, o)
	local p = Instance.new("Part")
	p.Anchored, p.TopSurface, p.BottomSurface = true, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.CFrame, p.Material, p.Color = size, typeof(at) == "CFrame" and at or CF(at), mat, col
	if o then
		for k, v in o do
			p[k] = v
		end
	end
	p.Parent = G
	count += 1
	return p
end
local DECO = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local GLAS = C3(46, 58, 68)

-- Modell aus der Sammlung, auf die gewünschten Maße gezogen. at = Punkt am Boden
-- Fahrzeuge stehen auf den Reifen, nicht auf der tiefsten Ecke des Netzes
local SINK = { ArmyTruck = 1, Sedan = 1, Pickup = 1, Van = 1, Bus = 1, WreckCar = 1 }
local missing = {}
local function modell(name, at, yaw, size, o)
	o = o or {}
	local src = SS.Modelle:FindFirstChild(name)
	if not src then
		missing[name] = true
		return
	end
	local m = src:Clone()
	local cf, s = m:GetBoundingBox()
	local pv = m:GetPivot().Rotation
	local k = type(size) == "number" and V3(1, 1, 1) * size or size and V3(size.X / s.X, size.Y / s.Y, size.Z / s.Z) or V3(1, 1, 1)
	if SINK[name] then
		at -= V3(0, 0.12 + s.Y * k.Y * 0.022, 0)
	end
	local base = CF(at) * CFrame.Angles(0, rad(yaw or 0), 0) * CFrame.Angles(o.tilt or 0, 0, o.roll or 0)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local l = pv:Inverse() * CF(cf.Position):Inverse() * d.CFrame
			d.Size *= k
			d.CFrame = base * CF(l.X * k.X, l.Y * k.Y + s.Y * k.Y / 2, l.Z * k.Z) * l.Rotation
			d.Anchored, d.CanTouch = true, false
			if o.ghost then
				d.CanCollide, d.CanQuery = false, false
			end
			if d:IsA("MeshPart") then
				d.CollisionFidelity = o.fit or Enum.CollisionFidelity.Hull
				d.RenderFidelity = Enum.RenderFidelity.Automatic
				if o.wrack then
					-- ausgebrannt: ohne Textur, rostig und schwarz
					d.TextureID, d.Material, d.Color = "", M.Slate, C3(58, 49, 43)
					local sa = d:FindFirstChildOfClass("SurfaceAppearance")
					if sa then
						sa:Destroy()
					end
				end
				if o.tint then
					d.Color = o.tint
				end
			end
			if o.noShadow then
				d.CastShadow = false
			end
			count += 1
		end
	end
	m.Name = name
	m.Parent = G
	return m
end
local EXAKT = Enum.CollisionFidelity.PreciseConvexDecomposition

---------------------------------------------------------------- Straßen
local ROAD, LINE, KERB, PAVE = C3(126, 126, 128), C3(196, 194, 184), C3(150, 148, 144), C3(156, 152, 146)
local Y = map.floor or 8 -- Bodenhöhe der ebenen Flächen
local function strasse(x0, z0, x1, z1, w, o)
	o = o or {}
	local long = math.abs(x1 - x0) > math.abs(z1 - z0)
	local len = long and math.abs(x1 - x0) or math.abs(z1 - z0)
	local mid = V3((x0 + x1) / 2, Y - 0.35 + (o.lift or 0), (z0 + z1) / 2)
	local r = long and CF(mid) * CFrame.Angles(0, rad(90), 0) or CF(mid)
	q(r, V3(w, 1, len), M.Asphalt, ROAD)
	grund("r", mid.X, mid.Z, long and len or w, long and w or len)
	if not o.plain then
		local n = math.floor(len / 26)
		for i = 0, n - 1 do
			q(r * CF(0, 0.51, -len / 2 + (i + 0.5) * len / n), V3(0.6, 0.06, 10), M.SmoothPlastic, LINE, DECO)
		end
		for s = -1, 1, 2 do
			q(r * CF(s * (w / 2 - 1), 0.51, 0), V3(0.35, 0.05, len), M.SmoothPlastic, LINE, DECO)
		end
	end
end
local function platte(x0, z0, x1, z1, h, mat, col)
	grund("p", (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0)
	return q(V3((x0 + x1) / 2, Y + h - 1, (z0 + z1) / 2), V3(x1 - x0, 2, z1 - z0), mat or M.Pavement, col or PAVE)
end

---------------------------------------------------------------- Stadthaus
-- x, z Mitte, w Breite (X), d Tiefe (Z), fl Stockwerke, open = begehbar bis aufs Dach
local FH = 13
local VORHANG = { C3(196, 188, 170), C3(150, 70, 56), C3(92, 112, 126), C3(176, 150, 96) }
local HOLZF = { C3(122, 88, 58), C3(98, 72, 50), C3(146, 112, 76) }
-- Einrichtung eines Zimmers: steht in den Ecken, Türen und Treppe bleiben frei. p baut im Haus, y = Fußboden
local function zimmer(p, y, iw, id, r)
	local h = HOLZF[r:NextInteger(1, 3)]
	local s = r:NextInteger(0, 1) * 2 - 1
	local x, z = s * (iw / 2 - 4), -(id / 2 - 4)
	p(0, y + 0.06, -id / 4, math.min(iw * 0.45, 16), 0.08, math.min(id * 0.3, 11), M.SmoothPlastic, VORHANG[r:NextInteger(1, 4)], DECO)
	if r:NextNumber() < 0.5 then
		-- Tisch mit Stuhl und Kram
		p(x, y + 2.9, z, 5.4, 0.3, 3, M.WoodPlanks, h)
		for a = -1, 1, 2 do
			p(x + a * 2.4, y + 1.4, z, 0.35, 2.8, 2.6, M.Wood, h, DECO)
		end
		p(x - 1.2, y + 3.5, z, 1.5, 0.9, 0.2, M.SmoothPlastic, C3(30, 32, 36), DECO)
		p(x + 1.3, y + 3.15, z + 0.4, 1.2, 0.2, 1.6, M.SmoothPlastic, C3(214, 208, 192), DECO)
		p(x, y + 1.6, z + 2.8, 1.8, 0.3, 1.8, M.Wood, h, DECO)
		p(x, y + 3, z + 3.6, 1.8, 2.6, 0.25, M.Wood, h, DECO)
		p(x, y + 0.75, z + 2.8, 0.4, 1.5, 0.4, M.Wood, h, DECO)
	else
		-- Sofa
		local c = VORHANG[r:NextInteger(1, 4)]
		p(x, y + 1, z, 6, 1.4, 3, M.SmoothPlastic, c)
		p(x, y + 2.4, z - 1.2, 6, 1.6, 0.8, M.SmoothPlastic, c)
		for a = -1, 1, 2 do
			p(x + a * 2.9, y + 1.7, z, 0.7, 1.4, 3, M.SmoothPlastic, c:Lerp(Color3.new(), 0.15), DECO)
		end
	end
	-- Regal gegenüber
	x = -s * (iw / 2 - 1.2)
	p(x, y + 3, z, 1.4, 6, 5, M.WoodPlanks, h)
	for k = 0, 2 do
		for i = -1, 1 do
			if r:NextNumber() < 0.75 then
				p(x + s * 0.72, y + 1.1 + k * 1.9, z + i * 1.5, 0.3, r:NextNumber(0.8, 1.4), 1.2, M.SmoothPlastic, VORHANG[r:NextInteger(1, 4)], DECO)
			end
		end
	end
	-- Kisten und Papier auf dem Boden
	p(s * (iw / 2 - 2.6), y + 0.9, 1, 2, 1.8, 2, M.WoodPlanks, C3(150, 122, 84), DECO)
	for _ = 1, 3 do
		p(r:NextNumber(-iw / 3, iw / 3), y + 0.05, r:NextNumber(-id / 2 + 3, 0), 0.9, 0.04, 1.2, M.SmoothPlastic, C3(204, 200, 186), DECO)
	end
end
local function haus(x, z, w, d, fl, o)
	o = o or {}
	local y0 = Y + (o.y or 0.9)
	grund("h", x, z, w, d, o.yaw)
	local H = fl * FH
	local wall, trim = o.wall or C3(176, 164, 146), o.trim or C3(206, 200, 188)
	local mat, tmat = o.mat or M.Plaster, o.tmat or M.Concrete
	local base = CF(x, y0, z) * CFrame.Angles(0, rad(o.yaw or 0), 0)
	local function p(cx, cy, cz, sx, sy, sz, m, c, k)
		return q(base * CF(cx, cy, cz), V3(sx, sy, sz), m, c, k)
	end
	local fr = Random.new(math.floor(math.abs(x * 3 + z * 17)) + fl)
	-- Fassaden
	for side = 0, 3 do
		local L = side % 2 == 0 and w or d
		local D = side % 2 == 0 and d or w
		local f = base * CFrame.Angles(0, rad(side * 90), 0) * CF(0, 0, -D / 2)
		local n = math.max(2, math.round(L / 11.5))
		local bay = L / n
		local shop = o.shop and (side == (o.front or 0))
		for i = 0, n do
			local e = i == 0 or i == n
			if not (e and side % 2 == 1) then
				q(f * CF(-L / 2 + i * bay, H / 2, e and 0.6 or 0.4), V3(e and 3 or 2.6, H, e and 3 or 1.8), mat, wall)
			end
		end
		for k = 1, fl do
			local top = k == fl
			-- Brüstung und Sturz in einem Band
			q(f * CF(0, k * FH + (top and -1.2 or 0.6), 0.7), V3(L - 1, top and 2.4 or 6, 1.2), mat, wall)
			q(f * CF(0, k * FH + (top and 0.3 or 3.8), 0.25), V3(L + (top and 2.4 or 0.6), top and 1.2 or 0.45, top and 2.6 or 1.9), tmat, trim)
		end
		if side % 2 == 0 then
			q(f * CF(-L / 2 + 2, H / 2, -1.15) * CFrame.Angles(0, 0, rad(90)), V3(H, 0.5, 0.5), M.Metal, C3(92, 94, 96), { Shape = Enum.PartType.Cylinder, CanCollide = false, CanQuery = false, CanTouch = false })
		end
		for k = 1, fl do
			for i = 1, n do
				local bx = -L / 2 + (i - 0.5) * bay
				local z0 = fr:NextNumber()
				if k < fl and z0 < 0.16 then
					local c = f * CF(bx + 1, k * FH + 0.2, -0.75)
					q(c, V3(3.2, 2.1, 1.7), M.Metal, C3(186, 186, 180), DECO)
					q(c * CF(0.5, 0, -0.88) * CFrame.Angles(0, rad(90), 0), V3(0.1, 1.6, 1.6), M.DiamondPlate, C3(52, 54, 56), { Shape = Enum.PartType.Cylinder, CanCollide = false, CanQuery = false, CastShadow = false })
				end
				if o.open and fr:NextNumber() < 0.3 and not (k == 1) then
					q(f * CF(bx + (i % 2 * 2 - 1) * bay * 0.27, (k - 1) * FH + 7.6, 1.5), V3(bay * 0.26, 5.6, 0.14), M.SmoothPlastic, VORHANG[fr:NextInteger(1, #VORHANG)], DECO)
				end
			end
		end
		local mid = (n + 1) / 2
		for i = 1, n do
			local bx = -L / 2 + (i - 0.5) * bay
			local door = o.open and (i == math.floor(mid) or n >= 6 and i == n - 1)
			if not door then
				q(f * CF(bx, 1.7, 0.7), V3(bay - 1, 3.4, 1.2), tmat, shop and C3(64, 60, 58) or trim)
			end
			-- Fensterrahmen: ein Mittelstab pro Feld über alle Stockwerke
			if not (o.open and door) then
				q(f * CF(bx, H / 2 + 1.5, 0.9), V3(0.35, H - 3, 0.35), M.Metal, o.frame or C3(58, 60, 64), { CanCollide = false, CanQuery = false, CastShadow = false })
			end
		end
		if shop then
			local col = o.sign or C3(160, 48, 40)
			for i = 1, n do
				local bx = -L / 2 + (i - 0.5) * bay
				q(f * CF(bx, 9.4, -2.1) * CFrame.Angles(rad(-20), 0, 0), V3(bay - 3, 0.25, 4.6), M.SmoothPlastic, i % 2 == 0 and col or C3(224, 218, 206), { CanCollide = false })
			end
			local s = q(f * CF(0, 12.2, -0.75), V3(math.min(L - 6, 30), 3, 0.5), M.SmoothPlastic, C3(32, 34, 38), { CanCollide = false })
			local g = Instance.new("SurfaceGui")
			g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 30, 0.6
			local t = Instance.new("TextLabel")
			t.Size, t.BackgroundTransparency, t.Text, t.TextColor3, t.TextScaled = UDim2.fromScale(1, 1), 1, o.shop, C3(255, 236, 200), true
			t.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
			t.Parent = g
			g.Parent = s
		end
	end
	if not o.open then
		-- verschlossen: spiegelndes Glas vor dunklem Kern
		p(0, H / 2, 0, w - 2.6, H - 1, d - 2.6, M.Glass, o.glas or GLAS, { Reflectance = 0.22 })
		p(0, H - 0.4, 0, w - 1, 0.8, d - 1, M.Concrete, C3(128, 126, 122))
	else
		local iw, id = w - 2.4, d - 2.4
		local sl = math.min(22, iw - 8) -- Länge des Treppenlochs
		p(0, -0.35, 0, iw, 0.7, id, M.CeramicTiles, C3(168, 160, 146))
		for k = 1, fl do
			local y = k * FH - 0.5
			local s = k % 2 == 0 and 1 or -1
			if w >= 32 then
				zimmer(p, (k - 1) * FH, iw, id, fr)
			end
			local hz = id / 2 - 4.5 -- Treppe an der Rückwand
			local m, c = k == fl and M.Concrete or M.WoodPlanks, k == fl and C3(136, 134, 130) or C3(122, 98, 74)
			p(0, y, -4.5, iw, 1, id - 9, m, c)
			p(-s * (sl / 2), y, hz, iw - sl, 1, 9, m, c)
			-- schräge Treppe mit sichtbaren Stufen
			local hx = s * (iw / 2 - sl / 2)
			local run = sl - 1
			local a = math.atan2(FH, run)
			p(hx, y - FH / 2 + 0.1, hz, 1, 1, 1, m, c, { CFrame = base * CF(hx, y - FH / 2 + 0.05, hz) * CFrame.Angles(0, 0, s * a), Size = V3(math.sqrt(run * run + FH * FH), 0.9, 7.6), Material = M.Concrete, Color = C3(150, 146, 140) })
			for i = 1, 10 do
				local t = (i - 0.5) / 10
				p(hx + s * (t - 0.5) * run, y - FH + t * FH + 0.72, hz, run / 10 + 0.1, 0.5, 7.6, M.Concrete, C3(164, 160, 152), DECO)
			end
			p(hx, y + 2.2, hz - 4.7, sl, 3.4, 0.4, M.Metal, C3(70, 74, 80))
			-- Zwischenwand mit Durchgang
			if k <= fl and w > 40 then
				local wy = (k - 1) * FH + 6
				p(-s * 6, wy, -id / 4 - 1 - 3, 0.8, 12, id / 2 - 10, M.Plaster, C3(198, 192, 180))
			end
			if k < fl or true then
				local lp = p(0, y - 0.7, -4, 6, 0.3, 1.2, M.Neon, C3(255, 238, 205), DECO)
				local l = Instance.new("PointLight")
				l.Range, l.Brightness, l.Color, l.Shadows = 26, 0.9, C3(255, 232, 196), false
				l.Parent = lp
			end
		end
	end
	-- Dach: Brüstung, Lüftung, Aufbau
	for side = 0, 3 do
		local L = side % 2 == 0 and w or d
		local D = side % 2 == 0 and d or w
		local f = base * CFrame.Angles(0, rad(side * 90), 0) * CF(0, 0, -D / 2)
		q(f * CF(0, H + 2, 0.9), V3(L, 3.2, 1.2), mat, wall)
	end
	local r2 = Random.new(math.floor(x * 7 + z * 13) + 99)
	for _ = 1, o.open and 2 or 4 do
		local ax, az = r2:NextNumber(-w / 2 + 7, w / 2 - 7), r2:NextNumber(-d / 2 + 6, d / 2 - 14)
		p(ax, H + 2, az, 6, 3.4, 4.4, M.Metal, C3(172, 174, 172))
		p(ax, H + 3.75, az, 0.3, 3.4, 3.4, M.DiamondPlate, C3(70, 72, 74), { Shape = Enum.PartType.Cylinder, CFrame = base * CF(ax, H + 3.75, az) * CFrame.Angles(0, 0, rad(90)) })
	end
	-- Antenne und Schüssel
	local ax = r2:NextNumber(-w / 3, w / 3)
	p(ax, H + 6, -d / 2 + 4, 0.25, 12, 0.25, M.Metal, C3(70, 72, 76), DECO)
	for i = 0, 2 do
		p(ax, H + 8.4 + i * 1.5, -d / 2 + 4, 4 - i, 0.14, 0.14, M.Metal, C3(70, 72, 76), DECO)
	end
	q(base * CF(-ax, H + 3.4, d / 2 - 4) * CFrame.Angles(rad(35), rad(40), 0) * CFrame.Angles(0, rad(90), 0), V3(0.3, 3.4, 3.4), M.Metal, C3(206, 206, 200), { Shape = Enum.PartType.Cylinder, CanCollide = false, CanQuery = false, CastShadow = false })
	return base
end

---------------------------------------------------------------- Dorfhaus mit Satteldach
local LADEN = { C3(62, 92, 84), C3(112, 58, 46), C3(70, 84, 112), C3(120, 104, 62) }
local function dorfhaus(x, z, w, d, yaw, o)
	o = o or {}
	local base = CF(x, Y + 0.3, z) * CFrame.Angles(0, rad(yaw), 0)
	local wall = o.wall or C3(214, 202, 180)
	grund("h", x, z, w, d, yaw)
	local h = 11
	local function p(cx, cy, cz, sx, sy, sz, m, c, k)
		return q(base * CF(cx, cy, cz), V3(sx, sy, sz), m, c, k)
	end
	p(0, -0.4, 0, w + 1, 1, d + 1, M.Concrete, C3(150, 146, 140))
	for s = -1, 1, 2 do
		-- lange Seite: Tür in der Mitte, zwei Fenster
		local zz = s * (d / 2 - 0.5)
		for t = -1, 1, 2 do
			p(t * (w / 2 - 1.6), h / 2, zz, 3.2, h, 1, M.Plaster, wall)
			p(t * 4.6, h / 2, zz, 3.4, h, 1, M.Plaster, wall)
			local a, b = 6.3, w / 2 - 3.2
			p(t * (a + b) / 2, 1.8, zz, b - a, 3.6, 1, M.Plaster, wall)
			p(t * (a + b) / 2, h - 1, zz, b - a, 2, 1, M.Plaster, wall)
			-- Fensterläden, Blumenkasten
			local lc = LADEN[math.floor(math.abs(x + z)) % #LADEN + 1]
			for _, xx in { a - 0.8, b + 0.8 } do
				p(t * xx, 6.7, zz + s * 0.62, 1.5, 5.6, 0.18, M.WoodPlanks, lc, DECO)
			end
			p(t * (a + b) / 2, 4.3, zz + s * 0.95, b - a - 0.4, 0.8, 0.8, M.Wood, C3(110, 72, 50), DECO)
			p(t * (a + b) / 2, 4.9, zz + s * 0.95, b - a - 0.7, 0.6, 0.7, M.LeafyGrass, C3(84, 112, 56), DECO)
			p(t * (a + b) / 2, 3.75, zz + s * 0.3, b - a + 0.6, 0.35, 1.4, M.WoodPlanks, C3(96, 74, 54))
		end
		p(0, h - 1.2, zz, 6, 2.4, 1, M.Plaster, wall)
		p(0, h - 2.3, zz + s * 0.2, 6.2, 0.6, 1.2, M.Wood, C3(92, 70, 52))
		-- kurze Seite mit Giebel
		p(s * (w / 2 - 0.5), h / 2, -d / 4 - 1, 1, h, d / 2 - 4, M.Plaster, wall)
		p(s * (w / 2 - 0.5), h / 2, d / 4 + 1, 1, h, d / 2 - 4, M.Plaster, wall)
		p(s * (w / 2 - 0.5), 1.8, 0, 1, 3.6, 7, M.Plaster, wall)
		p(s * (w / 2 - 0.5), h - 1, 0, 1, 2, 7, M.Plaster, wall)
		local gh = d / 2 * 0.62
		for t = -1, 1, 2 do
			local wd = Instance.new("WedgePart")
			wd.Anchored, wd.Size, wd.Material, wd.Color = true, V3(1, gh, d / 2), M.Plaster, wall
			wd.CFrame = base * CF(s * (w / 2 - 0.5), h + gh / 2, t * d / 4) * CFrame.Angles(0, t > 0 and math.pi or 0, 0)
			wd.Parent = G
			count += 1
		end
		local a = math.atan(0.62)
		local sl = (d / 2 + 2.4) / math.cos(a)
		p(0, 0, 0, 1, 1, 1, M.ClayRoofTiles, o.roof or C3(164, 88, 62), { Size = V3(w + 3, 0.9, sl), CFrame = base * CF(0, h + (d / 4 - 1.2 + 0.6) * 0.62 + 0.4, s * (d / 4 + 1.2)) * CFrame.Angles(s * a, 0, 0) })
	end
	p(0, h + 0.1, 0, w - 1.5, 0.5, d - 1.5, M.WoodPlanks, C3(134, 108, 82))
	p(w * 0.28, h + d * 0.31 + 1.5, d * 0.12, 3, 7, 3, M.Brick, C3(142, 84, 68))
	-- Hängelampe, Teppich, Regal, Bett
	p(0, h - 1.6, 0, 0.12, 3, 0.12, M.Metal, C3(40, 40, 42), DECO)
	p(0, h - 3.3, 0, 1.6, 0.8, 1.6, M.SmoothPlastic, C3(226, 200, 150), DECO)
	p(0, 0.14, 0, w * 0.4, 0.08, d * 0.36, M.SmoothPlastic, LADEN[math.floor(math.abs(x)) % 4 + 1], DECO)
	p(w / 2 - 1.7, 3, -d / 2 + 4, 1.2, 6, 4.4, M.WoodPlanks, C3(104, 78, 54), DECO)
	p(-w / 2 + 3.6, 1, d / 2 - 4.6, 4, 1.3, 6.2, M.SmoothPlastic, C3(196, 186, 164), DECO)
	p(-w / 2 + 3.6, 1.75, d / 2 - 5.4, 4.1, 0.3, 4.4, M.SmoothPlastic, LADEN[math.floor(math.abs(z)) % 4 + 1], DECO)
	p(w * 0.28, h + d * 0.31 + 5.2, d * 0.12, 3.6, 0.5, 3.6, M.Concrete, C3(120, 116, 110), DECO)
	-- Möbel als Deckung
	p(-w / 2 + 5, 1.4, -d / 2 + 4, 6, 2.8, 3, M.Wood, C3(118, 88, 62))
	p(w / 2 - 5, 1.6, d / 2 - 4.5, 4, 3.2, 4, M.WoodPlanks, C3(138, 104, 72))
end

---------------------------------------------------------------- Halle mit Rolltoren
local function halle(x, z, w, d, h, yaw, o)
	o = o or {}
	local base = CF(x, Y + 0.25, z) * CFrame.Angles(0, rad(yaw or 0), 0)
	local wall, trim = o.wall or C3(150, 158, 162), o.trim or C3(74, 84, 96)
	grund("h", x, z, w, d, yaw)
	local function p(cx, cy, cz, sx, sy, sz, m, c, k)
		return q(base * CF(cx, cy, cz), V3(sx, sy, sz), m, c, k)
	end
	p(0, -0.4, 0, w, 1, d, M.Concrete, C3(142, 140, 136))
	local tw = o.tor or 22
	local th = math.min(h - 4, o.torh or 16)
	for s = -1, 1, 2 do
		local zz = s * (d / 2 - 0.5)
		for t = -1, 1, 2 do
			local L = (w - tw) / 2
			p(t * (tw / 2 + L / 2), h / 2, zz, L, h, 1, M.Metal, wall)
			p(t * (tw / 2 + L / 2), 2, zz, L + 0.1, 4, 1.3, M.Concrete, C3(150, 148, 142))
			p(t * (tw / 2 + 0.4), th / 2, zz, 0.9, th, 1.6, M.Metal, o.acc or C3(214, 170, 50))
		end
		p(0, (h + th) / 2, zz, tw, h - th, 1, M.Metal, wall)
		p(0, th - 0.9, zz, tw, 2.2, 1.5, M.Metal, trim)
		-- Seiten mit Fensterband
		local xx = s * (w / 2 - 0.5)
		p(xx, 4, 0, 1, 8, d - 1, M.Metal, wall)
		p(xx, h - 3, 0, 1, 6, d - 1, M.Metal, wall)
		p(xx, (h + 2) / 2, 0, 0.3, h - 14, d - 1, M.Glass, C3(120, 146, 156), { Transparency = 0.35 })
		for i = 0, 4 do
			p(xx - s * 0.8, h / 2, -d / 2 + 1.5 + i * (d - 3) / 4, 1.2, h, 1.2, M.Metal, trim)
		end
	end
	-- Werkstatt-Ecken: Regal mit Kisten, Werkbank, Fässer; Warnstreifen vor den Toren
	local hr = Random.new(math.floor(math.abs(x + z * 3)))
	for s = -1, 1, 2 do
		local xx = s * (w / 2 - 3)
		for k = 0, 2 do
			p(xx, 1 + k * 3.4, s * (d / 2 - 8), 3, 0.25, 9, M.Metal, C3(92, 100, 112), DECO)
			for i = -1, 1 do
				if hr:NextNumber() < 0.8 then
					p(xx, 2.1 + k * 3.4, s * (d / 2 - 8) + i * 2.8, 2.2, hr:NextNumber(1.2, 2), 2.2, M.Cardboard, C3(170, 134, 92), DECO)
				end
			end
		end
		for i = -1, 1, 2 do
			p(xx, 4.4, s * (d / 2 - 8) + i * 4.4, 2.8, 8.8, 0.25, M.Metal, C3(72, 80, 92))
		end
		p(xx, 1.7, -s * (d / 2 - 8), 3, 3.4, 8, M.WoodPlanks, C3(116, 92, 66))
		p(xx, 3.7, -s * (d / 2 - 7), 1.4, 0.7, 2, M.Metal, C3(176, 58, 44), DECO)
		for i = 0, 2 do
			q(base * CF(s * (w / 2 - 6.5 - i * 2.2), 1.7, -s * (d / 2 - 3)) * CFrame.Angles(0, 0, rad(90)), V3(3.4, 2.1, 2.1), M.Metal, ({ C3(60, 88, 118), C3(150, 60, 44), C3(74, 84, 62) })[i + 1], { Shape = Enum.PartType.Cylinder })
		end
		for i = 0, math.floor(tw / 3) - 1 do
			p(-tw / 2 + 1.5 + i * 3, 0.13, s * (d / 2 - 2), 1.5, 0.04, 2.4, M.SmoothPlastic, i % 2 == 0 and C3(206, 166, 50) or C3(40, 40, 42), DECO)
		end
	end
	-- Dach leicht geneigt
	local a = rad(o.dach or 9)
	for s = -1, 1, 2 do
		local L = (w / 2 + 1.6) / math.cos(a)
		p(0, 0, 0, 1, 1, 1, M.Metal, o.roof or C3(112, 120, 126), { Size = V3(L, 0.8, d + 3), CFrame = base * CF(s * (w / 4 + 0.5), h + math.tan(a) * w / 4 + 0.2, 0) * CFrame.Angles(0, 0, -s * a) })
		local gh = math.tan(a) * w / 2
		for t = -1, 1, 2 do
			local wd = Instance.new("WedgePart")
			wd.Anchored, wd.Size, wd.Material, wd.Color = true, V3(1, gh, w / 2), M.Metal, wall
			wd.CFrame = base * CF(t * w / 4, h + gh / 2, s * (d / 2 - 0.5)) * CFrame.Angles(0, rad(-90 * t), 0)
			wd.Parent = G
			count += 1
		end
	end
	for i = -1, 1 do
		local b = p(0, h - 1.2, i * d / 3.4, w - 3, 1, 1, M.Metal, trim)
		b.CanCollide = false
		local lp = p(0, h - 2, i * d / 3.4, 8, 0.3, 1.4, M.Neon, C3(240, 244, 255), DECO)
		if i == 0 then
			local l = Instance.new("PointLight")
			l.Range, l.Brightness, l.Color = 50, 1.2, C3(235, 240, 255)
			l.Parent = lp
		end
	end
	return base
end

---------------------------------------------------------------- Container, Mauer, Flagge
local CONT = { C3(150, 52, 40), C3(36, 84, 124), C3(56, 104, 74), C3(196, 124, 40), C3(178, 178, 172), C3(74, 80, 88), C3(92, 60, 88) }
local function container(x, y, z, yaw, c, open)
	c = CONT[c or rng:NextInteger(1, #CONT)]
	local base = CF(x, y, z) * CFrame.Angles(0, rad(yaw), 0)
	local dark = c:Lerp(Color3.new(), 0.35)
	if open then
		-- hohl: man kann durchlaufen
		q(base * CF(0, 0.3, 0), V3(8.6, 0.6, 21), M.WoodPlanks, C3(110, 88, 66))
		q(base * CF(0, 8.6, 0), V3(8.6, 0.5, 21), M.Metal, c)
		for s = -1, 1, 2 do
			q(base * CF(s * 4.1, 4.4, 0), V3(0.4, 8.2, 21), M.Metal, c)
		end
	else
		q(base * CF(0, 4.45, 0), V3(8, 8.3, 20.6), M.Metal, c)
	end
	for s = -1, 1, 2 do
		for i = -3, 3 do
			q(base * CF(s * 4.12, 4.4, i * 2.8), V3(0.35, 7.5, 1.1), M.Metal, c, DECO)
		end
		for t = -1, 1, 2 do
			q(base * CF(s * 4.05, 4.45, t * 10.3), V3(0.7, 8.9, 0.7), M.Metal, dark, DECO)
		end
		q(base * CF(s * 4.05, 8.7, 0), V3(0.7, 0.5, 20.6), M.Metal, dark, DECO)
		q(base * CF(s * 4.05, 0.3, 0), V3(0.7, 0.6, 20.6), M.Metal, dark, DECO)
		if not open then
			q(base * CF(0, 4.45, s * 10.38), V3(0.25, 7.6, 0.2), M.Metal, dark, DECO)
			for t = -1, 1, 2 do
				q(base * CF(t * 1.6, 4.45, s * 10.42), V3(0.25, 7.8, 0.25), M.Metal, C3(190, 190, 186), DECO)
			end
		end
	end
end
local function mauer(x0, z0, x1, z1, h, mat, col)
	local a, b = V3(x0, 0, z0), V3(x1, 0, z1)
	local L = (b - a).Magnitude
	local f = CFrame.lookAt((a + b) / 2, b) + V3(0, Y, 0)
	q(f * CF(0, h / 2 - 0.5, 0), V3(1.2, h + 1, L), mat or M.Concrete, col or C3(158, 154, 146))
	q(f * CF(0, h + 0.2, 0), V3(1.8, 0.5, L), M.Concrete, C3(176, 172, 164))
end
local function reihe(name, x0, z0, x1, z1, step, yaw, size, o)
	local a, b = V3(x0, Y, z0), V3(x1, Y, z1)
	local L = (b - a).Magnitude
	local n = math.max(1, math.floor(L / step))
	for i = 0, n do
		modell(name, a:Lerp(b, i / n), yaw, size, o)
	end
end
-- Straßenlaterne mit Ausleger zur Fahrbahn
local function laterne(x, z, yaw, h)
	h = h or 21
	local b = CF(x, Y + 0.6, z) * CFrame.Angles(0, rad(yaw), 0)
	local c = C3(58, 62, 68)
	q(b * CF(0, 1, 0), V3(1.5, 2, 1.5), M.Metal, c)
	q(b * CF(0, h / 2, 0), V3(0.6, h, 0.6), M.Metal, c)
	q(b * CF(0, h, -2.6), V3(0.45, 0.45, 5.8), M.Metal, c, DECO)
	q(b * CF(0, h - 0.1, -5.4), V3(1.3, 0.5, 3), M.Metal, c, DECO)
	q(b * CF(0, h - 0.4, -5.4), V3(0.9, 0.15, 2.4), M.Neon, C3(255, 240, 214), DECO)
end
local TEAM = { Blue = C3(52, 120, 220), Red = C3(214, 58, 48) }
local function flagge(x, z, h, col)
	q(V3(x, Y + h / 2, z), V3(0.7, h, 0.7), M.Metal, C3(200, 204, 208))
	q(V3(x + 6, Y + h - 4.4, z), V3(11, 7, 0.2), M.SmoothPlastic, col, DECO)
end
local function schluss()
	bereich(nil)
	plans[TEIL] = mine
	Map:SetAttribute("Plaene", HS:JSONEncode(plans))
	local all = {}
	for _, l in plans do
		for _, e in l do
			table.insert(all, e)
		end
	end
	plan.Value = HS:JSONEncode(all)
	local miss = {}
	for k in missing do
		table.insert(miss, k)
	end
	return KARTE .. " Teile " .. count .. (#miss > 0 and " fehlt: " .. table.concat(miss, ", ") or "")
end
