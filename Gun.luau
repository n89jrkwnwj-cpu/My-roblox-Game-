-- Waffen in der Hand: Modell, Zielen, Schießen, Nachladen, Rückstoß, sanfte Zielhilfe (nur Touch und Gamepad, nur gegen Roboter).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Foes = require(script.Parent.Foes)
local FX = require(script.Parent.FX)
local Sound = require(script.Parent.Sound)
local Config = require(ReplicatedStorage.Shared.Config)
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local G = { ammo = {}, slot = 1, name = "Rifle", bloom = 0, spread = 1, reloading = nil, raise = 0, onTarget = nil, active = false }
local rng = Random.new()

-- Haltung: hip/ads = Lage der Waffe zur Kamera, r/l = rechte und linke Hand, muz = Mündung (alles im Maß des Modells)
local POSE = {
	Rifle = { s = 1.2, hip = CF(0.68, -1.00, -1.62), ads = CF(0, -0.858, -1.49), r = V3(0, -0.13, 0.62), l = V3(-0.02, -0.1, -0.42), muz = V3(0, 0.21, -1.2) },
	Shotgun = { s = 0.92, hip = CF(0.7, -0.98, -1.71), ads = CF(0, -0.474, -1.58), r = V3(0, -0.2, 0.9), l = V3(-0.02, 0.02, -0.95), muz = V3(0, 0.3, -1.75), pump = true },
	Marksman = { s = 0.98, hip = CF(0.72, -1.00, -1.55), ads = CF(0, -0.466, -1.42), r = V3(0, -0.38, 0.68), l = V3(-0.02, -0.15, -0.5), muz = V3(0, 0.15, -1.88) },
	SMG = { s = 1.3, hip = CF(0.66, -1.08, -1.24), ads = CF(0, -0.735, -1.11), r = V3(0, 0, 0.28), l = V3(-0.02, 0.24, -0.45), muz = V3(0, 0.35, -0.86) },
	Burst = { s = 1.05, hip = CF(0.68, -1.06, -1.59), ads = CF(0, -0.675, -1.46), r = V3(0, -0.02, 0.68), l = V3(-0.02, 0.2, -0.5), muz = V3(0, 0.33, -1.38) },
	AutoShotgun = { s = 0.9, hip = CF(0.7, -1.02, -1.49), ads = CF(0, -0.491, -1.36), r = V3(0, -0.08, 0.68), l = V3(-0.02, -0.04, -0.75), muz = V3(0, 0.3, -1.77) },
	LMG = { s = 1.95, hip = CF(0.78, -1.12, -1.43), ads = CF(0, -0.771, -1.30), r = V3(0, -0.04, 0.28), l = V3(-0.02, 0.08, -0.24), muz = V3(0, 0.21, -0.76) },
	Beam = { s = 1.35, hip = CF(0.72, -1.06, -1.39), ads = CF(0, -0.763, -1.26), r = V3(0, -0.12, 0.38), l = V3(-0.02, 0.14, -0.4), muz = V3(0, 0.26, -0.97) },
	Cannon = { s = 0.95, hip = CF(0.8, -1.18, -1.72), ads = CF(0, -0.793, -1.59), r = V3(0, -0.35, 0.88), l = V3(-0.05, 0.06, -0.5), muz = V3(0, 0.43, -1.42) },
	Magnum = { s = 0.85, hip = CF(0.57, -0.72, -1.89), ads = CF(0, -0.513, -1.25), r = V3(0, -0.25, 0.52), l = V3(-0.07, -0.33, 0.48), muz = V3(0, 0.46, -0.82) },
	Wasp = { s = 0.88, hip = CF(0.57, -0.74, -2.00), ads = CF(0, -0.559, -1.25), r = V3(0, -0.05, 0.62), l = V3(-0.06, -0.25, 0.18), muz = V3(0, 0.42, -0.92) },
	Pistol = { s = 1.0, hip = CF(0.55, -0.68, -1.83), ads = CF(0, -0.525, -1.2), r = V3(0, -0.2, 0.38), l = V3(-0.07, -0.28, 0.35), muz = V3(0, 0.22, -0.58) },
}
G.POSE = POSE
local views, view = {}, nil
local root = Instance.new("Folder")
root.Name = "ViewModel"

