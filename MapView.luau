-- Zeichnet die Karte von oben aus einfachen Flächen: Gelände, Straßen, Häuser. Für Einsatzkarte und kleine Karte.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maps = require(ReplicatedStorage.Shared.Maps)
local V = {}

local function tone(h, w, x, z)
	if Maps.map.desert then
		if h < 1 then
			return Color3.fromRGB(58, 92, 98)
		elseif h < 26 then
			return h < 12 and Color3.fromRGB(104, 74, 54) or Color3.fromRGB(122, 88, 62)
		elseif h > 58 then
			return h > 90 and Color3.fromRGB(118, 82, 60) or Color3.fromRGB(136, 98, 70)
		end
		return w > 0.92 and Color3.fromRGB(170, 140, 104) or h > 46 and Color3.fromRGB(172, 136, 96) or Color3.fromRGB(160, 126, 88)
	end
	if h < 1.2 then
		return h < -8 and Color3.fromRGB(30, 56, 78) or Color3.fromRGB(38, 70, 92)
	elseif h < 6.4 then
		return Color3.fromRGB(150, 138, 108)
	elseif h > 62 then
		return h > 92 and Color3.fromRGB(104, 106, 104) or Color3.fromRGB(86, 90, 84)
	elseif w > 0.92 then
		return Color3.fromRGB(78, 84, 78)
	end
	local n = h > 34 and 2 or h > 20 and 1 or 0
	return Color3.fromRGB(58 + n * 9, 74 + n * 7, 56 + n * 7)
end
-- cell: Rastergröße in Studs. Gleiche Nachbarn werden zu einer Fläche zusammengefasst.
function V.build(parent, w, cell)
	local map = Maps.map
	local b = map.bounds
	local k = w / (b[3] - b[1])
	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(w, (b[4] - b[2]) * k)
	f.BackgroundColor3, f.BorderSizePixel = Color3.fromRGB(30, 56, 78), 0
	f.Name = "Karte"
	local function rect(x0, z0, x1, z1, col, z, rot)
		local r = Instance.new("Frame")
		r.BorderSizePixel, r.BackgroundColor3, r.ZIndex = 0, col, z
		if rot then
			r.AnchorPoint = Vector2.new(0.5, 0.5)
			r.Rotation = rot
			r.Position = UDim2.fromOffset(((x0 + x1) / 2 - b[1]) * k, ((z0 + z1) / 2 - b[2]) * k)
			r.Size = UDim2.fromOffset((x1 - x0) * k, (z1 - z0) * k)
		else
			-- auf ganze Punkte runden, sonst entstehen feine Lücken
			local px, py = math.floor((x0 - b[1]) * k), math.floor((z0 - b[2]) * k)
			r.Position = UDim2.fromOffset(px, py)
			r.Size = UDim2.fromOffset(math.ceil((x1 - b[1]) * k) - px, math.ceil((z1 - b[2]) * k) - py)
		end
		r.Parent = f
		return r
	end
	for z = b[2], b[4] - 1, cell do
		local start, col = b[1], nil
		for x = b[1], b[3], cell do
			local h, fw = Maps.height(map, x + cell / 2, z + cell / 2)
			local c = x < b[3] and tone(h, fw, x, z) or nil
			if c ~= col then
				if col then
					rect(start, z, math.min(x, b[3]), math.min(z + cell, b[4]), col, 1)
				end
				start, col = x, c
			end
		end
		if col then
			rect(start, z, b[3], math.min(z + cell, b[4]), col, 1)
		end
	end
	local plan = workspace.Map:FindFirstChild("Plan")
	if plan then
		for _, q in HttpService:JSONDecode(plan.Value) do
			-- { Art, x, z, Breite, Tiefe, Drehung }
			local road = q[1] == "r"
			local turn = q[6] % 180
			local qw, qd = q[4], q[5]
			if turn == 90 then
				qw, qd, turn = qd, qw, 0
			end
			local r = rect(q[2] - qw / 2, q[3] - qd / 2, q[2] + qw / 2, q[3] + qd / 2, road and Color3.fromRGB(142, 144, 146) or q[1] == "p" and Color3.fromRGB(104, 106, 106) or Color3.fromRGB(204, 206, 206), road and 2 or q[1] == "p" and 2 or 3, turn ~= 0 and turn or nil)
			if q[1] == "h" and w > 400 then
				local s = Instance.new("UIStroke")
				s.Color, s.Thickness, s.Transparency = Color3.fromRGB(30, 34, 40), 1, 0.4
				s.Parent = r
			end
		end
	end
	f.Parent = parent
	local v = { gui = f, k = k, map = map.id }
	function v.at(p)
		return (p.X - b[1]) * k, (p.Z - b[2]) * k
	end
	return v
end
return V
