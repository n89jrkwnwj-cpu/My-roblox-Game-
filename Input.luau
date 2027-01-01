-- Eingaben: Tasten und Gamepad über das Input Action System, Handy über eigene Mehrfinger-Auswertung.
-- Wichtig am Handy: wer auf dem Feuerknopf den Finger zieht, dreht gleichzeitig die Kamera.
local UIS = game:GetService("UserInputService")
local Ctx = require(script.Parent.Ctx)
local I = { move = Vector2.zero, look = Vector2.zero, fire = false, aim = false, sprint = false, jump = false, use = false, buttons = {}, stick = nil }
local down = {}
local KC = Enum.KeyCode

local context
local function action(name, kind, binds)
	local a = Instance.new("InputAction")
	a.Name, a.Type = name, kind or Enum.InputActionType.Bool
	for _, b in binds do
		local x = Instance.new("InputBinding")
		if type(b) == "table" then
			for k, v in b do
				x[k] = v
			end
		else
			x.KeyCode = b
		end
		x.Parent = a
	end
	a.Parent = context
	return a
end
local function press(name)
	Ctx.fire("press", name)
end

function I.start()
	context = Instance.new("InputContext")
	context.Name = "Dropfall"
	local move = action("Move", Enum.InputActionType.Direction2D, { { Up = KC.W, Down = KC.S, Left = KC.A, Right = KC.D }, { Up = KC.Up, Down = KC.Down, Left = KC.Left, Right = KC.Right }, KC.Thumbstick1 })
	local look = action("Look", Enum.InputActionType.Direction2D, { KC.Thumbstick2 })
	I.moveA, I.lookA = move, look
	local function hold(name, field, binds)
		local a = action(name, nil, binds)
		a.Pressed:Connect(function()
			I[field] = true
			press(name)
		end)
		a.Released:Connect(function()
			I[field] = false
			Ctx.fire("release", name)
		end)
	end
	hold("Fire", "fire", { KC.MouseLeftButton, KC.ButtonR2 })
	hold("Aim", "aim", { KC.MouseRightButton, KC.ButtonL2 })
	hold("Sprint", "sprint", { KC.LeftShift, KC.ButtonL3 })
	hold("Jump", "jump", { KC.Space, KC.ButtonA })
	hold("Use", "use", { KC.E, KC.ButtonX })
	hold("Sink", "sink", { KC.C, KC.LeftControl, KC.ButtonB })
	hold("Board", "board", { KC.Tab, KC.DPadUp })
	for n, b in { Slide = { KC.C, KC.LeftControl, KC.ButtonB }, Reload = { KC.R }, Grenade = { KC.G, KC.ButtonR1 }, Strike = { KC.Q, KC.ButtonL1 }, One = { KC.One }, Two = { KC.Two }, Swap = { KC.F, KC.ButtonY }, Menu = { KC.P, KC.DPadDown }, Map = { KC.M, KC.DPadRight } } do
		action(n, nil, b).Pressed:Connect(function()
			press(n)
		end)
	end
	-- in einem Fenster ohne ResetOnSpawn: sonst löscht Roblox beim Neuerscheinen der Figur alle Tasten
	local halter = Instance.new("ScreenGui")
	halter.Name, halter.ResetOnSpawn = "Tasten", false
	context.Parent = halter
	halter.Parent = Ctx.player:WaitForChild("PlayerGui")
	UIS.WindowFocusReleased:Connect(I.clear)
	UIS.InputChanged:Connect(function(i, gp)
		if i.UserInputType == Enum.UserInputType.MouseWheel and not gp and Ctx.mode == "play" then
			press("Swap")
		end
	end)

	-- Handy ------------------------------------------------------------
	UIS.TouchStarted:Connect(function(t, gp)
		if gp or Ctx.menu then
			return
		end
		local p = Vector2.new(t.Position.X, t.Position.Y)
		local best, bd
		for n, b in I.buttons do
			if b.gui.Visible and b.shown ~= false then
				local c = b.gui.AbsolutePosition + b.gui.AbsoluteSize / 2
				local d = (p - c).Magnitude
				if d < b.gui.AbsoluteSize.X / 2 * 1.18 and (not bd or d < bd) then
					best, bd = n, d
				end
			end
		end
		local s = { p = p, role = best and "button" or nil, name = best }
		if best then
			local b = I.buttons[best]
			b.held = true
			if best == "Fire" or best == "Fire2" then
				I.fire = true
				press("Fire")
			elseif best == "Use" then
				I.use = true
				press("Use")
			elseif best == "Aim" then
				-- im Helikopter ist das der Raketenknopf: nur solange gedrückt
				b.hold = Ctx.mode == "drive"
				I.aim = b.hold or not I.aim
				press(I.aim and "Aim" or "AimOff")
			else
				press(best)
			end
		elseif p.X < Ctx.cam.ViewportSize.X * 0.42 and not I.stick then
			s.role = "stick"
			I.stick = { o = p, p = p }
		else
			s.role = "look"
		end
		down[t] = s
	end)
	UIS.TouchMoved:Connect(function(t)
		local s = down[t]
		if not s then
			return
		end
		local p = Vector2.new(t.Position.X, t.Position.Y)
		if s.role == "stick" then
			I.stick.p = p
		elseif s.role == "look" or s.role == "button" then
			I.look += (p - s.p) * I.touchScale()
		end
		s.p = p
	end)
	UIS.TouchEnded:Connect(function(t)
		local s = down[t]
		down[t] = nil
		if not s then
			return
		end
		if s.role == "stick" then
			I.stick = nil
		elseif s.role == "button" then
			local b = I.buttons[s.name]
			if b then
				b.held = false
			end
			if s.name == "Fire" or s.name == "Fire2" then
				I.fire = false
			elseif s.name == "Aim" and b.hold then
				b.hold = nil
				I.aim = false
			elseif s.name == "Use" then
				I.use = false
			end
		end
	end)
