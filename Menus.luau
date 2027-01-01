-- Kabine (Waffe wählen, aufrüsten, mitspielen), Ergebnis und Einstellungen. Ein Aufbau für Handy und PC, nur skaliert.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Ctx = require(script.Parent.Ctx)
local UI = require(script.Parent.UI)
local Sound = require(script.Parent.Sound)
local Hud = require(script.Parent.Hud)
local Deploy = require(script.Parent.Deploy)
local Config = require(ReplicatedStorage.Shared.Config)
local Maps = require(ReplicatedStorage.Shared.Maps)
local C = Config.Colors
local new, text, corner = UI.new, UI.text, UI.corner
local U, U2, V2 = UDim2.fromOffset, UDim2.new, Vector2.new
local M = {}
local State = Ctx.State
local Mid, Right = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local gui, cabin, results, settings, gear
local cards = {}

local scales = {}
local function box(props)
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	local f = new("Frame", props)
	table.insert(scales, new("UIScale", { Parent = f }))
	return f
end
function M.rescale()
	local v = Ctx.cam.ViewportSize
	local k = math.clamp(math.min(v.Y / 430, v.X / 860), 0.5, 1.75)
	for _, s in scales do
		s.Scale = k
	end
	-- auf kleinen Bildschirmen sitzen oben links die Roblox-Knöpfe: Titel rückt daneben
	if M.name then
		M.name.Position = U(v.Y < 520 and 150 or 0, 0)
	end
	UI.rescale()
end

-- 3D-Bild einer Waffe
local function picture(name, parent, size, pos)
	local v = new("ViewportFrame", { Size = size, Position = pos, BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 200, 220), LightColor = Color3.fromRGB(255, 244, 225), LightDirection = Vector3.new(-1, -1, 0.6), Parent = parent })
	local m = Ctx.Models[name]:Clone()
	m:PivotTo(CFrame.Angles(0, math.rad(-90), 0))
	m.Parent = v
	local cam = Instance.new("Camera")
	cam.FieldOfView = 24
	local s = m:GetExtentsSize()
	cam.CFrame = CFrame.lookAt(Vector3.new(0.4, 0.5, -1).Unit * (math.max(s.X, s.Y * 1.9) * 1.55), Vector3.zero)
	cam.Parent = v
	v.CurrentCamera = cam
	return v
end

