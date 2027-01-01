-- Räumt die fertige Karte auf (seit 2.4): nichts schwebt, keine nackten Klötze. Läuft nach k7 auf workspace.Map, vor k9.
-- Eigenständig, damit es auch auf eine schon gepackte Karte passt: KARTE davor setzen.
local V3, CF, rad, C3 = Vector3.new, CFrame.new, math.rad, Color3.fromRGB
local M, T, Map = Enum.Material, workspace.Terrain, workspace.Map
local Modelle = game:GetService("ServerStorage").Modelle
local R = Random.new(2424)
local log = {}
local function zahl(k) log[k] = (log[k] or 0) + 1 end
local rp = RaycastParams.new()
rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Map, T }
local op = OverlapParams.new()
op.FilterType, op.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { Map }
-- für die Suche muss jedes Teil auffindbar sein; am Ende steht alles wieder wie vorher
local stumm = {}
for _, d in Map:GetDescendants() do
	if d:IsA("BasePart") and not d.CanQuery then
		stumm[d] = true
		d.CanQuery = true
	end
end
local function farbe(p, hex) return p.Color:ToHex() == hex end
local function unter(p, weg, off)
	-- Abstand nach unten bis zum nächsten fremden Teil
	local hy = (math.abs(p.CFrame.RightVector.Y) * p.Size.X + math.abs(p.CFrame.UpVector.Y) * p.Size.Y + math.abs(p.CFrame.LookVector.Y) * p.Size.Z) / 2
	local at = (p.CFrame * CF((off or V3()) * p.Size)).Position
	local h = workspace:Raycast(at, V3(0, -120, 0), rp)
	local n = 0
	while h and (weg[h.Instance] or h.Instance == p) and n < 14 do
		n += 1
		h = workspace:Raycast(h.Position - V3(0, 0.02, 0), V3(0, -120, 0), rp)
	end
	return h and p.Position.Y - hy - h.Position.Y or 99
end
local function netz(name, cf, size, o)
	local src = Modelle[name]:FindFirstChildWhichIsA("MeshPart", true)
	local m = src:Clone()
	m.CollisionFidelity = o.fit or Enum.CollisionFidelity.Hull
	m.RenderFidelity = Enum.RenderFidelity.Automatic
	m.Anchored, m.CanTouch, m.Size, m.CFrame = true, false, size, cf
	if o.mat then
		m.TextureID = ""
		m:ClearAllChildren()
		m.Material, m.Color = o.mat, o.col
	end
	m.CanCollide, m.CanQuery, m.CastShadow = o.fest ~= false, o.fest ~= false, o.schatten ~= false
	m.Name, m.Parent = name, o.p
	return m
end

