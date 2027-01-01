-- Effekte aus festen Vorräten, damit nichts ruckelt: Leuchtspuren, Funken, Explosionen, Geschosse, Granaten, Trümmer.
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Ctx = require(script.Parent.Ctx)
local Sound = require(script.Parent.Sound)
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local FX = { shakeV = 0, bolts = {}, flash = 0 }
local V3, CF = Vector3.new, CFrame.new
local C = Config.Colors
local rng = Random.new()
local folder = Instance.new("Folder")
folder.Name = "FX"
folder.Parent = workspace
FX.folder = folder
local T = "rbxasset://textures/particles/"

local function part(size, color, mat, tr)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material = mat or Enum.Material.Neon
	p.Size, p.Color, p.Transparency = size, color, tr or 0
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end
FX.part = part
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
FX.tween = tween
local HIDE = CF(0, -500, 0)

function FX.shake(v, pos)
	if pos then
		v *= math.clamp(1 - (pos - Ctx.cam.CFrame.Position).Magnitude / 170, 0, 1)
	end
	FX.shakeV = math.min(1.6, math.max(FX.shakeV, v))
end

---------------------------------------------------------------- Teilchen
local host = part(V3(1, 1, 1), Color3.new(), nil, 1)
host.CFrame = CF()
local function seq(...)
	local k = {}
	for _, v in { ... } do
		table.insert(k, NumberSequenceKeypoint.new(v[1], v[2]))
	end
	return NumberSequence.new(k)
end
FX.seq = seq
local function emitter(parent, p)
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	for k, v in p do
		e[k] = v
	end
	e.Parent = parent
	return e
end
FX.emitter = emitter
local function pool(n, make)
	local l, i = {}, 0
	return function()
		i = i % n + 1
		if not l[i] then
			l[i] = make()
		end
		return l[i]
	end
end
local function att()
	local a = Instance.new("Attachment")
	a.Parent = host
	return a
end
local SPARK = { Texture = T .. "sparkles_main.dds", Lifetime = NumberRange.new(0.16, 0.4), Speed = NumberRange.new(14, 38), SpreadAngle = Vector2.new(48, 48), Size = seq({ 0, 0.34 }, { 1, 0 }), LightEmission = 1, Drag = 3, Acceleration = V3(0, -50, 0), EmissionDirection = Enum.NormalId.Front }
local sparks = pool(20, function()
	local a = att()
	return { a = a, e = emitter(a, SPARK), d = emitter(a, { Texture = T .. "smoke_main.dds", Lifetime = NumberRange.new(0.3, 0.6), Speed = NumberRange.new(3, 9), SpreadAngle = Vector2.new(40, 40), Size = seq({ 0, 0.5 }, { 1, 2 }), Transparency = seq({ 0, 0.5 }, { 1, 1 }), Drag = 4, EmissionDirection = Enum.NormalId.Front }) }
end)
function FX.impact(pos, normal, color, dust, n)
	local s = sparks()
	s.a.WorldCFrame = CFrame.lookAt(pos, pos + normal)
	s.e.Color = ColorSequence.new(color)
	s.e:Emit(n or 7)
	if dust then
		s.d.Color = ColorSequence.new(dust)
		s.d:Emit(4)
	end
end

local tracers = pool(26, function()
	return part(V3(0.09, 0.09, 1), Color3.new(1, 1, 1))
end)
-- große Geschosse (Panzer, Raketen, Werfer) ziehen eine Rauchfahne
local FAHNE = { Texture = T .. "smoke_main.dds", Lifetime = NumberRange.new(0.7, 1.4), Speed = NumberRange.new(0, 2), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), Size = seq({ 0, 0.7 }, { 1, 3.4 }), Color = ColorSequence.new(Color3.fromRGB(196, 190, 182)), Transparency = seq({ 0, 0.45 }, { 0.4, 0.7 }, { 1, 1 }), LightInfluence = 1 }
local shells = pool(8, function()
	local p = part(V3(0.4, 0.4, 1), Color3.new(1, 1, 1))
	return { p = p, e = emitter(p, FAHNE) }
end)
local live = {}
function FX.tracer(a, b, color, w, speed)
	local d = (b - a).Magnitude
	if d < 3 then
		return
	end
	local big = w and w >= 0.4 and shells()
	local p = big and big.p or tracers()
	p.Color = color:Lerp(Color3.new(1, 1, 1), 0.25)
	p.Transparency = 0
	if big then
		big.e.Enabled, big.e.Rate = true, Ctx.set.fx and 150 or 60
	end
	live[p] = { e = big and big.e, a = a, dir = (b - a) / d, d = d, x = 0, len = big and 3 or math.min(d * 0.6, 26), w = w or 0.1, v = speed or 1100 }
