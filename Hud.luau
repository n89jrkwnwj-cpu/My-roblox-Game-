-- Anzeigen im Einsatz. Die Bildmitte bleibt frei: nur Fadenkreuz, Treffer und Richtung des Schadens.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local UI = require(script.Parent.UI)
local Input = require(script.Parent.Input)
local Move = require(script.Parent.Move)
local Gun = require(script.Parent.Gun)
local Foes = require(script.Parent.Foes)
local FX = require(script.Parent.FX)
local Sound = require(script.Parent.Sound)
local MapView = require(script.Parent.MapView)
local Config = require(ReplicatedStorage.Shared.Config)
local Maps = require(ReplicatedStorage.Shared.Maps)
local C = Config.Colors
local new, text, corner, group = UI.new, UI.text, UI.corner, UI.group
local U, U2, V2 = UDim2.fromOffset, UDim2.new, Vector2.new
local H = {}
local State = Ctx.State
local R, M = Enum.TextXAlignment.Right, Enum.TextXAlignment.Center
local WHITE = Color3.new(1, 1, 1)

local safe, over, touchGui
local function frame(p, k)
	return new("Frame", p, k)
end

function H.build()
	over = UI.gui("Overlay", 2, Enum.ScreenInsets.None)
	safe = UI.gui("Hud", 4)
	touchGui = UI.gui("Touch", 5)
	H.safe, H.over, H.touchGui = safe, over, touchGui

	-- roter Rand bei wenig Leben, weißer Blitz
	H.vig = {}
	for i, q in { { V2(0, 0), U2(0.22, 0, 1, 0), 0 }, { V2(1, 0), U2(0.22, 0, 1, 0), 180 }, { V2(0, 0), U2(1, 0, 0.26, 0), 90 }, { V2(0, 1), U2(1, 0, 0.26, 0), 270 } } do
		H.vig[i] = frame({ AnchorPoint = q[1], Position = UDim2.fromScale(q[1].X, q[1].Y), Size = q[2], BackgroundColor3 = Color3.fromRGB(255, 40, 34), BackgroundTransparency = 1, Parent = over }, { new("UIGradient", { Rotation = q[3], Transparency = NumberSequence.new(0, 1) }) })
	end
	H.white = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, ZIndex = 20, Parent = over })
	-- Zielfernrohr
	H.scope = frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = over })
	H.lens = frame({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), BackgroundTransparency = 1, Parent = H.scope }, { new("UIAspectRatioConstraint", {}), corner(UDim.new(1, 0)), new("UIStroke", { Color = Color3.fromRGB(5, 7, 12), Thickness = 1400, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	for _, q in { { 0.5, 0.25, U2(0, 2, 0.4, 0) }, { 0.5, 0.75, U2(0, 2, 0.4, 0) }, { 0.25, 0.5, U2(0.4, 0, 0, 2) }, { 0.75, 0.5, U2(0.4, 0, 0, 2) } } do
		frame({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(q[1], q[2]), Size = q[3], BackgroundColor3 = Color3.fromRGB(12, 16, 24), BackgroundTransparency = 0.25, Parent = H.lens })
	end
	-- kleines Zielfernrohr (Config optic): größeres Sichtfeld, Rand nur abgedunkelt
	H.optic = frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = over })
	H.rim = new("UIStroke", { Color = Color3.fromRGB(5, 7, 12), Thickness = 1400, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	H.eye = frame({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), BackgroundTransparency = 1, Parent = H.optic }, { new("UIAspectRatioConstraint", {}), corner(UDim.new(1, 0)), H.rim })
	frame({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.985, 0.985), BackgroundTransparency = 1, Parent = H.eye }, { corner(UDim.new(1, 0)), new("UIStroke", { Color = Color3.fromRGB(16, 18, 22), Thickness = 12, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	frame({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.955, 0.955), BackgroundTransparency = 1, Parent = H.eye }, { corner(UDim.new(1, 0)), new("UIStroke", { Color = Color3.fromRGB(120, 170, 200), Thickness = 2, Transparency = 0.72, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
	-- Strichbild: feine Linien außen, darunter Marken für weite Schüsse
	H.marks = frame({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = H.eye })
	for _, q in { { 0.2, 0.5, U2(0.28, 0, 0, 2) }, { 0.8, 0.5, U2(0.28, 0, 0, 2) }, { 0.5, 0.79, U2(0, 2, 0.3, 0) }, { 0.5, 0.56, U2(0.05, 0, 0, 2) }, { 0.5, 0.6, U2(0.035, 0, 0, 2) } } do
		frame({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(q[1], q[2]), Size = q[3], BackgroundColor3 = Color3.fromRGB(12, 16, 24), BackgroundTransparency = 0.2, Parent = H.marks })
	end
	H.zoom = text({ Head = true, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.92), Size = U(80, 24), TextSize = 18, TextXAlignment = M, TextTransparency = 0.25, Parent = H.eye })
	-- Fadenkreuz
	H.cross = frame({ Position = UDim2.fromScale(0.5, 0.5), Size = U(0, 0), BackgroundTransparency = 1, Parent = over })
	H.lines, H.ls = {}, {}
	for i = 1, 4 do
		H.ls[i] = UI.stroke(Color3.new(), 1, 0.55)
		H.lines[i] = frame({ AnchorPoint = V2(0.5, 0.5), Size = i <= 2 and U(11, 2) or U(2, 11), BackgroundColor3 = WHITE, Parent = H.cross }, { H.ls[i] })
	end
	H.dot = frame({ AnchorPoint = V2(0.5, 0.5), Size = U(4, 4), BackgroundColor3 = WHITE, Parent = H.cross }, { corner(4), UI.stroke(Color3.new(), 1, 0.55) })
	H.ticks = {}
	for i = 1, 4 do
		H.ticks[i] = frame({ AnchorPoint = V2(0.5, 0.5), Size = U(13, 3), Rotation = (i == 1 or i == 3) and 45 or -45, BackgroundTransparency = 1, BackgroundColor3 = WHITE, Parent = H.cross })
	end
	H.relRing = frame({ AnchorPoint = V2(0.5, 0.5), Position = U(0, 44), Size = U(86, 5), BackgroundTransparency = 0.45, Visible = false, Parent = H.cross }, { corner(3) })
	H.relFill = frame({ Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.me, Parent = H.relRing }, { corner(3) })
	-- Schadensrichtung
	H.dirs = {}
	for i = 1, 4 do
		local f = frame({ AnchorPoint = V2(0.5, 0.5), Size = U(300, 300), BackgroundTransparency = 1, Parent = H.cross })
		local b = frame({ AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = U(86, 9), BackgroundColor3 = C.foe, BackgroundTransparency = 1, Parent = f }, { corner(5), new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }) })
		H.dirs[i] = { f = f, b = b, t = -9 }
	end
	-- Schadenszahlen
	H.nums = {}
	for i = 1, 14 do
		H.nums[i] = { l = UI.shadow(text({ Head = true, Size = U(120, 40), AnchorPoint = V2(0.5, 0.5), TextXAlignment = M, Visible = false, Parent = over }), 2), t = -9 }
	end

	-- Spielstand oben: Zähler beider Teams, Zeit, darunter die drei Punkte
	local top = group({ AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 10), Size = U(560, 104), Parent = safe })
	H.top = top
	-- am Handy: auf den Spielstand tippen zeigt die Tabelle, noch einmal tippen schließt sie
	new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 14, Parent = top }).Activated:Connect(function()
		if Ctx.device() == "touch" then
			H.tapped = not H.tapped
		end
	end)
	H.score = {}
	for i, t in { "Blue", "Red" } do
		local left = i == 1
		local col = Config.TeamColor[t]
		local b = frame({ AnchorPoint = V2(left and 1 or 0, 0), Position = U2(0.5, left and -52 or 52, 0, 0), Size = U(212, 40), BackgroundTransparency = 0.3, Parent = top }, { corner(8) })
		local fill = frame({ AnchorPoint = V2(left and 1 or 0, 0), Position = UDim2.fromScale(left and 1 or 0, 0), Size = UDim2.fromScale(0, 1), BackgroundColor3 = col, BackgroundTransparency = 0.25, Parent = b }, { corner(8) })
		local n = UI.shadow(text({ Head = true, Position = U(12, 0), Size = U2(1, -24, 1, 0), TextSize = 30, ZIndex = 3, TextXAlignment = left and R or Enum.TextXAlignment.Left, Parent = b }), 1.4)
		local you = UI.shadow(text({ FontFace = UI.Bold, Position = U(12, 0), Size = U2(1, -24, 1, 0), TextSize = 15, ZIndex = 3, TextXAlignment = left and Enum.TextXAlignment.Left or R, Parent = b }), 1.2)
		H.score[t] = { fill = fill, n = n, you = you }
	end
	H.time = UI.shadow(text({ Head = true, AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 0), Size = U(100, 40), TextSize = 27, TextXAlignment = M, Parent = top }), 1.6)
	H.pts = {}
	for i, id in { "A", "B", "C" } do
		local b = frame({ AnchorPoint = V2(0.5, 0), Position = U2(0.5, (i - 2) * 58, 0, 48), Size = U(44, 44), BackgroundTransparency = 0.25, Parent = top }, { corner(UDim.new(1, 0)) })
		local clip = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = b }, { corner(UDim.new(1, 0)) })
		local fill = frame({ AnchorPoint = V2(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), Parent = clip })
		local st = UI.stroke(C.text, 2.5)
		st.Parent = b
		UI.shadow(text({ Head = true, Text = id, Size = UDim2.fromScale(1, 1), TextSize = 26, TextXAlignment = M, ZIndex = 4, Parent = b }), 1.4)
		-- Marke in der Welt
		local m = group({ AnchorPoint = V2(0.5, 0.5), Size = U(60, 60), Visible = false, Parent = over })
		local d = frame({ AnchorPoint = V2(0.5, 0.5), Position = U(30, 22), Size = U(34, 34), BackgroundTransparency = 0.15, Parent = m }, { corner(UDim.new(1, 0)), UI.stroke(C.text, 2, 0.1) })
		text({ Head = true, Text = id, Size = UDim2.fromScale(1, 1), TextSize = 21, TextXAlignment = M, Parent = d })
		local mt = UI.shadow(text({ FontFace = UI.Bold, Position = U(-20, 42), Size = U(100, 18), TextSize = 15, TextXAlignment = M, Parent = m }), 1.4)
		H.pts[id] = { b = b, fill = fill, st = st, m = m, d = d, mt = mt }
	end
	-- Einnehmen: Balken unter dem Spielstand, solange man im Kreis steht
	H.cap = group({ AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 122), Size = U(340, 48), Visible = false, Parent = safe })
	H.capT = UI.shadow(text({ Head = true, Size = U(340, 28), TextSize = 25, TextXAlignment = M, Parent = H.cap }), 1.6)
	local cb = frame({ Position = U(0, 32), Size = U(340, 12), BackgroundTransparency = 0.3, Parent = H.cap }, { corner(6), UI.stroke(C.text, 1.5, 0.5) })
	H.capF = frame({ Size = UDim2.fromScale(0, 1), Parent = cb }, { corner(6) })
	-- kleine Karte
	H.map = group({ Position = U(18, 16), Size = U(212, 212), Parent = safe })
	H.mapF = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(30, 56, 78), ClipsDescendants = true, Parent = H.map }, { UI.stroke(C.text, 2, 0.45) })
	H.meDot = frame({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = U(20, 20), BackgroundTransparency = 1, ZIndex = 9, Parent = H.map })
	-- Pfeil aus zwei Balken
	for _, a in { -28, 28 } do
		frame({ AnchorPoint = V2(0.5, 0.5), Position = U2(0.5, a > 0 and -3.4 or 3.4, 0.5, 0), Size = U(4.5, 17), Rotation = a > 0 and 24 or -24, BackgroundColor3 = WHITE, ZIndex = 9, Parent = H.meDot }, { UI.stroke(Color3.new(), 1, 0.5) })
	end
	-- Hinweis auf die große Karte, am Handy ist die kleine Karte selbst der Knopf
	H.mapK = frame({ AnchorPoint = V2(1, 1), Position = U2(1, -6, 1, -6), Size = U(66, 24), BackgroundTransparency = 0.25, ZIndex = 12, Parent = H.map }, { corner(5) })
	H.mapKT = text({ FontFace = UI.Bold, Text = "M  MAP", Size = UDim2.fromScale(1, 1), TextSize = 15, TextXAlignment = M, ZIndex = 13, Parent = H.mapK })
	new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 14, Parent = H.map }).Activated:Connect(function()
		if Ctx.device() == "touch" then
			Ctx.fire("press", "Map")
		end
	end)
	-- wer wen ausgeschaltet hat
	H.kills = group({ AnchorPoint = V2(1, 0), Position = U2(1, -18, 0, 78), Size = U(400, 160), Parent = safe })
	H.kl = {}
	for i = 1, 5 do
		local b = frame({ AnchorPoint = V2(1, 0), Position = U2(1, 0, 0, (i - 1) * 29), Size = U(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0.45, Visible = false, Parent = H.kills }, { corner(6), new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })
		H.kl[i] = { b = b, t = text({ RichText = true, FontFace = UI.Bold, Size = U2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, TextSize = 17, Parent = b }), at = -99 }
	end
	-- Tabelle beider Teams (Taste Tab, am Handy auf den Spielstand tippen)
	H.board = group({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.54), Size = U(820, 400), Visible = false, Parent = safe })
	H.sheet = H.table(H.board, 820, 34, 20)

	-- große Meldung und Funk
	H.say = group({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = U(900, 70), Parent = safe })
	H.sayT = UI.shadow(text({ Head = true, Size = U(900, 70), TextSize = 54, TextXAlignment = M, TextTransparency = 1, Parent = H.say }), 2.4)
	H.radio = group({ Position = U2(0, 18, 0.34, 0), Size = U(380, 62), Parent = safe })
	H.radioF = new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.28, GroupTransparency = 1, Parent = H.radio }, { corner(8), frame({ Size = U2(0, 5, 1, 0), BackgroundColor3 = C.me }) })
	text({ Head = true, Text = "COMMAND", Position = U(18, 6), Size = U(200, 18), TextSize = 16, TextColor3 = C.me, Parent = H.radioF })
	H.radioT = text({ Position = U(18, 24), Size = U(350, 36), TextSize = 18, LineHeight = 0.9, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Parent = H.radioF })

	-- Leben und Schild
	H.hp = group({ AnchorPoint = V2(0, 1), Position = U2(0, 24, 1, -22), Size = U(330, 74), Parent = safe })
	local function meter(y, h, col)
		local b = frame({ Position = U(0, y), Size = U(330, h), BackgroundTransparency = 0.35, Parent = H.hp }, { corner(5) })
		local g = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.3, Parent = b }, { corner(5) })
		local f = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = col, Parent = b }, { corner(5) })
		return f, g
	end
	H.shF, H.shG = meter(28, 13, C.me)
	H.hpF, H.hpG = meter(46, 24, C.good)
	-- Panzerung des Fahrzeugs
	H.vh = frame({ Position = U(0, 6), Size = U(330, 14), BackgroundTransparency = 0.35, Visible = false, Parent = H.hp }, { corner(5) })
	H.vhF = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.gold, Parent = H.vh }, { corner(5) })
	H.vhT = UI.shadow(text({ FontFace = UI.Bold, Position = U(8, -20), Size = U(240, 18), TextSize = 16, Parent = H.vh }), 1.2)
	-- zeigt, wohin das Rohr gerade wirklich zeigt
	H.spot = frame({ AnchorPoint = V2(0.5, 0.5), Size = U(26, 26), BackgroundTransparency = 1, Visible = false, Parent = over }, { corner(UDim.new(1, 0)), UI.stroke(C.gold, 2.5, 0.1) })
	H.hpT = UI.shadow(text({ Head = true, Position = U(10, 46), Size = U(120, 24), TextSize = 21, Parent = H.hp }), 1.2)

	-- Waffe (PC)
	H.gun = group({ AnchorPoint = V2(1, 1), Position = U2(1, -24, 1, -22), Size = U(330, 132), Parent = safe })
	H.ammo = UI.shadow(text({ Head = true, Position = U(120, 58), Size = U(210, 72), TextSize = 70, TextXAlignment = R, Parent = H.gun }), 2)
	H.gunN = UI.shadow(text({ Head = true, Position = U(30, 36), Size = U(300, 24), TextSize = 23, TextXAlignment = R, TextColor3 = C.dim, Parent = H.gun }), 1.2)
	-- Fähigkeiten mit Taste (PC, Gamepad)
	H.keys = group({ AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -20), Size = U(420, 70), Parent = safe })
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 12), Parent = H.keys })
	local function key(k, pad, label)
		local f = frame({ Size = U(124, 62), BackgroundTransparency = 0.38, Parent = H.keys }, { corner(8) })
		local s = UI.stroke(C.me, 2, 1)
		s.Parent = f
		local fill = frame({ AnchorPoint = V2(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BackgroundColor3 = C.me, BackgroundTransparency = 0.72, Parent = f }, { corner(8) })
		local cap = frame({ Position = U(8, 8), Size = U(30, 26), BackgroundColor3 = C.text, ZIndex = 3, Parent = f }, { corner(5) })
		local ct = text({ Head = true, Text = k, Size = UDim2.fromScale(1, 1), TextSize = 18, TextColor3 = C.dark, TextXAlignment = M, ZIndex = 4, Parent = cap })
		text({ Text = label, Position = U(9, 37), Size = U(110, 20), TextSize = 16, ZIndex = 3, Parent = f })
		local n = text({ Head = true, Position = U(44, 6), Size = U(72, 30), TextSize = 26, TextXAlignment = R, ZIndex = 3, Parent = f })
		return { f = f, n = n, fill = fill, s = s, ct = ct, k = k, pad = pad }
	end
	H.kN, H.kS, H.kW = key("G", "RB", "Grenade"), key("Q", "LB", "Airstrike"), key("F", "Y", "Swap weapon")

	-- Hinweis: welche Taste jetzt
	H.hint = group({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.72), Size = U(520, 54), Parent = safe })
	H.hintF = new("CanvasGroup", { AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = U(0, 48), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 0.2, GroupTransparency = 1, Parent = H.hint }, { corner(10), new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }), new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 18) }) })
	H.hintK = new("TextLabel", { LayoutOrder = 1, Size = U(0, 32), AutomaticSize = Enum.AutomaticSize.X, FontFace = UI.Head, TextSize = 20, TextColor3 = C.dark, BackgroundColor3 = C.gold, Parent = H.hintF }, { corner(6), new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })
	H.hintT = text({ LayoutOrder = 2, FontFace = UI.Bold, Size = U(0, 40), AutomaticSize = Enum.AutomaticSize.X, TextSize = 22, Parent = H.hintF })

	-- eigene Meldungen: ausgeschaltet, Punkt eingenommen, Lohn
	H.feed = group({ AnchorPoint = V2(0.5, 0), Position = UDim2.fromScale(0.5, 0.585), Size = U(320, 40), Parent = safe })
	H.feedT = UI.shadow(text({ Head = true, Size = U(320, 34), TextSize = 25, TextXAlignment = M, TextTransparency = 1, Parent = H.feed }), 1.6)

	-- Fallanzeige
	H.fall = group({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.8), Size = U(420, 90), Visible = false, Parent = safe })
	H.fallN = UI.shadow(text({ Head = true, Size = U(420, 60), TextSize = 56, TextXAlignment = M, Parent = H.fall }), 2)
	H.fallT = UI.shadow(text({ Position = U(0, 58), Size = U(420, 26), TextSize = 21, TextXAlignment = M, Parent = H.fall }), 1.4)

	-- ausgeschaltet
	H.dead = frame({ Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(20, 4, 6), BackgroundTransparency = 1, Visible = false, Parent = over })
	local dg = group({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = U(600, 120), Parent = H.dead })
	UI.shadow(text({ Head = true, Text = "YOU WERE TAKEN OUT", Size = U(600, 60), TextSize = 50, TextXAlignment = M, TextColor3 = C.foe, Parent = dg }), 2.4)
	H.deadT = UI.shadow(text({ Position = U(0, 66), Size = U(600, 30), TextSize = 24, TextXAlignment = M, Parent = dg }), 1.5)

	-- am Handy zählt jeder Zentimeter: diese Gruppen dort kleiner
	for g, k in { [H.hp] = 0.62, [top] = 0.62, [H.cap] = 0.7, [H.say] = 0.62, [H.radio] = 0.72, [H.fall] = 0.85, [H.map] = 0.52, [H.kills] = 0.6, [H.board] = 0.62 } do
		g:SetAttribute("TouchK", k)
	end
	H.touch()
	UI.rescale()
