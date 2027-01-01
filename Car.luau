-- Fahrzeuge beim Spieler: einsteigen, fahren, fliegen, Geschütze bedienen, Kamera, drehende Teile, Rauch und Motorklang.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Sound = require(script.Parent.Sound)
local FX = require(script.Parent.FX)
local Foes = require(script.Parent.Foes)
local Config = require(ReplicatedStorage.Shared.Config)
local Deko = require(script.Parent.Deko)
local Drive = require(ReplicatedStorage.Shared.Drive)
local Kette = require(ReplicatedStorage.Shared.Kette)
local Maps = require(ReplicatedStorage.Shared.Maps)
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local C = { speed = 0, zoom = 0, guns = nil, def = nil, seat = nil }
local player = Ctx.player
local folder = workspace:WaitForChild("Cars")
local rng = Random.new()
local mine, sim, tracks = nil, nil, {}

local function kindOf(m)
	return Config.Vehicles[m:GetAttribute("Kind") or "Jeep"]
end
C.kindOf = kindOf
-- wer sitzt drin: Anzahl, Team
function C.crew(m)
	local n, team = 0, nil
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Car") == m.Name and p:GetAttribute("Where") == "vehicle" then
			n += 1
			team = p:GetAttribute("Team")
		end
	end
	return n, team
end
-- nächstes Fahrzeug, in das man einsteigen kann
function C.near()
	local root = Ctx.root()
	if not root or Ctx.mode ~= "play" then
		return nil
	end
	local best, bd
	for _, m in folder:GetChildren() do
		local r = m.PrimaryPart
		local d = r and not m:GetAttribute("Wreck") and (r.Position - root.Position).Magnitude
		if d and d < kindOf(m).reach and (not bd or d < bd) then
			local n, team = C.crew(m)
			if n < #kindOf(m).seats and (not team or team == Ctx.team()) then
				best, bd = m, d
			end
		end
	end
	return best
end
function C.use()
	if mine or C.near() then
		Ctx.act("Car")
		return true
	end
	return false
end
function C.swap()
	if mine and #C.def.seats > 1 then
		Ctx.act("Seat")
	end
end
function C.model()
	return mine
end

local function leave()
	mine, sim = nil, nil
	C.guns, C.def, C.seat, C.speed, C.zoom = nil, nil, nil, 0, 0
	Ctx.hidden = nil
	Foes.own = nil
	Foes.filter()
	if Move.align then
		Move.align.Enabled = true
	end
	Move.hide()
	-- die Figur gehört wieder diesem Gerät: selbst neben das Fahrzeug stellen
	task.spawn(function()
		local t = os.clock()
		while player:GetAttribute("Where") == "vehicle" and os.clock() - t < 1 do
			RunService.Heartbeat:Wait()
		end
		local w = player:GetAttribute("Where")
		local out, c = player:GetAttribute("Out"), player.Character
		if not out or not c or w ~= "ground" and w ~= "fall" then
			return
		end
		t = os.clock()
		while os.clock() - t < 0.3 do
			local r = c:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - out).Magnitude > (w == "fall" and 22 or 3) then
				r.CFrame = CF(out) * r.CFrame.Rotation
				r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = V3(), V3()
			end
			RunService.Heartbeat:Wait()
		end
	end)
