-- Große Karte auf Taste M (am Handy: auf die kleine Karte tippen). Man kann dabei weiterlaufen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local UI = require(script.Parent.UI)
local Move = require(script.Parent.Move)
local Foes = require(script.Parent.Foes)
local Sound = require(script.Parent.Sound)
local MapView = require(script.Parent.MapView)
local Config = require(ReplicatedStorage.Shared.Config)
local Maps = require(ReplicatedStorage.Shared.Maps)
local C = Config.Colors
local new, text, corner = UI.new, UI.text, UI.corner
local U, U2, V2 = UDim2.fromOffset, UDim2.new, Vector2.new
local Mid = Enum.TextXAlignment.Center
local WHITE, GREY = Color3.new(1, 1, 1), Color3.fromRGB(116, 124, 134)
local State = Ctx.State
local K = { open = false }
local W = 1040
local gui, box, holder, view, me, title
local pts, dots, cars, bases = {}, {}, {}, {}
local LETTER = { Jeep = "J", Gun = "G", Tank = "T", Heli = "H" }

function K.build()
	gui = UI.gui("Karte", 7)
	gui.Enabled = false
	new("Frame", { Size = UDim2.fromScale(1.4, 1.4), Position = UDim2.fromScale(-0.2, -0.2), BackgroundColor3 = Color3.fromRGB(6, 9, 14), BackgroundTransparency = 0.45, Parent = gui })
	box = UI.group({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = U(W, 560), Parent = gui })
	box:SetAttribute("TouchK", 0.68)
	title = UI.shadow(text({ Head = true, Position = U(4, -44), Size = U(600, 38), TextSize = 32, Parent = box }), 1.6)
	K.hint = UI.shadow(text({ AnchorPoint = V2(1, 0), Position = U2(1, -4, 0, -38), Size = U(500, 28), TextSize = 20, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(206, 218, 234), Parent = box }), 1.2)
	holder = new("Frame", { Size = U(W, 500), BackgroundTransparency = 1, ClipsDescendants = true, Parent = box }, { corner(10) })
	-- Tippen schließt die Karte
	local b = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 20, Parent = gui })
	b.Activated:Connect(function()
		if Ctx.device() == "touch" then
			K.toggle(false)
		end
	end)
	K.tap = b
	UI.rescale()
end
local function dotAt(i, p, col, size)
	local d = dots[i]
	if not d then
		d = new("Frame", { AnchorPoint = V2(0.5, 0.5), ZIndex = 7, Parent = holder }, { corner(8), UI.stroke(Color3.new(), 1.2, 0.35) })
		dots[i] = d
	end
	local x, y = view.at(p)
	d.Position, d.Size, d.BackgroundColor3, d.Visible = U(x, y), U(size, size), col, true
end
local function rebuild()
	holder:ClearAllChildren()
	corner(10).Parent = holder
	for _, t in { pts, dots, cars, bases } do
		table.clear(t)
	end
	local b = Maps.map.bounds
	view = MapView.build(holder, W, 12)
	local h = W * (b[4] - b[2]) / (b[3] - b[1])
	holder.Size, box.Size = U(W, h), U(W, h)
	for _, pt in Maps.map.points do
		local x, y = view.at(pt.pos)
		local r = pt.r * 2 * view.k
		local f = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = U(x, y), Size = U(r, r), BackgroundTransparency = 0.45, ZIndex = 5, Parent = holder }, { corner(UDim.new(1, 0)), UI.stroke(WHITE, 2.5, 0.1) })
		UI.shadow(text({ Head = true, Text = pt.id, Size = UDim2.fromScale(1, 1), TextSize = 30, TextXAlignment = Mid, ZIndex = 6, Parent = f }), 1.4)
		UI.shadow(text({ FontFace = UI.Bold, Text = pt.name, AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 1, 3), Size = U(200, 18), TextSize = 16, TextXAlignment = Mid, ZIndex = 6, Parent = f }), 1.3)
		pts[pt.id] = f
	end
	for t, q in Maps.map.bases do
		local x, y = view.at(q.pos)
		bases[t] = UI.shadow(text({ Head = true, AnchorPoint = V2(0.5, 0.5), Position = U(math.clamp(x, 62, W - 62), y + 44), Size = U(140, 24), TextSize = 18, TextXAlignment = Mid, ZIndex = 6, Parent = holder }), 1.4)
	end
	me = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = U(26, 26), BackgroundTransparency = 1, ZIndex = 10, Parent = holder })
	for _, a in { -28, 28 } do
		new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = U2(0.5, a > 0 and -4.4 or 4.4, 0.5, 0), Size = U(6, 22), Rotation = a > 0 and 24 or -24, BackgroundColor3 = C.gold, ZIndex = 10, Parent = me }, { UI.stroke(Color3.new(), 1.2, 0.3) })
	end