end

---------------------------------------------------------------- Tabelle: links Blau, rechts Rot
function H.table(parent, w, rowH, size)
	local s = {}
	local cw = (w - 16) / 2
	for i, t in { "Blue", "Red" } do
		local col = Config.TeamColor[t]
		local f = frame({ Position = U((i - 1) * (cw + 16), 0), Size = U(cw, rowH * 9 + 6), BackgroundColor3 = C.dark, BackgroundTransparency = 0.12, Parent = parent }, { corner(8) })
		frame({ Size = U2(1, 0, 0, rowH), BackgroundColor3 = col, BackgroundTransparency = 0.25, Parent = f }, { corner(8) })
		local c = { { 0.03, 0.5, "TEAM " .. Config.TeamName[t] }, { 0.5, 0.14, "KILLS" }, { 0.64, 0.14, "DOWN" }, { 0.78, 0.2, "POINTS" } }
		local rows = {}
		for n = 0, 8 do
			local l = {}
			for k, q in c do
				l[k] = text({ Head = n == 0, Text = n == 0 and q[3] or "", Position = U2(q[1], 0, 0, n * rowH), Size = U2(q[2], 0, 0, rowH), TextSize = n == 0 and size * 0.82 or size * 0.9, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = k > 1 and R or Enum.TextXAlignment.Left, Parent = f })
			end
			rows[n] = l
		end
		s[t] = rows
	end
	return s