local function build(name)
	local ps = POSE[name]
	local m = Instance.new("Model")
	local parts = {}
	local function take(src, scale, group, mirror)
		local c = src:Clone()
		c:ScaleTo(scale)
		local pv = c:GetPivot()
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
				table.insert(parts, { p = d, o = pv:ToObjectSpace(d.CFrame), g = group, n = d.Name:gsub("_geom$", "") })
				d.Parent = m
			end
		end
		c:Destroy()
	end
	take(Ctx.Models[name], ps.s, "gun")
	take(Ctx.Models.ArmR, 1.02, "r")
	take(Ctx.Models.ArmR, 1.02, "l")
	local muz = Instance.new("Part")
	muz.Anchored, muz.CanCollide, muz.CanQuery, muz.CanTouch, muz.Transparency, muz.Size = true, false, false, false, 1, V3(0.1, 0.1, 0.1)
	muz.Parent = m
	local w = Config.Weapons[name]
	local T = "rbxasset://textures/particles/"
	local fl = FX.emitter(muz, { Texture = T .. "explosion01_core_main.dds", Lifetime = NumberRange.new(0.04, 0.07), Speed = NumberRange.new(0, 0.5), Size = FX.seq({ 0, 0.5 * (w.auto and w.pellets == 1 and 1 or 1.5) }, { 1, 0.9 }), Rotation = NumberRange.new(0, 360), LightEmission = 1, LockedToPart = true, Color = ColorSequence.new(w.color:Lerp(Color3.new(1, 1, 1), 0.35)), Transparency = FX.seq({ 0, 0.05 }, { 1, 0.7 }) })
	local sm = FX.emitter(muz, { Texture = T .. "smoke_main.dds", Lifetime = NumberRange.new(0.25, 0.5), Speed = NumberRange.new(1, 3), Size = FX.seq({ 0, 0.15 }, { 1, 0.7 }), LockedToPart = false, Transparency = FX.seq({ 0, 0.75 }, { 1, 1 }), Acceleration = V3(0, 3, 0) })
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Enabled = w.color, 14, 2.2, false
	l.Parent = muz
	m.Name = name
	return { m = m, parts = parts, muz = muz, flash = fl, smoke = sm, light = l, pose = ps, w = w }
end

function G.reset()
	for n, w in Config.Weapons do
		G.ammo[n] = w.mag
	end
	G.reloading = nil
	G.burst, G.queue = 0, 0 -- ein angefangener Feuerstoß läuft nach dem Tod nicht weiter
	G.bloom = 0
end
G.reset()

function G.equip(name, quick)
	if not Config.Weapons[name] then
		return
	end
	if G.reloading then
		Ctx.act("Cancel", G.name)
		G.reloading = nil
	end
	G.name = name
	G.burst = 0
	if view then
		view.m.Parent = nil
	end
	views[name] = views[name] or build(name)
	view = views[name]
	view.m.Parent = root
	root.Parent = Ctx.cam
	G.raise = quick and 0 or 1
	G.next = os.clock() + 0.28
	Ctx.act("Held", name)
	Sound.play("swap")
	Ctx.fire("weapon", name)
end
function G.primary()
	return Ctx.player:GetAttribute("Weapon") or "Rifle"
end
function G.side()
	return Ctx.player:GetAttribute("Side") or "Pistol"
end
function G.select(slot)
	local n = slot == 1 and G.primary() or G.side()
	if n ~= G.name or G.slot ~= slot then
		G.slot = slot
		G.equip(n)
	end
end
function G.show(on)
	G.active = on
	if view then
		view.m.Parent = on and root or nil
	end
	root.Parent = Ctx.cam
end

function G.reload()
	local w = Config.Weapons[G.name]
	if G.reloading or G.ammo[G.name] >= w.mag or not G.active then
		return
	end
	G.reloading = { t = os.clock(), d = w.reload, name = G.name, a = false, b = false }
	Ctx.act("Reload", G.name)
	Ctx.fire("reload", w.reload)
end

local assistOK, bend = false, nil
local autoT, wasFire, lastShot = 0, false, 0
local springP, springV, springR, springRV = V3(), V3(), V3(), V3()
local rail = 0