end

---------------------------------------------------------------- Explosion
-- Aufbau: greller Blitz, Feuerball, dunkler Rauchpilz, Staub flach über dem Boden, Funken und Brocken
local RGB = Color3.fromRGB
local booms = pool(9, function()
	local a = att()
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Enabled = 50, 0, false
	l.Parent = a
	local ball = part(V3(1, 1, 1), RGB(255, 236, 200), nil, 1)
	ball.Shape = Enum.PartType.Ball
	ball.CFrame = HIDE
	local boden = att()
	return {
		a = a, l = l, ball = ball, boden = boden,
		fire = emitter(a, { Texture = T .. "explosion01_core_main.dds", Lifetime = NumberRange.new(0.35, 0.8), Speed = NumberRange.new(4, 26), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120), LightEmission = 1, Brightness = 2.4, Drag = 5, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, RGB(255, 236, 190)), ColorSequenceKeypoint.new(0.35, RGB(255, 164, 66)), ColorSequenceKeypoint.new(1, RGB(150, 40, 16)) }), Transparency = seq({ 0, 0 }, { 0.55, 0.25 }, { 1, 1 }) }),
		smoke = emitter(a, { Texture = T .. "smoke_main.dds", Lifetime = NumberRange.new(2.4, 4.6), Speed = NumberRange.new(5, 19), SpreadAngle = Vector2.new(70, 70), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Drag = 2.6, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, RGB(92, 64, 48)), ColorSequenceKeypoint.new(0.18, RGB(46, 42, 42)), ColorSequenceKeypoint.new(1, RGB(84, 80, 78)) }), Transparency = seq({ 0, 1 }, { 0.05, 0.12 }, { 0.45, 0.42 }, { 1, 1 }), Acceleration = V3(1, 7, 0.4), LightInfluence = 0.9, ZOffset = -1, EmissionDirection = Enum.NormalId.Top }),
		dust = emitter(boden, { Texture = T .. "smoke_main.dds", Lifetime = NumberRange.new(0.9, 1.9), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), Drag = 4.5, SpreadAngle = Vector2.new(180, 4), EmissionDirection = Enum.NormalId.Front, LightInfluence = 1, Transparency = seq({ 0, 1 }, { 0.1, 0.45 }, { 0.5, 0.7 }, { 1, 1 }), Acceleration = V3(0, 1.5, 0) }),
		spark = emitter(a, { Texture = T .. "sparkles_main.dds", Lifetime = NumberRange.new(0.4, 1.1), Speed = NumberRange.new(30, 85), SpreadAngle = Vector2.new(180, 180), Size = seq({ 0, 0.55 }, { 1, 0 }), LightEmission = 1, Drag = 2.2, Acceleration = V3(0, -80, 0) }),
	}
end)
-- groß: Einschlag von Granate, Rakete oder Panzer. Nur dann fliegen Brocken und Staub.
function FX.boom(pos, r, color, quiet, big)
	local b = booms()
	local k = r / 22
	b.a.WorldPosition = pos
	color = color or C.gold
	local few = Ctx.set.fx and 1 or 0.5
	local dist = (pos - Ctx.cam.CFrame.Position).Magnitude
	b.fire.Size = seq({ 0, 3 * k }, { 0.3, 9 * k }, { 1, 3 * k })
	b.fire.Speed = NumberRange.new(6 * k, 36 * k)
	b.smoke.Size = seq({ 0, 4 * k }, { 0.3, 11 * k }, { 1, 19 * k })
	b.smoke.Speed = NumberRange.new(8 * k, 30 * k)
	b.fire:Emit(math.ceil(18 * few))
	b.smoke:Emit(math.ceil(15 * few))
	b.spark.Color = ColorSequence.new(color)
	b.spark:Emit(math.ceil(20 * few))
	b.l.Color, b.l.Enabled, b.l.Brightness, b.l.Range = RGB(255, 178, 96), true, 5, math.min(56, 22 + r * 1.2)
	tween(b.l, 0.45, { Brightness = 0 })
	-- Blitz: nur ein Augenblick, hell und klein
	b.ball.CFrame = CF(pos)
	b.ball.Size = V3(r, r, r) * 0.3
	b.ball.Transparency = 0.1
	tween(b.ball, 0.11, { Size = V3(r, r, r) * 0.8, Transparency = 1 })
	local g = big and dist < 320 and workspace:Raycast(pos + V3(0, 1, 0), V3(0, -9, 0), Ctx.map)
	if g then
		local c = g.Instance:IsA("Terrain") and g.Material ~= Enum.Material.Water and g.Instance:GetMaterialColor(g.Material) or not g.Instance:IsA("Terrain") and g.Instance.Color or RGB(150, 146, 140)
		b.boden.WorldPosition = g.Position + V3(0, 0.8, 0)
		b.dust.Color = ColorSequence.new(c:Lerp(RGB(214, 202, 184), 0.5))
		b.dust.Size = seq({ 0, 2.5 * k }, { 1, 10 * k })
		b.dust.Speed = NumberRange.new(22 * k, 60 * k)
		b.dust:Emit(math.ceil(16 * few))
		if Ctx.set.fx and dist < 170 then
			for _ = 1, 6 do
				local s = rng:NextNumber(0.35, 1)
				local p = part(V3(s, s * 0.7, s * 1.2), c:Lerp(RGB(30, 28, 26), rng:NextNumber(0.2, 0.6)), Enum.Material.Slate)
				p.CFrame = CF(g.Position + V3(0, 1.2, 0)) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0)
				local w = rng:NextNumber(0, 6.28)
				FX.scrap(p, V3(math.cos(w) * rng:NextNumber(12, 34), rng:NextNumber(34, 66), math.sin(w) * rng:NextNumber(12, 34)) * math.clamp(k, 0.6, 1.2), V3(rng:NextNumber(-14, 14), rng:NextNumber(-14, 14), 4), rng:NextNumber(1.4, 2.4))
			end
		end
	end
	if not quiet then
		Sound.at("boom", pos, math.clamp(k, 0.5, 1.4), math.clamp(1.25 - k * 0.2, 0.7, 1.4))
	end
	FX.shake(0.35 + 0.35 * k, pos)