end
local function update()
	local n = player:GetAttribute("Where") == "vehicle" and player:GetAttribute("Car")
	local m = n and folder:FindFirstChild(n)
	if not m then
		if mine then
			leave()
		end
		return
	end
	local K = kindOf(m)
	local idx = player:GetAttribute("Seat") or 1
	if mine ~= m then
		mine = m
		C.def = K
		sim = nil
		Sound.at("thud", m.PrimaryPart.Position, 0.5, 1.5)
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.PlatformStand = true
		end
		-- sonst hielte die Blickrichtung der Figur das ganze Fahrzeug fest
		if Move.align then
			Move.align.Enabled = false
		end
		Move.yaw = select(2, m.PrimaryPart.CFrame:ToOrientation())
		Move.pitch = -0.12
		Foes.own = m
		Foes.filter()
	end
	local s = K.seats[idx]
	if C.seat ~= idx then
		C.seat = idx
		C.guns = s and s.guns
		C.zoom = 0
		Ctx.hidden = s and s.hide or nil
		Move.hide()
		if tracks[player] then
			tracks[player].t:Stop(0)
			tracks[player] = nil
		end
	end
	if idx ~= 1 then
		sim = nil
	elseif not sim then
		local ig = { m }
		for _, p in Players:GetPlayers() do
			table.insert(ig, p.Character)
		end
		local hx, hz = 2.7, 4.6
		if K.kind == "tank" then
			hx, hz = 4, 6.4
		end
		for _, d in m:GetChildren() do
			if d:IsA("BasePart") and d.Name:lower():find("wheel") and d.Name:lower():find("left") then
				local l = m.PrimaryPart.CFrame:PointToObjectSpace(d.Position)
				hx, hz = math.abs(l.X), math.abs(l.Z)
			end
		end
		if K.kind == "car" then
			sim = Drive.new(m.PrimaryPart, K.spec, { ignore = ig, halfX = hx, halfZ = hz, hubY = 2.3 - K.ride, direct = Ctx.device() ~= "pc" })
		else
			local rp = RaycastParams.new()
			rp.FilterType, rp.FilterDescendantsInstances, rp.RespectCanCollide = Enum.RaycastFilterType.Exclude, ig, true
			sim = { root = m.PrimaryPart, spec = K.spec, rp = rp, halfX = hx, halfZ = hz, hubY = 2.3 - K.ride, ride = K.ride, bounds = Maps.map.bounds, speed = 0, height = 0 }
		end
	end
end
for _, n in { "Where", "Car", "Seat" } do
	player:GetAttributeChangedSignal(n):Connect(update)
end
folder.ChildAdded:Connect(function(m)
	task.defer(update)
	task.defer(Foes.filter)
	return m
end)
folder.ChildRemoved:Connect(function()
	task.defer(Foes.filter)
end)

local function held(n)
	local b = Input.buttons[n]
	return b ~= nil and b.held == true
end
RunService.PreSimulation:Connect(function(dt)
	if not sim or not mine or not mine.PrimaryPart or Ctx.mode ~= "drive" then
		return
	end
	local mv = Ctx.menu and Vector2.zero or Input.move
	local dev = Ctx.device()
	local up = not Ctx.menu and (Input.jump or held("Jump"))
	if C.def.kind == "heli" then
		local dn = not Ctx.menu and (Input.sink or held("Slide"))
		Drive.heli(sim, { fwd = mv.Y, side = mv.X, lift = up and 1 or dn and -1 or 0, yaw = Move.yaw }, dt)
		return
	end
	local gas, brake = math.max(0, mv.Y), math.max(0, -mv.Y)
	if dev == "touch" and gas > 0.25 then
		gas = 1
	end
	if C.def.kind == "tank" then
		Drive.tank(sim, { gas = gas, brake = brake, steer = mv.X }, dt)
		return
	end
	if dev == "pad" and not Ctx.menu then
		gas, brake = Input.fire and 1 or gas, Input.aim and 1 or brake
	end
	Drive.step(sim, { gas = gas, brake = brake, steer = mv.X, hand = up == true }, dt)
end)

---------------------------------------------------------------- Figuren sitzen oder stehen am Geschütz
local SIT, STAND = "rbxassetid://2506281703", "rbxassetid://507768375"
local function sit()
	for _, p in Players:GetPlayers() do
		local on = p:GetAttribute("Where") == "vehicle"
		local c = p.Character
		local m = on and folder:FindFirstChild(p:GetAttribute("Car") or "")
		local s = m and kindOf(m).seats[p:GetAttribute("Seat") or 1]
		local id = s and s.stand and STAND or SIT
		local t = tracks[p]
		if t and (not on or t.c ~= c or t.id ~= id) then
			t.t:Stop(0.1)
			tracks[p] = nil
			t = nil
		end
		if on and s and not t and c then
			local h = c:FindFirstChildOfClass("Humanoid")
			local an = h and h:FindFirstChildOfClass("Animator")
			if an then
				local a = Instance.new("Animation")
				a.AnimationId = id
				local x = an:LoadAnimation(a)
				x.Priority, x.Looped = Enum.AnimationPriority.Action4, true
				x:Play(0.1)
				tracks[p] = { t = x, c = c, id = id }
			end
		end
	end
	for p in tracks do
		if not p.Parent then
			tracks[p] = nil
		end
	end