local function spreadDeg(w)
	local s = w.spread[1] + (w.spread[2] - w.spread[1]) * Move.ads
	s += G.bloom * (1 - 0.65 * Move.ads)
	if Move.air then
		s += 1.2 * (1 - 0.6 * Move.ads)
	elseif Move.speed > 20 then
		s += 0.6 * (1 - Move.ads)
	end
	return s
end

local function shoot()
	G.burst = (G.burst or 0) + 1
	local n, w = G.name, Config.Weapons[G.name]
	G.ammo[n] -= 1
	lastShot = os.clock()
	Ctx.shotT = lastShot
	local cf = Ctx.cam.CFrame
	local o = cf.Position
	local base = cf.LookVector
	-- Zielhilfe biegt den Schuss nur minimal und nie durch Wände
	if bend and assistOK then
		base = (bend - o).Unit
	end
	local sp = rad(spreadDeg(w))
	local look = CFrame.lookAt(V3(), base)
	local hits, order = {}, {}
	local mz = view.muz.Position
	local endPos
	local tracers = 0
	for i = 1, w.pellets do
		local a, r = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * sp
		local d = (look * CFrame.Angles(math.sin(a) * r, math.cos(a) * r, 0)).LookVector
		local res, e, tag, at = Foes.ray(o, d, w.range)
		local stop = at or o + d * math.min(w.range, 400)
		endPos = endPos or stop
		if e then
			local h = hits[e.id]
			if not h then
				h = { e = e, n = 0, tag = tag, pos = at }
				hits[e.id] = h
				table.insert(order, h)
			end
			h.n += 1
			if tag == "head" or tag == "core" then
				h.tag = tag
				h.pos = at
			end
			if i <= 5 then
				FX.impact(at, res.Normal, (tag ~= "body") and Color3.fromRGB(255, 230, 140) or w.color, nil, tag ~= "body" and 12 or 7)
			end
		elseif res and i <= 6 then
			local car = Foes.carOf(res)
			if car then
				local h = hits[car]
				if not h then
					h = { car = car, n = 0, tag = "body", pos = at }
					hits[car] = h
					table.insert(order, h)
				end
				h.n += 1
			end
			local mt = res.Material
			local dust = mt == Enum.Material.Sand and Color3.fromRGB(226, 204, 158) or (mt == Enum.Material.Metal or mt == Enum.Material.DiamondPlate) and nil or Color3.fromRGB(140, 134, 128)
			FX.impact(res.Position, res.Normal, w.color, dust, 5)
		end
		if tracers < 6 then
			tracers += 1
			FX.tracer(mz, stop, w.color, w.scope and 0.2 or w.beam and 0.16 or w.blast and 0.3 or 0.09, w.scope and 2600 or w.beam and 6000 or w.blast and 900 or 1100)
		end
	end
	local list = {}
	local crit, any = false, false
	for i, h in order do
		if i <= 9 then
			list[i] = { h.e and h.e.id or h.car.Name, h.tag, h.pos, h.n }
		end
		any = true
		crit = crit or h.tag ~= "body"
		if h.e then
			Foes.flashHit(h.e, h.tag ~= "body")
		end
	end
	Ctx.act("Shot", { w = n, o = o, d = base, h = list, e = endPos })
	if any then
		Ctx.fire("mark", crit)
		Sound.play(crit and "crit" or "hit")
	end
	-- Gefühl
	local k = 1 - (w.optic and 0.45 or 0.32) * Move.ads -- durchs Fernrohr wirkt derselbe Rückstoß stärker
	Move.addRecoil(rad(w.kick[1]) * k, rad(rng:NextNumber(-1, 1) * w.kick[2]) * k)
	G.bloom = math.min(w.bloomMax, G.bloom + w.bloom)
	local heavy = math.clamp(w.kick[1] / 2.2, 0.35, 1.4)
	springV += V3(rng:NextNumber(-0.6, 0.6) * heavy, 0.9 * heavy, 6.4 * heavy) * (1 - 0.45 * Move.ads)
	springRV += V3(5.2 * heavy, rng:NextNumber(-1.4, 1.4) * heavy, rng:NextNumber(-2.5, 2.5) * heavy) * (1 - 0.6 * Move.ads)
	rail = 1
	view.flash:Emit(1)
	view.smoke:Emit(1)
	view.light.Enabled = true
	local light = view.light -- die Waffe kann in der Zwischenzeit gewechselt sein
	task.delay(0.045, function()
		light.Enabled = false
	end)
	Move.fov += 1
	FX.shake(0.1 + heavy * 0.12)
	Sound.play(n)
	Sound.play(n .. "Low")
	Sound.play(n .. "Hi")
	if G.ammo[n] <= 0 then
		task.delay(0.12, function()
			if G.name == n then
				G.reload()
			end
		end)
	end
