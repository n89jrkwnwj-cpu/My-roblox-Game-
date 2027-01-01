-- Einsatzort wählen: Karte von oben mit den eigenen Punkten, Waffenwahl und Absprung-Knopf.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local UI = require(script.Parent.UI)
local Sound = require(script.Parent.Sound)
local World = require(script.Parent.World)
local Foes = require(script.Parent.Foes)
local MapView = require(script.Parent.MapView)
local Config = require(ReplicatedStorage.Shared.Config)
local Maps = require(ReplicatedStorage.Shared.Maps)
local C = Config.Colors
local new, text, corner = UI.new, UI.text, UI.corner
local U, U2, V2 = UDim2.fromOffset, UDim2.new, Vector2.new
local Mid, Right = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local State = Ctx.State
local D = { sel = "base", spots = {}, dots = {} }
local W = 560
local page, holder, view, picture
local slots = {}

function D.select(id, quiet)
	D.sel = id
	if not quiet then
		Sound.play("tap")
	end
end
function D.go()
	if D.sent and os.clock() - D.sent < 2 then
		return
	end
	D.sent = os.clock()
	Ctx.act("Deploy", D.sel)
	Sound.play("power")
end
local function spot(id, pos, label, name)
	local b = new("TextButton", { AutoButtonColor = false, Text = "", AnchorPoint = V2(0.5, 0.5), Size = U(46, 46), BackgroundColor3 = C.panel, ZIndex = 8, Parent = holder }, { corner(id == "base" and 10 or UDim.new(1, 0)) })
	local x, y = view.at(pos)
	b.Position = U(x, y)
	local st = UI.stroke(C.text, 2.5)
	st.Parent = b
	-- Ring außen, wenn ausgewählt
	local ring = new("Frame", { AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = U(62, 62), BackgroundTransparency = 1, ZIndex = 7, Parent = b }, { corner(id == "base" and 14 or UDim.new(1, 0)), UI.stroke(C.gold, 3) })
	local l = text({ Head = true, Text = label, Size = UDim2.fromScale(1, 1), TextSize = id == "base" and 15 or 27, TextXAlignment = Mid, ZIndex = 9, Parent = b })
	local n = UI.shadow(text({ FontFace = UI.Bold, Text = name, AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 1, 7), Size = U(150, 16), TextSize = 13, TextXAlignment = Mid, ZIndex = 9, Parent = b }), 1.4)
	b.Activated:Connect(function()
		if D.sel == id then
			D.go()
		elseif id == "base" or State:GetAttribute("O" .. id) == Ctx.team() then
			D.select(id)
		else
			Sound.play("dry")
			D.note = os.clock() + 2
		end
	end)
	D.spots[id] = { b = b, st = st, ring = ring, l = l, n = n, pos = pos, name = name }
end
local function rebuild()
	holder:ClearAllChildren()
	table.clear(D.spots)
	table.clear(D.dots)
	corner(10).Parent = holder
	local b = Maps.map.bounds
	holder.Size = U(W, W * (b[4] - b[2]) / (b[3] - b[1]))
	holder.Position = U(0, 70 + (322 - holder.Size.Y.Offset) / 2)
	view = MapView.build(holder, W, 16)
	corner(10).Parent = view.gui
	for _, pt in Maps.map.points do
		spot(pt.id, pt.pos, pt.id, pt.name)
	end
	D.team = Ctx.team()
	spot("base", Maps.map.bases[D.team].pos, "BASE", "SAFE START")
	local e = Maps.map.bases[Ctx.other(D.team)].pos
	local x, y = view.at(e)
	text({ Head = true, Text = "ENEMY BASE", AnchorPoint = V2(0.5, 0.5), Position = U(math.clamp(x, 48, W - 48), y), Size = U(100, 20), TextSize = 14, TextXAlignment = Mid, TextColor3 = Ctx.col(Ctx.other(D.team)), ZIndex = 6, Parent = holder })
	for i = 1, 20 do
		D.dots[i] = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = U(7, 7), ZIndex = 5, Visible = false, Parent = holder }, { corner(4) })
	end
end

