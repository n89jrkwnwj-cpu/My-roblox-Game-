-- Felsen ohne Bildtextur: nehmen das gleiche Material wie das Gelände. Mehrfach ausführbar.
local L = game.ServerStorage.Modelle
local o = {}
for n, a in {
	Fels1 = { "Rock1", Enum.Material.Sandstone, Color3.fromRGB(176, 128, 88) },
	Fels2 = { "Rock2", Enum.Material.Sandstone, Color3.fromRGB(190, 146, 104) },
	FelsGrau = { "Rock1", Enum.Material.Rock, Color3.fromRGB(112, 112, 110) },
} do
	local alt = L:FindFirstChild(n)
	if alt then
		alt:Destroy()
	end
	local m = L[a[1]]:Clone()
	m.Name = n
	for _, d in m:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			d:Destroy()
		elseif d:IsA("MeshPart") then
			d.TextureID, d.Material, d.Color = "", a[2], a[3]
		end
	end
	m.Parent = L
	table.insert(o, n)
end
return "Felsen: " .. table.concat(o, " ")