end

function G.grenade()
	if not G.active or (Ctx.player:GetAttribute("Nades") or 0) < 1 or os.clock() < (G.nadeT or 0) then
		return
	end
	G.nadeT = os.clock() + Config.Grenade.cool
	local cf = Ctx.cam.CFrame
	Ctx.act("Nade", (cf * CF(-0.6, -0.2, -1)).Position, (cf * CFrame.Angles(rad(4), 0, 0)).LookVector)
	Sound.play("whoosh", 0.8, 1.3)
	springRV += V3(-7, 5, 5)
	springV += V3(1, -4, 2)
	Ctx.fire("threw")
end
function G.strike()
	if not G.active or (Ctx.player:GetAttribute("Charge") or 0) < Config.Strike.need then
		return
	end
	local cf = Ctx.cam.CFrame
	local r = Foes.ray(cf.Position, cf.LookVector, 440)
	local p = r and r.Position
	if not p then
		Ctx.fire("hint", "Aim at the ground")
		return
	end
	local g = Ctx.ground(p, 4, 60) or p
	Ctx.act("Strike", g)
	Ctx.fire("struck")
end

-- Zielhilfe: bremst die Drehung über einem Roboter und folgt seiner Bewegung ein wenig
local lastFoe, lastDir
local function assist(dt)
	assistOK, bend = false, nil
	Move.drag = 1
	local dev = Ctx.device()
	if dev == "pc" or not Ctx.set.assist or not G.active then
		lastFoe = nil
		return
	end
	local cf = Ctx.cam.CFrame
	local e, p, a = Foes.nearest(cf.Position, cf.LookVector, rad(5.5), math.min(260, Config.Weapons[G.name].range))
	if not e then
		lastFoe = nil
		return
	end
	local dir = (p - cf.Position).Unit
	Move.drag = 0.55 + 0.45 * math.clamp(a / rad(5.5), 0, 1)
	if lastFoe == e and lastDir then
		-- halbe Eigenbewegung des Ziels mitgehen
		local y0, y1 = math.atan2(-lastDir.X, -lastDir.Z), math.atan2(-dir.X, -dir.Z)
		local dy = (y1 - y0 + math.pi) % (math.pi * 2) - math.pi
		local dp = math.asin(dir.Y) - math.asin(lastDir.Y)
		if math.abs(dy) < 0.08 and math.abs(dp) < 0.08 then
			Move.yaw += dy * 0.5
			Move.pitch += dp * 0.5
		end
		if Input.fire or Input.aim or G.autoFire then
			local my = (y1 - Move.yaw + math.pi) % (math.pi * 2) - math.pi
			local mp = math.asin(dir.Y) - Move.pitch
			Move.yaw += math.clamp(my, -0.32 * dt, 0.32 * dt)
			Move.pitch += math.clamp(mp, -0.26 * dt, 0.26 * dt)
		end
	end
	lastFoe, lastDir = e, dir
	if a < rad(1.7) then
		assistOK, bend = true, p
	end
end