-- Eine Karte im Waffenladen: antippen = ausrüsten, rechts der Knopf zum Kaufen oder Aufrüsten
local function card(name, i, parent)
	local w = Config.Weapons[name]
	local function owned()
		return Ctx.profile ~= nil and Config.owns(Ctx.profile, name)
	end
	local b = UI.button({ LayoutOrder = i, Size = U(366, 58), Color = C.panel, BackgroundTransparency = 0.12, Parent = parent }, function()
		local d = Ctx.profile
		if owned() then
			Ctx.act("Equip", name)
			d[w.side and "side" or "weapon"] = name
			M.refresh()
		else
			Sound.play("dry")
		end
	end)
	local edge = UI.stroke(w.color, 2, 1)
	edge.Parent = b
	picture(name, b, U(92, 54), U(4, 2))
	local n = text({ Head = true, Text = w.name, Position = U(102, 6), Size = U(150, 22), TextSize = 20, Parent = b })
	local d = text({ Text = w.desc, Position = U(102, 29), Size = U(150, 20), TextSize = 14, TextColor3 = C.dim, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
	local up = UI.button({ AnchorPoint = V2(1, 0.5), Position = U2(1, -7, 0.5, 0), Size = U(104, 44), Color = Color3.fromRGB(44, 58, 82), ZIndex = 3, Parent = b }, function()
		local p = Ctx.profile
		if not p then
			return
		end
		if not owned() then
			if w.price and p.coins >= w.price then
				Ctx.act("Buy", name)
			else
				Sound.play("dry")
				if w.price then
					M.flash(w.price - p.coins)
				end
			end
		elseif p.upg[name] < Config.UpgradeMax then
			if p.coins >= Config.upgradeCost(p.upg[name]) then
				Ctx.act("Upgrade", name)
			else
				Sound.play("dry")
				M.flash(Config.upgradeCost(p.upg[name]) - p.coins)
			end
		end
	end)
	local u1 = text({ Head = true, Position = U(0, 4), Size = U2(1, 0, 0, 18), TextSize = 15, TextXAlignment = Mid, ZIndex = 4, Parent = up })
	local u2 = text({ FontFace = UI.Bold, Position = U(0, 22), Size = U2(1, 0, 0, 16), TextSize = 14, TextXAlignment = Mid, TextColor3 = C.gold, ZIndex = 4, Parent = up })
	cards[name] = { b = b, edge = edge, n = n, d = d, up = up, u1 = u1, u2 = u2, w = w }
end
local flashT = 0
function M.flash(miss)
	flashT = os.clock() + 2.2
	M.coins.Text = "NEED " .. miss .. " MORE SCRAP"
	M.coins.TextColor3 = C.foe
	task.delay(2.3, function()
		if os.clock() > flashT then
			M.refresh()
		end
	end)
end

function M.tab(side)
	for k, q in M.tabs do
		q.list.Visible = (k == 2) == side
		UI.paint(q.b, (k == 2) == side and Color3.fromRGB(62, 86, 124) or C.panel)
	end
end

function M.refresh()
	local p = Ctx.profile
	if not p or not M.lvl then
		return
	end
	M.lvl.Text = "LEVEL " .. p.level
	if os.clock() > flashT then
		M.coins.Text = p.coins .. " SCRAP"
		M.coins.TextColor3 = C.gold
	end
	M.xpF.Size = UDim2.fromScale(math.clamp(p.xp / Config.xpNeed(p.level), 0, 1), 1)
	for name, c in cards do
		local open = Config.owns(p, name)
		local on = p.weapon == name or p.side == name
		c.edge.Transparency = on and 0 or 1
		UI.paint(c.b, on and C.panel:Lerp(c.w.color, 0.16) or C.panel)
		c.n.TextColor3 = open and C.text or C.dim
		c.d.Text = open and on and "Equipped" or (open or c.w.price) and c.w.desc or ("Free at level " .. c.w.level)
		c.d.TextColor3 = on and c.w.color or C.dim
		local lv = p.upg[name]
		c.up.Visible = open or c.w.price ~= nil
		c.u1.TextColor3 = C.text
		if not open then
			local ok = c.w.price ~= nil and p.coins >= c.w.price
			c.u1.Text, c.u2.Text = "BUY", (c.w.price or 0) .. " scrap"
			c.u1.TextColor3 = ok and C.dark or C.text
			c.u2.TextColor3 = ok and C.dark or C.gold
			UI.paint(c.up, ok and C.gold or Color3.fromRGB(34, 44, 62))
		elseif lv >= Config.UpgradeMax then
			c.u1.Text, c.u2.Text = "MAX", "+" .. math.floor(lv * Config.UpgradeStep * 100) .. "% damage"
			c.u2.TextColor3 = C.gold
			UI.paint(c.up, Color3.fromRGB(34, 44, 62))
		else
			local cost = Config.upgradeCost(lv)
			c.u1.Text, c.u2.Text = "UPGRADE " .. (lv + 1), cost .. " scrap"
			local ok = p.coins >= cost
			c.u2.TextColor3 = ok and C.gold or C.dim
			UI.paint(c.up, ok and Color3.fromRGB(62, 86, 124) or Color3.fromRGB(34, 44, 62))
		end
	end
end

local function buildCabin()
	cabin = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = gui })
	-- dunkler Verlauf links, damit die Schrift lesbar bleibt
	new("Frame", { Position = U(-200, -100), Size = U2(0.62, 200, 1, 200), BackgroundColor3 = Color3.fromRGB(8, 12, 20), ZIndex = 0, Parent = cabin }, { new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.6, 0.35), NumberSequenceKeypoint.new(1, 1) }) }) })
	local l = box({ AnchorPoint = V2(0, 0.5), Position = U2(0, 22, 0.5, 0), Size = U(400, 400), Parent = cabin })
	M.name = text({ Head = true, Text = "DROPFALL", Position = U(0, 0), Size = U(300, 46), TextSize = 46, Parent = l })
	M.isle = text({ Head = true, Position = U(0, 48), Size = U(390, 28), TextSize = 25, TextColor3 = C.gold, Parent = l })
	M.threat = text({ Position = U(0, 76), Size = U(390, 20), TextSize = 16, TextColor3 = Color3.fromRGB(206, 218, 234), Parent = l })
	M.modT = text({ RichText = true, FontFace = UI.Bold, Position = U(0, 95), Size = U(390, 20), TextSize = 16, Parent = l })
	M.tabs = {}
	for k, q in { { "MAIN WEAPONS", false }, { "SIDEARMS", true } } do
		local b = UI.button({ Position = U((k - 1) * 188, 120), Size = U(180, 32), Text = q[1], TextSize = 17, Color = C.panel, Parent = l }, function()
			M.tab(q[2])
		end)
		local list = new("ScrollingFrame", { Position = U(0, 158), Size = U(384, 242), BackgroundTransparency = 1, ScrollBarThickness = 5, ScrollBarImageColor3 = C.gold, ScrollBarImageTransparency = 0.2, CanvasSize = U(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, VerticalScrollBarInset = Enum.ScrollBarInset.None, Selectable = false, Parent = l }, {
			new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
			new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }),
		})
		M.tabs[k] = { b = b, list = list }
		for i, n in Config.WeaponOrder do
			if (Config.Weapons[n].side == true) == q[2] then
				card(n, i, list)
			end
		end
	end
	M.tab(false)
	local r = box({ AnchorPoint = V2(1, 0), Position = U2(1, -20, 0, 14), Size = U(260, 60), Parent = cabin })
	M.lvl = UI.shadow(text({ Head = true, Position = U(0, 0), Size = U(190, 24), TextSize = 22, TextXAlignment = Right, Parent = r }))
	M.coins = UI.shadow(text({ FontFace = UI.Bold, Position = U(0, 34), Size = U(190, 20), TextSize = 17, TextXAlignment = Right, TextColor3 = C.gold, Parent = r }), 1.2)
	local xb = new("Frame", { Position = U(70, 26), Size = U(120, 6), BackgroundTransparency = 0.3, Parent = r }, { corner(3) })
	M.xpF = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.me, Parent = xb }, { corner(3) })
	local d = box({ AnchorPoint = V2(1, 1), Position = U2(1, -20, 1, -18), Size = U(250, 96), Parent = cabin })
	M.count = UI.shadow(text({ FontFace = UI.Bold, Size = U(250, 22), TextSize = 17, TextXAlignment = Mid, Parent = d }), 1.3)
	M.go = UI.button({ Position = U(0, 28), Size = U(250, 64), Text = "PLAY", TextSize = 38, TextColor3 = C.dark, Color = C.gold, Parent = d }, function(b)
		Ctx.act("Play")
		b.Text = "LOADING..."
		task.delay(4, function()
			if b.Text == "LOADING..." then
				b.Text = "PLAY" -- falls die Runde gerade zu Ende ging
			end
		end)
	end)
	-- Abstimmung über die nächste Karte
	if #Maps.Order > 1 then
		local h = 26 + #Maps.Order * 38
		local v = new("Frame", { Position = U(0, -h - 6), Size = U(250, h), BackgroundTransparency = 1, Parent = d })
		UI.shadow(text({ FontFace = UI.Bold, Text = "VOTE FOR THE NEXT MAP", Size = U(250, 20), TextSize = 15, TextXAlignment = Mid, Parent = v }), 1.3)
		M.votes = {}
		for i, id in Maps.Order do
			M.votes[id] = UI.button({ Position = U(0, 24 + (i - 1) * 38), Size = U(250, 33), Text = Maps.List[id].name, TextSize = 17, Color = C.panel, BackgroundTransparency = 0.15, Parent = v }, function()
				Ctx.act("Vote", id)
				Ctx.player:SetAttribute("Vote", id)
			end)
		end
	end