end
function H.fillTable(s, list)
	local n = { Blue = 0, Red = 0 }
	for _, q in list do
		local t = q[2]
		n[t] += 1
		local l = s[t][n[t]]
		if l then
			l[1].Text, l[2].Text, l[3].Text, l[4].Text = q[1], q[3], q[4], q[6]
			local me = q[7] == Ctx.player.UserId
			for _, x in l do
				x.TextColor3 = me and C.gold or C.text
			end
		end
	end
	for t, rows in s do
		for i = n[t] + 1, 8 do
			for _, x in rows[i] do
				x.Text = ""
			end
		end
	end
end
function H.setBoard(list)
	H.fillTable(H.sheet, list)
end

---------------------------------------------------------------- Knöpfe am Handy
function H.touch()
	local g = group({ AnchorPoint = V2(1, 1), Position = UDim2.fromScale(1, 1), Size = U(420, 380), Parent = touchGui })
	local function btn(name, x, y, d, label, col, size)
		local f = frame({ Name = name, AnchorPoint = V2(0.5, 0.5), Position = U2(1, -x, 1, -y), Size = U(d, d), BackgroundColor3 = col or C.dark, BackgroundTransparency = col and 0.25 or 0.42, Parent = g }, { corner(UDim.new(1, 0)), UI.stroke(col or C.text, 2, col and 0.1 or 0.55) })
		local t = UI.shadow(text({ Head = true, Text = label, Size = UDim2.fromScale(1, 1), TextSize = size or 15, TextXAlignment = M, Parent = f }), 1.2)
		local b = { gui = f, t = t, base = col or C.dark, tr = col and 0.25 or 0.42 }
		Input.buttons[name] = b
		return b
	end
	btn("Fire", 128, 104, 90, "FIRE", C.foe, 22)
	btn("Jump", 46, 56, 62, "JUMP")
	btn("Aim", 44, 142, 58, "AIM")
	btn("Slide", 206, 44, 54, "SLIDE", nil, 14)
	local r = btn("Reload", 214, 118, 56, "32", nil, 22)
	r.t.Position = U(0, -6)
	UI.shadow(text({ Text = "RELOAD", FontFace = UI.Bold, Position = U2(0, 0, 0.5, 7), Size = U2(1, 0, 0, 12), TextSize = 11, TextXAlignment = M, Parent = r.gui }), 1)
	local n = btn("Grenade", 166, 184, 54, "2", nil, 20)
	n.t.Position = U(0, -6)
	UI.shadow(text({ Text = "GRENADE", FontFace = UI.Bold, Position = U2(0, 0, 0.5, 6), Size = U2(1, 0, 0, 12), TextSize = 10, TextXAlignment = M, Parent = n.gui }), 1)
	btn("Swap", 98, 204, 50, "SWAP", nil, 14)
	btn("Strike", 40, 220, 60, "STRIKE", C.me, 16)
	btn("Use", 312, 172, 78, "DRIVE", C.gold, 19)
	-- Knüppel
	H.st = frame({ AnchorPoint = V2(0.5, 0.5), Size = U(116, 116), BackgroundTransparency = 0.72, Parent = touchGui }, { corner(UDim.new(1, 0)), UI.stroke(C.text, 2, 0.5) })
	H.stK = frame({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = U(52, 52), BackgroundColor3 = C.text, BackgroundTransparency = 0.25, Parent = H.st }, { corner(UDim.new(1, 0)) })
	H.stT = text({ Text = "MOVE", FontFace = UI.Bold, Size = UDim2.fromScale(1, 1), TextSize = 13, TextColor3 = C.dark, TextXAlignment = M, Parent = H.stK })
