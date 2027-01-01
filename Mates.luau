-- Mitspieler: Waffe in der Hand, Name und Leben über dem Kopf, Schüsse der anderen, Schubdüsen im Fall.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local FX = require(script.Parent.FX)
local Sound = require(script.Parent.Sound)
local UI = require(script.Parent.UI)
local Config = require(ReplicatedStorage.Shared.Config)
local C = Config.Colors
local V3, CF = Vector3.new, CFrame.new
local M = { list = {} }
-- { Griff, Vorderhand, Abstand der Mündung, Größe }
local HOLD = {
	Rifle = { V3(0, -0.13, 0.62), V3(-0.02, -0.1, -0.42), 1.58, 1.32 },
	Shotgun = { V3(0, -0.2, 0.9), V3(-0.02, 0.02, -0.95), 1.77, 1.01 },
	Marksman = { V3(0, -0.38, 0.68), V3(-0.02, -0.15, -0.5), 2.03, 1.08 },
	SMG = { V3(0, 0, 0.28), V3(-0.02, 0.24, -0.45), 1.23, 1.43 },
	Burst = { V3(0, -0.02, 0.68), V3(-0.02, 0.2, -0.5), 1.59, 1.16 },
	AutoShotgun = { V3(0, -0.08, 0.68), V3(-0.02, -0.04, -0.75), 1.75, 0.99 },
	LMG = { V3(0, -0.04, 0.28), V3(-0.02, 0.08, -0.24), 1.63, 2.15 },
	Beam = { V3(0, -0.12, 0.38), V3(-0.02, 0.14, -0.4), 1.44, 1.49 },
	Cannon = { V3(0, -0.35, 0.88), V3(-0.05, 0.06, -0.5), 1.48, 1.04 },
	Magnum = { V3(0, -0.25, 0.52), V3(-0.07, -0.33, 0.48), 0.77, 0.94 },
	Wasp = { V3(0, -0.05, 0.62), V3(-0.06, -0.25, 0.18), 0.89, 0.97 },
	Pistol = { V3(0, -0.2, 0.38), V3(-0.07, -0.28, 0.35), 0.64, 1.10 },
}

-- Ausrüstung in Teamfarbe: Weste und (bei Bots) Helm, damit man sofort sieht, wer zu wem gehört
local function wear(c, name, limb, size, off, col)
	local src = Ctx.Models:FindFirstChild(name)
	if not src or not limb then
		return
	end
	for _, d in src:GetDescendants() do
		if d:IsA("BasePart") then
			local x = d:Clone()
			x.Name = "Gear"
			x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch, x.Massless = false, false, false, false, true
			x.Size = V3(limb.Size.X * size.X, limb.Size.Y * size.Y, limb.Size.Z * size.Z)
			x.Color = col
			local sa = x:FindFirstChildOfClass("SurfaceAppearance")
			if sa then
				sa.Color = col
			end
			x.CFrame = limb.CFrame * CF(0, limb.Size.Y * off, 0)
			-- feste Verbindung mit eigenem Versatz: bleibt auch beim Versetzen der ganzen Figur am Körper
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = limb, x, CF(0, limb.Size.Y * off, 0)
			w.Parent = x
			x.Parent = c
			return
		end
	end
end
function M.uniform(c, team, helmet)
	for _, d in c:GetChildren() do
		if d.Name == "Gear" then
			d:Destroy()
		end
	end
	local col = Ctx.col(team)
	wear(c, "Vest", c:FindFirstChild("UpperTorso"), V3(1.12, 1.04, 1.42), 0, col:Lerp(Color3.new(0.1, 0.1, 0.12), 0.25))
	if helmet then
		for _, a in c:GetChildren() do
			if a:IsA("Accessory") and (a.AccessoryType == Enum.AccessoryType.Hat or a.AccessoryType == Enum.AccessoryType.Hair) then
				a:Destroy()
			end
		end
		wear(c, "Helmet", c:FindFirstChild("Head"), V3(1.16, 0.8, 1.2), 0.24, col:Lerp(Color3.new(0.1, 0.1, 0.12), 0.35))
	end
