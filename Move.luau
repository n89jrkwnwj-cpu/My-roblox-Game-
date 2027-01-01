-- Bewegung und Kamera: Sprint, Rutschen, Doppelsprung, freier Fall, Ich-Sicht mit weichem Wackeln.
local UIS = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ctx = require(script.Parent.Ctx)
local Input = require(script.Parent.Input)
local FX = require(script.Parent.FX)
local Sound = require(script.Parent.Sound)
local Config = require(ReplicatedStorage.Shared.Config)
local P = Config.Player
local V3, CF = Vector3.new, CFrame.new
local M = {
	yaw = 0, pitch = 0, recoil = Vector2.zero, kick = Vector2.zero, eye = 2.3, bob = 0, bobAmt = 0, air = false, sprinting = false, sliding = false, ads = 0, adsFov = 60,
	land = 0, roll = 0, fov = 75, speed = 0, vel = V3(), drag = 1, cutscene = nil,
}
local jumps, slideT, slideCool, slideDir, coyote = 0, 0, 0, V3(), 0
local stepAcc = 0
local char, hum, root, align

local function hide()
	if not char then
		return
	end
	local v = (Ctx.mode == "play" or Ctx.mode == "fall" or Ctx.mode == "dead") and 1 or 0
	if Ctx.mode == "drive" and Ctx.hidden then
		v = 1 -- im Inneren des Fahrzeugs
	end
	if M.showBody then
		v = 0
	end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = v
		elseif d:IsA("Decal") then
			d.Transparency = v
		end
	end
end
M.hide = hide

function M.bind(c)
	char = c
	hum = c:WaitForChild("Humanoid")
	root = c:WaitForChild("HumanoidRootPart")
	hum.AutoRotate = false
	hum.MaxSlopeAngle = 56
	hum.UseJumpPower = true
	hum.JumpPower = P.jump
	hum.CameraOffset = V3()
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	local a = Instance.new("Attachment")
	a.Name = "Turn"
	a.Parent = root
	align = Instance.new("AlignOrientation")
	align.Mode, align.Attachment0, align.RigidityEnabled = Enum.OrientationAlignmentMode.OneAttachment, a, false
	align.Responsiveness, align.MaxTorque = 60, 1e6
	align.CFrame = root.CFrame.Rotation
	align.Parent = root
	M.align = align
	task.delay(0.2, hide)
	c.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			task.defer(hide)
		end
	end)
end

function M.jump()
	if not hum or Ctx.mode ~= "play" then
		return
	end
	if not M.air or os.clock() - coyote < 0.12 then
		coyote = 0
		jumps = 1
		M.stopSlide()
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		root.AssemblyLinearVelocity = V3(root.AssemblyLinearVelocity.X, P.jump, root.AssemblyLinearVelocity.Z)
		Sound.play("step", 2, 0.8)
		Ctx.fire("jumped", 1)
	elseif jumps < 2 and Ctx.mode == "play" then
		jumps = 2
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = V3(v.X, P.airJump, v.Z)
		Sound.play("whoosh", 0.8, 1.6)
		FX.impact(root.Position - V3(0, 3, 0), V3(0, -1, 0), Config.Colors.me, Color3.fromRGB(220, 230, 240), 10)
		Ctx.fire("jumped", 2)
	end
end

function M.slide()
	if not hum or Ctx.mode ~= "play" or M.air or M.sliding or os.clock() < slideCool or Input.move.Magnitude < 0.2 then
		return
	end
	M.sliding = true
	slideT = os.clock()
	local d = CFrame.Angles(0, M.yaw, 0):VectorToWorldSpace(V3(Input.move.X, 0, -Input.move.Y))
	slideDir = d.Unit
	Sound.play("slide")
	Ctx.fire("slid")
end
function M.stopSlide()
	if M.sliding then
		M.sliding = false
		slideCool = os.clock() + P.slideCool
	end
end

function M.push(v)
	if root then
		root.AssemblyLinearVelocity = v
	end
end

-- Blick auf einen Punkt richten (Anfang einer Runde)
function M.face(p)
	if root then
		local d = p - (root.Position + V3(0, 2, 0))
		M.yaw = math.atan2(-d.X, -d.Z)
		M.pitch = math.clamp(math.atan2(d.Y, V3(d.X, 0, d.Z).Magnitude), -1.3, 1.3)
	end
end