end

---------------------------------------------------------------- Teile, die sich bewegen: Räder, Turm, Rohr, Rotoren
local rigs = {}
local function rigOf(m)
	local w = rigs[m]
	if w or not m.PrimaryPart then
		return w
	end
	local K = kindOf(m)
	w = { K = K, spin = 0, steer = 0, rot = rng:NextNumber(0, 6), power = 0, wheels = {}, yaw = {}, gun = {}, main = {}, tail = {}, ay = 0, ap = 0, D = Deko.new(m, K) }
	for _, d in m:GetChildren() do
		local n = d.Name:lower()
		local j = d:FindFirstChildOfClass("Weld")
		if not j then
			continue
		elseif K.kind == "car" and n:find("wheel") and (n:find("left") or n:find("right")) then
			table.insert(w.wheels, { j = j, c = j.C0, front = n:find("front") ~= nil })
		elseif n == "glied" then
			w.belt = w.belt or {}
			table.insert(w.belt, { j = j, i = d:GetAttribute("Nr"), s = d:GetAttribute("Seite") })
		elseif n:find("main rotor") then
			table.insert(w.main, { j = j, c = j.C0 })
			if n == "main rotor disc" then
				w.disc = d
			end
			if n == "main rotor" then
				w.hub = CF(j.C0.Position)
			end
		elseif n:find("tail rotor") then
			table.insert(w.tail, { j = j, c = j.C0 })
			w.tailHub = CF(j.C0.Position)
		elseif K.kind == "tank" and n:find("turret") then
			table.insert(w.yaw, { j = j, c = j.C0 })
		elseif K.kind == "tank" and n:find("barrel") or n:find("gun with shield") or n:find("nose gun") then
			table.insert(w.gun, { j = j, c = j.C0 })
		end
	end
	rigs[m] = w
	m.Destroying:Once(function()
		rigs[m] = nil
		if w.puppet then
			Foes.leave(w.puppet)
		end
	end)
	return w
end
-- Lage des Geschützes im Fahrzeug: erst drehen, dann um die Achse neigen
local function mountCF(K, y, p)
	local t = CF(K.trunnion or V3())
	return CF(K.mount) * CFrame.Angles(0, y, 0) * t * CFrame.Angles(p, 0, 0) * t:Inverse()
end
local function muzzle(m, K, y, p)
	return m.PrimaryPart.CFrame * mountCF(K, y, p) * CF(K.muzzle)
end
-- Raketen kommen abwechselnd aus den Behältern unter den Stummelflügeln
local function pod(m, w)
	local at = w.K.pods
	if not at then
		return nil
	end
	w.side = -(w.side or 1)
	return (m.PrimaryPart.CFrame * CF(at.X * w.side, at.Y, at.Z)).Position
end
local function wrap(a)
	return (a + math.pi) % (math.pi * 2) - math.pi
end
local function smoke(m, w)
	local hp = m:GetAttribute("HP") or 1
	local lv = m:GetAttribute("Wreck") and 3 or hp < 0.3 and 2 or hp < 0.6 and 1 or 0
	if lv == w.lv then
		return
	end
	w.lv = lv
	if lv == 3 then
		Deko.burn(m, w.D)
	end
	if not w.sm then
		local a = Instance.new("Attachment")
		a.Position = V3(0, w.K.hull.Y / 2, w.K.kind == "car" and -w.K.hull.Z * 0.35 or 1)
		a.Parent = m.PrimaryPart
		local T = "rbxasset://textures/particles/"
		w.sm = FX.emitter(a, { Texture = T .. "smoke_main.dds", Lifetime = NumberRange.new(1.4, 2.6), Speed = NumberRange.new(6, 11), SpreadAngle = Vector2.new(14, 14), Size = FX.seq({ 0, 1.6 }, { 1, 9 }), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-30, 30), Color = ColorSequence.new(Color3.fromRGB(48, 45, 45)), Transparency = FX.seq({ 0, 1 }, { 0.15, 0.4 }, { 1, 1 }), Acceleration = V3(2, 4, 0), Rate = 6 })
		w.fi = FX.emitter(a, { Texture = T .. "fire_main.dds", Lifetime = NumberRange.new(0.4, 0.8), Speed = NumberRange.new(5, 10), SpreadAngle = Vector2.new(24, 24), Size = FX.seq({ 0, 3 }, { 1, 0.4 }), LightEmission = 1, Rotation = NumberRange.new(0, 360), Color = ColorSequence.new(Color3.fromRGB(255, 190, 110), Color3.fromRGB(255, 80, 30)), Rate = 22 })
	end
	w.sm.Enabled, w.sm.Rate = lv > 0, lv == 1 and 5 or lv == 2 and 10 or 16
	w.fi.Enabled, w.fi.Rate = lv > 1, lv == 2 and 10 or 28