end
local function allowed()
	return Ctx.mode == "play" or Ctx.mode == "drive" or Ctx.mode == "dead" or Ctx.mode == "fall"
end
function K.toggle(on)
	if on == nil then
		on = not K.open
	end
	on = on and allowed() and not Ctx.menu
	if on == K.open then
		return
	end
	K.open = on
	Sound.play("tap")
	if on and (not view or view.map ~= Maps.map.id) then
		rebuild()
	end
	gui.Enabled = on
	K.t = 0
end
function K.step()
	if not K.open then
		return
	end
	if not allowed() or Ctx.menu or view.map ~= Maps.map.id then
		K.toggle(false)
		return
	end
	local root = Ctx.root()
	if root then
		local x, y = view.at(root.Position)
		me.Position, me.Rotation = U(x, y), -math.deg(Move.yaw)
	end
	local now = os.clock()
	if now < (K.t or 0) then
		return
	end
	K.t = now + 0.1
	local touch = Ctx.device() == "touch"
	K.tap.Visible = touch
	K.hint.Text = touch and "Tap to close" or Ctx.device() == "pad" and "D-pad right: close" or "M: close"
	title.Text = Maps.map.name
	local mine = Ctx.team()
	for id, f in pts do
		local own = State:GetAttribute("O" .. id) or ""
		f.BackgroundColor3 = State:GetAttribute("C" .. id) and math.sin(now * 9) > 0 and C.gold or own ~= "" and Ctx.col(own) or GREY
	end
	for t, l in bases do
		l.Text, l.TextColor3 = t == mine and "YOUR BASE" or "ENEMY BASE", Ctx.col(t):Lerp(WHITE, 0.25)
	end
	local n = 0
	local function dot(p, col, size)
		n += 1
		dotAt(n, p, col, size)
	end
	-- Kameraden immer, Gegner nur kurz nach einem Schuss in der Nähe
	for _, e in Foes.all do
		if e.host then
			continue
		elseif not e.foe then
			dot(e.pos, Ctx.col(mine):Lerp(WHITE, 0.35), 10)
		elseif e.kick and now - e.kick < 1.5 and root and (e.pos - root.Position).Magnitude < 170 then
			dot(e.pos, Ctx.col(e.team), 11)
		end
	end
	for _, p in Players:GetPlayers() do
		local w = p:GetAttribute("Where")
		local r = p ~= Ctx.player and p:GetAttribute("Team") == mine and (w == "ground" or w == "fall" or w == "vehicle") and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if r then
			dot(r.Position, WHITE, 11)
		end
	end
	for i = n + 1, #dots do
		dots[i].Visible = false
	end
	-- Fahrzeuge: Buchstabe je Art, eigene in Teamfarbe, freie grau. Gegnerische sieht man nicht.
	local seen = {}
	for _, m in workspace.Cars:GetChildren() do
		local r = m.PrimaryPart
		local L = LETTER[m:GetAttribute("Kind") or ""]
		if not r or not L or m:GetAttribute("Wreck") then
			continue
		end
		local team
		for _, p in Players:GetPlayers() do
			if p:GetAttribute("Car") == m.Name and p:GetAttribute("Where") == "vehicle" then
				team = p:GetAttribute("Team")
			end
		end
		if team and team ~= mine then
			continue
		end
		seen[m] = true
		local f = cars[m]
		if not f then
			f = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = U(21, 21), ZIndex = 8, Parent = holder }, { corner(5), UI.stroke(Color3.new(), 1.2, 0.35), text({ Head = true, Text = L, Size = UDim2.fromScale(1, 1), TextSize = 16, TextXAlignment = Mid, ZIndex = 9 }) })
			cars[m] = f
		end
		local x, y = view.at(r.Position)
		f.Position, f.BackgroundColor3 = U(x, y), team and Ctx.col(team) or Color3.fromRGB(70, 76, 84)
	end
	for m, f in cars do
		if not seen[m] then
			f:Destroy()
			cars[m] = nil
		end
	end
end
return K