function G.think(dt)
	local w = Config.Weapons[G.name]
	assist(dt)
	G.bloom = math.max(0, G.bloom - dt * (os.clock() - lastShot > 0.12 and 7 or 1.2))
	local now = os.clock()
	-- Nachladen
	local r = G.reloading
	if r then
		local k = (now - r.t) / r.d
		if k > 0.22 and not r.a then
			r.a = true
			Sound.play("mag", 1, 1.05)
		elseif k > 0.72 and not r.b then
			r.b = true
			Sound.play("swap", 1.2, 0.9)
		end
		if k >= 1 then
			G.ammo[r.name] = w.mag
			G.burst = 0
			G.reloading = nil
			Ctx.fire("reloaded")
		end
	end
	local canAim = G.active and not G.reloading and not Move.sliding
	Move.adsFov = w.fov
	local goal = (canAim and Input.aim) and 1 or 0
	Move.ads += math.clamp(goal - Move.ads, -dt / (w.ads * 0.9), dt / w.ads)
	if not G.active or Ctx.menu then
		Ctx.shooting = false
		wasFire = Input.fire
		return
	end
	-- was liegt unter dem Fadenkreuz
	local cf = Ctx.cam.CFrame
	local _, e = Foes.ray(cf.Position, cf.LookVector, w.range)
	e = e or (assistOK and lastFoe) or nil
	G.onTarget = e
	local auto = false
	if Ctx.device() == "touch" and Ctx.set.auto then
		if e and (Foes.aimPoint(e) - cf.Position).Magnitude < (w.pellets > 1 and 42 or w.range) then
			autoT += dt
		else
			autoT = 0
		end
		auto = autoT > 0.12
	end
	G.autoFire = auto
	local trig = Input.fire or auto
	local press = (Input.fire and not wasFire) or auto
	-- ein kurz zu früher Klick geht nicht verloren
	if Input.fire and not wasFire then
		G.queue = now + 0.16
	end
	wasFire = Input.fire
	Ctx.shooting = trig or now - lastShot < 0.2
	-- eine angefangene Salve wird immer zu Ende geschossen
	local rest = w.burst and G.burst and G.burst % w.burst ~= 0
	local go = (w.auto and trig) or press or (G.queue or 0) > now or rest
	if go and now >= (G.next or 0) and not Move.sprinting then
		if G.ammo[G.name] > 0 and not G.reloading then
			G.queue = 0
			-- gleichmäßige Feuerrate unabhängig von der Bildrate
			local gap = 60 / w.rpm
			G.next = math.max(now - dt, G.next or 0) + gap
			shoot()
			if w.burst and G.burst % w.burst == 0 then
				G.next += w.burstGap
			end
		elseif not G.reloading then
			G.queue = 0
			G.next = now + 0.25
			Sound.play("dry")
			G.reload()
		end
	end
	G.spread = spreadDeg(w)
end