end
-- Marke für Kameraden (Raute in Teamfarbe) und Lebensbalken. Namen werden bewusst nicht angezeigt.
function M.nameTag(adornee, parent)
	local g = UI.new("BillboardGui", { Size = UDim2.fromOffset(70, 30), StudsOffsetWorldSpace = V3(0, 2.7, 0), LightInfluence = 0, Adornee = adornee, Parent = parent })
	local t = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(8, 8), Rotation = 45, Parent = g }, { UI.stroke(Color3.fromRGB(8, 10, 16), 1.5, 0.35) })
	local b = UI.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 21), Size = UDim2.fromOffset(60, 5), BackgroundTransparency = 0.3, Parent = g }, { UI.corner(3) })
	return g, t, UI.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.good, Parent = b }, { UI.corner(3) })
end

local function drop(p)
	local e = M.list[p]
	if e then
		M.list[p] = nil
		for _, x in { e.gun, e.tag, e.ik1, e.ik2, e.flame } do
			if x then
				x:Destroy()
			end
		end
	end
end
local function ik(hum, side, target)
	local c = hum.Parent
	local a, h = c:FindFirstChild(side .. "UpperArm"), c:FindFirstChild(side .. "Hand")
	if not a or not h then
		return nil
	end
	local k = Instance.new("IKControl")
	k.Type, k.ChainRoot, k.EndEffector, k.Target, k.SmoothTime, k.Priority = Enum.IKControlType.Position, a, h, target, 0, 5
	k.Parent = hum
	return k
end
local function arm(p, e, name)
	e.name = name
	for _, x in { e.gun, e.ik1, e.ik2 } do
		x:Destroy()
	end
	e.ik1, e.ik2 = nil, nil
	local m = Ctx.Models[name]:Clone()
	local h = HOLD[name]
	m:ScaleTo(h[4])
	-- der Griff liegt bei jeder Waffe an derselben Stelle vor der Schulter
	local shift = 0.46 - h[1].Z * h[4]
	e.tip = CF(0, 0.3, shift - h[3])
	local pv = m:GetPivot()
	e.parts = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
			table.insert(e.parts, { p = d, o = CF(0, 0, shift) * pv:ToObjectSpace(d.CFrame) })
		end
	end
	m.Parent = FX.folder
	e.gun = m
	local base = e.parts[1].p
	local function at(v)
		local a = Instance.new("Attachment")
		a.Parent = base
		a.WorldPosition = pv:PointToWorldSpace(v * h[4])
		return a
	end
	e.ik1, e.ik2 = ik(e.hum, "Right", at(h[1])), ik(e.hum, "Left", at(h[2]))
end
M.arm, M.HOLD = arm, HOLD
local function make(p, c, root, hum)
	drop(p)
	local e = { c = c, root = root, hum = hum }
	M.list[p] = e
	local head = c:FindFirstChild("Head")
	if p ~= Ctx.player and head then
		e.tag, e.tagT, e.fill = M.nameTag(head, Ctx.player.PlayerGui)
		e.fill.Parent.Visible = false
	end
	local a = Instance.new("Attachment")
	a.Position = V3(0, -2.6, 0)
	a.Parent = root
	e.jet = FX.emitter(a, { Texture = "rbxasset://textures/particles/fire_main.dds", Lifetime = NumberRange.new(0.2, 0.4), Speed = NumberRange.new(20, 32), Rate = 50, Size = FX.seq({ 0, 1.8 }, { 1, 0.2 }), LightEmission = 1, EmissionDirection = Enum.NormalId.Bottom, SpreadAngle = Vector2.new(12, 12), Color = ColorSequence.new(Color3.fromRGB(150, 230, 255), Color3.fromRGB(255, 150, 60)) })
	e.flame = a
	return e
