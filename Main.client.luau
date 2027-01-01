-- Startpunkt auf dem Gerät: verbindet Module, entscheidet über den Spielzustand, gibt den Takt vor.
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local Sound = require(script.Parent.Sound)
local FX = require(script.Parent.FX)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Foes = require(script.Parent.Foes)
local Gun = require(script.Parent.Gun)
local Hud = require(script.Parent.Hud)
local Menus = require(script.Parent.Menus)
local World = require(script.Parent.World)
local Mates = require(script.Parent.Mates)
local Config = require(ReplicatedStorage.Shared.Config)
local player, State = Ctx.player, Ctx.State
local Car = require(script.Parent.Car)
local Maps = require(ReplicatedStorage.Shared.Maps)
local Karte = require(script.Parent.Karte)
local V3 = Vector3.new
Mates.covered, Mates.carShot = Foes.covered, Car.shotFrom

task.spawn(function()
	for _, t in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.PlayerList } do
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, false)
	end
	for _ = 1, 20 do
		if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", false) then
			break
		end
		task.wait(0.5)
	end
end)

Sound.start()
Input.start()
Hud.build()
Menus.build()
Karte.build()

---------------------------------------------------------------- Zustand
local falling = false
local function setMode(m)
	if Ctx.mode == m then
		return
	end
	local old = Ctx.mode
	Ctx.mode = m
	-- Chatfenster links in der Mitte und nur im Einsatz, damit es weder Menü noch Funk verdeckt
	local chat = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	if chat then
		chat.VerticalAlignment = Enum.VerticalAlignment.Center
		chat.HeightScale, chat.WidthScale = 0.6, 0.8
		chat.Enabled = m == "play" or m == "drive" or m == "dead"
	end
	Move.showBody = m == "cabin"
	Move.hide()
	Gun.show(m == "play")
	Input.aim = false
	World.hideCabin(m ~= "cabin")
	if m == "cabin" then
		FX.clear()
		Move.cutscene = World.cabinCam
		Sound.music("cabin")
		Gun.reset()
	elseif m == "deploy" then
		Move.cutscene = World.overview
		Gun.reset()
		if old == "results" or old == "cabin" then
			Sound.music("fight")
		end
	elseif m == "fall" then
		Move.cutscene = nil
		Move.fallStart()
		World.jumped = old == "drive"
		if World.jumped then
			-- aus dem Helikopter gesprungen: Blick bleibt, kein Transporter
			Move.pitch = -0.4
		else
			World.dropShip(player:GetAttribute("Goal") or Ctx.root().Position)
		end
		Sound.music("fight")
	elseif m == "play" then
		-- Munition bleibt, wie sie ist: aufgefüllt wird nur beim neuen Einsatz, so wie auf dem Server
		Move.cutscene = nil
		Gun.slot = 1
		Gun.equip(Gun.primary())
		Gun.show(true)
		if old == "fall" and not World.jumped then
			-- Blick auf den nächsten Punkt, den es zu holen gibt
			local best, bd
			for _, pt in Maps.map.points do
				local d = (pt.pos - Ctx.root().Position).Magnitude + (State:GetAttribute("O" .. pt.id) == Ctx.team() and 900 or 0)
				if not bd or d < bd then
					best, bd = pt.pos, d
				end
			end
			Move.face(best + V3(0, 6, 0))
		end
	elseif m == "drive" then
		Move.cutscene = Car.camera
		Gun.show(false)
	elseif m == "dead" then
		Ctx.deadUntil = os.clock() + Config.Player.respawn
		FX.shake(1)
		Sound.play("shield", 1.3, 0.5)
	elseif m == "results" then
		World.focus = nil
		Move.cutscene = World.overview
		local win = State:GetAttribute("Win")
		Sound.music(win == Ctx.team() and "win" or (win or "") == "" and "cabin" or "fail")
	end
end
-- Der Server sagt über das Merkmal Where, wo der Spieler ist: cabin, deploy, drop, fall, ground, vehicle
local function decide()
	local ph, w = State:GetAttribute("Phase"), player:GetAttribute("Where")
	if not Ctx.root() or not player:GetAttribute("Loaded") or not Ctx.profile then
		return
	end
	if w == nil or w == "cabin" then
		falling = false
		setMode("cabin")
	elseif ph ~= "Fight" then
		falling = false
		setMode("results")
	elseif player:GetAttribute("Dead") then
		falling = false
		setMode("dead")
	elseif w == "deploy" or w == "drop" then
		falling = false
		setMode("deploy")
	elseif w == "vehicle" then
		falling = false
		setMode("drive")
	elseif falling then
		setMode("fall")
	else
		setMode("play")
	end