---------------------------------------------------------------- 1. schwarze Pfosten werden verbrannte Bäume, Würfel in Ruinen werden zerbrochene Platten
local waende = {}
for _, p in Map.Krieg:GetChildren() do
	if p:IsA("Part") and p.Material == M.Wood and farbe(p, "2a2420") then
		local h = math.clamp(p.Size.Y * 1.05, 11, 19)
		local fuss = V3(p.Position.X, 300, p.Position.Z)
		local g = workspace:Raycast(fuss, V3(0, -360, 0), (function()
			local q = RaycastParams.new()
			q.FilterType, q.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { T }
			return q
		end)())
		-- nicht in Häusern, Bunkern oder Wracks
		local frei = g and true
		for _, o in g and workspace:GetPartBoundsInBox(CF(g.Position + V3(0, 4.5, 0)), V3(5, 11, 5), op) or {} do
			if o ~= p and o.Transparency < 1 and o.Name ~= "Platte" then frei = false end
		end
		if frei then
			local b = h * R:NextNumber(0.6, 0.72)
			netz("BurntTree", CF(g.Position + V3(0, h / 2 - 0.5, 0)) * CFrame.Angles(R:NextNumber(-0.06, 0.06), R:NextNumber(0, 6.28), R:NextNumber(-0.06, 0.06)), V3(b, h, b), { p = Map.Krieg, fit = Enum.CollisionFidelity.PreciseConvexDecomposition })
			zahl("Baum")
		end
		p:Destroy()
	elseif p:IsA("Part") and p.Material == M.Concrete and math.max(p.Size.X, p.Size.Y, p.Size.Z) < 5 and math.abs(p.Size.Z / p.Size.X - 1.2) < 0.02 and math.abs(p.Size.Y / p.Size.X - 0.7) < 0.02 then
		local s = p.Size.X
		-- zerbrochene Deckenplatten: flach übereinander, mit Bewehrungsstahl
		local g = CF(p.Position.X, p.Position.Y - s * 0.3, p.Position.Z) * CFrame.Angles(0, R:NextNumber(0, 6.28), 0)
		local function platte(cf, size, mat, col, fest)
			local n = Instance.new("Part")
			n.Anchored, n.CanTouch, n.CanCollide, n.CanQuery = true, false, fest, fest
			n.Material, n.Color, n.Size, n.CFrame = mat, col, size, cf
			n.Name, n.Parent = "Platte", Map.Krieg
		end
		platte(g * CF(0, s * 0.16, 0) * CFrame.Angles(R:NextNumber(-0.12, 0.12), 0, R:NextNumber(-0.12, 0.12)), V3(s * 1.7, s * 0.26, s * 1.3), M.Concrete, p.Color, true)
		platte(g * CF(s * 0.3, s * 0.42, s * 0.12) * CFrame.Angles(R:NextNumber(-0.2, 0.2), R:NextNumber(0.4, 1.1), R:NextNumber(0.15, 0.4)), V3(s * 1.2, s * 0.24, s * 0.95), M.Concrete, p.Color:Lerp(Color3.new(), 0.08), true)
		for i = -1, 1 do
			platte(g * CF(s * 0.95, s * 0.2, i * s * 0.32) * CFrame.Angles(0, i * 0.25, R:NextNumber(0.1, 0.5)), V3(s * 0.7, 0.1, 0.1), M.Metal, C3(96, 66, 50), false)
		end
		p:Destroy()
		zahl("Brocken")
	elseif p:IsA("Part") and p.Shape == Enum.PartType.Block and math.abs(p.Size.Z - 1.3) < 0.01 and (p.Material == M.Brick or p.Material == M.Plaster) then
		table.insert(waende, p)
	end
end

---------------------------------------------------------------- 2. Ruinen: Mauerstücke ohne Halt weg, dann zackige Bruchkanten statt Treppenstufen
local function oben(p) return p.Position.Y + p.Size.Y / 2 end
local function fuss(p) return p.Position.Y - p.Size.Y / 2 end
local function nachbar(p, s)
	local c = p.CFrame * V3(s * p.Size.X, 0, 0)
	local l = {}
	for _, w in waende do
		if w.Parent and w ~= p and V3(w.Position.X - c.X, 0, w.Position.Z - c.Z).Magnitude < 0.6 and math.abs(w.CFrame.LookVector:Dot(p.CFrame.LookVector)) > 0.99 then
			table.insert(l, w)
		end
	end
	return l
end
for _ = 1, 4 do
	for _, p in waende do
		if p.Parent then
			local halt = unter(p, {}, V3(0, 0, 0)) < 0.4
			for s = -1, 1, 2 do
				for _, w in nachbar(p, s) do
					-- der Nachbar trägt, wenn er bis zum Boden reicht und hoch genug an diesem Stück anliegt
					if oben(w) - fuss(p) > 2 and unter(w, {}, V3(0, 0, 0)) < 0.4 then halt = true end
				end
			end
			if not halt then
				p:Destroy()
				zahl("Mauer schwebte")
			end
		end
	end
end
local kanten = {}
for _, p in waende do
	if p.Parent then
		local hoch = true
		for _, w in waende do
			if w.Parent and w ~= p and math.abs(w.Position.X - p.Position.X) < 0.3 and math.abs(w.Position.Z - p.Position.Z) < 0.3 and oben(w) > oben(p) then hoch = false end
		end
		if hoch then
			local top = {}
			for s = -1, 1, 2 do
				top[s] = -1e3
				for _, w in nachbar(p, s) do top[s] = math.max(top[s], oben(w)) end
			end
			local s = top[1] > top[-1] and 1 or -1
			local d = top[s] - oben(p)
			local kante, seite
			if d > 0.7 then
				kante, seite = math.min(d, p.Size.X * R:NextNumber(0.75, 1.15)), s
			elseif top[1] < -500 or top[-1] < -500 or R:NextNumber() < 0.75 then
				kante, seite = R:NextNumber(0.8, 2.2), top[1] > top[-1] and 1 or -1
			end
			if kante then table.insert(kanten, { p, kante, seite }) end
		end
	end