local swayX, swayY, lastYaw, lastPitch, low = 0, 0, 0, 0, 0
local slideK = 0
local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
-- nach der Kamera: Waffe an die Hand setzen
function G.draw(dt)
	if not view or not G.active then
		return
	end
	dt = math.min(dt, 1 / 20)
	-- Federn (Frequenz ~20, gut gedämpft)
	for _ = 1, 2 do
		local h = dt / 2
		springV += (-springP * 330 - springV * 23) * h
		springP += springV * h
		springRV += (-springR * 300 - springRV * 21) * h
		springR += springRV * h
	end
	rail = math.max(0, rail - dt * 11)
	G.raise = math.max(0, G.raise - dt * 3.8)
	local dy = (Move.yaw - lastYaw + math.pi) % (math.pi * 2) - math.pi
	local dp = Move.pitch - lastPitch
	lastYaw, lastPitch = Move.yaw, Move.pitch
	swayX += (math.clamp(dy / math.max(dt, 0.001) * 0.012, -0.09, 0.09) - swayX) * math.min(1, dt * 10)
	swayY += (math.clamp(dp / math.max(dt, 0.001) * 0.012, -0.08, 0.08) - swayY) * math.min(1, dt * 10)
	local ps = view.pose
	local a = smooth(Move.ads)
	local hipK = 1 - a * 0.93
	local cam = Ctx.cam.CFrame
	-- vor Wänden zurückziehen
	local wall = workspace:Raycast(cam.Position, cam.LookVector * 3.2, Ctx.map)
	local lowWant = wall and math.clamp(1 - (wall.Distance - 0.8) / 2.4, 0, 1) * 0.8 or 0
	local run = (Move.sprinting and not Ctx.shooting) and 1 or 0
	low += (lowWant - low) * math.min(1, dt * 10)
	G.runK = (G.runK or 0) + (run - (G.runK or 0)) * math.min(1, dt * 9)
	slideK += ((Move.sliding and 1 or 0) - slideK) * math.min(1, dt * 11)
	local b = Move.bobAmt * hipK
	local bx = math.sin(Move.bob * 0.5) * (0.05 + 0.09 * G.runK) * b
	local by = -math.abs(math.cos(Move.bob * 0.5)) * (0.045 + 0.05 * G.runK) * b
	local t = os.clock()
	local breathe = CF(math.sin(t * 0.9) * 0.008 * hipK, math.sin(t * 1.7) * 0.011 * hipK, 0)
	local rk, mag, tilt = 0, 0, 0
	if G.reloading then
		local k = math.clamp((t - G.reloading.t) / G.reloading.d, 0, 1)
		rk = smooth(k / 0.16) * (1 - smooth((k - 0.84) / 0.16))
		mag = smooth((k - 0.16) / 0.14) * (1 - smooth((k - 0.5) / 0.2))
		tilt = smooth((k - 0.7) / 0.06) * (1 - smooth((k - 0.78) / 0.06))
	end
	local vy = Move.air and math.clamp(-Move.vel.Y * 0.0022, -0.1, 0.12) or 0
	G.airK = (G.airK or 0) + (vy - (G.airK or 0)) * math.min(1, dt * 8)
	local pose = ps.hip:Lerp(ps.ads, a)
	local g = cam * breathe * pose
		* CF(bx + swayX * hipK * 0.8, by - swayY * hipK * 0.6 + G.airK * hipK - low * 0.35 - Move.land * 0.12, low * 0.7)
		* CF(springP.X * 0.02, springP.Y * 0.02, springP.Z * 0.045)
		* CFrame.Angles(springR.X * 0.045 - swayY * 0.7 * hipK - low * 0.7 - G.raise * G.raise * 1.2, swayX * 0.9 * hipK + springR.Y * 0.03, springR.Z * 0.03 + swayX * 1.2 * hipK + slideK * 0.35 * hipK)
		* CF(0, -G.raise * 0.5, 0)
		* CFrame.Angles(G.runK * -0.28, G.runK * 0.75, G.runK * 0.18)
		* CF(-G.runK * 0.18, -G.runK * 0.06, G.runK * 0.12)
		* CFrame.Angles(rk * 0.32, rk * 0.42, rk * -0.42 + tilt * 0.18)
		* CF(0, rk * -0.05 + tilt * 0.06, rk * 0.12)
	local s = ps.s
	local rh = g * CF(ps.r * s)
	local pump = ps.pump and math.sin(math.clamp((t - lastShot - 0.16) / 0.34, 0, 1) * math.pi) * 0.42 or 0
	local lh = g * CF(ps.l * s + V3(0, -mag * 0.75, pump + mag * 0.55))
	-- Unterarme zeigen von unten zur Hand
	local rc = rh * CFrame.Angles(rad(52), rad(-6), rad(6)) * CF(0.02, 0.2, 0.42)
	local lc = lh * CFrame.Angles(rad(46), rad(28), rad(-62)) * CF(0, 0.2, 0.42)
	local pl, cl = {}, {}
	-- durchs Zielfernrohr sieht man die eigene Waffe nicht
	local out = G.scoped and CF(0, -500, 0) or nil
	for i, q in view.parts do
		local c
		if q.g == "gun" then
			local o = q.o
			if q.n == "magazine" and mag > 0 then
				o = CF(0, -mag * 1.1, mag * 0.15) * o
			elseif q.n == "slide" then
				o = CF(0, 0, rail * 0.22) * o
			elseif q.n == "pump" then
				o = CF(0, 0, pump) * o
			end
			c = g * o
		elseif q.g == "r" then
			c = rc * q.o
		else
			c = lc * q.o
		end
		pl[i], cl[i] = q.p, out or c
	end
	table.insert(pl, view.muz)
	table.insert(cl, g * CF(ps.muz * s))
	workspace:BulkMoveTo(pl, cl, Enum.BulkMoveMode.FireCFrameChanged)
end
return G
