-- Kleine Dinge an den Fahrzeugen: Scheinwerfer, Bremslichter, Teamfarbe, federnde Antennen, Abgas, Staub, Reifenspuren, Rotorwind.
local Ctx = require(script.Parent.Ctx)
local FX = require(script.Parent.FX)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local D = {}
local M = Enum.Material
local TEX = "rbxasset://textures/particles/smoke_main.dds"
local OLIV = Color3.fromRGB(104, 106, 88)
local HARD = { [M.Asphalt] = true, [M.Concrete] = true, [M.Pavement] = true, [M.Metal] = true, [M.DiamondPlate] = true, [M.SmoothPlastic] = true, [M.CeramicTiles] = true }

local function dust(parent, rate, size, speed)
	return FX.emitter(parent, { Texture = TEX, Lifetime = NumberRange.new(0.9, 1.9), Speed = NumberRange.new(speed * 0.5, speed), SpreadAngle = Vector2.new(35, 35), Size = FX.seq({ 0, size * 0.3 }, { 1, size }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Transparency = FX.seq({ 0, 1 }, { 0.12, 0.22 }, { 0.5, 0.5 }, { 1, 1 }), Drag = 2, Acceleration = V3(0, 2, 0), Rate = rate })
end
function D.new(m, K)
	local d = { K = K, lamps = {}, brakes = {}, team = {}, sway = {}, blink = {}, gas = {}, dust = {}, trail = {}, t = 0, tt = 0, ax = 0, az = 0, vx = 0, vz = 0, vel = V3(), v = 0, hold = 0 }
	for _, p in m:GetChildren() do
		local n = p.Name
		local j = p:FindFirstChildOfClass("Weld")
		if n == "Lampe" then
			table.insert(d.lamps, { p = p, l = p:FindFirstChildWhichIsA("SpotLight", true) })
		elseif n == "Bremse" then
			table.insert(d.brakes, p)
		elseif n == "Blinker" then
			table.insert(d.blink, p)
		elseif n == "Auspuff" then
			local a = p:FindFirstChild("Abgas")
			if a then
				table.insert(d.gas, FX.emitter(a, { Texture = TEX, Lifetime = NumberRange.new(0.4, 0.9), Speed = NumberRange.new(3, 6), SpreadAngle = Vector2.new(10, 10), Size = FX.seq({ 0, 0.4 }, { 1, 2.2 }), Rotation = NumberRange.new(0, 360), Color = ColorSequence.new(Color3.fromRGB(92, 90, 88)), Transparency = FX.seq({ 0, 0.6 }, { 1, 1 }), Rate = 8 }))
			end
		end
		if n:find("Team") then
			table.insert(d.team, p)
		end
		local f = p:GetAttribute("Fuss")
		if f and j then
			table.insert(d.sway, { j = j, c = j.C0, f = CF(f), b = CF(-f), w = n:find("Team") ~= nil })
		end
	end
	local r = m.PrimaryPart
	if K.kind ~= "heli" then
		-- Staub und Reifenspur an den Hinterrädern
		local x, z = K.kind == "tank" and 4.5 or 3.2, K.kind == "tank" and 8.6 or K.hull.Z * 0.33
		for s = -1, 1, 2 do
			local a = Instance.new("Attachment", r)
			a.CFrame = CF(s * x, 0.4 - K.ride, z) * CFrame.Angles(rad(50), 0, 0)
			table.insert(d.dust, dust(a, 0, K.kind == "tank" and 11 or 9, 7))
			if K.kind == "car" then
				local e, g = Instance.new("Attachment", r), Instance.new("Attachment", r)
				e.Position, g.Position = V3(s * x - 0.6, 0.22 - K.ride, z), V3(s * x + 0.6, 0.22 - K.ride, z)
				local t = Instance.new("Trail")
				t.Attachment0, t.Attachment1, t.Lifetime, t.MinLength, t.LightInfluence = e, g, 7, 0.6, 1
				t.Color, t.Transparency, t.Enabled = ColorSequence.new(Color3.fromRGB(16, 16, 17)), FX.seq({ 0, 0.45 }, { 0.7, 0.6 }, { 1, 1 }), false
				t.Parent = r
				table.insert(d.trail, t)
			end
		end
	end
	m.Destroying:Once(function()
		if d.wind then
			d.wind:Destroy()
		end
	end)
	return d
end
-- ausgebrannt: alles schwarz und rostig, Lichter aus
function D.burn(m, d)
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			p.Material, p.Color = M.Slate, Color3.fromRGB(44, 40, 37)
			local sa = p:FindFirstChildOfClass("SurfaceAppearance")
			if sa then
				sa.Color = Color3.fromRGB(42, 36, 33)
			elseif p:IsA("MeshPart") then
				p.TextureID = ""
			end
			local g = p:FindFirstChildOfClass("SurfaceGui")
			if g then
				g.Enabled = false
			end
		end
	end
	for _, l in d.lamps do
		if l.l then
			l.l.Enabled = false
		end
	end
	for _, l in { d.gas, d.dust, d.trail } do
		for _, e in l do
			e.Enabled = false
		end
	end
	d.dead = true
end
-- Panzerkanone wirbelt den Boden auf
function D.shot(d, gun)
	if gun == "TankShell" and not d.dead then
		for _, e in d.dust do
			e:Emit(Ctx.set.fx and 14 or 6)
		end
	end
end
local down = V3(0, -60, 0)
local function ground(d, r, len)
	local h = workspace:Raycast(r.Position, down.Unit * len, Ctx.map)
	d.air = h == nil
	if h then
		d.hard = HARD[h.Material] == true
		local c = h.Instance:IsA("Terrain") and h.Instance:GetMaterialColor(h.Material) or h.Instance.Color
		d.color = ColorSequence.new(c:Lerp(Color3.fromRGB(236, 222, 200), 0.65))
		d.spur = ColorSequence.new(d.hard and Color3.fromRGB(16, 16, 17) or c:Lerp(Color3.fromRGB(38, 28, 20), 0.6))
		d.y = h.Position
	end
end
function D.step(m, d, dt, o)
	if d.dead then
		return
	end
	local r, K = m.PrimaryPart, d.K
	-- Teamfarbe: wer drin sitzt, sonst wem die Basis gehört
	d.tt -= dt
	if d.tt < 0 then
		d.tt = 0.5
		local _, team = o.crew(m)
		team = team or m:GetAttribute("Side")
		if team ~= d.was then
			d.was = team
			for _, p in d.team do
				p.Color = team and Config.TeamColor[team]:Lerp(Color3.new(), 0.22) or OLIV
			end
		end
	end
	if o.running ~= d.on then
		d.on = o.running
		for _, l in d.lamps do
			l.p.Material = d.on and M.Neon or M.Glass
			if l.l then
				l.l.Enabled = d.on
			end
		end
		for _, e in d.gas do
			e.Enabled = d.on
		end
	end
	if o.dist > 260 then
		if not d.far then
			d.far = true
			for _, e in d.dust do
				e.Enabled = false
			end
			for _, e in d.trail do
				e.Enabled = false
			end
		end
		if d.wind then
			d.wind.E.Enabled = false
		end
		return
	end
	d.far = false
	-- Beschleunigung, geglättet
	local vel = r.AssemblyLinearVelocity
	local acc = r.CFrame:VectorToObjectSpace((vel - d.vel) / math.max(dt, 1 / 240))
	d.vel = vel
	d.az2 = (d.az2 or 0) + (math.clamp(acc.Z, -90, 90) - (d.az2 or 0)) * math.min(1, dt * 8)
	local slow = o.v > 3 and d.az2 > 7 or o.v < -3 and d.az2 < -7
	-- Bremslicht: beim Bremsen und im Stand mit laufendem Motor, bleibt kurz an
	d.hold = slow and 0.25 or math.max(0, d.hold - dt)
	local lit = o.running and (d.hold > 0 or math.abs(o.v) < 1.5)
	if lit ~= d.lit then
		d.lit = lit
		for _, p in d.brakes do
			p.Material, p.Color = lit and M.Neon or M.SmoothPlastic, lit and Color3.fromRGB(255, 44, 30) or Color3.fromRGB(120, 24, 20)
		end
	end
	if #d.blink > 0 then
		local b = o.running and os.clock() % 1.1 < 0.55
		if b ~= d.b then
			d.b = b
			for _, p in d.blink do
				p.Material = b and M.Neon or M.SmoothPlastic
			end
		end
	end
	local speed = math.abs(o.v)
	-- Antennen: gedämpfte Feder
	if #d.sway > 0 and o.dist < 130 and (o.running or math.abs(d.ax) + math.abs(d.az) > 0.004) then
		local h = math.min(dt, 1 / 30)
		local tx, tz = math.clamp(-acc.Z * 0.004, -0.4, 0.4) + math.min(0.16, speed * 0.004), math.clamp(acc.X * 0.004, -0.3, 0.3)
		d.vx += ((tx - d.ax) * 130 - d.vx * 5) * h
		d.vz += ((tz - d.az) * 130 - d.vz * 5) * h
		d.ax, d.az = math.clamp(d.ax + d.vx * h, -0.5, 0.5), math.clamp(d.az + d.vz * h, -0.5, 0.5)
		local a = CFrame.Angles(d.ax, 0, d.az)
		for _, s in d.sway do
			s.j.C0 = s.f * a * s.b * s.c
		end
	end
	for _, e in d.gas do
		e.Rate = 6 + math.min(16, math.abs(d.az2) * 0.7)
	end
	-- Untergrund alle Viertelsekunde
	d.t -= dt
	local heli = K.kind == "heli"
	if d.t < 0 then
		d.t = 0.25
		if speed > 3 or heli and o.power > 0.4 then
			ground(d, r, heli and 48 or K.ride + 3)
			local rate = speed > 6 and not d.air and math.min(1, speed / 45) * (d.hard and 3 or K.kind == "tank" and 38 or 34) or 0
			if not Ctx.set.fx then
				rate *= 0.4
			end
			for _, e in d.dust do
				e.Rate, e.Enabled = rate, rate > 0
				if d.color then
					e.Color = d.color
				end
			end
		else
			d.air = d.air or false
			for _, e in d.dust do
				e.Enabled = false
			end
		end
		if heli then
			local on = o.power > 0.5 and not d.air and d.y ~= nil
			if on and not d.wind then
				local w = Instance.new("Part")
				w.Name, w.Size, w.Transparency, w.Anchored, w.CanCollide, w.CanQuery, w.CanTouch = "Rotorwind", V3(20, 1, 20), 1, true, false, false, false
				local e = dust(w, 0, 9, 26)
				e.Name, e.Shape, e.ShapeStyle, e.ShapeInOut = "E", Enum.ParticleEmitterShape.Cylinder, Enum.ParticleEmitterShapeStyle.Surface, Enum.ParticleEmitterShapeInOut.Outward
				e.SpreadAngle = Vector2.new(6, 6)
				w.Parent = workspace:FindFirstChild("FX") or workspace
				d.wind = w
			end
			if d.wind then
				local e = d.wind.E
				e.Enabled = on
				if on then
					d.wind.Position = d.y
					e.Color = d.color
					e.Rate = (1 - math.clamp((r.Position.Y - d.y.Y) / 48, 0, 1)) * (Ctx.set.fx and 46 or 16)
				end
			end
		end
	end
	if #d.trail > 0 then
		local side = math.abs(r.CFrame:VectorToObjectSpace(vel).X)
		local on = not d.air and d.y ~= nil and speed > 4 and (not d.hard or side > 6 or o.sim ~= nil and o.sim.drifting == true or slow and d.az2 > 22)
		if on ~= d.mark or on and d.spur ~= d.wasSpur then
			d.mark, d.wasSpur = on, d.spur
			for _, t in d.trail do
				t.Enabled = on
				if d.spur then
					t.Color = d.spur
				end
			end
		end
	end
end
return D