end

---------------------------------------------------------------- Ergebnis
local function buildResults()
	results = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 12, 20), BackgroundTransparency = 0.25, Visible = false, Parent = gui })
	local f = box({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = U(800, 408), Parent = results })
	M.rT = text({ Head = true, Size = U(800, 56), TextSize = 54, TextXAlignment = Mid, Parent = f })
	M.rS = text({ RichText = true, FontFace = UI.Bold, Position = U(0, 56), Size = U(800, 26), TextSize = 22, TextXAlignment = Mid, Parent = f })
	local tb = new("Frame", { Position = U(0, 90), Size = U(800, 210), BackgroundTransparency = 1, Parent = f })
	M.sheet = Hud.table(tb, 800, 23, 17)
	M.rL = text({ Head = true, Position = U(0, 308), Size = U(300, 24), TextSize = 20, Parent = f })
	M.rX = text({ Head = true, Position = U(200, 308), Size = U(320, 24), TextSize = 20, TextXAlignment = Right, TextColor3 = C.me, Parent = f })
	local b = new("Frame", { Position = U(0, 334), Size = U(520, 12), BackgroundColor3 = C.panel, Parent = f }, { corner(6) })
	M.rB = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.me, Parent = b }, { corner(6) })
	M.rC = text({ Head = true, Position = U(0, 354), Size = U(520, 26), TextSize = 21, TextColor3 = C.gold, Parent = f })
	M.rU = new("Frame", { Position = U(300, 352), Size = U(220, 54), BackgroundColor3 = C.panel, Visible = false, Parent = f }, { corner(8), UI.stroke(C.gold, 2) })
	M.rN = UI.button({ Position = U(552, 316), Size = U(248, 44), Text = "", TextSize = 21, Color = C.panel, Parent = f }, function() end)
	M.rH = UI.button({ Position = U(552, 366), Size = U(248, 38), Text = "BACK TO HOME", TextSize = 19, Color = Color3.fromRGB(150, 44, 40), Parent = f }, function()
		Ctx.act("Home")
	end)