end
-- Computer-Kamerad am Geschütz, wenn der Fahrer allein ist
local function puppet(m, w, K)
	local on = m:GetAttribute("Auto") == true and not m:GetAttribute("Wreck")
	if on and not w.puppet then
		local _, team = C.crew(m)
		local id = 61000 + (tonumber(m.Name:match("%d+")) or 0)
		local r = m.PrimaryPart
		if Foes.all[id] then
			Foes.leave(id)
		end
		local e = Foes.spawn(id, "Rival", r.Position, 0, { team = team or Ctx.team(), name = "Gunner", host = m })
		if e then
			w.puppet = id
			e.hopT = math.huge
			for _, q in e.hold.parts do
				q.p.Transparency = 1
			end
		end
	elseif not on and w.puppet then
		Foes.leave(w.puppet)
		w.puppet = nil
	end
	local e = w.puppet and Foes.all[w.puppet]
	if e then
		local at = m.PrimaryPart.CFrame * CF(K.mount) * CFrame.Angles(0, w.ay, 0) * CF(0, 0, 2.3)
		e.pos, e.pitch = at.Position, w.ap
		e.aim = select(2, at:ToOrientation())
		Foes.pose(e, 0)
	end
end

---------------------------------------------------------------- Geschütz bedienen
local nextShot, sendT, sentY, sentP = {}, 0, 9, 9
local wasFire = false
local function fire(name, w)
	local W = Config.Mounted[name]
	local now = os.clock()
	if now < (nextShot[name] or 0) then
		return
	end
	nextShot[name] = math.max(now - Ctx.dt, nextShot[name] or 0) + 60 / W.rpm
	local mz = muzzle(mine, C.def, w.ay, w.ap)
	local o = mz.Position
	local d = mz.LookVector
	-- steht das Rohr auf dem Ziel, trifft der Schuss genau dorthin, wo das Fadenkreuz ist
	if C.aimAt and (C.aimAt - o).Magnitude > 4 and (C.aimAt - o).Unit:Dot(d) > 0.985 then
		d = (C.aimAt - o).Unit
	end
	local a, r = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * rad(W.spread)
	local dir = (CFrame.lookAt(V3(), d) * CFrame.Angles(math.sin(a) * r, math.cos(a) * r, 0)).LookVector
	local res, e, tag, at = Foes.ray(o, dir, W.range)
	local stop = at or o + dir * W.range
	local list = {}
	local car = res and Foes.carOf(res)
	if e then
		list[1] = { e.id, tag, at, 1 }
		Foes.flashHit(e, tag ~= "body")
	elseif car then
		list[1] = { car.Name, "body", at, 1 }
	end
	if (e or car) and not W.blast then
		Ctx.fire("mark", tag == "head")
		Sound.play("hit")
	end
	if res then
		FX.impact(at, res.Normal, W.color, not e and Color3.fromRGB(140, 134, 128) or nil, 9)
	end
	Ctx.act("Shot", { w = name, o = o, d = dir, h = list, e = stop })
	C.flash(name, W.blast and pod(mine, w) or o, stop)
	FX.shake(W.kick)
	Deko.shot(w.D, name)
	w.kick = 1
end
-- Mündungsfeuer, Leuchtspur und Ton, auch für die Schüsse der anderen
function C.flash(name, o, stop)
	local W = Config.Mounted[name]
	FX.impact(o, (stop - o).Unit, W.color, W.blast and Color3.fromRGB(120, 116, 112) or nil, W.blast and 16 or 4)
	FX.tracer(o, stop, W.color, W.blast and 0.45 or 0.14, W.blast and 760 or 1200)
	Sound.at(W.sound, o, W.blast and 1.2 or 0.9)
