-- Alles Große: Kabine, Absprung durch die Wolken, Licht der Karte, Kreise und Flaggen der Punkte, Jets am Himmel.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local FX = require(script.Parent.FX)
local Sound = require(script.Parent.Sound)
local UI = require(script.Parent.UI)
local Move = require(script.Parent.Move)
local Config = require(ReplicatedStorage.Shared.Config)
local Maps = require(ReplicatedStorage.Shared.Maps)
local C = Config.Colors
local V3, CF = Vector3.new, CFrame.new
local W = {}
local State = Ctx.State
local UIS = game:GetService("UserInputService")
workspace:WaitForChild("Map")
local Cabin = workspace:WaitForChild("Cabin")
local K = CF(Maps.Cabin)
local rng = Random.new()

---------------------------------------------------------------- Kabine
local scr
do
	local s = Cabin:FindFirstChild("Screen")
	if s then
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Brightness = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, 0, 1.4
		g.Parent = s
		scr = { UI.text({ Head = true, Position = UDim2.fromOffset(30, 20), Size = UDim2.fromOffset(440, 60), TextSize = 44, TextColor3 = C.gold, Parent = g }), UI.text({ Head = true, Position = UDim2.fromOffset(30, 110), Size = UDim2.fromOffset(200, 110), TextSize = 90, TextColor3 = Config.TeamColor.Blue, Parent = g }), UI.text({ Head = true, Position = UDim2.fromOffset(270, 110), Size = UDim2.fromOffset(200, 110), TextSize = 90, TextColor3 = Config.TeamColor.Red, Parent = g }) }
	end
end
-- Kamera in der Kabine: die eigene Figur mit Waffe, rechts im Bild
function W.cabinCam()
	local root = Ctx.root()
	if not root then
		return K * CF(0, 5.5, -9) * CFrame.Angles(0, math.pi, 0), 60
	end
	local t = os.clock()
	local p = root.Position
	local from = V3(Maps.Cabin.X + (p.X - Maps.Cabin.X) * 0.1, Maps.Cabin.Y + 4.7 + math.sin(t * 0.6) * 0.08, p.Z - 8.4)
	local wide = Ctx.cam.ViewportSize.X / math.max(1, Ctx.cam.ViewportSize.Y)
	local side = wide > 1.2 and 2.3 or 0
	return CFrame.lookAt(from + V3(math.sin(t * 0.4) * 0.12, 0, 0), V3(p.X + side, p.Y + 0.7, p.Z)) * CFrame.Angles(0, 0, math.sin(t * 0.7) * 0.006), 58
end
local cabinTr = {}
function W.hideCabin(on)
	if on == (next(cabinTr) ~= nil) then
		return
	end
	for _, d in Cabin:GetDescendants() do
		if d:IsA("Light") then
			d.Enabled = not on
		elseif d:IsA("BasePart") and on then
			cabinTr[d] = d.Transparency
			d.Transparency = 1
		end
	end
	if not on then
		for d, t in cabinTr do
			d.Transparency = t
		end
		table.clear(cabinTr)
	end
end

---------------------------------------------------------------- Absprung
local streaks = {}
local function newStreak(s)
	local a, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(5, 26)
	s.o = V3(math.cos(a) * r, 0, math.sin(a) * r)
end
for i = 1, 26 do
	local p = FX.part(V3(0.05, rng:NextNumber(5, 12), 0.05), Color3.new(1, 1, 1), nil, 0.62)
	p.CFrame = CF(0, -500, 0)
	streaks[i] = { p = p, y = rng:NextNumber(-50, 50) }
	newStreak(streaks[i])
end
local ship, flyT, flyAt
function W.dropShip(goal)
	if not ship then
		ship = Ctx.Models.Dropship:Clone()
		ship:ScaleTo(1.35)
		for _, d in ship:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			end
		end
		ship.Name = "Transport"
	end
	ship.Parent = FX.folder
	flyT, flyAt = os.clock(), goal + V3(0, 282, 0)
	Sound.play("whoosh", 1.4, 0.6)