local function weapon(k, y, side)
	local f = new("Frame", { Position = U(0, y), Size = U(240, 74), BackgroundColor3 = C.panel, BackgroundTransparency = 0.1, Parent = D.right }, { corner(8) })
	local pic = new("Frame", { Size = U2(1, 0, 0, 52), Position = U(0, 2), BackgroundTransparency = 1, Parent = f })
	local n = text({ Head = true, Position = U(0, 51), Size = U2(1, 0, 0, 20), TextSize = 17, TextXAlignment = Mid, Parent = f })
	local function turn(d)
		local p = Ctx.profile
		if not p then
			return
		end
		local own = {}
		for _, w in Config.WeaponOrder do
			if (Config.Weapons[w].side == true) == side and Config.owns(p, w) then
				table.insert(own, w)
			end
		end
		local i = table.find(own, p[k]) or 1
		local w = own[(i - 1 + d) % #own + 1]
		if w ~= p[k] then
			p[k] = w
			Ctx.act("Equip", w)
			D.show()
		end
	end
	for _, q in { { 0, 4, "<", -1 }, { 1, -4, ">", 1 } } do
		UI.button({ AnchorPoint = V2(q[1], 0.5), Position = U2(q[1], q[2], 0.5, -6), Size = U(34, 46), Text = q[3], TextSize = 24, Color = Color3.fromRGB(44, 58, 82), ZIndex = 4, Parent = f }, function()
			turn(q[4])
		end)
	end
	slots[k] = { pic = pic, n = n }
end
function D.show()
	local p = Ctx.profile
	if not p then
		return
	end
	for k, s in slots do
		if s.now ~= p[k] then
			s.now = p[k]
			s.pic:ClearAllChildren()
			picture(p[k], s.pic, U(150, 50), U(45, 1))
			s.n.Text = Config.Weapons[p[k]].name
		end
	end
end

function D.build(gui, box, pictureFn)
	picture = pictureFn
	page = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 12, 20), BackgroundTransparency = 0.38, Visible = false, Parent = gui })
	D.page = page
	local f = box({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = U(824, 392), Parent = page })
	D.title = text({ Head = true, Text = "CHOOSE YOUR DROP", Size = U(400, 38), TextSize = 34, Parent = f })
	D.sub = text({ Position = U(0, 40), Size = U(W, 22), TextSize = 17, TextColor3 = Color3.fromRGB(206, 218, 234), Parent = f })
	holder = new("Frame", { Position = U(0, 70), Size = U(W, 300), BackgroundTransparency = 1, Parent = f })
	-- Punktestand
	D.sB = text({ Head = true, Position = U(330, 2), Size = U(80, 34), TextSize = 30, TextXAlignment = Right, TextColor3 = Ctx.col("Blue"), Parent = f })
	D.sT = text({ Head = true, Position = U(414, 4), Size = U(66, 32), TextSize = 20, TextXAlignment = Mid, TextColor3 = C.dim, Parent = f })
	D.sR = text({ Head = true, Position = U(484, 2), Size = U(76, 34), TextSize = 30, TextColor3 = Ctx.col("Red"), Parent = f })
	D.right = new("Frame", { Position = U(W + 24, 70), Size = U(240, 320), BackgroundTransparency = 1, Parent = f })
	weapon("weapon", 0, false)
	weapon("side", 82, true)
	D.where = text({ Head = true, Position = U(0, 168), Size = U(240, 26), TextSize = 22, TextXAlignment = Mid, Parent = D.right })
	D.go_ = UI.button({ Position = U(0, 200), Size = U(240, 72), Text = "DROP IN", TextSize = 36, TextColor3 = C.dark, Color = C.gold, Parent = D.right }, D.go)
end

local shown = false
function D.step()
	local on = Ctx.mode == "deploy" and Ctx.profile ~= nil
	if on ~= shown then
		shown = on
		page.Visible = on
		World.focus = nil
		if on then
			D.sent = nil
			if not view or view.map ~= Maps.map.id or D.team ~= Ctx.team() then
				rebuild()
			end
			D.show()
			-- Vorschlag: der eigene Punkt, der dem Gegner am nächsten liegt
			local foe = Maps.map.bases[Ctx.other(D.team)].pos
			local best, bd = "base", nil
			for id, s in D.spots do
				if id ~= "base" and State:GetAttribute("O" .. id) == D.team then
					local d = (s.pos - foe).Magnitude
					if not bd or d < bd then
						best, bd = id, d
					end
				end
			end
			D.select(best, true)
		end
	end
	if not on then
		return
	end
	local now = os.clock()
	if D.sel ~= "base" and State:GetAttribute("O" .. D.sel) ~= D.team then
		D.select("base", true)
	end
	for id, s in D.spots do
		local own = id == "base" and D.team or State:GetAttribute("O" .. id) or ""
		local mine = own == D.team
		local col = own ~= "" and Ctx.col(own) or Color3.fromRGB(116, 124, 134)
		s.b.BackgroundColor3 = col:Lerp(C.dark, mine and 0.1 or 0.35)
		s.st.Color = State:GetAttribute("C" .. id) and math.sin(now * 9) > 0 and C.gold or C.text
		s.st.Transparency = mine and 0 or 0.55
		s.ring.Visible = D.sel == id
		s.ring.Size = U(60 + math.sin(now * 5) * 3, 60 + math.sin(now * 5) * 3)
		s.b.ZIndex = D.sel == id and 10 or 8
	end
	World.focus = D.spots[D.sel].pos
	D.where.Text = D.sel == "base" and "FROM YOUR BASE" or "NEAR " .. D.spots[D.sel].name
	D.where.TextColor3 = Ctx.col(D.team)
	local nt = D.note and now < D.note
	D.sub.Text = nt and "You can only drop at points your team holds" or "You are on team " .. Config.TeamName[D.team] .. ". Tap a point your team holds, then drop in"
	D.sub.TextColor3 = nt and C.foe or Color3.fromRGB(206, 218, 234)
	D.go_.Text = D.sent and now - D.sent < 2 and "DROPPING..." or "DROP IN"
	D.sB.Text, D.sR.Text = State:GetAttribute("Blue") or 0, State:GetAttribute("Red") or 0
	local l = math.max(0, math.floor((State:GetAttribute("Ends") or 0) - workspace:GetServerTimeNow()))
	D.sT.Text = string.format("%d:%02d", l // 60, l % 60)
	-- Kameraden als kleine Punkte
	local i = 0
	local function dot(p)
		i += 1
		local d = D.dots[i]
		if d then
			local x, y = view.at(p)
			d.Position, d.Visible, d.BackgroundColor3 = U(x, y), true, Ctx.col(D.team):Lerp(Color3.new(1, 1, 1), 0.35)
		end
	end
	for _, e in Foes.all do
		if not e.foe and not e.host then
			dot(e.pos)
		end
	end
	for _, p in Players:GetPlayers() do
		local r = p ~= Ctx.player and p:GetAttribute("Team") == D.team and (p:GetAttribute("Where") == "ground" or p:GetAttribute("Where") == "vehicle") and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if r then
			dot(r.Position)
		end
	end
	for k = i + 1, #D.dots do
		D.dots[k].Visible = false
	end
end
return D
