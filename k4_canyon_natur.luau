-- DUST CANYON, Teil 3: Bäume, Büsche, Felsen, Grenzen
bereich("Natur")
local T = workspace.Terrain
local rp = RaycastParams.new()
rp.FilterType, rp.FilterDescendantsInstances, rp.IgnoreWater = Enum.RaycastFilterType.Include, { T, Map }, true
local spots = {}
local function frei(x, z, r)
	for _, s in spots do
		if (s[1] - x) ^ 2 + (s[2] - z) ^ 2 < (s[3] + r) ^ 2 then return false end
	end
	return true
end
local function boden(x, z)
	local r = workspace:Raycast(V3(x, 300, z), V3(0, -330, 0), rp)
	return r and r.Instance == T and r.Position, r and r.Normal, r and r.Material
end
local function streu(n, r, f, x0, z0, x1, z1, maxW)
	local k, tries = 0, 0
	while k < n and tries < n * 14 do
		tries += 1
		local x, z = rng:NextNumber(x0, x1), rng:NextNumber(z0, z1)
		local _, w = Maps.height(map, x, z)
		if w < (maxW or 0.55) and frei(x, z, r) then
			local g, nr, mt = boden(x, z)
			if g and g.Y > 5 and nr.Y > 0.72 and mt ~= M.Sand then
				k += 1
				table.insert(spots, { x, z, r })
				f(g, x, z)
			end
		end
	end
	return k
end
local function baum(name, h0, h1, b)
	return function(g)
		local h = rng:NextNumber(h0, h1)
		modell(name, g - V3(0, 0.8, 0), rng:NextNumber(0, 360), V3(h * b, h, h * b), { ghost = true })
		-- schmaler Stamm hält auf, die Krone nicht
		q(g + V3(0, 6, 0), V3(2, 14, 2), M.Wood, C3(90, 70, 52), { Transparency = 1, CastShadow = false })
	end
end
streu(38, 26, function(g) local s = rng:NextNumber(0.5, 1.15) modell(rng:NextNumber() < 0.5 and "Fels1" or "Fels2", g - V3(0, 7 * s, 0), rng:NextNumber(0, 360), V3(62, 48, 50) * s, { fit = EXAKT }) end, -915, -410, 915, 410, 0.2)
streu(64, 9, function(g) local s = rng:NextNumber(0.5, 1.3) modell(rng:NextNumber() < 0.5 and "Fels1" or "Fels2", g - V3(0, 3 * s, 0), rng:NextNumber(0, 360), V3(22, 15, 19) * s) end, -915, -410, 915, 410, 0.5)
streu(110, 7, function(g) local h = rng:NextNumber(9, 17) modell("Saguaro", g - V3(0, 0.6, 0), rng:NextNumber(0, 360), V3(h * 0.45, h, h * 0.4)) end, -915, -410, 915, 410, 0.75)
streu(32, 12, baum("DesertPalm", 24, 34, 0.55), -915, -410, 915, 410, 0.4)
for _, s in { { -262, -164 }, { -150, -164 }, { -262, -250 }, { -205, -186 }, { -330, -240 }, { -104, -240 }, { -900, 70 }, { 900, -70 } } do
	modell("DesertPalm", V3(s[1], Y, s[2]), s[1] * 7, V3(15, 28, 15), { ghost = true })
	q(V3(s[1], Y + 7, s[2]), V3(1.6, 14, 1.6), M.Wood, C3(90, 70, 52), { Transparency = 1 })
end
-- Felsen und Deckung unten am Bach
for z = -300, 300, 34 do
	local x = -40 * math.sin(z / 150) + (z % 68 == 0 and 21 or -22)
	local g = boden(x, z)
	if g and math.abs(z) > 30 then modell(z % 68 == 0 and "Fels1" or "Fels2", g - V3(0, 2, 0), z * 3, V3(15, 11, 13)) end
end
-- unsichtbare Grenze am Rand
bereich("Grenze")
local b = map.bounds
for _, w in { { (b[1] + b[3]) / 2, b[2], b[3] - b[1], 4 }, { (b[1] + b[3]) / 2, b[4], b[3] - b[1], 4 }, { b[1], (b[2] + b[4]) / 2, 4, b[4] - b[2] }, { b[3], (b[2] + b[4]) / 2, 4, b[4] - b[2] } } do
	q(V3(w[1], 90, w[2]), V3(w[3], 260, w[4]), M.SmoothPlastic, C3(0, 0, 0), { Transparency = 1, CanQuery = false, CastShadow = false })
end
return schluss()