end
local function count(l, to, t, fmt)
	task.spawn(function()
		local t0 = os.clock()
		while true do
			local k = math.min(1, (os.clock() - t0) / t)
			l.Text = string.format(fmt, math.floor(to * (1 - (1 - k) ^ 3) + 0.5))
			if k >= 1 then
				break
			end
			task.wait()
		end
	end)
end
function M.showResults(r)
	local mine = r.win == r.team
	M.rT.Text = not r.win and "DRAW" or mine and "VICTORY" or "DEFEAT"
	M.rT.TextColor3 = not r.win and C.text or mine and C.gold or C.foe
	M.rS.Text = string.format('<font color="#%s">BLUE  %d</font>   :   <font color="#%s">%d  RED</font>', Ctx.col("Blue"):ToHex(), r.blue, Ctx.col("Red"):ToHex(), r.red)
	Hud.fillTable(M.sheet, r.board)
	M.rL.Text = "LEVEL " .. r.from
	count(M.rX, r.xp, 1, "+%d XP")
	count(M.rC, r.coins, 1.2, "+%d scrap")
	M.rB.Size = UDim2.fromScale(0, 1)
	results.Visible = true
	task.spawn(function()
		task.wait(0.5)
		for lv = r.from, r.level do
			local last = lv == r.level
			UI.tween(M.rB, 0.6, { Size = UDim2.fromScale(last and r.cur / r.need or 1, 1) }, Enum.EasingStyle.Quad)
			task.wait(0.65)
			if not last then
				Sound.play("power")
				M.rB.Size = UDim2.fromScale(0, 1)
				M.rL.Text = "LEVEL " .. lv + 1 .. "  LEVEL UP!"
			end
		end
	end)
	M.rU:ClearAllChildren()
	corner(8).Parent = M.rU
	UI.stroke(C.gold, 2).Parent = M.rU
	local n = r.unlock[1]
	M.rU.Visible = n ~= nil
	if n then
		picture(n, M.rU, U(84, 46), U(4, 4))
		text({ Head = true, Text = "NEW WEAPON", Position = U(94, 6), Size = U(120, 16), TextSize = 14, TextColor3 = C.gold, Parent = M.rU })
		text({ Head = true, Text = Config.Weapons[n].name, Position = U(94, 24), Size = U(122, 24), TextSize = 19, Parent = M.rU })
	end