end
Ctx.on("landed", function()
	falling = false
	setMode("play")
end)
player:GetAttributeChangedSignal("Where"):Connect(function()
	if player:GetAttribute("Where") == "fall" then
		falling = true
	end
end)

---------------------------------------------------------------- Nachrichten vom Server
local E = {}
E.Spawn = Foes.spawn
E.Gone = Foes.leave
E.Die = Foes.die
E.ClearFoes = Foes.clear
function E.Hit(id, dmg, crit, dead, pos)
	Hud.hit(id, dmg, crit, dead, pos)
end
function E.HitCar(dmg, dead, pos)
	Ctx.fire("mark", false)
	Hud.hit("car", dmg, false, dead == true, pos)
end
function E.Boom(pos, r, kind)
	if kind ~= "strike" then
		FX.boom(pos, r * (kind == "TankShell" and 1.05 or 0.9), Config.Colors.gold, false, true)
	end
end
function E.Bolt(id, from, vel, kind, foe)
	FX.bolt(id, from, vel, kind)
	Foes.fired(foe)
end
E.Say = Hud.sayIt
E.Radio = Hud.radioIt
E.Kill = Hud.kill
E.Pay = Hud.pay
E.Board = Hud.setBoard
function E.Down(uid)
	local p = game:GetService("Players"):GetPlayerByUserId(uid)
	local c = p and p ~= player and p.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if r then
		FX.impact(r.Position, V3(0, 1, 0), Ctx.col(p:GetAttribute("Team")), nil, 16)
		Sound.at("break_", r.Position, 0.5, 1.7)
	end
end
E.Ouch = Hud.ouch
function E.ShieldBreak()
	Sound.play("shield")
end
E.Nade = FX.nade
E.NadeEnd = FX.nadeEnd
E.Strike = World.strike
function E.Results(r)
	Menus.showResults(r)
end
function E.Profile(d)
	local first = Ctx.profile == nil
	Ctx.profile = d
	if first then
		for k, v in d.set do
			Ctx.set[k] = v
		end
	end
	Menus.refresh()
end
function E.Bought()
	Sound.play("power")
end
Ctx.Remotes.Event.OnClientEvent:Connect(function(n, ...)
	local f = E[n]
	if f then
		local ok, err = pcall(f, ...)
		if not ok then
			warn("[Event " .. n .. "]", err)
		end
	end
end)
Ctx.Remotes.FX.OnClientEvent:Connect(function(n, ...)
	if n == "Shot" then
		Mates.shot(...)
	elseif n == "BotShot" then
		Foes.botShot(...)
	elseif n == "CarShot" then
		local name, to = ...
		Car.shotFrom(name, "TruckGun", to)
	elseif n == "BoltEnd" then
		FX.boltEnd(...)
	end
end)
Ctx.Remotes.Snap.OnClientEvent:Connect(Foes.snap)

---------------------------------------------------------------- Tasten
local K = {
	Jump = Move.jump, Slide = Move.slide, Reload = Gun.reload, Grenade = Gun.grenade, Strike = Gun.strike,
	Menu = function()
		Menus.toggleSettings()
	end,
}
function K.One()
	Gun.select(1)
end
function K.Two()
	Gun.select(2)
end
K.Map = Karte.toggle
function K.Swap()
	if Ctx.mode == "drive" then
		Car.swap()
		return
	end
	Gun.select(Gun.slot == 1 and 2 or 1)
end
function K.Use()
	if not Car.use() and Ctx.device() == "pad" then
		Gun.reload()
	end
end
Ctx.on("press", function(n)
	if n == "Menu" then
		-- am Gamepad gehört das Steuerkreuz im Menü zur Auswahl
		if Ctx.device() ~= "pad" or not Menus.open() then
			K.Menu()
		end
		return
	elseif n == "Slide" and Ctx.menu and Ctx.device() == "pad" then
		Menus.toggleSettings(false)
		return
	end
	local ok = Ctx.mode == "play" or Ctx.mode == "drive" and (n == "Use" or n == "Swap") or n == "Map"
	if Ctx.mode == "drive" and n == "Grenade" and not Ctx.menu then
		Car.second()
	end
	if ok and not Ctx.menu and K[n] then
		K[n]()
	end
end)