end
-- Schuss eines anderen: car = Name des Fahrzeugs
function C.shotFrom(name, gun, stop)
	local m = folder:FindFirstChild(name or "")
	local w = m and rigOf(m)
	if w then
		w.kick = 1
		C.flash(gun, Config.Mounted[gun].blast and pod(m, w) or muzzle(m, w.K, w.ay, w.ap).Position, stop)
		Deko.shot(w.D, gun)
	end
end
local function gunner(dt)
	C.spot = nil
	local w = mine and rigOf(mine)
	if not w or not C.guns or Ctx.mode ~= "drive" then
		C.zoom = 0
		return
	end
	local K = C.def
	local cam = Ctx.cam.CFrame
	if Ctx.selfie then
		-- Filmkamera in Studio: gezielt wird weiter nach vorn, nicht dorthin, wo die Kamera steht
		cam = C.camera(0)
	end
	local from = cam.Position + cam.LookVector * (C.back or 0)
	local _, _, _, at = Foes.ray(from, cam.LookVector, 700)
	C.aimAt = at or from + cam.LookVector * 500
	-- Turm dreht mit begrenztem Tempo hinterher
	local base = mine.PrimaryPart.CFrame * CF(K.mount) * CF(K.trunnion or V3())
	local l = base:PointToObjectSpace(C.aimAt)
	local y, p = math.atan2(-l.X, -l.Z), math.atan2(l.Y - (K.muzzle.Y - (K.trunnion and K.trunnion.Y or 0)), V3(l.X, 0, l.Z).Magnitude)
	p = math.clamp(p, K.pitch[1], K.pitch[2])
	w.ay = wrap(w.ay + math.clamp(wrap(y - w.ay), -K.turn * dt, K.turn * dt))
	w.ap += math.clamp(p - w.ap, -K.turn * dt, K.turn * dt)
	local mz = muzzle(mine, K, w.ay, w.ap)
	C.spot = mz.Position + mz.LookVector * math.max(20, (C.aimAt - mz.Position).Magnitude)
	C.ready = math.clamp(1 - ((nextShot[C.guns[1]] or 0) - os.clock()) * Config.Mounted[C.guns[1]].rpm / 60, 0, 1)
	C.ready2 = C.guns[2] and math.clamp(1 - ((nextShot[C.guns[2]] or 0) - os.clock()) * Config.Mounted[C.guns[2]].rpm / 60, 0, 1)
	local heli = K.kind == "heli"
	local z = Input.aim and not heli and not Ctx.menu and 1 or 0
	C.zoom += (z - C.zoom) * math.min(1, dt * 12)
	sendT += dt
	if sendT > 0.1 and (math.abs(wrap(w.ay - sentY)) > 0.01 or math.abs(w.ap - sentP) > 0.01) then
		sendT, sentY, sentP = 0, w.ay, w.ap
		Ctx.act("Aim", w.ay, w.ap)
	end
	if Ctx.menu then
		return
	end
	local W = Config.Mounted[C.guns[1]]
	local auto = false
	if Ctx.device() == "touch" and Ctx.set.auto and W.auto then
		local _, e = Foes.ray(mz.Position, mz.LookVector, W.range)
		auto = e ~= nil
	end
	if Input.fire and (W.auto or not wasFire or C.ready >= 1) or auto then
		fire(C.guns[1], w)
	end
	if C.guns[2] and (Input.aim or held("Grenade")) then
		fire(C.guns[2], w)
	end
	wasFire = Input.fire
end
function C.second()
	local w = mine and rigOf(mine)
	if w and C.guns and C.guns[2] then
		fire(C.guns[2], w)
	end
end