end

---------------------------------------------------------------- Einstellungen
local KEYS = {
	pc = { { "W A S D", "Move" }, { "Shift", "Sprint" }, { "Space (x2)", "Jump, double jump" }, { "C", "Slide" }, { "Left click", "Shoot" }, { "Right click", "Aim" }, { "R", "Reload" }, { "G", "Grenade" }, { "Q", "Airstrike" }, { "F  1  2", "Swap weapon" }, { "E", "Vehicles: get in, out" }, { "F", "In vehicles: change seat" }, { "M", "Map" }, { "Tab", "Scoreboard" }, { "P", "Settings" } },
	pad = { { "Left stick", "Move, press to sprint" }, { "A (x2)", "Jump, double jump" }, { "B", "Slide" }, { "RT / LT", "Shoot / aim" }, { "X", "Reload, drive" }, { "RB", "Grenade" }, { "LB", "Airstrike" }, { "Y", "Swap weapon" }, { "D-Pad right", "Map" }, { "D-Pad up", "Scoreboard" }, { "D-Pad down", "Settings" } },
	touch = { { "Left thumb", "Move. All the way up = sprint" }, { "Right thumb", "Look around" }, { "FIRE", "Shoot. Drag to turn while shooting" }, { "Auto-fire", "Shoots when you aim at an enemy" }, { "AIM", "Zoom on and off" }, { "JUMP (x2)", "Double jump" }, { "SLIDE", "Dodge under fire" }, { "STRIKE", "Appears when it is charged" }, { "Tap the score", "Scoreboard" }, { "Tap the map", "Big map" } },
}
local keyBox
local function fillKeys()
	keyBox:ClearAllChildren()
	local l = KEYS[Ctx.device()]
	for i, k in l do
		local y = (i - 1) * 23
		text({ Head = true, Text = k[1], Position = U(0, y), Size = U(100, 22), TextSize = 15, TextColor3 = C.gold, Parent = keyBox })
		text({ Text = k[2], Position = U(106, y), Size = U(210, 22), TextSize = 15, Parent = keyBox })
	end