end
for _, k in kanten do
	local p, h, s = k[1], k[2], k[3]
	local w = Instance.new("WedgePart")
	w.Anchored, w.CanTouch, w.Material, w.Color = true, false, p.Material, p.Color
	w.Size = V3(p.Size.Z, h, p.Size.X)
	-- hohe Seite des Keils liegt am höheren Nachbarn
	w.CFrame = p.CFrame * CF(0, p.Size.Y / 2 + h / 2, 0) * CFrame.Angles(0, rad(s * 90), 0)
	w.Name, w.Parent = "Bruchkante", p.Parent
	zahl("Bruchkante")
end

---------------------------------------------------------------- 3. Steine neben der Straße: Würfel werden echte Felsbrocken
for _, p in Map.Details:GetChildren() do
	if p:IsA("Part") and p.Shape == Enum.PartType.Block then
		local s = p.Size
		local stein = p.Material == M.Sandstone and math.abs(s.X / s.Y - 1.4) < 0.02 and math.abs(s.Z / s.Y - 1.1) < 0.02
		if stein then
			local k = s.Y
			netz("FelsGrau", CF(p.Position + V3(0, k * 0.1, 0)) * CFrame.Angles(math.pi, R:NextNumber(0, 6.28), 0), V3(k * 1.6, k * 1.05, k * 1.3), { p = Map.Details, fest = false, schatten = k > 1.4, mat = M.Sandstone, col = p.Color })
			p:Destroy()
			zahl("Stein")
		elseif p.Material == M.SmoothPlastic and farbe(p, "baa074") then
			-- Ware auf dem Teppich: Holzkiste statt Klotz
			local g = unter(p, {}, V3()) < 5
			if g then
				netz("Crate2", CF(p.Position + V3(0, 0.55, 0)) * CFrame.Angles(0, R:NextNumber(0, 3), 0), V3(2.5, 2.3, 2.5), { p = Map.Details, fest = false })
			end
			p:Destroy()
			zahl("Kiste")
		end
	end
end
-- Kisten in den Zimmern
for _, p in Map:GetDescendants() do
	if p:IsA("Part") and p.Material == M.WoodPlanks and farbe(p, "967a54") and p.Size == V3(2, 1.8, 2) then
		netz("Crate2", p.CFrame * CF(0, 0.2, 0) * CFrame.Angles(0, R:NextNumber(-0.3, 0.3), 0), V3(2.3, 2.2, 2.3), { p = p.Parent, fest = false })
		p:Destroy()
		zahl("Kiste")
	end
end

-- die großen Felsen standen auf der schmalen Seite wie Schalen: umdrehen
for _, d in Map.Natur:GetDescendants() do
	if d:IsA("MeshPart") and d.MeshId == Modelle.FelsGrau:FindFirstChildWhichIsA("MeshPart", true).MeshId then
		d.CFrame = CF(d.Position) * CFrame.Angles(math.pi, 0, 0) * d.CFrame.Rotation
		zahl("Fels gedreht")
	end
end

---------------------------------------------------------------- 4. Möbel bekommen Füße
for _, p in Map.Details:GetChildren() do
	if p:IsA("Part") then
		if p.Size == V3(0.3, 1.8, 0.2) and p.Material == M.Metal then
			-- Banklehne: Pfosten bis zum Boden
			p.Size = V3(0.3, 3.3, 0.2)
			p.CFrame *= CF(0, -0.75, 0)
			zahl("Bank")
		elseif p.Size == V3(3, 0.6, 6.6) and farbe(p, "6e705c") then
			for x = -1, 1, 2 do
				for z = -1, 1, 2 do
					local f = Instance.new("Part")
					f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch, f.CastShadow = true, false, false, false, false
					f.Material, f.Color, f.Size = M.Metal, C3(74, 78, 82), V3(0.22, 1, 0.22)
					f.CFrame = p.CFrame * CF(x * 1.3, -0.75, z * 3)
					f.Parent = p.Parent
				end
			end
			zahl("Feldbett")
		end
	end
