-- Zeichnet die Bots beider Teams und merkt sich, auf wen man schießen darf: gegnerische Bots und gegnerische Spieler.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local Sound = require(script.Parent.Sound)
local FX = require(script.Parent.FX)
local Mates = require(script.Parent.Mates)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
-- list: Gegner (treffbar), all: jeder gezeichnete Bot, players: gegnerische Spieler
local F = { list = {}, all = {}, info = {}, players = {} }
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local DELAY = 0.11
local folder = Instance.new("Folder")
folder.Name = "Foes"
folder.Parent = workspace
F.folder = folder
local both = RaycastParams.new()
both.FilterType = Enum.RaycastFilterType.Include
both.IgnoreWater = true
local function filter()
	local l = { folder, workspace.Map, workspace.Terrain }
	for _, e in F.players do
		table.insert(l, e.model)
	end
	-- eigenes Fahrzeug nie treffen
	local cars = workspace:FindFirstChild("Cars")
	for _, m in cars and cars:GetChildren() or {} do
		if m ~= F.own then
			table.insert(l, m)
		end
	end
	both.FilterDescendantsInstances = l
end
filter()
F.filter = filter

local function neon(size, col, name)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Material, p.Color, p.Size, p.Name = Enum.Material.Neon, col, size, name or "glow"
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return p
end