end
local rows = {}
local function buildSettings()
	settings = new("TextButton", { Text = "", AutoButtonColor = false, Modal = true, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 12, 20), BackgroundTransparency = 0.06, Visible = false, ZIndex = 10, Parent = gui })
	local f = box({ AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = U(760, 400), Parent = settings })
	text({ Head = true, Text = "SETTINGS", Size = U(300, 40), TextSize = 36, Parent = f })
	local function send(k, v)
		Ctx.set[k] = v
		Ctx.act("Set", k, v)
	end
	local y = 54
	local function slider(label, key, lo, hi, fmt)
		text({ Text = label, Position = U(0, y), Size = U(260, 24), TextSize = 17, Parent = f })
		local vT = text({ FontFace = UI.Bold, Position = U(300, y), Size = U(60, 24), TextSize = 17, TextXAlignment = Right, Parent = f })
		local bar = new("TextButton", { Text = "", AutoButtonColor = false, Position = U(0, y + 24), Size = U(360, 22), BackgroundTransparency = 1, Parent = f })
		local tr = new("Frame", { AnchorPoint = V2(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = U2(1, 0, 0, 8), BackgroundColor3 = C.panel, Parent = bar }, { corner(4) })
		local fi = new("Frame", { Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = C.me, Parent = tr }, { corner(4) })
		local kn = new("Frame", { AnchorPoint = V2(0.5, 0.5), Size = U(20, 20), BackgroundColor3 = C.text, Parent = tr }, { corner(10) })
		local drag = false
		local function show()
			local k = (Ctx.set[key] - lo) / (hi - lo)
			fi.Size = UDim2.fromScale(k, 1)
			kn.Position = UDim2.fromScale(k, 0.5)
			vT.Text = string.format(fmt, Ctx.set[key] * (fmt:find("%%%%") and 100 or 1))
		end
		local function at(p)
			local k = math.clamp((p.X - tr.AbsolutePosition.X) / tr.AbsoluteSize.X, 0, 1)
			Ctx.set[key] = math.floor((lo + (hi - lo) * k) * 20 + 0.5) / 20
			show()
		end
		bar.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				drag = true
				at(i.Position)
			end
		end)
		UIS.InputChanged:Connect(function(i)
			if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				at(i.Position)
			end
		end)
		UIS.InputEnded:Connect(function(i)
			if drag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
				drag = false
				send(key, Ctx.set[key])
			end
		end)
		-- Gamepad: links und rechts verschieben den Regler
		bar.NextSelectionLeft, bar.NextSelectionRight = bar, bar
		UIS.InputBegan:Connect(function(i)
			local s = i.KeyCode == Enum.KeyCode.DPadLeft and -1 or i.KeyCode == Enum.KeyCode.DPadRight and 1
			if s and settings.Visible and GuiService.SelectedObject == bar then
				send(key, math.clamp(math.floor((Ctx.set[key] + s * (hi - lo) / 10) * 20 + 0.5) / 20, lo, hi))
				show()
			end
		end)
		table.insert(rows, show)
		y += 54
	end
	local function toggle(label, key)
		text({ Text = label, Position = U(0, y), Size = U(280, 34), TextSize = 17, Parent = f })
		local b
		local function show()
			b.Text = Ctx.set[key] and "ON" or "OFF"
			UI.paint(b, Ctx.set[key] and Color3.fromRGB(38, 128, 80) or C.panel)
		end
		b = UI.button({ Position = U(290, y + 1), Size = U(70, 32), TextSize = 17, Parent = f }, function()
			send(key, not Ctx.set[key])
			show()
		end)
		table.insert(rows, show)
		y += 40
	end
	slider("Sensitivity", "sens", 0.1, 3, "%.2f")
	slider("Sensitivity while aiming", "aimSens", 0.1, 3, "%.2f")
	slider("Screen shake", "shake", 0, 1, "%d%%")
	slider("Music", "music", 0, 1, "%d%%")
	toggle("Auto-fire on phones", "auto")
	toggle("Aim assist (phone, gamepad)", "assist")
	toggle("Full effects", "fx")
	text({ Head = true, Text = "CONTROLS", Position = U(420, 8), Size = U(200, 28), TextSize = 24, Parent = f })
	keyBox = new("Frame", { Position = U(420, 50), Size = U(330, 310), BackgroundTransparency = 1, Parent = f })
	settings.Selectable = false
	settings.SelectionGroup = true
	for _, d in { "Up", "Down", "Left", "Right" } do
		settings["SelectionBehavior" .. d] = Enum.SelectionBehavior.Stop
	end
	-- Zurück in die Kabine: erst beim zweiten Druck, damit es nie aus Versehen passiert
	local askT = 0
	M.home = UI.button({ Position = U(420, 352), Size = U(180, 46), Text = "BACK TO HOME", TextSize = 21, Color = Color3.fromRGB(150, 44, 40), Parent = f }, function(b)
		if os.clock() > askT then
			askT = os.clock() + 3
			b.Text = "LEAVE? TAP AGAIN"
			task.delay(3.05, function()
				if os.clock() > askT then
					b.Text = "BACK TO HOME"
				end
			end)
			return
		end
		askT = 0
		b.Text = "BACK TO HOME"
		Ctx.act("Home")
		M.toggleSettings(false)
	end)
	M.back = UI.button({ Position = U(612, 352), Size = U(148, 46), Text = "RESUME", TextSize = 24, TextColor3 = C.dark, Color = C.gold, Parent = f }, function()
		M.toggleSettings(false)
	end)