---------------------------------------------------------------- Takt
local sitT, idle, camP = 0, 0, nil
local ENGINE = { car = "car", tank = "tank", heli = "heli" }
function C.step(dt)
	sitT += dt
	if sitT > 0.15 then
		sitT = 0
		sit()
	end
	gunner(dt)
	local eye = Ctx.cam.CFrame.Position
	local vol, pitch = { car = 0, tank = 0, heli = 0 }, { car = 1, tank = 1, heli = 1 }
	for _, m in folder:GetChildren() do
		local r = m.PrimaryPart
		local w = r and rigOf(m)
		if not w then
			continue
		end
		local K = w.K
		local dist = (r.Position - eye).Magnitude
		local wreck = m:GetAttribute("Wreck")
		local running = m:GetAttribute("Driver") ~= nil and not wreck
		smoke(m, w)
		if K.gunner == 2 then
			puppet(m, w, K)
		end
		local v = -r.CFrame:VectorToObjectSpace(r.AssemblyLinearVelocity).Z
		if K.kind == "heli" then
			w.power += math.clamp((running and 1 or 0) - w.power, -dt * 0.4, dt * 0.55)
		end
		-- Motor hört man auch von anderen Fahrzeugen
		if running or w.power > 0.02 then
			local far = K.kind == "heli" and 420 or 190
			local a = m == mine and 1 or math.max(0, 1 - dist / far) ^ 2 * 0.9
			if a > vol[K.kind] then
				vol[K.kind] = a
				local x = m == mine and sim and sim.rpm and sim.rpm / K.spec.red or math.clamp(math.abs(v) / (K.spec.top or 50), 0.2, 1)
				if K.kind == "heli" then
					pitch.heli = 0.55 + 0.45 * w.power
					vol.heli *= w.power
				else
					vol[K.kind] *= 0.45 + 0.5 * x
					pitch[K.kind] = K.kind == "tank" and 0.7 + 0.5 * x or 0.65 + 0.85 * x
				end
			end
		end
		Deko.step(m, w.D, dt, { running = running, wreck = wreck, v = v, dist = dist, power = w.power, mine = m == mine, sim = m == mine and sim or nil, crew = C.crew })
		if dist > 520 then
			continue
		end
		if #w.wheels > 0 and dist < 300 and (math.abs(v) > 0.3 or m == mine) then
			w.spin = (w.spin + v / K.radius * dt) % (math.pi * 2)
			local want = m == mine and sim and sim.steer or math.clamp(-r.AssemblyAngularVelocity.Y * 9 / math.max(12, math.abs(v)), -0.5, 0.5)
			w.steer += (want - w.steer) * math.min(1, dt * 10)
			for _, q in w.wheels do
				q.j.C0 = q.c * CFrame.Angles(0, q.front and -w.steer or 0, 0) * CFrame.Angles(-w.spin, 0, 0)
			end
		end
		-- Panzerkette: jede Seite läuft so schnell, wie sich diese Seite über den Boden bewegt
		if w.belt and dist < (Ctx.set.fx and 170 or 80) then
			local turn = r.CFrame:VectorToObjectSpace(r.AssemblyAngularVelocity).Y * Kette.x
			w.roll = w.roll or { 0, 0 }
			local a, b = (v - turn) * dt, (v + turn) * dt
			if math.abs(a) + math.abs(b) > 0.004 then
				w.roll[1], w.roll[2] = (w.roll[1] + a) % Kette.length, (w.roll[2] + b) % Kette.length
				for _, q in w.belt do
					q.j.C0 = Kette.at(q.i / Kette.n * Kette.length + w.roll[q.s < 0 and 1 or 2], q.s * Kette.x, K.ride)
				end
			end
		end
		if w.power > 0.01 then
			w.rot = (w.rot + dt * w.power * 26) % (math.pi * 2)
			local a = w.hub and w.hub * CFrame.Angles(0, w.rot, 0) * w.hub:Inverse()
			for _, q in w.main do
				q.j.C0 = a and a * q.c or q.c
			end
			if w.disc then
				w.disc.Transparency = 1 - 0.16 * math.max(0, w.power - 0.4) / 0.6
			end
			local b = w.tailHub and w.tailHub * CFrame.Angles(w.rot * 1.7, 0, 0) * w.tailHub:Inverse()
			for _, q in w.tail do
				q.j.C0 = b * q.c
			end
		end
		if K.mount and not wreck then
			if m ~= mine or not C.guns then
				local y, p = m:GetAttribute("AimY") or 0, m:GetAttribute("AimP") or 0
				w.ay = wrap(w.ay + wrap(y - w.ay) * math.min(1, dt * 14))
				w.ap += (p - w.ap) * math.min(1, dt * 14)
			end
			w.kick = math.max(0, (w.kick or 0) - dt * (K.kind == "tank" and 3 or 12))
			local still = w.oy == w.ay and w.op == w.ap and w.ok == w.kick
			w.oy, w.op, w.ok = w.ay, w.ap, w.kick
			if #w.yaw > 0 and not still then
				local a = mountCF(K, w.ay, 0)
				local back = CF(-K.mount)
				for _, q in w.yaw do
					q.j.C0 = a * back * q.c
				end
			end
			if #w.gun > 0 and not still then
				local a = mountCF(K, w.ay, w.ap) * CF(0, 0, w.kick * (K.kind == "tank" and 1.4 or 0.18)) * CF(-K.mount)
				for _, q in w.gun do
					q.j.C0 = a * q.c
				end
			end
		end
	end
	for n, l in ENGINE do
		Sound.loop(l, vol[n], pitch[n])
	end
	-- wer am Geschütz steht, dreht sich mit
	for _, p in Players:GetPlayers() do
		local m = p:GetAttribute("Where") == "vehicle" and folder:FindFirstChild(p:GetAttribute("Car") or "")
		local w = m and rigs[m]
		local s = w and w.K.seats[p:GetAttribute("Seat") or 1]
		if s and s.stand and p.Character then
			for _, j in m.PrimaryPart:GetChildren() do
				if j.Name == "Sitz" and j:IsA("Weld") and j.Part1 and j.Part1.Parent == p.Character then
					j.C0 = CF(w.K.mount) * CFrame.Angles(0, w.ay, 0) * CF(0, 3.05, 2.3)
				end
			end
		end
	end
	if mine and mine.PrimaryPart then
		local v = mine.PrimaryPart.AssemblyLinearVelocity
		C.speed = C.def.kind == "heli" and v.Magnitude or V3(v.X, 0, v.Z).Magnitude
		C.hp = mine:GetAttribute("HP") or 1
		C.height = sim and sim.height
		if sim and sim.drifting then
			FX.shake(0.05)
		end
	end