local ps, cs = {}, {}
local function put(p, c)
	ps[#ps + 1] = p
	cs[#cs + 1] = c
end
local function flush()
	if #ps > 0 then
		workspace:BulkMoveTo(ps, cs, Enum.BulkMoveMode.FireCFrameChanged)
		table.clear(ps)
		table.clear(cs)
	end
end

---------------------------------------------------------------- Freund oder Gegner
function F.side(e)
	local foe = e.team ~= Ctx.team()
	e.foe = foe
	F.list[e.id] = foe and not e.host and e or nil
	for d, i in F.info do
		if i.e == e then
			d.CanQuery = foe
		end
	end
	if e.tag then
		-- keine Namen: Kameraden tragen nur eine kleine Marke, Gegner gar nichts
		local col = Ctx.col(e.team)
		e.tag.AlwaysOnTop, e.tag.MaxDistance = not foe, foe and 120 or 220
		e.tagT.Visible, e.tagT.BackgroundColor3 = not foe and not e.host, col:Lerp(Color3.new(1, 1, 1), 0.15)
		e.fill.BackgroundColor3 = col
	end
end

local ANIM = { run = "rbxassetid://913376220", idle = "rbxassetid://507766388", jump = "rbxassetid://507765000" }
-- o: { team, name, look, gun }
function F.spawn(id, kind, pos, yaw, o)
	local def = Config.Enemies[kind]
	if F.all[id] or not def then
		return
	end
	o = o or {}
	local looks = Ctx.Models.Rivals:GetChildren()
	local m = looks[(o.look or id * 7) % #looks + 1]:Clone()
	m:ScaleTo(1.08)
	local root, hum = m.HumanoidRootPart, m.Humanoid
	local e = { id = id, host = o.host, kind = kind, team = o.team or "Red", name = o.name or "Bot", def = def, model = m, human = true, root = root, hum = hum, parts = {}, snaps = {}, pos = pos, yaw = yaw or 0, aim = yaw or 0, pitch = 0, state = "idle", hp = 1, speed = 0, hurt = 0, seed = math.random() * 10, hopT = os.clock() + 2 + math.random() * 4 }
	e.high = hum.HipHeight + root.Size.Y / 2
	Mates.uniform(m, e.team, true)
	for _, d in m:GetChildren() do
		if d:IsA("BasePart") and d ~= root and d.Name ~= "Gear" then
			F.info[d] = { e = e, tag = d.Name == "Head" and "head" or "body" }
		end
	end
	e.parts.head = { p = m.Head }
	e.main = m.UpperTorso
	m.Name = kind
	root.CFrame = CF(pos + V3(0, e.high, 0)) * CFrame.Angles(0, e.aim, 0)
	m.Parent = folder
	e.tr = {}
	local an = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	for n, a in ANIM do
		local x = Instance.new("Animation")
		x.AnimationId = a
		local t = an:LoadAnimation(x)
		t.Priority = n == "idle" and Enum.AnimationPriority.Idle or n == "run" and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action
		t.Looped = n ~= "jump"
		e.tr[n] = t
	end
	e.tr.idle:Play(0)
	local h = { hum = hum }
	Mates.arm(nil, h, o.gun or def.guns[id % #def.guns + 1])
	h.gun.Parent = m
	e.hold = h
	e.tag, e.tagT, e.fill = Mates.nameTag(m.Head, folder)
	if def.laser then
		e.laser = neon(V3(0.1, 0.1, 1), Color3.fromRGB(255, 70, 60))
		e.laser.Transparency = 1
		e.laser.Parent = folder
	end
	F.all[id] = e
	F.side(e)
	F.pose(e, 0)
	return e
end

function F.gone(e)
	for d, i in F.info do
		if i.e == e then
			F.info[d] = nil
		end
	end
	F.list[e.id], F.all[e.id] = nil, nil
	for _, x in { e.laser, e.tag } do
		x:Destroy()
	end
end
-- ausgeschaltet: kein Blut, die Figur löst sich in Licht der Teamfarbe auf
function F.die(id, _, crit)
	local e = F.all[id]
	if not e then
		return
	end
	F.gone(e)
	local c, col = e.main.Position, Ctx.col(e.team)
	for _, x in { e.hold.ik1, e.hold.ik2 } do
		x:Destroy()
	end
	for _, q in e.hold.parts do
		q.p.Parent = folder
		FX.scrap(q.p, V3(math.random() * 10 - 5, 16, math.random() * 10 - 5), V3(4, 6, 3), 1.5)
	end
	F.beam(e.model, e.pos, col, e.root)
	FX.impact(c, V3(0, 1, 0), col, nil, crit and 18 or 12)
	Sound.at("break_", c, 0.5, 1.7)
end
function F.beam(model, pos, col, root)
	local h = Instance.new("Highlight")
	h.FillColor, h.OutlineColor, h.FillTransparency, h.DepthMode = col, Color3.new(1, 1, 1), 0.1, Enum.HighlightDepthMode.Occluded
	h.Parent = model
	local b = neon(V3(26, 3, 3), col)
	b.Shape = Enum.PartType.Cylinder
	b.CFrame, b.Transparency = CF(pos + V3(0, 13, 0)) * CFrame.Angles(0, 0, rad(90)), 0.35
	b.Parent = folder
	FX.tween(b, 0.4, { Size = V3(40, 0.1, 0.1), Transparency = 1 })
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d ~= root or d:IsA("Decal") then
			FX.tween(d, 0.38, { Transparency = 1 })
		end
	end
	FX.tween(h, 0.38, { FillTransparency = 1, OutlineTransparency = 1 })
	task.delay(0.45, function()
		model:Destroy()
		b:Destroy()
	end)
end
function F.leave(id)
	local e = F.all[id]
	if e then
		F.gone(e)
		e.model:Destroy()
	end
end
function F.clear()
	for id in F.all do
		F.leave(id)
	end
end

function F.snap(b)
	local t, l = Net.unpack(b)
	for _, s in l do
		local e = F.all[s.id]
		if e then
			s.t = t
			local q = e.snaps
			if #q > 0 and t < q[#q].t - 5000 then
				table.clear(q) -- die Serveruhr zählt nur bis 10000 und fängt dann neu an
			end
			if #q == 0 or t > q[#q].t then
				table.insert(q, s)
				if #q > 8 then
					table.remove(q, 1)
				end
			end
		end
	end
end
local function lerpA(a, b, k)
	return a + ((b - a + math.pi) % (math.pi * 2) - math.pi) * k
end

function F.pose(e, dt)
	local now = os.clock()
	local tr = e.tr
	local moving = e.speed > 2
	if moving ~= e.moving then
		e.moving = moving
		if moving then
			tr.run:Play(0.12)
		else
			tr.run:Stop(0.15)
		end
	end
	if moving then
		-- läuft er rückwärts, laufen auch die Beine rückwärts
		tr.run:AdjustSpeed(math.clamp(e.speed / 17, 0.5, 1.5) * (math.cos(e.yaw - e.aim) < -0.4 and -1 or 1))
	end
	local hop = 0
	if e.hop then
		local k = (now - e.hop) / 0.62
		hop = k < 1 and 4 * 3.4 * k * (1 - k) or 0
		if k >= 1 then
			e.hop = nil
			tr.jump:Stop(0.1)
		end
	elseif now > e.hopT then
		e.hopT = now + 5 + math.random() * 9
		if e.speed > 9 then
			e.hop = now
			tr.jump:Play(0.05)
		end
	end
	local rc = CF(e.pos + V3(0, e.high + hop, 0)) * CFrame.Angles(0, e.aim, 0)
	e.root.CFrame = rc
	local h = e.hold
	local kick = e.kick and math.max(0, 1 - (now - e.kick) * 9) or 0
	local g = rc * CF(0.6, 0.42, -1.3 + kick * 0.25) * CFrame.Angles(math.clamp(e.pitch, -0.9, 0.9) + kick * 0.08, 0, 0)
	for _, q in h.parts do
		put(q.p, g * q.o)
	end
	e.muzzle = (g * h.tip).Position
	if e.fill.Size.X.Scale ~= e.hp then
		e.fill.Size = UDim2.fromScale(e.hp, 1)
	end
	-- Lebensbalken: bei Kameraden nie, bei Gegnern kurz nach einem Treffer
	e.fill.Parent.Visible = e.foe and now - e.hurt < 3 and e.hp < 1
	if e.laser then
		if e.state == "aim" and e.muzzle then
			local dir = (CFrame.Angles(0, e.aim, 0) * CFrame.Angles(e.pitch, 0, 0)).LookVector
			local r = workspace:Raycast(e.muzzle, dir * 420, Ctx.map)
			local d = r and r.Distance or 420
			e.laserT = e.laserT or now
			local k = math.clamp((now - e.laserT) / 1.5, 0, 1)
			e.laser.Transparency = 0.6 - 0.45 * k
			e.laser.Size = V3(0.05 + 0.08 * k, 0.05 + 0.08 * k, d)
			put(e.laser, CFrame.lookAt(e.muzzle, e.muzzle + dir) * CF(0, 0, -d / 2))
		else
			e.laser.Transparency = 1
			e.laserT = nil
		end
	end
	if dt == 0 then
		flush()
	end
end

function F.fired(id)
	local e = F.all[id]
	if e then
		e.kick = os.clock()
	end
end
-- Bot schießt auf Bot: nur Leuchtspur und Ton
local boom = { Shotgun = 0.7, Marksman = 0.9 }
function F.botShot(id, to)
	local e = F.all[id]
	if not e or not e.muzzle then
		return
	end
	e.kick = os.clock()
	local d = to - e.muzzle
	if d.Magnitude < 1 then
		return
	end
	FX.tracer(e.muzzle, to, Color3.fromRGB(255, 214, 140), 0.07)
	if (e.muzzle - Ctx.cam.CFrame.Position).Magnitude < 160 then
		FX.impact(e.muzzle, d.Unit, Color3.fromRGB(255, 200, 120), nil, 2)
	end
	Sound.at(e.hold.name, e.muzzle, boom[e.hold.name] or 0.55)
end

---------------------------------------------------------------- gegnerische Spieler als Ziele
local function dropPlayer(p)
	local e = F.players[p]
	if e then
		F.players[p], F.list[e.id] = nil, nil
		for d, i in F.info do
			if i.e == e then
				F.info[d] = nil
			end
		end
		filter()
	end
end
-- sitzt geschützt im Inneren eines Fahrzeugs
function F.covered(p)
	local cars = workspace:FindFirstChild("Cars")
	local m = cars and cars:FindFirstChild(p:GetAttribute("Car") or "")
	local K = m and Config.Vehicles[m:GetAttribute("Kind") or ""]
	local s = K and K.seats[p:GetAttribute("Seat") or 1]
	return s ~= nil and s.hide == true
end
-- getroffenes Fahrzeug, wenn Gegner darin sitzen
function F.carOf(r)
	local cars = workspace:FindFirstChild("Cars")
	local i = F.info[r.Instance]
	local m = i and i.e.host
	if not m and cars and r.Instance:IsDescendantOf(cars) then
		m = r.Instance
		while m.Parent ~= cars do
			m = m.Parent
		end
	end
	if not m or m:GetAttribute("Wreck") then
		return nil
	end
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Car") == m.Name and p:GetAttribute("Where") == "vehicle" then
			return p:GetAttribute("Team") ~= Ctx.team() and m or nil
		end
	end
	-- leer: Fahrzeuge der gegnerischen Basis darf man zerstören, freie an den Punkten sind für alle da
	local side = m:GetAttribute("Side")
	return side and side ~= Ctx.team() and m or nil
end
local playT = 0
local function syncPlayers()
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local w = p:GetAttribute("Where")
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local ok = p ~= Ctx.player and root and c:FindFirstChild("Head") and p:GetAttribute("Team") ~= Ctx.team() and not p:GetAttribute("Dead") and (w == "ground" or w == "vehicle" and not F.covered(p))
		local e = F.players[p]
		if e and (not ok or e.model ~= c) then
			dropPlayer(p)
			e = nil
		end
		if ok and not e then
			e = { id = -math.abs(p.UserId), player = p, team = p:GetAttribute("Team"), foe = true, name = p.DisplayName, def = Config.Enemies.Rival, model = c, human = true, root = root, parts = { head = { p = c.Head } }, main = c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or root, pos = root.Position, hurt = 0, hp = 1 }
			F.players[p], F.list[e.id] = e, e
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") then
					local own = d.Parent == c and d ~= root and d.Name ~= "Gear"
					d.CanQuery = own
					if own then
						F.info[d] = { e = e, tag = d.Name == "Head" and "head" or "body" }
					end
				end
			end
			filter()
		end
	end
	for p in F.players do
		if not p.Parent then
			dropPlayer(p)
		end
	end
end

local frame = 0
function F.step(dt)
	frame += 1
	playT += dt
	if playT > 0.25 then
		playT = 0
		syncPlayers()
	end
	for _, e in F.players do
		e.pos = e.root.Position - V3(0, 3, 0)
	end
	local rt = workspace:GetServerTimeNow() % 10000 - DELAY
	local cam = Ctx.cam.CFrame
	for _, e in F.all do
		if e.host then
			continue -- Schütze auf dem Wagen: Car.luau setzt ihn
		end
		-- weit weg oder hinter der Kamera reicht jedes vierte Bild
		local off = e.pos - cam.Position
		local far = off.Magnitude > 260 or off:Dot(cam.LookVector) < -20
		e.wait = (e.wait or 0) + dt
		if far and (frame + e.id) % 4 ~= 0 then
			continue
		end
		local step = e.wait
		e.wait = 0
		local q = e.snaps
		if #q > 0 then
			local a, b = q[1], q[1]
			for i = #q, 1, -1 do
				if q[i].t <= rt then
					a, b = q[i], q[i + 1] or q[i]
					break
				end
			end
			local k = b.t > a.t and math.clamp((rt - a.t) / (b.t - a.t), 0, 1) or 0
			local p = a.pos:Lerp(b.pos, k)
			local v = (p - e.pos)
			e.speed += ((step > 0 and math.min(60, V3(v.X, 0, v.Z).Magnitude / step) or 0) - e.speed) * math.min(1, step * 10)
			e.pos = p
			e.yaw = lerpA(a.yaw, b.yaw, k)
			e.aim = lerpA(a.aimYaw, b.aimYaw, k)
			e.pitch = a.pitch + (b.pitch - a.pitch) * k
			e.state = a.state
			if a.hp < e.hp then
				e.hurt = os.clock()
			end
			e.hp = a.hp
		end
		F.pose(e, math.max(step, 1e-4))
	end
	flush()
	F.flashStep()
end
Ctx.player:GetAttributeChangedSignal("Team"):Connect(function()
	for _, e in F.all do
		F.side(e)
	end
	for p in F.players do
		dropPlayer(p)
	end
end)

---------------------------------------------------------------- Aufleuchten bei Treffern
local hl = {}
for i = 1, 3 do
	local h = Instance.new("Highlight")
	h.FillColor, h.OutlineTransparency, h.FillTransparency, h.Enabled = Color3.new(1, 1, 1), 1, 0.72, false
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Parent = folder
	hl[i] = { h = h, t = 0 }
end
function F.flashHit(e, crit)
	local s = hl[1]
	for _, x in hl do
		if x.h.Adornee == e.model or x.t < s.t then
			s = x
			if x.h.Adornee == e.model then
				break
			end
		end
	end
	s.h.Adornee, s.h.Enabled, s.t = e.model, true, os.clock() + 0.05
	s.h.FillColor = crit and Color3.fromRGB(255, 220, 120) or Color3.new(1, 1, 1)
end
function F.flashStep()
	for _, x in hl do
		if x.h.Enabled and os.clock() > x.t then
			x.h.Enabled = false
			x.h.Adornee = nil
		end
	end
end

---------------------------------------------------------------- Strahl gegen Gegner und Welt
function F.ray(o, dir, range)
	local r = workspace:Raycast(o, dir * range, both)
	if not r then
		return nil
	end
	local i = F.info[r.Instance]
	if i and i.e.host then
		i = nil -- zählt als Treffer auf das Fahrzeug
	end
	return r, i and i.e, i and i.tag, r.Position
end
-- bester Punkt zum Zielen (für Zielhilfe und automatisches Feuer)
function F.aimPoint(e)
	return e.main.Position:Lerp(e.parts.head.p.Position, 0.35)
end
function F.visible(o, p)
	return workspace:Raycast(o, p - o, Ctx.map) == nil
end
-- nächster Gegner im Blickwinkel
function F.nearest(o, look, maxAng, range)
	local best, ba, bp
	for _, e in F.list do
		local p = F.aimPoint(e)
		local d = p - o
		local m = d.Magnitude
		if m < range and m > 1 then
			local a = math.acos(math.clamp(d.Unit:Dot(look), -1, 1))
			a = math.max(0, a - math.atan2(e.def.r * 0.45, m))
			if a < maxAng and (not ba or a < ba) and F.visible(o, p) then
				best, ba, bp = e, a, p
			end
		end
	end
	return best, bp, ba
end
return F
