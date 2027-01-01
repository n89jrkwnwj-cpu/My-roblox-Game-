-- Nur für Studio: spielt eine Runde allein durch, damit jede Änderung ohne Hände geprüft werden kann.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Foes = require(script.Parent.Foes)
local Gun = require(script.Parent.Gun)
local Hud = require(script.Parent.Hud)
local Config = require(ReplicatedStorage.Shared.Config)
local Maps = require(ReplicatedStorage.Shared.Maps)
local State = Ctx.State
local V3 = Vector3.new
local B = { on = false, aim = 0, god = false }
local f = Instance.new("BindableFunction")
f.Name = "DF_Test"
f.OnInvoke = function(what, a, b)
	if what == "info" then
		local n = 0
		for _ in Foes.list do
			n += 1
		end
		local r = Ctx.root()
		return { mode = Ctx.mode, pos = r and tostring(r.Position), yaw = Move.yaw, pitch = Move.pitch, foes = n, gun = Gun.name, ammo = Gun.ammo[Gun.name], dev = Ctx.device(), speed = Move.speed, hp = Ctx.player:GetAttribute("HP"), team = Ctx.team(), where = Ctx.player:GetAttribute("Where"), phase = State:GetAttribute("Phase"), blue = State:GetAttribute("Blue"), red = State:GetAttribute("Red"), a = State:GetAttribute("OA"), b = State:GetAttribute("OB"), c = State:GetAttribute("OC"), on = Gun.onTarget and Gun.onTarget.kind }
	elseif what == "look" then
		Move.yaw, Move.pitch = a, b
	elseif what == "face" then
		Move.face(a)
	elseif what == "pose" then
		Gun.POSE[a].hip = b
	elseif what == "adspose" then
		Gun.POSE[a].ads = b
	elseif what == "input" then
		Input[a] = b
	elseif what == "key" then
		Ctx.fire("press", a)
	elseif what == "hud" then
		Hud.hidden, Ctx.hideUI = a, a
	elseif what == "cam" then
		-- freie Kamera für Bilder und Film: a = CFrame (nil = zurück), b = Blickwinkel
		Ctx.selfie = a ~= nil
		Move.cutscene = a and function()
			return a, b or 60
		end or Ctx.mode == "drive" and require(script.Parent.Car).camera or nil
	elseif what == "flug" then
		-- Kamerafahrt für Film: a = { { von, Ziel }, { bis, Ziel } }, b = { Dauer, Blickwinkel }
		Ctx.selfie = true
		local t0 = os.clock()
		Move.cutscene = function()
			local k = math.clamp((os.clock() - t0) / b[1], 0, 1)
			k = k * k * (3 - 2 * k) * 0.5 + k * 0.5
			return CFrame.lookAt(a[1][1]:Lerp(a[2][1], k), a[1][2]:Lerp(a[2][2], k)), b[2]
		end
	elseif what == "jagd" then
		-- für Aufnahmen: mitten ins Gefecht stellen, a = Abstand zum nächsten Gegner mit freier Sicht
		B.head = 0.7
		local root = Ctx.root()
		for _, e in Foes.list do
			local g = Foes.aimPoint(e)
			for i = 0, 11 do
				local w = i / 12 * math.pi * 2
				local p = Ctx.ground(g + V3(math.cos(w) * a, 6, math.sin(w) * a), 6, 30)
				if p and math.abs(p.Y - g.Y) < 7 and Foes.visible(p + V3(0, 5, 0), g) and Foes.visible(p + V3(0, 5, 0), g + V3(0, 1.5, 0)) then
					root.CFrame = CFrame.new(p + V3(0, 3.2, 0))
					Move.face(g + V3(math.sin(w) * 6, 1, 0))
					return true
				end
			end
		end
		return false
	elseif what == "waffe" then
		Gun.show(a)
	elseif what == "fahrt" then
		-- Filmkamera: a = { { Sekunde, Ort, Blickziel, Winkel, Schräglage }, ... }, b = { teil, dreh = mitdrehen, wackel = Stärke, linear }
		-- Orte sind relativ zum Teil, sonst Weltpunkte
		b = b or {}
		Ctx.selfie = true
		Gun.show(false)
		local t0, base = os.clock(), b.teil and b.teil.CFrame
		Move.cutscene = function(dt)
			local t, n = os.clock() - t0, #a
			local i = 1
			while i < n - 1 and t >= a[i + 1][1] do
				i += 1
			end
			local p, q = a[i], a[math.min(n, i + 1)]
			local k = math.clamp((t - p[1]) / math.max(0.01, q[1] - p[1]), 0, 1)
			k = b.linear and k or k * k * (3 - 2 * k) * 0.6 + k * 0.4
			local at, look = p[2]:Lerp(q[2], k), p[3]:Lerp(q[3], k)
			if b.teil and b.teil.Parent then
				local c = b.teil.CFrame
				base = base:Lerp(b.dreh and c or CFrame.new(c.Position) * base.Rotation, math.min(1, dt * 14))
				at, look = base:PointToWorldSpace(at), base:PointToWorldSpace(look)
			end
			local w = b.wackel or 0.4
			local s = CFrame.Angles(math.noise(t * 1.7, 3) * 0.012 * w, math.noise(t * 1.4, 7) * 0.012 * w, math.rad((p[5] or 0) + ((q[5] or 0) - (p[5] or 0)) * k))
			return CFrame.lookAt(at, look) * s, p[4] + (q[4] - p[4]) * k
		end
	elseif what == "foecam" then
		-- Kamera hängt vor dem nächsten Gegner im Spieler-Look: a = Versatz, b = Blickwinkel
		Ctx.selfie = a ~= nil
		Move.cutscene = a and function()
			local best, bd
			for _, e in Foes.all do
				local d = e.human and not e.player and (e.pos - Ctx.root().Position).Magnitude
				if d and (not bd or d < bd) then
					best, bd = e, d
				end
			end
			B.foe = B.foe and Foes.all[B.foe.id] and B.foe or best
			if not B.foe then
				return Ctx.cam.CFrame, b or 50
			end
			local r = B.foe.root.CFrame
			return CFrame.lookAt((r * CFrame.new(a)).Position, r.Position + V3(0, 0.7, 0)), b or 50
		end or nil
	elseif what == "puppet" then
		-- Statist für Bilder: a = { kind, pos, yaw, look, speed, pitch, state, tag, lift }
		B.n = (B.n or 50000) + 1
		local id = B.n
		local e = Foes.spawn(id, a.kind or "Rival", a.pos, a.yaw, a)
		e.speed, e.pitch, e.state, e.hopT = a.speed or 0, a.pitch or 0, a.state or "idle", math.huge
		if a.bare then
			-- ohne Waffe: Roblox erlaubt auf Icon und Vorschaubildern keine gezogenen Waffen
			e.hold.ik1:Destroy()
			e.hold.ik2:Destroy()
			e.hold.gun.Parent = nil
		end
		if a.jump then
			e.tr.jump.Looped = true
			e.tr.jump:Play(0)
		end
		e.tag.Enabled = a.tag == true
		if a.vel then
			local c
			c = RunService.Heartbeat:Connect(function(dt)
				if Foes.all[id] ~= e then
					c:Disconnect()
					return
				end
				local p = e.pos + a.vel * dt
				local g = a.vel.Y == 0 and Ctx.ground(p, 4, 20)
				e.pos = g and V3(p.X, e.pos.Y + (g.Y - e.pos.Y) * math.min(1, dt * 14), p.Z) or p
			end)
		end
		return id
	elseif what == "fx" then
		require(script.Parent.FX)[a](table.unpack(b))
	elseif what == "clearfoes" then
		Foes.clear()
	elseif what == "selfie" then
		-- eigene Figur von außen ansehen, so wie Mitspieler sie sehen
		Ctx.selfie = a ~= nil
		Move.cutscene = a and function()
			local r = Ctx.root()
			return CFrame.lookAt((r.CFrame * CFrame.new(a)).Position, r.Position + Vector3.new(0, 0.8, 0)), 55
		end or nil
		task.delay(0.2, Move.hide)
	elseif what == "bot" then
		B.on = a
		Input.forced = nil
		Input.fire, Input.use = false, false
	end
	return nil
