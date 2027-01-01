-- PORT MERIDIAN, Teil 3: Bäume, Büsche, Felsen, Grenzen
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
streu(130, 11, baum("Pine2", 34, 56, 0.42), -985, -560, 985, -300)
streu(84, 13, baum("Oak", 24, 36, 0.92), -980, -420, 980, 236)
streu(40, 10, baum("Pine2", 30, 44, 0.42), -980, 40, 980, 230)
streu(48, 9, function(g) local s = rng:NextNumber(0.5, 1.25) modell("FelsGrau", g - V3(0, 3 * s, 0), rng:NextNumber(0, 360), V3(24, 16, 20) * s, { tint = nil }) end, -980, -520, 980, 230, 0.4)
streu(110, 4, function(g) local s = rng:NextNumber(0.8, 1.5) modell("Bush", g - V3(0, 0.6, 0), rng:NextNumber(0, 360), V3(8, 5.6, 8) * s, { ghost = true, noShadow = true }) end, -980, -420, 980, 236, 0.85)
-- Bäume in Stadt und Dorf
for _, s in { { -40, 2 }, { 40, 2 }, { -40, 62 }, { 40, 62 }, { -350, 146 }, { -412, 140 }, { -318, 146 } } do
	local h = 22
	modell("Oak", V3(s[1], Y + 0.4, s[2]), s[1] * 7, V3(h * 0.85, h, h * 0.85), { ghost = true })
	q(V3(s[1], Y + 7, s[2]), V3(2, 14, 2), M.Wood, C3(90, 70, 52), { Transparency = 1 })
end
-- unsichtbare Grenze am Rand
bereich("Grenze")
local b = map.bounds
for _, w in { { (b[1] + b[3]) / 2, b[2], b[3] - b[1], 4 }, { (b[1] + b[3]) / 2, b[4], b[3] - b[1], 4 }, { b[1], (b[2] + b[4]) / 2, 4, b[4] - b[2] }, { b[3], (b[2] + b[4]) / 2, 4, b[4] - b[2] } } do
	q(V3(w[1], 90, w[2]), V3(w[3], 260, w[4]), M.SmoothPlastic, C3(0, 0, 0), { Transparency = 1, CanQuery = false, CastShadow = false })
end
return schluss()