end

---------------------------------------------------------------- Handy: winziger Zierkram fliegt raus, das spart Rechenzeit
if UIS.TouchEnabled and not UIS.KeyboardEnabled then
	local function lite(p)
		if p:IsA("BasePart") and not p.CanCollide and not p.CanQuery and not p.CastShadow and p.Size.Magnitude < 4.2 and p.Material ~= Enum.Material.Neon and not p:FindFirstChildOfClass("SurfaceGui") then
			task.defer(p.Destroy, p)
		end
	end
	workspace.Map.DescendantAdded:Connect(lite)
	for _, p in workspace.Map:GetDescendants() do
		lite(p)
	end
end

---------------------------------------------------------------- Licht der Karte
function W.light()
	local map = Maps.use(State:GetAttribute("Map") or "harbor")
	local th = map.theme
	W.theme = th
	local L, Ter = Lighting, workspace.Terrain
	L.ClockTime, L.Ambient, L.OutdoorAmbient = th.time, th.amb, th.out
	L.Brightness, L.ExposureCompensation, L.ColorShift_Top = th.bright, th.expo, th.shift
	L.EnvironmentDiffuseScale = th.diff
	local at, look, cl = L:FindFirstChildOfClass("Atmosphere"), L:FindFirstChild("Look"), Ter:FindFirstChildOfClass("Clouds")
	if at then
		at.Color, at.Decay, at.Density, at.Haze, at.Glare = th.air, th.decay, th.dens, th.haze, th.glare
	end
	if look then
		look.TintColor, look.Saturation, look.Contrast = th.tint, th.sat, th.contrast
	end
	if cl then
		cl.Cover, cl.Color = th.cover, th.cloud
	end
	Ter.WaterColor, Ter.WaterTransparency = th.wcol, th.wtr
	for m, c in th.col do
		Ter:SetMaterialColor(Enum.Material[m], c)
	end
end

---------------------------------------------------------------- Punkte: Kreis am Boden und Flagge
local marks, markKey = {}, nil
local NEUTRAL = Color3.fromRGB(226, 228, 230)
local function buildMarks()
	for _, m in marks do
		for _, p in m.all do
			p:Destroy()
		end
	end
	table.clear(marks)
	for _, pt in Maps.map.points do
		local m = { id = pt.id, pt = pt, all = {}, h = 0 }
		-- Kreis folgt dem Boden, damit er nirgends verschwindet
		m.ring = FX.ring(pt.pos, pt.r, NEUTRAL, 56, 0.3, 0.9)
		for _, p in m.ring do
			local g = Ctx.ground(p.Position, 12, 24)
			p.CFrame = p.CFrame.Rotation + V3(p.Position.X, (g and math.abs(g.Y - pt.pos.Y) < 5 and g.Y or pt.pos.Y) + 0.2, p.Position.Z)
			p.Transparency = 0.25
			table.insert(m.all, p)
		end
		local at = pt.pos + (pt.flag or V3())
		local g = Ctx.ground(at, 30, 60) or at
		m.foot = g
		local pole = FX.part(V3(0.7, 34, 0.7), Color3.fromRGB(196, 200, 206), Enum.Material.Metal)
		pole.CFrame = CF(g + V3(0, 17, 0))
		pole.CastShadow = true
		local ball = FX.part(V3(1.5, 1.5, 1.5), Color3.fromRGB(222, 186, 92), Enum.Material.Metal)
		ball.Shape = Enum.PartType.Ball
		ball.CFrame = CF(g + V3(0, 34.6, 0))
		table.insert(m.all, pole)
		table.insert(m.all, ball)
		m.cloth = {}
		for i = 1, 6 do
			local p = FX.part(V3(2.1, 7.4, 0.18), NEUTRAL, Enum.Material.SmoothPlastic)
			p.CastShadow = true
			m.cloth[i] = p
			table.insert(m.all, p)
		end
		marks[pt.id] = m
	end