-- vor der Kamera: Eingaben in Bewegung umsetzen
function M.control(dt)
	Input.ads = M.ads
	local look = Input.read(dt)
	M.turned = look.Magnitude
	local free = Ctx.mode == "play" or Ctx.mode == "drive" or Ctx.mode == "fall" or Ctx.mode == "dead"
	if free and not Ctx.menu then
		local slow = 1
		if M.ads > 0 then
			slow = 1 + (M.fov / 75 * 0.95 - 1) * M.ads
		end
		look *= slow * M.drag
		M.yaw = (M.yaw - look.X) % (math.pi * 2)
		M.pitch = math.clamp(M.pitch - look.Y, -1.45, 1.45)
	end
	if not root or not root.Parent or root.Anchored then
		return
	end
	if Ctx.mode == "drive" then
		-- im Wagen steuert Car.luau, die Figur hängt am Sitz
		M.speed, M.sprinting, M.sliding, M.air = 0, false, false, false
		return
	end
	local mv = (free and Ctx.mode ~= "dead" and not Ctx.menu) and Input.move or Vector2.zero
	local dir = CFrame.Angles(0, M.yaw, 0):VectorToWorldSpace(V3(mv.X, 0, -mv.Y))
	if Ctx.mode == "cabin" then
		align.CFrame = CFrame.Angles(0, 0, 0)
	else
		align.CFrame = CFrame.Angles(0, M.yaw, 0)
	end
	local v = root.AssemblyLinearVelocity
	M.vel = v
	M.speed = V3(v.X, 0, v.Z).Magnitude
	if Ctx.mode == "fall" then
		M.fall(dt, dir)
		return
	end
	local air = hum.FloorMaterial == Enum.Material.Air
	if air and not M.air then
		-- nach einem Sprung gilt die Gnadenfrist nicht, sonst wären drei Sprünge möglich
		coyote = jumps > 0 and 0 or os.clock()
		M.airV = 0
	elseif not air and M.air then
		jumps = 0
		local hard = math.clamp(-(M.airV or 0) / 70, 0, 1)
		M.land = math.max(M.land, hard * 0.9)
		if hard > 0.25 then
			Sound.play("thud", hard * 0.6, 1.4)
		end
	end
	M.air = air
	if air then
		M.airV = math.min(M.airV or 0, v.Y)
	end
	local touch = Ctx.device() == "touch"
	local fwd = mv.Y > 0.5
	-- am Handy: Knüppel ganz nach vorn = Sprint
	local want = fwd and (Input.sprint or (touch and mv.Magnitude > 0.93 and mv.Y > 0.8)) and not Input.aim and not Ctx.shooting
	M.sprinting = want and not M.sliding
	local speed = M.sprinting and P.sprint or P.walk
	speed += (P.ads - speed) * M.ads
	if M.sliding then
		local k = (os.clock() - slideT) / P.slideTime
		if k >= 1 or air then
			M.stopSlide()
		else
			speed = P.slide + (P.walk - P.slide) * k * k
			dir = slideDir
		end
	end
	hum.WalkSpeed = speed
	hum:Move(dir, false)
	-- Schritte
	if not air and not M.sliding and M.speed > 4 then
		stepAcc += M.speed * dt
		if stepAcc > (M.sprinting and 11.5 or 9) then
			stepAcc = 0
			Sound.play("step", M.sprinting and 1.3 or 0.9)
		end
	end
end

---------------------------------------------------------------- freier Fall
M.fallV, M.brake = 0, 0
function M.fallStart()
	M.fallV = 30
	M.brake = 0
	M.rest = 0
	M.pitch = -0.75
end
function M.fall(dt, dir)
	local goal = Ctx.player:GetAttribute("Goal") or V3(0, 7, 260)
	local g = Ctx.ground(root.Position, 1, 900)
	local h = root.Position.Y - (g and g.Y or 0) - 3
	M.height = h
	local flat = V3(goal.X - root.Position.X, 0, goal.Z - root.Position.Z)
	-- Rückenwind: man kommt immer am Ziel an, kann aber selbst steuern
	local t = math.max(0.5, (h - 40) / 112)
	local want = flat / t
	local top = h > 62 and 185 or 95
	if want.Magnitude > top then
		want = want.Unit * top
	end
	want += dir * (h > 40 and 34 or 14)
	local vy
	if h > 62 then
		M.fallV = math.min(125, M.fallV + 95 * dt)
		vy = -M.fallV
		M.brake, M.hover = 0, 0
	else
		if M.brake == 0 then
			Sound.play("whoosh", 1.6, 0.7)
			FX.shake(0.5)
		end
		M.brake = math.min(1, M.brake + dt * 3)
		M.fallV = math.max(17, M.fallV - 230 * dt)
		vy = -M.fallV
		-- noch nicht über dem Landeplatz: schweben statt ins Meer fallen
		M.hover = (M.hover or 0) + dt
		if flat.Magnitude > 9 and h < 34 and M.hover < 3.5 then
			vy = -2
		end
	end
	local v = root.AssemblyLinearVelocity
	local hv = V3(v.X, 0, v.Z):Lerp(want, math.min(1, dt * 3))
	root.AssemblyLinearVelocity = V3(hv.X, vy, hv.Z)
	hum:Move(V3(), false)
	-- hängt die Figur mit der Kante auf Säcken oder einer Mauer, trifft der Messstrahl daneben: Stillstand zählt als Landung
	M.rest = vy < -8 and M.brake >= 1 and v.Y > -2 and (M.rest or 0) + dt or 0
	if h < 1.6 or M.rest > 0.25 then
		root.AssemblyLinearVelocity = V3(hv.X * 0.3, -8, hv.Z * 0.3)
		M.land = 1.5
		M.air = false
		FX.shake(1.1)
		Sound.play("thud", 1.5, 0.75)
		local p = root.Position - V3(0, 2.6, 0)
		for i = 1, 8 do
			local a = i / 8 * math.pi * 2
			FX.impact(p + V3(math.cos(a), 0, math.sin(a)) * 2, V3(math.cos(a), 0.35, math.sin(a)), Config.Colors.gold, Color3.fromRGB(226, 204, 158), 2)
		end
		Ctx.fire("landed")
	end