end

function M.shot(uid, name, to)
	local p = Players:GetPlayerByUserId(uid)
	local e = p and M.list[p]
	local w = Config.Weapons[name]
	if p and Config.Mounted[name] then
		M.carShot(p:GetAttribute("Car"), name, to)
		return
	end
	if not e or not w or not e.muz then
		return
	end
	FX.tracer(e.muz, to, w.color, 0.1)
	FX.impact(e.muz, (to - e.muz).Unit, w.color, nil, 3)
	FX.impact(to, V3(0, 1, 0), w.color, nil, 4)
	Sound.at(name, e.muz, 0.8)
end

function M.step()
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local root = c and c:FindFirstChild("HumanoidRootPart")
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local e = M.list[p]
		if not root or not hum then
			if e then
				drop(p)
			end
			continue
		end
		if not e or e.c ~= c then
			e = make(p, c, root, hum)
		end
		local me = p == Ctx.player and not Ctx.selfie
		local cab = Ctx.mode == "cabin"
		-- eigene Figur ist nur in der Kabine zu sehen
		local w = p:GetAttribute("Where")
		local see = me and cab or not me and not p:GetAttribute("Dead") and (w == "ground" or w == "fall" or w == "vehicle" and not M.covered(p) or cab)
		local team = p:GetAttribute("Team")
		if team and e.team ~= team .. Ctx.team() then
			e.team = team .. Ctx.team()
			M.uniform(c, team, false)
			if e.tag then
				local foe = team ~= Ctx.team()
				e.tag.AlwaysOnTop, e.tag.MaxDistance = not foe, 600
				e.tagT.Visible, e.tagT.BackgroundColor3 = not foe, Ctx.col(team):Lerp(Color3.new(1, 1, 1), 0.15)
				e.fill.BackgroundColor3 = Ctx.col(team)
			end
		end
		local name = (cab and p:GetAttribute("Weapon")) or p:GetAttribute("Held") or p:GetAttribute("Weapon") or "Rifle"
		if see and e.name ~= name and Ctx.Models:FindFirstChild(name) then
			arm(p, e, name)
		end
		if e.see ~= see then
			e.see, e.car = see, nil
			if e.gun then
				e.gun.Parent = see and FX.folder or nil
			end
			for _, k in { e.ik1, e.ik2 } do
				k.Enabled = see
			end
			if not me then
				for _, d in c:GetDescendants() do
					if d:IsA("BasePart") then
						d.LocalTransparencyModifier = see and 0 or 1
					end
				end
				if e.tag then
					e.tag.Enabled = see
				end
			end
		end
		if e.gun and see then
			local car = w == "vehicle"
			if e.car ~= car then
				e.car = car
				e.gun.Parent = not car and FX.folder or nil
				for _, k in { e.ik1, e.ik2 } do
					k.Enabled = not car
				end
			end
		end
		if see and e.gun and not e.car then
			local pitch = me and -0.12 or p:GetAttribute("Pitch") or 0
			local low = cab and CF(0.35, 0.5, -1.25) * CFrame.Angles(-0.25, 0.55, 0) or CF(0.55, 0.78, -1.25) * CFrame.Angles(pitch, 0, 0)
			local g = root.CFrame * low
			local ps, cs = {}, {}
			for i, q in e.parts do
				ps[i], cs[i] = q.p, g * q.o
			end
			workspace:BulkMoveTo(ps, cs, Enum.BulkMoveMode.FireCFrameChanged)
			e.muz = (g * e.tip).Position
		end
		if e.fill then
			e.fill.Size = UDim2.fromScale(math.clamp((p:GetAttribute("HP") or 100) / Config.Player.health, 0, 1), 1)
		end
		e.jet.Enabled = not me and p:GetAttribute("Where") == "fall" and see and root.AssemblyLinearVelocity.Y > -90
	end
	for p in M.list do
		if not p.Parent then
			drop(p)
		end
	end
end
return M