end
function M.toggleSettings(on)
	if on == nil then
		on = not settings.Visible
	end
	settings.Visible = on
	local m = Ctx.mode
	M.home.Visible = m == "play" or m == "drive" or m == "dead" or m == "fall" or m == "deploy"
	Ctx.menu = on
	if on then
		fillKeys()
		for _, s in rows do
			s()
		end
	end
end

function M.build()
	gui = UI.gui("Menus", 8)
	buildCabin()
	buildResults()
	Deploy.build(gui, box, picture)
	buildSettings()
	local g = box({ AnchorPoint = V2(1, 0), Position = U2(1, -20, 0, 14), Size = U(44, 44), ZIndex = 5, Parent = gui })
	gear = UI.button({ Size = U(44, 44), Text = "II", TextSize = 20, BackgroundTransparency = 0.25, Parent = g }, function()
		M.toggleSettings()
	end)
	M.rescale()
	Ctx.cam:GetPropertyChangedSignal("ViewportSize"):Connect(M.rescale)
	UIS:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		M.rescale()
		if settings.Visible then
			fillKeys()
		end
	end)
end

-- Gamepad: in jedem Menü ist sofort der wichtigste Knopf ausgewählt
local focused
local function focus()
	local want = nil
	if UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		want = settings.Visible and M.back or results.Visible and M.rH or Deploy.page.Visible and Deploy.go_ or cabin.Visible and M.go or nil
	end
	local sel = GuiService.SelectedObject
	if want ~= focused or (want and not sel) then
		focused = want
		if want or (sel and sel:IsDescendantOf(gui)) then
			GuiService.SelectedObject = want
		end
	end
end

function M.open()
	return settings.Visible or results.Visible or cabin.Visible or Deploy.page.Visible
end

function M.step()
	focus()
	Deploy.step()
	local mode = Ctx.mode
	local on = mode == "cabin" and Ctx.profile ~= nil
	if cabin.Visible ~= on then
		cabin.Visible = on
		if on then
			M.go.Text = "PLAY"
			M.refresh()
		end
	end
	if mode ~= "results" and results.Visible then
		results.Visible = false
	end
	gear.Visible = not settings.Visible and mode ~= "results" and mode ~= "load" and not Ctx.hideUI
	if on then
		local fight = State:GetAttribute("Phase") == "Fight"
		M.isle.Text = Maps.map.name
		M.threat.Text = "Blue against Red. Take the points A, B and C and hold them"
		M.modT.Text = string.format('<font color="#%s">BLUE %d</font>  :  <font color="#%s">%d RED</font>', Ctx.col("Blue"):Lerp(Color3.new(1, 1, 1), 0.2):ToHex(), State:GetAttribute("Blue") or 0, Ctx.col("Red"):Lerp(Color3.new(1, 1, 1), 0.2):ToHex(), State:GetAttribute("Red") or 0)
		M.count.Text = fight and "Match is running, jump in" or "Next match starts in a moment"
		for id, b in M.votes or {} do
			local n = 0
			for _, p in game:GetService("Players"):GetPlayers() do
				n += p:GetAttribute("Vote") == id and 1 or 0
			end
			b.Text = Maps.List[id].name .. (n > 0 and "   " .. n or "")
			UI.paint(b, Ctx.player:GetAttribute("Vote") == id and Color3.fromRGB(62, 86, 124) or C.panel)
		end
	elseif results.Visible then
		local l = math.max(0, math.ceil((State:GetAttribute("Until") or 0) - workspace:GetServerTimeNow()))
		M.rN.Text = "NEXT MATCH IN " .. l
	end
end
return M