end

---------------------------------------------------------------- Meldungen
local TONE = { gold = C.gold, red = C.foe, blue = C.me }
local sayN = 0
function H.sayIt(t, tone)
	sayN += 1
	local n = sayN
	H.sayT.Text = t
	H.sayT.TextColor3 = TONE[tone] or C.text
	H.sayT.TextSize = 74
	H.sayT.TextTransparency = 1
	UI.tween(H.sayT, 0.3, { TextSize = 54, TextTransparency = 0 })
	Sound.play(tone == "red" and "alarm" or "up", 0.8)
	task.delay(2.2, function()
		if n == sayN then
			UI.tween(H.sayT, 0.5, { TextTransparency = 1 })
		end
	end)
end
local radN = 0
function H.radioIt(t)
	radN += 1
	local n = radN
	Sound.play("radio")
	H.radioT.Text = t
	H.radioF.Position = U(-40, 0)
	UI.tween(H.radioF, 0.35, { GroupTransparency = 0, Position = U(0, 0) })
	task.delay(4.6, function()
		if n == radN then
			UI.tween(H.radioF, 0.5, { GroupTransparency = 1 })
		end
	end)
end
local hintKey, hintUntil = nil, 0
-- k: { pc, pad, touch }
function H.showHint(k, t, secs)
	local dev = Ctx.device()
	local s = type(k) == "table" and (dev == "touch" and k[3] or dev == "pad" and k[2] or k[1]) or k
	hintUntil = os.clock() + (secs or 0.25)
	if hintKey == s .. t then
		return
	end
	hintKey = s .. t
	H.hintK.Text = s
	H.hintK.Visible = s ~= ""
	H.hintT.Text = t
	UI.tween(H.hintF, 0.2, { GroupTransparency = 0 })