---------------------------------------------------------------- Erklären, was man drückt: nur im passenden Moment, je einmal
local done = { t = {} }
local function known(id)
	return Ctx.profile and Ctx.profile.tips[id]
end
local function learn(id)
	if Ctx.profile and not Ctx.profile.tips[id] then
		Ctx.profile.tips[id] = true
		Ctx.act("Tip", id)
	end
end
Ctx.on("jumped", function(n)
	if n == 2 then
		learn("jump")
	end
end)
Ctx.on("slid", function()
	learn("slide")
end)
Ctx.on("threw", function()
	learn("nade")
end)
Ctx.on("struck", function()
	learn("strike")
end)
Ctx.on("reload", function()
	learn("reload")
end)
local function near(r)
	local n = 0
	local root = Ctx.root()
	for _, e in Foes.list do
		if root and (e.pos - root.Position).Magnitude < r then
			n += 1
		end
	end
	return n
end
local function guide(dt)
	Hud.canUse = false
	if Ctx.mode == "drive" then
		-- je Fahrzeug und Platz kurz erklären, wie es geht
		local K, seat = Car.def, Car.seat
		if not K then
			return
		end
		local key = K.name .. (seat == 1 and "" or Car.guns and "G" or "P")
		done[key] = (done[key] or 0) + dt
		local x = done[key]
		if x > 14 then
			return
		end
		if seat ~= 1 then
			if Car.guns then
				Hud.showHint({ "LEFT CLICK", "RT", "FIRE" }, "Shoot. Hold aim to zoom in")
			else
				Hud.showHint({ "F", "Y", "SEAT" }, "Change seat")
			end
		elseif K.kind == "heli" then
			if x < 6 then
				Hud.showHint({ "SPACE", "A", "UP" }, "Climb")
			elseif x < 10 then
				Hud.showHint({ "C", "B", "DOWN" }, "Sink. It flies where you look")
			else
				Hud.showHint({ "RIGHT CLICK", "LT", "ROCKET" }, "Fire rockets")
			end
		elseif K.kind == "tank" then
			if x < 6 then
				Hud.showHint({ "W A S D", "LEFT STICK", "LEFT THUMB" }, "Drive. The turret follows your view")
			else
				Hud.showHint({ "LEFT CLICK", "RT", "FIRE" }, "Fire the cannon")
			end
		elseif x < 7 then
			Hud.showHint({ "W A S D", "RT / LT", "LEFT THUMB" }, ({ touch = "Drive.  EXIT gets you out", pad = "Drive.  X gets you out" })[Ctx.device()] or "Drive.  E gets you out")
		elseif K.gunner == 2 then
			Hud.showHint({ "F", "Y", "SEAT" }, "Take the gun yourself")
		end
		return
	elseif Ctx.mode ~= "play" then
		return
	end
	local near_ = Car.near()
	if near_ then
		Hud.canUse = true
		Hud.showHint({ "E", "X", "DRIVE" }, "Get in the " .. Car.kindOf(near_).name:lower())
		return
	end
	local t = done.t
	local function show(id, limit, keys, txt)
		if known(id) then
			return false
		end
		t[id] = (t[id] or 0) + dt
		if t[id] > limit then
			learn(id)
			return false
		end
		Hud.showHint(keys, txt)
		return true
	end
	if Move.speed > 8 then
		done.moved = (done.moved or 0) + dt
		if done.moved > 1 then
			learn("move")
		end
	end
	if Gun.ammo[Gun.name] < Config.Weapons[Gun.name].mag then
		learn("fire")
	end
	if Move.ads > 0.6 then
		done.ads = (done.ads or 0) + dt
		if done.ads > 0.5 then
			learn("aim")
		end
	end
	local touch = Ctx.device() == "touch"
	if (player:GetAttribute("Charge") or 0) >= Config.Strike.need and show("strike", 14, { "Q", "LB", "STRIKE" }, "Airstrike is ready. Aim at the ground and call it in!") then
		return
	end
	-- worum es geht: der wichtigste Hinweis des Spiels
	if player:GetAttribute("Zone") and show("circle", 9, { "", "", "" }, "Stay in the circle to take this point for your team") then
		return
	end
	if Hud.goal and not player:GetAttribute("Zone") and known("move") and show("goto", 12, { "POINT " .. Hud.goal, "POINT " .. Hud.goal, "POINT " .. Hud.goal }, "Run to the marker and stand in the circle") then
		return
	end
	if show("move", 9, { "W A S D", "LEFT STICK", "LEFT THUMB" }, "Move") then
		return
	end
	if next(Foes.list) and show("fire", 12, { "LEFT CLICK", "RT", "FIRE" }, touch and Ctx.set.auto and "Point at an enemy. It shoots by itself" or "Shoot the enemies") then
		return
	end
	if next(Foes.list) and show("aim", 8, { "RIGHT CLICK", "LT", "AIM" }, touch and "Zoom in for far targets" or "Hold to aim. Hit the head for more damage") then
		return
	end
	if near(70) >= 3 and (player:GetAttribute("Nades") or 0) > 0 and show("nade", 7, { "G", "RB", "GRENADE" }, "Throw a grenade into the group") then
		return
	end
	if Gun.ammo[Gun.name] < Config.Weapons[Gun.name].mag * 0.3 and not Gun.reloading and show("reload", 6, { "R", "X", "RELOAD" }, "Reload") then
		return
	end
	if not next(Foes.list) or near(60) == 0 then
		if show("jump", 7, { "SPACE x2", "A x2", "JUMP x2" }, "Double jump") then
			return
		end
		if Move.speed > 10 and show("slide", 7, { "C", "B", "SLIDE" }, "Slide while running") then
			return
		end
	end