end

---------------------------------------------------------------- Kamera
local eyeY
function M.addRecoil(p, y)
	M.kick += Vector2.new(y, p)
end
function M.camera(dt)
	local cam = Ctx.cam
	-- Rückstoß: schnell hoch, weich zurück
	M.recoil += (M.kick - M.recoil) * math.min(1, dt * 26)
	M.kick *= math.max(0, 1 - dt * 7.5)
	M.land = math.max(0, M.land - dt * 3.2)
	local want = 75
	if Ctx.mode == "fall" then
		want = 92 - 10 * M.brake
	elseif M.sprinting or M.sliding then
		want = 80
	end
	want += (M.adsFov - want) * M.ads
	M.fov += (want - M.fov) * math.min(1, dt * (M.ads > 0 and 18 or 9))
	if M.cutscene then
		local cf, fov = M.cutscene(dt)
		if cf then
			local s = FX.shakeV * FX.shakeV * Ctx.set.shake * 0.02
			local t = os.clock() * 24
			cam.CFrame = cf * CFrame.Angles(math.noise(t, 1) * s, math.noise(t, 7) * s, math.noise(t, 13) * s)
			cam.FieldOfView = fov or 60
			return
		end
	end
	cam.FieldOfView = M.fov
	if not root or not root.Parent then
		return
	end
	local target = M.sliding and 0.5 or 2.3
	M.eye += (target - M.eye) * math.min(1, dt * 13)
	local pos = root.Position
	-- Treppen und Kanten glätten
	eyeY = eyeY or pos.Y
	if M.air or Ctx.mode == "fall" or math.abs(pos.Y - eyeY) > 4 then
		eyeY = pos.Y
	else
		eyeY += (pos.Y - eyeY) * math.min(1, dt * 20)
	end
	local moving = (not M.air and not M.sliding and Ctx.mode == "play") and math.clamp(M.speed / P.sprint, 0, 1) or 0
	M.bobAmt += (moving - M.bobAmt) * math.min(1, dt * 8)
	M.bob += dt * (M.sprinting and 13.5 or 10.5)
	local b = M.bobAmt * (1 - 0.8 * M.ads) * math.min(1, Ctx.set.shake)
	local bx, by = math.sin(M.bob * 0.5) * 0.11 * b, math.abs(math.cos(M.bob * 0.5)) * 0.13 * b
	local dip = -math.sin(math.min(1, M.land) * math.pi * 0.5) * 0.9 * math.min(1, M.land)
	local s = FX.shakeV * FX.shakeV * Ctx.set.shake * 0.045
	local t = os.clock() * 22
	local side = Input.move.X
	M.roll += ((M.sliding and 0.055 or -side * 0.014 * (1 - M.ads)) - M.roll) * math.min(1, dt * 8)
	if Ctx.mode == "fall" then
		s += 0.006 * math.min(1, Ctx.set.shake) * (1 - M.brake * 0.4)
	end
	local rot = CFrame.Angles(0, M.yaw + M.recoil.X, 0) * CFrame.Angles(math.clamp(M.pitch + M.recoil.Y, -1.5, 1.5), 0, 0)
	cam.CFrame = CF(pos.X, eyeY + M.eye + by + dip, pos.Z) * rot * CF(bx, 0, 0) * CFrame.Angles(math.noise(t, 1.3) * s, math.noise(t, 7.7) * s, M.roll + math.noise(t, 13.1) * s)
	cam.Focus = cam.CFrame * CF(0, 0, -10)
end

function M.mouse()
	local lock = (Ctx.mode == "play" or Ctx.mode == "drive" or Ctx.mode == "fall" or Ctx.mode == "dead") and not Ctx.menu and Ctx.device() ~= "touch"
	UIS.MouseBehavior = lock and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
	UIS.MouseIconEnabled = not lock
end
return M
