-- Farbton von Modellen anpassen: Textur in ein SurfaceAppearance umhängen, das lässt sich einfärben. Mehrfach ausführbar.
local C3 = Color3.fromRGB
local o = {}
for n, c in { ArmR = C3(92, 96, 80), Oak = C3(120, 130, 90), Pine2 = C3(120, 150, 84), Bush = C3(150, 150, 110), StreetLamp = C3(84, 90, 98), Vest = C3(255, 255, 255), Helmet = C3(255, 255, 255), DesertPalm = C3(200, 196, 160) } do
	local m = game.ServerStorage.Modelle:FindFirstChild(n)
	if m then
		for _, d in m:GetDescendants() do
			if d:IsA("MeshPart") and d.TextureID ~= "" then
				local s = d:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
				s.ColorMapContent = d.TextureContent
				s.Color = c
				s.Parent = d
			end
		end
		table.insert(o, n)
	end
end
return "eingefärbt: " .. table.concat(o, " ")