end

---------------------------------------------------------------- Kreis am Boden (Punkte A, B, C und Luftschlag)
function FX.ring(pos, r, color, seg, h, w)
	local m = {}
	for i = 1, seg do
		local a = i / seg * math.pi * 2
		m[i] = part(V3(math.max(0.5, r * 2 * math.pi / seg * 0.82), h or 0.25, w or 0.5), color)
		m[i].CFrame = CF(pos + V3(math.cos(a) * r, 0, math.sin(a) * r)) * CFrame.Angles(0, -a + math.pi / 2, 0)
	end
	return m
end

---------------------------------------------------------------- Geschosse der Gegner
local boltPool, rocketPool = {}, {}
local KIND = {
	bolt = { V3(0.12, 0.12, 9), Color3.fromRGB(255, 196, 110), "foe" }, heavy = { V3(0.75, 0.75, 7), Color3.fromRGB(255, 120, 50), "heavy" },
	rail = { V3(0.16, 0.16, 26), Color3.fromRGB(255, 226, 170), "Marksman" }, rocket = { V3(0.9, 0.9, 2.6), Color3.fromRGB(255, 170, 70), "whoosh" },
}
function FX.bolt(id, from, vel, kind)
	FX.boltEnd(id)
	local k = KIND[kind] or KIND.bolt
	local rocket = kind == "rocket"
	local b = table.remove(rocket and rocketPool or boltPool) or part(V3(1, 1, 1), Color3.new())
	if rocket then
		local e = b:FindFirstChildOfClass("ParticleEmitter") or emitter(b, FAHNE)
		e.Rate, e.Enabled = Ctx.set.fx and 60 or 24, true
	end
	b.Size, b.Color, b.Transparency = k[1], k[2], 0
	b.CFrame = CFrame.lookAt(from, from + vel)
	FX.bolts[id] = { p = b, pos = from, vel = vel, die = os.clock() + 3.4, kind = kind, col = k[2], half = k[1].Z / 2 }
	Sound.at(k[3], from)
	FX.impact(from, vel.Unit, k[2], nil, 5)
end
function FX.boltEnd(id, pos)
	local b = FX.bolts[id]
	if b then
		FX.bolts[id] = nil
		b.p.CFrame = HIDE
		if b.kind == "rocket" then
			b.p:FindFirstChildOfClass("ParticleEmitter").Enabled = false
			table.insert(rocketPool, b.p)
		else
			table.insert(boltPool, b.p)
		end
		if pos then
			FX.impact(pos, -b.vel.Unit, b.col, nil, 9)
		end
	end
end

