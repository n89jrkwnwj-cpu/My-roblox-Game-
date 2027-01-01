-- Setzt die kleinen Zielfernrohre auf Gewehr, Dreischuss, Maschinengewehr und Revolver (Config: optic).
-- Schreibt in ServerStorage.Modelle (<Name>2) und ReplicatedStorage.Models. Mehrfach ausführbar, nach zusammenbau.luau.
local V3, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
-- oben: Höhe der Schiene, z: Lage, s: Größe (die Modelle sind verschieden groß gebaut)
local AN = { Rifle = { 0.585, -0.08, 1 }, Burst = { 0.5, -0.06, 1.1 }, LMG = { 0.325, 0.06, 0.54 }, Magnum = { 0.47, -0.16, 1.02 } }
local out = {}
for name, a in AN do
	for _, m in { game.ServerStorage.Modelle[name .. "2"], game.ReplicatedStorage.Models[name] } do
		for _, d in m:GetChildren() do
			if d.Name == "optik" then d:Destroy() end
		end
		local vor = m:GetPivot()
		local k = a[3] * m:GetScale()
		local function teil(size, at, col, mat, rund, x)
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = "optik", true, false, false, false, false, true
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.Size, p.Color, p.Material = size * k, col, mat
			p.Shape = rund and Enum.PartType.Cylinder or Enum.PartType.Block
			local c = CF(V3(0, a[1] * m:GetScale(), a[2] * m:GetScale()) + at * k)
			p.CFrame = vor * c * (rund == "hoch" and CFrame.Angles(0, 0, math.rad(90)) or rund and CFrame.Angles(0, math.rad(90), 0) or CF())
			for i, v in x or {} do p[i] = v end
			p.Parent = m
		end
		local S, D, ME, H = C3(34, 36, 40), C3(22, 23, 26), Enum.Material.Metal, 0.13
		teil(V3(0.05, 0.07, 0.07), V3(0, 0.03, -0.13), D, ME)
		teil(V3(0.05, 0.07, 0.07), V3(0, 0.03, 0.12), D, ME)
		teil(V3(0.46, 0.115, 0.115), V3(0, H, 0), S, ME, true)
		teil(V3(0.15, 0.175, 0.175), V3(0, H, -0.25), S, ME, true)
		teil(V3(0.11, 0.155, 0.155), V3(0, H, 0.24), D, ME, true)
		teil(V3(0.06, 0.07, 0.07), V3(0, H + 0.075, 0), D, ME, "hoch")
		teil(V3(0.012, 0.145, 0.145), V3(0, H, -0.322), C3(70, 120, 170), Enum.Material.Glass, true, { Reflectance = 0.35 })
		teil(V3(0.012, 0.125, 0.125), V3(0, H, 0.292), C3(40, 60, 90), Enum.Material.Glass, true, { Reflectance = 0.2 })
		assert((m:GetPivot().Position - vor.Position).Magnitude < 0.001, name .. ": Drehpunkt verschoben")
	end
	table.insert(out, string.format("%s Achse %.3f", name, a[1] + 0.13 * a[3]))
end
return table.concat(out, ", ")