end
f.Parent = ReplicatedStorage

local function flat(v)
	return V3(v.X, 0, v.Z)
end
-- Weg über das Navigationsnetz des Spiels
local function route(from, to)
	local PS = game:GetService("PathfindingService")
	local p = PS:CreatePath({ AgentRadius = 2.2, AgentHeight = 6, AgentCanJump = true, WaypointSpacing = 10 })
	local ok = pcall(p.ComputeAsync, p, from, to)
	local l = {}
	if ok and p.Status == Enum.PathStatus.Success then
		for _, w in p:GetWaypoints() do
			table.insert(l, w.Position)
		end
	end
	table.insert(l, to)
	return l
end
local path, goal, stuck, lastP, side = nil, nil, 0, V3(), 1
RunService.Heartbeat:Connect(function(dt)
	if not B.on then
		return
	end
	if Ctx.mode == "cabin" or Ctx.mode == "deploy" then
		if os.clock() > (B.nextAct or 0) then
			B.nextAct = os.clock() + 1.5
			if Ctx.mode == "cabin" then
				Ctx.act("Play")
			else
				require(script.Parent.Deploy).go()
			end
		end
		return
	elseif Ctx.mode ~= "play" then
		Input.forced = nil
		Input.fire = false
		path = nil
		return
	end
	local root = Ctx.root()
	if not root then
		return
	end
	local cf = Ctx.cam.CFrame
	local best, bd
	for _, e in Foes.list do
		local p = Foes.aimPoint(e)
		local d = (p - cf.Position).Magnitude
		if B.head and e == B.ziel then
			d *= 0.4 -- für Aufnahmen: beim selben Gegner bleiben
		end
		if d < 230 and Foes.visible(cf.Position, p) and (not bd or d < bd) then
			B.neu = e
			best, bd = p + V3(0, B.head or 0, 0), d
		end
	end
	-- Ziel: der nächste Punkt, der dem eigenen Team noch nicht gehört
	local pos, pd
	for _, pt in Maps.map.points do
		local d = (pt.pos - root.Position).Magnitude + (State:GetAttribute("O" .. pt.id) == Ctx.team() and 700 or 0)
		if not pd or d < pd then
			pos, pd = pt.pos + V3(9, 0, 9), d
		end
	end
	B.ziel = best and B.neu or nil
	local dist = pos and flat(pos - root.Position).Magnitude or 0
	local reach = 14
	local want
	if pos and dist > reach then
		if goal ~= pos or not path then
			goal, path = pos, { pos }
			task.spawn(function()
				local l = route(root.Position, pos)
				if goal == pos then
					path = l
				end
			end)
		end
		while #path > 1 and flat(path[1] - root.Position).Magnitude < 9 do
			table.remove(path, 1)
		end
		want = flat(path[1] - root.Position)
	else
		path = nil
		local t = os.clock()
		want = cf.RightVector * math.sin(t * 0.9) + V3()
	end
	local target = best or (want and root.Position + V3(0, 2, 0) + want.Unit * 30)
	if want.Magnitude > 0.05 then
		local l = CFrame.Angles(0, Move.yaw, 0):VectorToObjectSpace(want.Unit)
		Input.forced = Vector2.new(l.X, -l.Z)
	end
	Input.sprint = not best
	-- hängt er fest, springt er und weicht seitlich aus
	stuck += dt
	if stuck > 0.7 then
		if path and flat(root.Position - lastP).Magnitude < 4 then
			side = -side
			Ctx.fire("press", "Jump")
			task.delay(0.25, Ctx.fire, "press", "Jump")
			Input.forced = Vector2.new(side, 0.6)
			goal = nil
		end
		stuck, lastP = 0, root.Position
	end
	if target then
		local d = (target - cf.Position).Unit
		local y, pi = math.atan2(-d.X, -d.Z), math.asin(d.Y)
		local dy = (y - Move.yaw + math.pi) % (math.pi * 2) - math.pi
		local dp = pi - Move.pitch
		Move.yaw += math.clamp(dy, -3.2 * dt, 3.2 * dt)
		Move.pitch += math.clamp(dp, -2.2 * dt, 2.2 * dt)
		if B.head then
			-- für Aufnahmen: weich zum Ziel schwenken statt mit fester Geschwindigkeit
			local k = 1 - math.exp(-dt * (best and 11 or 4))
			Move.yaw += dy * k - math.clamp(dy, -3.2 * dt, 3.2 * dt)
			Move.pitch += dp * k - math.clamp(dp, -2.2 * dt, 2.2 * dt)
			dy, dp = dy * 0.6, dp * 0.6
			if best then
				Input.forced = Vector2.new(math.sin(os.clock() * 0.8) * 0.5, 0.25)
			end
		end
		B.aim = (best and math.abs(dy) < 0.05 and math.abs(dp) < 0.05) and B.aim + dt or 0
		Input.fire = B.aim > (B.head and 0.03 or 0.18) and (Config.Weapons[Gun.name].auto or math.floor(os.clock() * 5) % 2 == 0)
	else
		Input.fire = false
	end
	if (Ctx.player:GetAttribute("Charge") or 0) >= Config.Strike.need and best then
		Ctx.fire("press", "Strike")
	end
end)