end
Ctx.on("hint", function(t)
	H.showHint("", t, 1.5)
end)

local markT, markCrit, markKill = -9, false, false
Ctx.on("mark", function(crit)
	if os.clock() - markT > 0.2 or not markKill then
		markT, markCrit, markKill = os.clock(), crit, false
	end
end)
local combo, comboT, comboShow = 0, -9, -9
local numI = 0
function H.hit(id, dmg, crit, dead, pos)
	numI = numI % #H.nums + 1
	local n = H.nums[numI]
	-- Treffer am selben Roboter zusammenzählen statt Zahlen zu stapeln
	for _, q in H.nums do
		if q.id == id and os.clock() - q.t < 0.28 then
			n = q
			dmg += q.v
			crit = crit or q.crit
			break
		end
	end
	n.id, n.v, n.crit, n.t, n.pos = id, dmg, crit, os.clock(), pos + Vector3.new(0, 1.4, 0)
	n.x = math.random(-26, 26)
	n.l.Text = tostring(dmg)
	n.l.TextColor3 = crit and C.gold or WHITE
	if dead then
		markT, markKill = os.clock(), true
		Sound.play("kill")
		if id == "car" then
			return -- Fahrzeug: Text und Punkte meldet der Server
		end
		combo = os.clock() - comboT < 4 and combo + 1 or 1
		comboT = os.clock()
		local names = { "ENEMY DOWN", "DOUBLE KILL", "TRIPLE KILL", "QUAD KILL", "RAMPAGE" }
		H.note(combo > 1 and names[math.min(5, combo)] .. (combo > 5 and "  x" .. combo or "") or crit and "HEADSHOT" or names[1], "+" .. (crit and 125 or 100), combo > 1 and C.gold or C.text)
	end
end
function H.note(t, extra, col)
	H.feedT.Text = t .. (extra and "   " .. extra or "")
	H.feedT.TextColor3 = col or C.text
	H.feedT.TextTransparency = 0
	H.feedT.TextSize = 32
	comboShow = os.clock()
	UI.tween(H.feedT, 0.2, { TextSize = 25 })
end
function H.pay(label, xp)
	H.note(label, "+" .. xp, C.gold)
	Sound.play("power", 0.8, 1.2)
end
local function hex(c)
	return "#" .. c:Lerp(WHITE, 0.2):ToHex()
