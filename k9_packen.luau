-- Vorher prüfen, dass kein Bereich fehlt (Liste aus den k2/k3/k4-Dateien)
local SOLL = {
	harbor = { "Strassen", "Gehwege", "Stadt Nord", "Stadt Mitte", "Stadt Sued", "Strassenmoebel", "Flugplatz", "Hafen", "Industrie", "Dorf", "Basis Blue", "Basis Red", "Krieg", "Details", "Natur", "Grenze" },
	canyon = { "Strassen", "Bruecke", "Altstadt", "Raffinerie", "Oelfeld", "Aussenposten", "Basis Blau", "Basis Rot", "Krieg", "Details", "Natur", "Grenze" },
}
for _, n in SOLL[KARTE] do
	assert(workspace.Map:FindFirstChild(n), KARTE .. ": Bereich fehlt: " .. n)
end
-- Fertige Karte aus der Welt nach ServerStorage.Karten.<id> legen, damit der Server sie im Spiel wechseln kann.
local SS = game:GetService("ServerStorage")
local K = SS:FindFirstChild("Karten") or Instance.new("Folder", SS)
K.Name = "Karten"
local old = K:FindFirstChild(KARTE)
if old then
	old:Destroy()
end
local F = Instance.new("Folder")
F.Name = KARTE
local A = Instance.new("Folder", F)
A.Name = "Gelaende"
local B = Instance.new("Folder", F)
B.Name = "Map"
local map = Maps.use(KARTE)
local X0, Z0 = -map.size.X / 8, -map.size.Z / 8
local n = 0
for x = X0, -X0 - 1, 64 do
	for z = Z0, -Z0 - 1, 64 do
		local lo = Vector3int16.new(math.floor(x), -8, math.floor(z))
		local hi = Vector3int16.new(math.floor(math.min(x + 64, -X0)), 56, math.floor(math.min(z + 64, -Z0)))
		local r = workspace.Terrain:CopyRegion(Region3int16.new(lo, hi))
		r.Name = "R" .. n
		r:SetAttribute("Ecke", Vector3.new(lo.X, lo.Y, lo.Z))
		r.Parent = A
		n += 1
	end
end
for _, c in workspace.Map:GetChildren() do
	c:Clone().Parent = B
end
F.Parent = K
return "gepackt " .. KARTE .. " " .. n .. " Geländestücke, " .. #B:GetDescendants() .. " Objekte"