end

function I.touchScale()
	-- gleiche Drehung pro Daumenweg auf kleinen und großen Bildschirmen
	return 0.0072 * 390 / math.max(300, Ctx.cam.ViewportSize.Y)
end

function I.clear()
	table.clear(down)
	I.fire, I.aim, I.sprint, I.use, I.jump, I.sink, I.board, I.stick = false, false, false, false, false, false, false, nil
	for _, b in I.buttons do
		b.held = false
	end
end

local RADIUS = 58
function I.read(dt)
	local dev = Ctx.device()
	local m = Vector2.zero
	if dev == "touch" then
		if I.stick then
			local d = I.stick.p - I.stick.o
			if d.Magnitude > RADIUS then
				-- der Knüppel wandert mit, so verliert der Daumen ihn nie
				I.stick.o = I.stick.p - d.Unit * RADIUS
				d = d.Unit * RADIUS
			end
			local v = d / RADIUS
			m = v.Magnitude > 0.14 and Vector2.new(v.X, -v.Y) or m
		end
	else
		local v = I.moveA:GetState()
		m = typeof(v) == "Vector2" and v or m
		if m.Magnitude < 0.16 then
			m = Vector2.zero
		end
		if dev == "pad" then
			local l = I.lookA:GetState()
			if typeof(l) == "Vector2" and l.Magnitude > 0.13 then
				local k = l.Magnitude
				I.look += Vector2.new(l.X, -l.Y) * (k * k) * 3.4 * dt
			end
		elseif UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then
			I.look += UIS:GetMouseDelta() * 0.0042 * UserSettings():GetService("UserGameSettings").MouseSensitivity
		end
	end
	m = I.forced or m -- nur der Selbsttest in Studio setzt das
	I.move = m.Magnitude > 1 and m.Unit or m
	local l = I.look
	I.look = Vector2.zero
	-- beim Zielen gilt zusätzlich die eigene Empfindlichkeit fürs Zielen
	return l * Ctx.set.sens * (1 + (Ctx.set.aimSens - 1) * (I.ads or 0))
end
return I