end
local function plain(t)
	return (tostring(t):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end
local TOOL = { grenade = "GRENADE", strike = "AIRSTRIKE", car = "RAN OVER", BotRocket = "LAUNCHER", BotNade = "GRENADE" }
for n, w in Config.Mounted do
	TOOL[n] = w.name
end
function H.kill(n, t, vName, vTeam, weapon, uid, vUid)
	-- neue Zeile oben, die anderen rutschen nach unten
	local l = table.remove(H.kl)
	table.insert(H.kl, 1, l)
	for i, q in H.kl do
		q.b.Position = U2(1, 0, 0, (i - 1) * 29)
	end
	local w = TOOL[weapon] or Config.Weapons[weapon] and Config.Weapons[weapon].name or "OUT"
	l.t.Text = (n and '<font color="' .. hex(Ctx.col(t)) .. '">' .. plain(n) .. "</font>   " or "") .. '<font color="#c8d0da">' .. w .. '</font>   <font color="' .. hex(Ctx.col(vTeam)) .. '">' .. plain(vName) .. "</font>"
	local mine = uid == Ctx.player.UserId or vUid == Ctx.player.UserId
	l.b.BackgroundColor3 = mine and Color3.fromRGB(70, 58, 20) or C.dark
	l.b.BackgroundTransparency = mine and 0.2 or 0.45
	l.at = os.clock()
end
local dirI = 0
local hurtT, hurtK = -9, 0.5
function H.ouch(dmg, from, shielded)
	hurtT, hurtK = os.clock(), shielded and 0.2 or 0.5
	Sound.play("hurt", math.clamp(dmg / 20, 0.5, 1.4))
	FX.shake(math.clamp(dmg / 60, 0.15, 0.7))
	if typeof(from) == "Vector3" then
		dirI = dirI % 4 + 1
		local d = H.dirs[dirI]
		d.t, d.from = os.clock(), from
		d.b.BackgroundColor3 = shielded and C.me or C.foe
	end
end

---------------------------------------------------------------- Takt
-- nur ändern, wenn sich etwas geändert hat (spart Rechenzeit auf Handys)
local function lazy(o, k, v)
	if o[k] ~= v then
		o[k] = v
	end
end
local gh, gs = 1, 1
local overT = 0
local mini, dots, dotT, mapT = nil, {}, 0, 0
local MR = 0.62 -- kleine Karte: Punkte pro Stud
local GREY = Color3.fromRGB(96, 104, 114)
-- Spielstand, Punkte, Marken und kleine Karte
function H.fight(dt, now, hud, vp)
	local cf = Ctx.cam.CFrame
	local me, mine = Ctx.root(), Ctx.team()
	for t, s in H.score do
		local v = State:GetAttribute(t) or 0
		lazy(s.n, "Text", tostring(v))
		s.fill.Size = UDim2.fromScale(math.clamp(v / Config.Match.score, 0, 1), 1)
		lazy(s.you, "Text", t == mine and "YOUR TEAM" or "ENEMY")
	end
	local left = math.max(0, math.floor((State:GetAttribute("Ends") or 0) - workspace:GetServerTimeNow()))
	lazy(H.time, "Text", string.format("%d:%02d", left // 60, left % 60))
	lazy(H.time, "TextColor3", left < 60 and C.foe or C.text)
	for i, l in H.kl do
		lazy(l.b, "Visible", now - l.at < 6 and i <= 5)
	end
	-- der nächste Punkt, der noch nicht uns gehört, ist hervorgehoben
	local goal, gd
	for _, pt in Maps.map.points do
		if State:GetAttribute("O" .. pt.id) ~= mine and me then
			local d = (pt.pos - me.Position).Magnitude
			if not gd or d < gd then
				goal, gd = pt.id, d
			end
		end
	end
	H.goal = goal
	for _, pt in Maps.map.points do
		local q = H.pts[pt.id]
		local v, own, con = State:GetAttribute("V" .. pt.id) or 0, State:GetAttribute("O" .. pt.id) or "", State:GetAttribute("C" .. pt.id)
		local col = own ~= "" and Ctx.col(own) or GREY
		local blink = con and math.sin(now * 9) > 0
		lazy(q.fill, "BackgroundColor3", v >= 0 and Ctx.col("Blue") or Ctx.col("Red"))
		q.fill.Size = q.fill.Size:Lerp(UDim2.fromScale(1, math.abs(v)), math.min(1, dt * 8))
		lazy(q.st, "Color", blink and C.gold or own ~= "" and col or C.text)
		local show = hud and me ~= nil
		if show then
			local at = pt.pos + (pt.flag or Vector3.zero) + Vector3.new(0, 40, 0)
			local dist = (pt.pos - me.Position).Magnitude
			if dist < pt.r then
				show = false
			end
			local s = Ctx.cam:WorldToViewportPoint(at)
			local x, y = s.X, s.Y
			local mx, my = vp.X * 0.08 + 20, vp.Y * 0.2
			if s.Z < 0 or x < mx or x > vp.X - mx or y < my or y > vp.Y - my * 1.5 then
				local rel = cf:PointToObjectSpace(at)
				if s.Z < 0 or x < mx or x > vp.X - mx then
					local a = math.atan2(rel.X, -rel.Z)
					x = vp.X / 2 + math.clamp(math.sin(a) * 1.4, -1, 1) * (vp.X / 2 - mx)
					y = vp.Y * 0.42
				else
					y = math.clamp(y, my, vp.Y - my * 1.5)
				end
			end
			q.m.Position = U(x, y)
			lazy(q.mt, "Text", math.floor(dist / 3.6) .. " m")
			lazy(q.d, "BackgroundColor3", blink and C.gold or col)
			local tr = pt.id == goal and 0.05 or 0.4
			lazy(q.d, "BackgroundTransparency", tr)
			lazy(q.d, "Size", pt.id == goal and U(38, 38) or U(30, 30))
		end
		lazy(q.m, "Visible", show)
	end
	local z = hud and Ctx.player:GetAttribute("Zone")
	lazy(H.cap, "Visible", z ~= nil and z ~= false and H.pts[z] ~= nil)
	if z and H.pts[z] then
		local v, own, con = State:GetAttribute("V" .. z) or 0, State:GetAttribute("O" .. z), State:GetAttribute("C" .. z)
		local full = own == mine and math.abs(v) >= 1
		lazy(H.capT, "Text", con and "CONTESTED: CLEAR THE CIRCLE" or full and "POINT " .. z .. " IS YOURS" or (own ~= "" and own ~= mine) and "TAKING " .. z .. " FROM THE ENEMY" or "CAPTURING " .. z)
		lazy(H.capT, "TextColor3", con and C.gold or full and C.good or C.text)
		H.capF.Size = H.capF.Size:Lerp(UDim2.fromScale(math.abs(v), 1), math.min(1, dt * 10))
		lazy(H.capF, "BackgroundColor3", v >= 0 and Ctx.col("Blue") or Ctx.col("Red"))
	end
	-- kleine Karte
	lazy(H.map, "Visible", hud)
	local showB = H.tab == true and not Ctx.menu
	lazy(H.board, "Visible", showB)
	if not hud or not me then
		return
	end
	if not mini or mini.map ~= Maps.map.id then
		if mini then
			mini.gui:Destroy()
		end
		table.clear(dots)
		local b = Maps.map.bounds
		mini = MapView.build(H.mapF, (b[3] - b[1]) * MR, 22)
		mini.pt = {}
		for _, pt in Maps.map.points do
			local x, y = mini.at(pt.pos)
			mini.pt[pt.id] = frame({ AnchorPoint = V2(0.5, 0.5), Position = U(x, y), Size = U(pt.r * 2 * MR, pt.r * 2 * MR), BackgroundTransparency = 0.6, ZIndex = 5, Parent = mini.gui }, { corner(UDim.new(1, 0)), text({ Head = true, Text = pt.id, Size = UDim2.fromScale(1, 1), TextSize = 24, TextXAlignment = M, ZIndex = 6 }) })
		end
	end
	mapT += dt
	if mapT > 0.05 then
		mapT = 0
		local x, y = mini.at(me.Position)
		mini.gui.Position = U(106 - x, 106 - y)
		H.meDot.Rotation = -math.deg(Move.yaw)
	end
	dotT += dt
	if dotT > 0.12 then
		dotT = 0
		for id, f in mini.pt do
			local own = State:GetAttribute("O" .. id) or ""
			lazy(f, "BackgroundColor3", own ~= "" and Ctx.col(own) or GREY)
		end
		local n = 0
		local function dot(p, col, size)
			n += 1
			local d = dots[n]
			if not d then
				d = frame({ AnchorPoint = V2(0.5, 0.5), ZIndex = 7, Parent = mini.gui }, { corner(6), UI.stroke(Color3.new(), 1, 0.4) })
				dots[n] = d
			end
			local x, y = mini.at(p)
			d.Position, d.Size, d.BackgroundColor3, d.Visible = U(x, y), U(size, size), col, true
		end
		-- Kameraden immer, Gegner nur kurz nach einem Schuss in der Nähe
		for _, e in Foes.all do
			if e.host then
				continue
			elseif not e.foe then
				dot(e.pos, Ctx.col(mine):Lerp(WHITE, 0.35), 8)
			elseif e.kick and now - e.kick < 1.5 and (e.pos - me.Position).Magnitude < 170 then
				dot(e.pos, Ctx.col(e.team), 9)
			end
		end
		for _, p in Players:GetPlayers() do
			local rt = p ~= Ctx.player and p:GetAttribute("Team") == mine and p:GetAttribute("Where") ~= "cabin" and p:GetAttribute("Where") ~= "deploy" and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if rt then
				dot(rt.Position, WHITE, 9)
			end
		end
		for i = n + 1, #dots do
			lazy(dots[i], "Visible", false)
		end
	end
end
function H.step(dt)
	local now = os.clock()
	local play = Ctx.mode == "play"
	if Ctx.device() ~= "touch" or Ctx.menu or Ctx.mode == "cabin" or Ctx.mode == "deploy" or Ctx.mode == "results" then
		H.tapped = false
	end
	local drive = Ctx.mode == "drive"
	local hud = play and not H.hidden
	local dev = Ctx.device()
	local touch = dev == "touch"
	local p = Ctx.player
	local vp = Ctx.cam.ViewportSize
	lazy(safe, "Enabled", not Ctx.menu and not H.hidden and (play or drive or Ctx.mode == "fall" or Ctx.mode == "dead"))
	lazy(touchGui, "Enabled", touch and not Ctx.menu and (play or drive or Ctx.mode == "fall"))
	lazy(H.hp, "Visible", play or drive)
	lazy(H.gun, "Visible", (hud or drive and not H.hidden) and not touch)
	lazy(H.keys, "Visible", hud and not touch)
	H.fight(dt, now, hud or drive and not H.hidden, vp)
	-- Leben
	local hp, sh = (p:GetAttribute("HP") or 100) / Config.Player.health, (p:GetAttribute("SH") or 60) / Config.Player.shield
	gh = math.max(hp, gh - dt * 0.6)
	gs = math.max(sh, gs - dt)
	H.hpF.Size, H.hpG.Size = UDim2.fromScale(hp, 1), UDim2.fromScale(gh, 1)
	H.shF.Size, H.shG.Size = UDim2.fromScale(sh, 1), UDim2.fromScale(gs, 1)
	lazy(H.hpT, "Text", tostring(p:GetAttribute("HP") or 100))
	lazy(H.hpF, "BackgroundColor3", hp < 0.35 and C.foe or C.good)
	local low = play and math.clamp((0.45 - hp) / 0.45, 0, 1) * (0.75 + 0.25 * math.sin(now * 6)) or 0
	local v = math.max(low * 0.65, play and math.clamp(1 - (now - hurtT) * 3.5, 0, 1) * hurtK or 0)
	for _, f in H.vig do
		lazy(f, "BackgroundTransparency", 1 - v)
	end
	lazy(H.white, "BackgroundTransparency", 1 - FX.flash)
	-- Waffe
	local w = Config.Weapons[Gun.name]
	local am = Gun.ammo[Gun.name]
	local warn = am <= w.mag * 0.25
	local car = drive and H.car or nil
	local K = car and car.def
	lazy(H.ammo, "Text", drive and tostring(math.floor((H.kmh or 0) * 1.008 + 0.5)) or Gun.reloading and "--" or tostring(am))
	lazy(H.ammo, "TextColor3", warn and not drive and C.foe or C.text)
	lazy(H.gunN, "Text", K and (K.kind == "heli" and "KM/H    HEIGHT " .. math.max(0, math.floor((car.height or 0) / 3.6)) .. " m" or "KM/H    LIMIT " .. K.spec.top) or drive and "KM/H" or w.name)
	lazy(H.mapK, "Visible", not touch)
	lazy(H.mapKT, "Text", dev == "pad" and "PAD >  MAP" or "M  MAP")
	lazy(H.vh, "Visible", K ~= nil)
	if K then
		lazy(H.vhT, "Text", K.name)
		H.vhF.Size = UDim2.fromScale(car.hp or 1, 1)
		lazy(H.vhF, "BackgroundColor3", (car.hp or 1) < 0.35 and C.foe or C.gold)
	end
	local gunner = K ~= nil and car.guns ~= nil
	lazy(H.spot, "Visible", gunner and not H.hidden and car.spot ~= nil)
	if gunner and car.spot then
		local s, on = Ctx.cam:WorldToViewportPoint(car.spot)
		H.spot.Position = U(on and s.X or -99, on and s.Y or -99)
		local r = 12 + 20 * (1 - math.min(car.ready or 1, 1)) * (Config.Mounted[car.guns[1]].auto and 0 or 1)
		H.spot.Size = U(r * 2, r * 2)
	end
	local nades, ch = p:GetAttribute("Nades") or 0, (p:GetAttribute("Charge") or 0) / Config.Strike.need
	for _, k in { H.kN, H.kS, H.kW } do
		lazy(k.ct, "Text", dev == "pad" and k.pad or k.k)
	end
	lazy(H.kN.n, "Text", "x" .. nades)
	lazy(H.kS.n, "Text", ch >= 1 and "READY" or math.floor(ch * 100) .. "%")
	lazy(H.kS.n, "TextSize", ch >= 1 and 21 or 26)
	H.kS.fill.Size = UDim2.fromScale(1, ch)
	lazy(H.kS.s, "Transparency", ch >= 1 and 0.3 + 0.3 * math.sin(now * 7) or 1)
	lazy(H.kW.n, "Text", Gun.slot == 2 and "1" or "2")
	-- Fadenkreuz
	lazy(H.cross, "Visible", hud or gunner and not H.hidden)
	local optic = w.optic
	local scoped = ((w.scope or optic) and Move.ads > 0.86) and true or false
	lazy(H.scope, "Visible", hud and scoped and play and not optic)
	lazy(H.optic, "Visible", hud and scoped and play and optic ~= nil)
	if optic then
		lazy(H.zoom, "Text", optic.zoom)
		lazy(H.marks, "Visible", not optic.dot)
		lazy(H.rim, "Transparency", optic.dot and 0.5 or 0.25)
		lazy(H.eye, "Size", UDim2.fromScale(optic.size, optic.size))
	end
	Gun.scoped = scoped
	local foe = Gun.onTarget ~= nil
	local col = foe and C.foe or WHITE
	local px = math.tan(math.rad(Gun.spread or 1)) / math.tan(math.rad(Ctx.cam.FieldOfView / 2)) * vp.Y / 2
	local off = math.clamp(px, 3, 150) + 6
	if gunner then
		off = 16
	end
	local fade = gunner and 0.1 or (scoped or (w.scope or optic) and Move.ads > 0.2) and 1 or Move.sprinting and 0.6 or Move.ads * 0.7
	for i, l in H.lines do
		l.Position = i == 1 and U(-off, 0) or i == 2 and U(off, 0) or i == 3 and U(0, -off) or U(0, off)
		lazy(l, "BackgroundColor3", col)
		lazy(l, "BackgroundTransparency", fade)
		lazy(H.ls[i], "Transparency", 0.55 + 0.45 * fade)
	end
	lazy(H.dot, "BackgroundColor3", scoped and optic and Color3.fromRGB(255, 38, 38) or (foe or Move.ads > 0.5) and C.foe or WHITE)
	lazy(H.dot, "Size", scoped and optic and U(7, 7) or U(4, 4))
	local mt = (now - markT) / (markKill and 0.34 or 0.13)
	for i, t in H.ticks do
		local o = (markKill and 15 or 11) + math.max(0, 1 - mt) * 5
		-- 1 oben links, 2 oben rechts, 3 unten rechts, 4 unten links
		t.Position = U((i == 1 or i == 4) and -o or o, i <= 2 and -o or o)
		lazy(t, "BackgroundTransparency", mt < 1 and mt * mt or 1)
		lazy(t, "BackgroundColor3", markKill and C.foe or markCrit and C.gold or WHITE)
	end
	lazy(H.relRing, "Visible", hud and Gun.reloading ~= nil)
	if Gun.reloading then
		H.relFill.Size = UDim2.fromScale(math.clamp((now - Gun.reloading.t) / Gun.reloading.d, 0, 1), 1)
	end
	local cf = Ctx.cam.CFrame
	for _, d in H.dirs do
		local k = now - d.t
		if k < 1.1 and d.from then
			local rel = cf:PointToObjectSpace(d.from)
			d.f.Rotation = math.deg(math.atan2(rel.X, -rel.Z))
			d.b.BackgroundTransparency = math.max(0, (k - 0.5) / 0.6)
		else
			lazy(d.b, "BackgroundTransparency", 1)
		end
	end
	for _, n in H.nums do
		local k = (now - n.t) / 0.75
		if k < 1 and n.pos then
			local s, on = Ctx.cam:WorldToViewportPoint(n.pos)
			n.l.Visible = on
			n.l.Position = U(s.X + n.x, s.Y - 26 * k)
			n.l.TextTransparency = math.max(0, (k - 0.6) / 0.4)
			n.l.TextSize = (n.crit and 30 or 23) * (1 + 0.5 * math.max(0, 1 - k * 7)) * math.max(0.8, UI.k)
		else
			lazy(n.l, "Visible", false)
		end
	end
	if now - comboShow > 1.5 then
		lazy(H.feedT, "TextTransparency", math.min(1, (now - comboShow - 1.5) * 3))
	end
	-- Hinweis ausblenden
	if hintKey and now > hintUntil then
		hintKey = nil
		UI.tween(H.hintF, 0.25, { GroupTransparency = 1 })
	end
	lazy(H.fall, "Visible", Ctx.mode == "fall")
	if Ctx.mode == "fall" then
		lazy(H.fallN, "Text", math.max(0, math.floor((Move.height or 0) / 3.6)) .. " m")
		lazy(H.fallT, "Text", Move.brake > 0 and "THRUSTERS ON" or (touch and "Left thumb: steer    Right thumb: look around" or dev == "pad" and "Left stick: steer    Right stick: look around" or "W A S D: steer    Mouse: look around"))
	end
	-- Handy
	if touch then
		local B = Input.buttons
		lazy(B.Reload.t, "Text", Gun.reloading and "--" or tostring(am))
		lazy(B.Reload.t, "TextColor3", warn and C.foe or C.text)
		lazy(B.Grenade.t, "Text", tostring(nades))
		for n, b in B do
			local vis = play
			if n == "Strike" then
				vis = play and ch >= 1
			elseif n == "Fire" or n == "Aim" then
				vis = play or gunner
				if n == "Aim" then
					lazy(b.t, "Text", gunner and K.kind == "heli" and "ROCKET" or "AIM")
				end
			elseif n == "Swap" then
				vis = play or K ~= nil and #K.seats > 1
				lazy(b.t, "Text", drive and "SEAT" or "SWAP")
			elseif n == "Slide" then
				vis = play or K ~= nil and K.kind == "heli" and car.seat == 1
				lazy(b.t, "Text", drive and "DOWN" or "SLIDE")
			elseif n == "Use" then
				vis = play and H.canUse == true or drive
				lazy(b.t, "Text", drive and "EXIT" or "DRIVE")
				lazy(b.gui, "Position", U2(1, -312, 1, -172))
			elseif n == "Jump" then
				vis = play or K ~= nil and car.seat == 1 and K.kind ~= "tank"
				lazy(b.t, "Text", K and K.kind == "heli" and "UP" or drive and "BRAKE" or "JUMP")
			end
			lazy(b.gui, "Visible", vis)
			local on = b.held or n == "Aim" and Input.aim or n == "Fire" and Gun.autoFire
			lazy(b.gui, "BackgroundTransparency", on and 0.05 or b.tr)
			lazy(b.gui, "BackgroundColor3", on and b.base:Lerp(WHITE, 0.3) or b.base)
		end
		local st = Input.stick
		local org = touchGui.AbsolutePosition
		if st then
			H.st.Position = U(st.o.X - org.X, st.o.Y - org.Y)
			local d = st.p - st.o
			H.stK.Position = U2(0.5, d.X, 0.5, d.Y)
		else
			H.st.Position = U2(0, 104 * UI.k, 1, -92 * UI.k)
			H.stK.Position = UDim2.fromScale(0.5, 0.5)
		end
		lazy(H.stT, "Visible", st == nil)
		lazy(H.hp, "AnchorPoint", V2(0.5, 1))
		lazy(H.hp, "Position", U2(0.43, 0, 1, -8))
		lazy(H.hint, "Position", UDim2.fromScale(0.45, 0.75))
	else
		lazy(H.hp, "AnchorPoint", V2(0, 1))
		lazy(H.hp, "Position", U2(0, 24, 1, -22))
		lazy(H.hint, "Position", UDim2.fromScale(0.5, 0.72))
	end
	-- ausgeschaltet
	local dead = Ctx.mode == "dead"
	overT += ((dead and 1 or 0) - overT) * math.min(1, dt * 5)
	lazy(H.dead, "Visible", overT > 0.02)
	H.dead.BackgroundTransparency = 1 - overT * 0.5
	if dead then
		local l = Ctx.deadUntil and math.max(0, Ctx.deadUntil - now) or 0
		lazy(H.deadT, "Text", ((p:GetAttribute("KilledBy") or "") ~= "" and "by " .. p:GetAttribute("KilledBy") .. ".   " or "") .. string.format("Choose your next drop in %d", math.ceil(l)))
	end
end
return H