end

-- Verfolgerkamera: man darf sich umsehen, beim Fahren schwenkt sie von selbst hinter den Wagen
function C.camera(dt)
	local r = mine and mine.PrimaryPart
	if not r then
		camP = nil
		return nil
	end
	local K = C.def
	local s = K.seats[C.seat or 1] or K.seats[1]
	local set = s.cam or K.cam
	if C.look and C.look > 0.0005 then
		idle = 0
	end
	idle += dt
	if K.kind == "car" and not C.guns and idle > 0.9 and C.speed > 8 then
		local v = r.AssemblyLinearVelocity
		local back = r.CFrame.LookVector:Dot(v) < -4
		local dir = back and -r.CFrame.LookVector or v
		local want = math.atan2(-dir.X, -dir.Z)
		Move.yaw += wrap(want - Move.yaw) * math.min(1, dt * 3.4)
		Move.pitch += (-0.16 - Move.pitch) * math.min(1, dt * 2)
	end
	local anchor = s.stand and (r.CFrame * CF(K.mount)).Position + V3(0, 3 + set[2], 0) or r.Position + V3(0, set[2], 0)
	-- im Fahrzeugtempo mitgehen, nur das Rütteln glätten
	camP = camP and (camP + r.AssemblyLinearVelocity * dt):Lerp(anchor, math.min(1, dt * 16)) or anchor
	if (camP - anchor).Magnitude > 12 then
		camP = anchor
	end
	local rot = CFrame.Angles(0, Move.yaw, 0) * CFrame.Angles(math.clamp(Move.pitch, -1.2, 0.55), 0, 0)
	local dist = set[1] * (1 - 0.8 * C.zoom)
	local back = rot * V3(0, (set[3] or 1.6) * (1 - C.zoom), dist)
	local hit = workspace:Raycast(camP, back, Ctx.map)
	local k = hit and math.max(0.12, (hit.Distance - 0.8) / back.Magnitude) or 1
	C.back = dist * k
	return CF(camP + back * k) * rot, (72 + math.min(12, C.speed * 0.12)) * (1 - C.zoom) + 30 * C.zoom
end
return C