end

---------------------------------------------------------------- Figur
local function bind(c)
	Move.bind(c)
	Move.showBody = Ctx.mode == "cabin" or Ctx.mode == "load" or Ctx.selfie == true
	Move.hide()
end
player.CharacterAdded:Connect(bind)
if player.Character then
	task.spawn(bind, player.Character)
end
---------------------------------------------------------------- Takt
local poseT, lastPose = 0, 9
Ctx.cam.CameraType = Enum.CameraType.Scriptable
local function control(dt)
	Ctx.dt = dt
	decide()
	Move.control(dt)
	Gun.think(dt)
end
local drawn = 0
local function view(dt)
	drawn = os.clock()
	if Ctx.cam.CameraType ~= Enum.CameraType.Scriptable then
		Ctx.cam.CameraType = Enum.CameraType.Scriptable
	end
	Move.mouse()
	Foes.step(dt)
	World.step(dt)
	Car.look = Move.turned
	Car.step(dt)
	Hud.kmh, Hud.car = Car.speed, Car.def and Car or nil
	Karte.step()
	Move.camera(dt)
	Gun.draw(dt)
	Mates.step()
	FX.step(dt)
	guide(dt)
	Hud.tab = Input.board or Hud.tapped == true
	Hud.step(dt)
	Menus.step()
	Sound.step(dt)
	poseT += dt
	if poseT > 0.13 and Ctx.mode == "play" and math.abs(Move.pitch - lastPose) > 0.03 then
		poseT, lastPose = 0, Move.pitch
		Ctx.act("Pose", Move.pitch)
	end
end
RunService:BindToRenderStep("DF_Control", Enum.RenderPriority.Input.Value + 5, control)
RunService:BindToRenderStep("DF_View", Enum.RenderPriority.Camera.Value + 5, view)
if RunService:IsStudio() then
	-- nur zum Prüfen: zeichnet Studio gerade nicht (Bildschirm gesperrt), läuft der Takt trotzdem weiter
	RunService.Heartbeat:Connect(function(dt)
		if os.clock() - drawn > 1 or player:GetAttribute("OhneBild") then
			player:SetAttribute("OhneBild", true)
			control(dt)
			view(dt)
		end
	end)
	RunService.RenderStepped:Connect(function()
		if player:GetAttribute("OhneBild") then
			player:SetAttribute("OhneBild", nil)
		end
	end)
end
player:SetAttribute("ClientReady", true)
task.spawn(function()
	while not player:GetAttribute("Booted") do
		task.wait(0.05)
	end
	-- der Server nimmt die Meldung erst an, wenn der Speicherstand geladen ist
	while not player:GetAttribute("Loaded") do
		task.wait(0.05)
	end
	Ctx.act("In")
end)

-- Prüfzugang nur in Studio, im echten Spiel wird das Modul nie geladen
if RunService:IsStudio() then
	require(script.Parent.Bot)
end