end
local ps, cs = {}, {}
local function markStep(dt)
	if markKey ~= State:GetAttribute("Map") and State:GetAttribute("Phase") == "Fight" then
		markKey = State:GetAttribute("Map")
		buildMarks()
	end
	local t = os.clock()
	table.clear(ps)
	table.clear(cs)
	for id, m in marks do
		local v, own = State:GetAttribute("V" .. id) or 0, State:GetAttribute("O" .. id) or ""
		local col = own ~= "" and Ctx.col(own) or NEUTRAL
		if m.col ~= col then
			m.col = col
			for _, p in m.ring do
				p.Color = col
			end
		end
		-- Tuch: Farbe des Teams, das gerade zieht. Je voller der Balken, desto höher die Flagge.
		local cloth = v > 0.02 and Ctx.col("Blue") or v < -0.02 and Ctx.col("Red") or NEUTRAL
		if m.clothC ~= cloth then
			m.clothC = cloth
			for _, p in m.cloth do
				p.Color = cloth
			end
		end
		m.h += (math.abs(v) - m.h) * math.min(1, dt * 3)
		if (m.foot - Ctx.cam.CFrame.Position).Magnitude < 520 then
			local y = 7 + 22.6 * m.h
			for i, p in m.cloth do
				local w = math.sin(t * 4.2 - i * 0.85) * 0.32 * (i / 6)
				ps[#ps + 1], cs[#cs + 1] = p, CF(m.foot + V3(0.5 + (i - 0.5) * 2, y - i * 0.08, w * 2.4)) * CFrame.Angles(0, w * 0.9, 0)
			end
		end
	end
	if #ps > 0 then
		workspace:BulkMoveTo(ps, cs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

---------------------------------------------------------------- Jets: ziehen ab und zu über die Karte und fliegen den Luftschlag
local jets = {}
-- fliegt so, dass die Maschine nach delay Sekunden genau über pos ist
function W.jet(pos, dir, delay, speed, loud)
	local src = Ctx.Models:FindFirstChild("FighterJet")
	if not src then
		return
	end
	local m = src:Clone()
	local parts = {}
	local pv = m:GetPivot()
	local s = m:GetExtentsSize()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			d.CollisionGroup = "Default"
			-- echtes Flugzeugmaß: länger und flacher als das Rohmodell
			local l = pv:ToObjectSpace(d.CFrame)
			d.Size *= V3(38 / s.X, 11 / s.Y, 54 / s.Z)
			table.insert(parts, { d, CF(l.X * 38 / s.X, l.Y * 11 / s.Y, l.Z * 54 / s.Z) * l.Rotation })
		end
	end
	for _, x in { -2.6, 2.6 } do
		local a = Instance.new("Attachment")
		a.Parent = parts[1][1]
		a.WorldCFrame = parts[1][1].CFrame * CF(x, 0, 24)
		local f = FX.emitter(a, { Texture = "rbxasset://textures/particles/fire_main.dds", Lifetime = NumberRange.new(0.1, 0.16), Speed = NumberRange.new(4, 8), Rate = 70, Size = FX.seq({ 0, 3.4 }, { 1, 0.5 }), LightEmission = 1, LockedToPart = false, Color = ColorSequence.new(Color3.fromRGB(255, 210, 150), Color3.fromRGB(255, 120, 50)) })
		f.Enabled = true
	end
	m.Parent = FX.folder
	table.insert(jets, { m = m, parts = parts, pos = pos, dir = dir.Unit, t = -delay, v = speed, loud = loud })
end
local nextFly = os.clock() + 20
local function jetStep(dt)
	if os.clock() > nextFly then
		nextFly = os.clock() + rng:NextNumber(35, 60)
		if Ctx.mode ~= "cabin" and Ctx.mode ~= "load" then
			local a = rng:NextNumber(0, 6.28)
			local d = V3(math.cos(a), 0, math.sin(a) * 0.4)
			local side = V3(-d.Z, 0, d.X).Unit
			local mid = V3(rng:NextNumber(-250, 250), 210, rng:NextNumber(-120, 120))
			W.jet(mid, d, 4.5, 330)
			W.jet(mid + side * 52 - d.Unit * 46 + V3(0, 9, 0), d, 4.5, 330)
		end
	end
	for i = #jets, 1, -1 do
		local j = jets[i]
		j.t += dt
		local p = j.pos + j.dir * j.v * j.t
		local up = j.loud and math.max(0, j.t - 0.3) ^ 2 * 40 or 0
		local cf = CFrame.lookAt(p, p + j.dir) + V3(0, up, 0)
		cf *= CFrame.Angles(math.min(0.5, up * 0.012), 0, math.sin(j.t * 0.6) * 0.12)
		for _, q in j.parts do
			q[1].CFrame = cf * q[2]
		end
		if not j.heard and (p - Ctx.cam.CFrame.Position).Magnitude < 420 then
			j.heard = true
			Sound.play("rumble", j.loud and 0.9 or 0.5, 1.7)
			Sound.play("whoosh", j.loud and 1.3 or 0.8, 0.5)
		end
		if j.t > 6 then
			j.m:Destroy()
			table.remove(jets, i)
		end
	end
end
-- Luftschlag: zwei Jets im Tiefflug, dann eine Reihe Einschläge
function W.strike(pos, r, delay)
	local from = Ctx.cam.CFrame.Position - pos
	local dir = V3(-from.Z, 0, from.X)
	dir = dir.Magnitude > 1 and dir.Unit or V3(1, 0, 0)
	local rim = FX.ring(pos + V3(0, 0.7, 0), r, C.foe, 36, 0.3, 0.7)
	Sound.at("alarm", pos, 1.4, 1.2)
	W.jet(pos + V3(0, 84, 0), dir, delay - 0.35, 300, true)
	W.jet(pos + V3(0, 90, 0) + V3(-dir.Z, 0, dir.X) * 44, dir, delay - 0.2, 300, true)
	task.delay(delay, function()
		for _, p in rim do
			p:Destroy()
		end
		FX.shake(1.4, pos)
		for i = -3, 3 do
			task.delay((i + 3) * 0.07, function()
				FX.boom(pos + dir * i * r * 0.27 + V3(rng:NextNumber(-5, 5), 2, rng:NextNumber(-5, 5)), r * 0.62, C.gold, i % 2 ~= 0, i % 3 == 0)
			end)
		end
		if (pos - Ctx.cam.CFrame.Position).Magnitude < 120 then
			FX.flash = 0.35
		end
	end)
end

---------------------------------------------------------------- Kamera über der Karte (Einsatzort wählen, Ergebnis)
W.focus = nil
local look = V3(0, 20, 0)
function W.overview(dt)
	local want = W.focus or V3(0, 20, 0)
	look = look:Lerp(want, math.min(1, (dt or 0.016) * 2.2))
	local a = os.clock() * 0.05
	local d = W.focus and 150 or 330
	return CFrame.lookAt(look + V3(math.sin(a) * d, d * 0.62, math.cos(a) * d), look), 56
end

---------------------------------------------------------------- Front: Wetterleuchten der Artillerie am Horizont, Donner, Ascheflocken
local nextGun = 0
local ash
do
	local p = FX.part(V3(70, 1, 70), Color3.new(), nil, 1)
	p.Name = "Asche"
	ash = { p = p, e = FX.emitter(p, { Texture = "rbxasset://textures/particles/smoke_main.dds", Rate = 16, Lifetime = NumberRange.new(5, 8), Speed = NumberRange.new(2, 5), EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(40, 40), Size = FX.seq({ 0, 0.05 }, { 1, 0.03 }), Transparency = FX.seq({ 0, 1 }, { 0.15, 0.35 }, { 0.8, 0.4 }, { 1, 1 }), Color = ColorSequence.new(Color3.fromRGB(196, 190, 182)), Acceleration = V3(1.5, -0.4, 0.6), LightInfluence = 1 }) }
end
local function frontStep(c, out)
	if ash.e.Enabled ~= out then
		ash.e.Enabled = out
	end
	if not out then
		return
	end
	ash.p.CFrame = CF(c + V3(0, 16, 0))
	if os.clock() < nextGun then
		return
	end
	nextGun = os.clock() + rng:NextNumber(5, 13)
	local a = rng:NextNumber(0, 6.28)
	local at = c + V3(math.cos(a) * 900, 0, math.sin(a) * 900)
	for i = 0, rng:NextInteger(0, 2) do
		task.delay(i * 0.35, function()
			local p = FX.part(V3(1, 1, 1), Color3.fromRGB(255, 176, 104), Enum.Material.Neon, 0.35)
			p.Shape = Enum.PartType.Ball
			p.Size = Vector3.one * rng:NextNumber(34, 60)
			p.CFrame = CF(at.X + i * 40, 4, at.Z)
			game:GetService("TweenService"):Create(p, TweenInfo.new(0.45), { Transparency = 1, Size = p.Size * 1.4 }):Play()
			game:GetService("Debris"):AddItem(p, 0.6)
		end)
	end
	-- der Schall kommt später an
	task.delay(1.6, function()
		Sound.play("rumble", 0.22, rng:NextNumber(0.55, 0.8))
	end)
end

---------------------------------------------------------------- Takt
function W.step(dt)
	local mode = Ctx.mode
	if scr and mode == "cabin" then
		scr[1].Text = Maps.map.name
		scr[2].Text = State:GetAttribute("Blue") or 0
		scr[3].Text = State:GetAttribute("Red") or 0
	end
	local fall = mode == "fall"
	local v = fall and Move.fallV or 0
	local c = Ctx.cam.CFrame.Position
	if fall or W.wasFall then
		local a, b = {}, {}
		for i, s in streaks do
			a[i] = s.p
			if fall and v > 40 then
				s.y += v * dt * 1.5
				if s.y > 45 then
					s.y = -rng:NextNumber(35, 60)
					newStreak(s)
				end
				b[i] = CF(c + s.o + V3(0, s.y, 0))
			else
				b[i] = CF(0, -500, 0)
			end
		end
		workspace:BulkMoveTo(a, b, Enum.BulkMoveMode.FireCFrameChanged)
	end
	W.wasFall = fall
	if flyT then
		local t = os.clock() - flyT
		if t > 7 then
			ship.Parent = nil
			flyT = nil
		else
			ship:PivotTo(CF(flyAt) * CF(t * t * 6, t * t * 3, t * 26) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(0, -t * 0.12, -math.min(0.5, t * 0.15)))
		end
	end
	markStep(dt)
	jetStep(dt)
	-- Geräuschkulisse
	local out = mode == "play" or mode == "dead" or mode == "drive"
	local sea = math.clamp((c.Z - 60) / 170, 0, 1)
	frontStep(c, out)
	Sound.loop("war", out and 1 or 0)
	Sound.loop("ship", mode == "cabin" and 1 or 0)
	Sound.loop("wind", fall and math.clamp(v / 110, 0.2, 1) or out and 0.12 or 0)
	Sound.loop("burn", fall and Move.brake or 0)
	Sound.loop("surf", out and sea or 0)
	Sound.loop("jungle", out and (1 - sea) * 0.2 or 0)
end
State:GetAttributeChangedSignal("Map"):Connect(W.light)
W.light()
return W
