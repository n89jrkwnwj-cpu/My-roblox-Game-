-- Gelände einer Karte in Streifen. Davor stehen Maps, KARTE, CX0, CX1 (Zellen).
local map = Maps.use(KARTE)
local T, Mt = workspace.Terrain, Enum.Material
local V3 = Vector3.new
local X0, Z0, Y0 = math.floor(-map.size.X / 8) * 4, math.floor(-map.size.Z / 8) * 4, -32 -- am 4er-Raster
local NZ, NY, ch = map.size.Z / 4, 60, 25
local function top(h, sl, w, n, n2, x, z)
	if w > 0.9 then
		for _, r in map.pave do
			if x > r[1] and x < r[3] and z > r[2] and z < r[4] then return Mt[r[5]] end
		end
	end
	if map.desert then
		if h < 1.5 then return Mt.Mud end
		if sl > 0.8 + n * 0.25 then return Mt.Sandstone end
		return n2 > 0.42 and Mt.Ground or Mt.Sand
	end
	if h < 6.4 + n * 2 and w < 0.7 then return Mt.Sand end
	if sl > 1.15 + n * 0.3 then return Mt.Rock end
	if w > 0.92 then return n2 > 0.12 and Mt.Ground or Mt.Grass end
	return n2 > 0.3 and Mt.Ground or n > -0.1 and Mt.LeafyGrass or Mt.Grass
end
for cx = CX0, CX1, ch do
	for cz = 0, NZ - 1, ch do
		local mats, occ, hs = table.create(ch), table.create(ch), {}
		local hi = 0
		for i = 0, ch + 1 do
			hs[i] = {}
			for k = 0, ch + 1 do
				local h, w = Maps.height(map, X0 + (cx + i - 0.5) * 4, Z0 + (cz + k - 0.5) * 4)
				hs[i][k] = { h - 2.4, w }
				hi = math.max(hi, h)
			end
		end
		local ny = math.min(NY, math.ceil((math.max(hi, 4) - Y0) / 4) + 2)
		for i = 1, ch do
			mats[i], occ[i] = table.create(ny), table.create(ny)
			for j = 1, ny do mats[i][j], occ[i][j] = table.create(ch), table.create(ch) end
			for k = 1, ch do
				local h, w = hs[i][k][1], hs[i][k][2]
				local sl = math.max(math.abs(hs[i + 1][k][1] - hs[i - 1][k][1]), math.abs(hs[i][k + 1][1] - hs[i][k - 1][1])) / 8
				local x, z = X0 + (cx + i - 0.5) * 4, Z0 + (cz + k - 0.5) * 4
				local m = top(h, sl, w, math.noise(x / 27, z / 27, 1.7), math.noise(x / 60, z / 60, 9.1) + math.noise(x / 17, z / 17, 4.4) * 0.35, x, z)
				for j = 1, ny do
					local yb = Y0 + (j - 1) * 4
					local o = math.clamp((h - yb) / 4, 0, 1)
					if o > 0.02 then
						mats[i][j][k], occ[i][j][k] = h - yb > 9 and (map.desert and Mt.Sandstone or Mt.Rock) or m, o
					elseif yb < 0 then
						mats[i][j][k], occ[i][j][k] = Mt.Water, 1
					else
						mats[i][j][k], occ[i][j][k] = Mt.Air, 0
					end
				end
			end
		end
		T:WriteVoxels(Region3.new(V3(X0 + cx * 4, Y0, Z0 + cz * 4), V3(X0 + (cx + ch) * 4, Y0 + ny * 4, Z0 + (cz + ch) * 4)), 4, mats, occ)
	end
	task.wait()
end
return "ok " .. CX0