---------------------------------------------------------------- Granaten
FX.nades = {}
function FX.nade(id, pos, vel)
	FX.nadeEnd(id)
	-- echte Handgranate: Körper, Zünderkopf, Bügel. Das rote Blinklicht warnt.
	local OLIV, STAHL = Color3.fromRGB(70, 80, 50), Color3.fromRGB(96, 98, 94)
	local l = {}
	local function add(size, col, at, shape)
		local p = part(size, col, Enum.Material.Metal)
		p.Shape = shape or Enum.PartType.Block
		table.insert(l, { p = p, at = at })
		return p
	end
	add(V3(0.95, 0.95, 0.95), OLIV, CF(), Enum.PartType.Ball)
	add(V3(0.4, 0.42, 0.42), STAHL, CF(0, 0.55, 0) * CFrame.Angles(0, 0, math.rad(90)), Enum.PartType.Cylinder)
	add(V3(0.2, 0.9, 0.07), STAHL, CF(0, 0.3, 0.44) * CFrame.Angles(math.rad(-20), 0, 0))
	local p = add(V3(0.26, 0.26, 0.26), Color3.fromRGB(255, 60, 40), CF(0, 0.82, 0), Enum.PartType.Ball)
	p.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = p.Color, 11, 2.5
	light.Parent = p
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V3(0, 0.16, 0), V3(0, -0.16, 0)
	a0.Parent, a1.Parent = l[1].p, l[1].p
	local tr = Instance.new("Trail")
	tr.Attachment0, tr.Attachment1, tr.Color, tr.Lifetime, tr.LightInfluence, tr.FaceCamera = a0, a1, ColorSequence.new(Color3.fromRGB(226, 220, 210)), 0.3, 1, true
	tr.Transparency = seq({ 0, 0.65 }, { 1, 1 })
	tr.Parent = l[1].p
	FX.nades[id] = { l = l, light = light, pos = pos, vel = vel, t = os.clock(), r = rng:NextNumber(0, 6) }
end
function FX.nadeEnd(id)
	local n = FX.nades[id]
	if n then
		for _, q in n.l do
			q.p:Destroy()
		end
		FX.nades[id] = nil
	end
end

function FX.clear()
	for id in FX.bolts do
		FX.boltEnd(id)
	end
	for id in FX.nades do
		FX.nadeEnd(id)
	end
end

---------------------------------------------------------------- Trümmer
local shards = {}
function FX.scrap(p, vel, spin, life)
	p.Anchored, p.CanCollide, p.CanQuery = false, true, false
	p.CollisionGroup = "Debris"
	p.AssemblyLinearVelocity = vel
	p.AssemblyAngularVelocity = spin
	table.insert(shards, { p = p, t = os.clock() + (life or 1.6) })
	if #shards > 42 then
		table.remove(shards, 1).p:Destroy()
	end
end

---------------------------------------------------------------- Takt
function FX.step(dt)
	local now = os.clock()
	local ps, cs = {}, {}
	for p, t in live do
		t.x += t.v * dt
		local a, b = math.max(0, t.x - t.len), math.min(t.d, t.x)
		if a >= t.d then
			live[p] = nil
			if t.e then
				t.e.Enabled = false
			end
			table.insert(ps, p)
			table.insert(cs, HIDE)
		else
			p.Size = V3(t.w, t.w, math.max(0.1, b - a))
			local m = t.a + t.dir * ((a + b) / 2)
			table.insert(ps, p)
			table.insert(cs, CFrame.lookAt(m, m + t.dir))
		end
	end
	for id, b in FX.bolts do
		b.pos += b.vel * dt
		if now > b.die then
			FX.boltEnd(id)
		else
			table.insert(ps, b.p)
			table.insert(cs, CFrame.lookAt(b.pos, b.pos + b.vel) * CF(0, 0, b.half))
		end
	end
	for id, n in FX.nades do
		n.vel += V3(0, -90 * dt, 0)
		local r = workspace:Raycast(n.pos, n.vel * dt, Ctx.map)
		if r then
			n.pos = r.Position + r.Normal * 0.4
			n.vel = (n.vel - 2 * n.vel:Dot(r.Normal) * r.Normal) * 0.42
		else
			n.pos += n.vel * dt
		end
		n.r += n.vel.Magnitude * dt * 0.16
		local at = CF(n.pos) * CFrame.Angles(n.r, 0.6, n.r * 0.4)
		for _, q in n.l do
			table.insert(ps, q.p)
			table.insert(cs, at * q.at)
		end
		-- blinkt immer schneller
		n.light.Enabled = (now - n.t) * (3 + (now - n.t) * 3) % 1 < 0.5
		if now - n.t > 3 then
			FX.nadeEnd(id)
		end
	end
	if #ps > 0 then
		workspace:BulkMoveTo(ps, cs, Enum.BulkMoveMode.FireCFrameChanged)
	end
	for i = #shards, 1, -1 do
		local s = shards[i]
		if now > s.t then
			table.remove(shards, i)
			tween(s.p, 0.35, { Transparency = 1, Size = s.p.Size * 0.2 })
			Debris:AddItem(s.p, 0.4)
		end
	end
	FX.shakeV = math.max(0, FX.shakeV - dt * (1.6 + FX.shakeV * 2))
	FX.flash = math.max(0, FX.flash - dt * 1.4)
end
return FX