-- Prüflauf mit mehreren Spielern: alle spielen von allein und melden ihre Fehler an den Server
task.spawn(function()
	local log = game:GetService("ReplicatedStorage"):WaitForChild("DF_Log", 15)
	if not log then
		return
	end
	game:GetService("LogService").MessageOut:Connect(function(m, ty)
		if ty == Enum.MessageType.MessageError then
			log:FireServer("FEHLER " .. m)
		end
	end)
	log.OnClientEvent:Connect(function(was, a)
		if was == "leave" then
			game:GetService("StudioTestService"):LeaveTest()
		elseif was == "car" then
			Ctx.act("Car")
		elseif was == "gas" then
			Input.forced = a
		elseif was == "bot" then
			B.on = a
			if not a then
				Input.forced, Input.fire, Input.sprint, Input.aim = nil, false, false, false
			end
		elseif was == "duell" then
			-- sechs Sekunden gezielt auf den gegnerischen Spieler schießen
			local t = os.clock()
			Input.fire = true
			while os.clock() - t < 6 do
				for _, e in require(script.Parent.Foes).list do
					if e.player then
						Move.face(e.pos)
					end
				end
				task.wait()
			end
			Input.fire = false
		end
	end)
	while not Ctx.player:GetAttribute("Ready") do
		task.wait(0.1)
	end
	log:FireServer("bereit")
	B.on = true
	while task.wait(6) do
		log:FireServer(string.format("Modus %s, Mitspieler %d, Gegner %s", tostring(Ctx.mode), #game:GetService("Players"):GetPlayers() - 1, (function()
			local n, o = {}, {}
			for _, e in require(script.Parent.Foes).list do
				local k = e.kind or "Spieler"
				n[k] = (n[k] or 0) + 1
			end
			for k, v in n do
				table.insert(o, k .. " " .. v)
			end
			return table.concat(o, ", ")
		end)()))
	end
end)
return B