end
-- Schüsseln auf den Dächern: Mast darunter, ohne Dach darunter weg
for _, p in Map:GetDescendants() do
	if p:IsA("Part") and p.Shape == Enum.PartType.Cylinder and p.Size == V3(0.3, 3.4, 3.4) and farbe(p, "cececa") or p:IsA("Part") and p.Size == V3(0.3, 3.4, 3.4) and p.Color == C3(206, 206, 200) then
		local h = workspace:Raycast(p.Position - V3(0, 0.5, 0), V3(0, -9, 0), rp)
		if h and p.Position.Y - h.Position.Y < 5 then
			local l = p.Position.Y - h.Position.Y
			local f = Instance.new("Part")
			f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch, f.CastShadow = true, false, false, false, false
			f.Material, f.Color, f.Size, f.CFrame = M.Metal, C3(70, 72, 76), V3(0.3, l, 0.3), CF(p.Position - V3(0, l / 2, 0))
			f.Parent = p.Parent
			zahl("Schuessel")
		else
			p:Destroy()
			zahl("Schuessel weg")
		end
	end
end

---------------------------------------------------------------- 5. Müllcontainer standen auf der Fahrbahn
local ZIEL = { { -60, 40, -73, 46 }, { 62, 70, 73, 64 } }
for _, m in Map:GetDescendants() do
	if m:IsA("Model") and m.Name == "Dumpster" then
		local at = m:GetBoundingBox().Position
		for _, z in ZIEL do
			if math.abs(at.X - z[1]) < 5 and math.abs(at.Z - z[2]) < 5 then
				m:PivotTo(CF(z[3], at.Y, z[4]) * CFrame.Angles(0, rad(90), 0) * CF(at):Inverse() * m:GetPivot())
				zahl("Container")
			end
		end
	end
end

---------------------------------------------------------------- 6. was knapp über dem Boden schwebt, wird abgesetzt
local P, par = {}, {}
for _, d in Map:GetDescendants() do
	if d:IsA("BasePart") and not (Map:FindFirstChild("Grenze") and d:IsDescendantOf(Map.Grenze)) then
		d.CanQuery = true
		table.insert(P, d)
		par[d] = d
	end
end
for _, d in P do
	if d.Name == "FelsGrau" and d.CanCollide == false or d.Name == "Crate2" and d.CanCollide == false then stumm[d] = true end
	if d.Name == "Platte" and not d.CanCollide then stumm[d] = true end
	if d:IsA("Part") and d.Size == V3(0.22, 1, 0.22) or d:IsA("Part") and d.Size.X == 0.3 and d.Size.Z == 0.3 and d.Color == C3(70, 72, 76) then stumm[d] = true end
end
local function f(a)
	while par[a] ~= a do
		par[a] = par[par[a]]
		a = par[a]
	end
	return a
end
for i, p in P do
	for _, o in workspace:GetPartBoundsInBox(p.CFrame, p.Size + V3(0.2, 0.2, 0.2), op) do
		if par[o] then
			local a, b = f(p), f(o)
			if a ~= b then par[a] = b end
		end
	end
	if i % 1500 == 0 then task.wait() end
end
local C, boden = {}, {}
local tp = RaycastParams.new()
tp.FilterType, tp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { T }
for _, p in P do
	local r = f(p)
	C[r] = C[r] or {}
	table.insert(C[r], p)
	local s = p.Size / 2
	for _, c in { V3(0, 0, 0), V3(1, -1, 1), V3(1, -1, -1), V3(-1, -1, 1), V3(-1, -1, -1), V3(1, 1, 1), V3(-1, 1, -1) } do
		local w = (p.CFrame * CF(c * s)).Position
		local h = workspace:Raycast(V3(w.X, 300, w.Z), V3(0, -360, 0), tp)
		if h and w.Y - h.Position.Y < 0.12 then boden[r] = true end
	end
end
for r, l in C do
	if not boden[r] and #l <= 5 then
		local weg, tief, zier = {}, 99, false
		for _, p in l do
			weg[p] = true
			zier = zier or p.Name == "Platte" or p.Transparency >= 1 or p.Material == M.Plastic
		end
		if not zier then
			for _, p in l do
				for _, c in { V3(), V3(0.4, 0, 0.4), V3(-0.4, 0, 0.4), V3(0.4, 0, -0.4), V3(-0.4, 0, -0.4) } do tief = math.min(tief, unter(p, weg, c)) end
			end
			if tief > 0.08 and tief < 1.2 then
				for _, p in l do p.CFrame -= V3(0, tief - 0.02, 0) end
				zahl("abgesetzt")
			end
		end
	end
end
for d in stumm do
	if d.Parent then d.CanQuery = false end
end
local o = {}
for k, v in log do table.insert(o, k .. " " .. v) end
table.sort(o)
return KARTE .. ": " .. table.concat(o, ", ")
