-- Ton über die neue Audio-API: ein Topf mit Abspielern, 3D-Töne laufen über feste Punkte in der Welt.
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local Ctx = require(script.Parent.Ctx)
local S = {}

-- { ids, Lautstärke, Tempo-Streuung, Start, Dauer (nil = ganz), Tempo }
local DEF = {
	Rifle = { { 9116225257 }, 0.5, 0.05, 0, 0.35, 1.25 }, RifleLow = { { 9118174272 }, 0.36, 0.05, 0, 0.45, 1.15 },
	Shotgun = { { 9118173988 }, 0.85, 0.05, 0, 1.1, 0.8 }, ShotgunHi = { { 9116226663 }, 0.4, 0.05, 0, 0.6, 0.7 },
	Marksman = { { 9118174539 }, 0.85, 0.04, 0, 1.4, 0.75 }, MarksmanHi = { { 9116225555 }, 0.55, 0.03, 0, 1, 0.65 },
	Pistol = { { 9116225555 }, 0.45, 0.06, 0, 0.35, 1.5 }, PistolLow = { { 9117402631 }, 0.35, 0.05, 0, 0.5, 1.2 },
	SMG = { { 9116225555 }, 0.4, 0.06, 0, 0.25, 1.75 }, SMGLow = { { 9118174272 }, 0.26, 0.06, 0, 0.3, 1.5 },
	Burst = { { 9116225257 }, 0.5, 0.04, 0, 0.32, 1.45 }, BurstLow = { { 9117402631 }, 0.36, 0.05, 0, 0.4, 0.95 },
	AutoShotgun = { { 9118173988 }, 0.75, 0.06, 0, 0.7, 1 }, AutoShotgunHi = { { 9116226663 }, 0.35, 0.05, 0, 0.45, 0.85 },
	LMG = { { 9116225257 }, 0.58, 0.06, 0, 0.45, 0.95 }, LMGLow = { { 9118174272 }, 0.46, 0.05, 0, 0.5, 0.85 },
	Beam = { { 9116226663 }, 0.3, 0.03, 0, 0.2, 2 }, BeamLow = { { 9114237705 }, 0.2, 0.05, 0, 0.2, 1.9 },
	Cannon = { { 9118174539 }, 0.8, 0.04, 0, 1.2, 0.55 }, CannonLow = { { 9118173988 }, 0.5, 0.04, 0, 0.9, 0.6 },
	Magnum = { { 9118174539 }, 0.7, 0.05, 0, 0.8, 1.1 }, MagnumLow = { { 9117402631 }, 0.5, 0.05, 0, 0.6, 0.8 },
	Wasp = { { 9116225555 }, 0.4, 0.06, 0, 0.22, 2 }, WaspLow = { { 9117402631 }, 0.24, 0.05, 0, 0.25, 1.7 },
	howitzer = { { 9114840880 }, 1, 0.03, 0, 2.4, 1 },
	foe = { { 9116226663 }, 0.4, 0.08, 0, 0.5, 0.95 }, heavy = { { 9116225257 }, 0.6, 0.06, 0, 0.5, 0.7 }, rail = { { 1841352055 }, 0.9, 0.03, 0, 1.2, 0.8 },
	mag = { { 9113104176 }, 0.7, 0.04, 0, nil, 1 }, dry = { { 9114706610 }, 0.6, 0.04 }, swap = { { 9117028601 }, 0.6, 0.05 },
	hit = { { 9116673678, 9118269934 }, 0.28, 0.08, 0, 0.18, 1.8 }, crit = { { 9126073001 }, 0.32, 0.04, 0, 0.3, 1.9 }, kill = { { 9126073318 }, 0.5, 0.03, 0, 0.6, 1.25 },
	boom = { { 1843024924 }, 0.95, 0.08, 0, 3.4, 1.15 }, break_ = { { 9125672726 }, 0.6, 0.1, 0, 0.9, 1 }, spark = { { 9114237705 }, 0.4, 0.1, 0, 0.6, 1.2 },
	thud = { { 9113524447, 9116488211 }, 0.8, 0.06 }, step = { { 9116999817 }, 0.14, 0.14, 0, 0.3, 1.5 }, stomp = { { 9118240078 }, 0.9, 0.06, 0, nil, 0.6 }, whoosh = { { 9126229255 }, 0.5, 0.08 }, slide = { { 9120709477 }, 0.5, 0.06 },
	alarm = { { 9119662934 }, 0.35, 0, 0, 2.2 }, beep = { { 9126073001 }, 0.3, 0, 0, 0.2, 1.4 }, charge = { { 9125973984 }, 0.6, 0.04 }, servo = { { 9118377325 }, 0.5, 0.08 },
	power = { { 9117297453 }, 0.6, 0 }, up = { { 9119816710 }, 0.7, 0 }, radio = { { 9118021986 }, 0.35, 0.04, 0, 0.5 }, click = { { 15675059323 }, 0.5, 0.03 }, tap = { { 15675032796 }, 0.5, 0.03 },
	hurt = { { 9116488211 }, 0.5, 0.1, 0, 0.3, 1.5 }, shield = { { 9116275998 }, 0.55, 0.05, 0, 0.9 }, heal = { { 9126073318 }, 0.4, 0.02, 0, 1, 0.9 }, rumble = { { 9113220485 }, 0.8, 0, 0, 6 },
}
local LOOP = { ship = { 9119414082, 0.55 }, wind = { 9119462099, 0.9 }, surf = { 9119677305, 0.22 }, jungle = { 9114892930, 0.25 }, burn = { 9119412672, 0.7 }, car = { 9119414082, 0.8 }, tank = { 9112754989, 1 }, heli = { 9119414082, 1.6 }, war = { 9112892993, 0.5 } }
local MUSIC = { cabin = 1843943906, fight = 1838649615, boss = 1840676054, win = 1845466596, fail = 1837822530 }

local out, musicBus, sfxBus
local flatPool, spacePool = {}, {}
local loops = {}
local host

local function wire(a, b, parent)
	local w = Instance.new("Wire")
	w.SourceInstance, w.TargetInstance = a, b
	w.Parent = parent
end
local function asset(id)
	return "rbxassetid://" .. id
end

function S.start()
	local folder = Instance.new("Folder")
	folder.Name = "DropfallAudio"
	out = Instance.new("AudioDeviceOutput")
	out.Parent = folder
	sfxBus = Instance.new("AudioFader")
	sfxBus.Parent = folder
	musicBus = Instance.new("AudioFader")
	musicBus.Parent = folder
	wire(sfxBus, out, folder)
	wire(musicBus, out, folder)
	folder.Parent = SoundService
	host = Instance.new("Part")
	host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch, host.Transparency = true, false, false, false, 1
	host.Size = Vector3.one
	host.Name = "AudioHost"
	host.Parent = workspace
	for i = 1, 14 do
		local p = Instance.new("AudioPlayer")
		p.Parent = folder
		wire(p, sfxBus, p)
		flatPool[i] = { p = p, t = 0 }
	end
	for i = 1, 16 do
		local a = Instance.new("Attachment")
		a.Parent = host
		local e = Instance.new("AudioEmitter")
		e:SetDistanceAttenuation({ [0] = 1, [18] = 0.85, [60] = 0.42, [140] = 0.16, [320] = 0.04, [600] = 0 })
		e.Parent = a
		local p = Instance.new("AudioPlayer")
		p.Parent = a
		wire(p, e, a)
		spacePool[i] = { p = p, a = a, t = 0 }
	end
	for n, l in LOOP do
		local p = Instance.new("AudioPlayer")
		p.Asset, p.Looping, p.Volume = asset(l[1]), true, 0
		p.Parent = folder
		local ok, tr = false, nil
		if n == "heli" then
			-- schnelles An- und Abschwellen macht aus dem Turbinenton das Knattern der Rotorblätter
			ok, tr = pcall(Instance.new, "AudioTremolo")
		end
		if ok and tr then
			tr.Depth, tr.Frequency = 0.85, 11
			tr.Parent = p
			wire(p, tr, p)
			wire(tr, sfxBus, p)
		else
			wire(p, sfxBus, p)
		end
		loops[n] = { p = p, max = l[2], want = 0, now = 0 }
	end
	for i = 1, 2 do
		local p = Instance.new("AudioPlayer")
		p.Looping = true
		p.Volume = 0
		p.Parent = folder
		wire(p, musicBus, p)
		S["m" .. i] = p
	end
	task.spawn(function()
		local l = {}
		for _, d in DEF do
			for _, id in d[1] do
				table.insert(l, asset(id))
			end
		end
		pcall(ContentProvider.PreloadAsync, ContentProvider, l)
	end)
end

local rng = Random.new()
local function run(slot, d, vol, pitch)
	local p = slot.p
	local id = asset(d[1][rng:NextInteger(1, #d[1])])
	if p.Asset ~= id then
		p.Asset = id
	end
	local start = d[4] or 0
	p.PlaybackSpeed = (d[6] or 1) * (pitch or 1) * (1 + rng:NextNumber(-1, 1) * (d[3] or 0))
	p.Volume = d[2] * (vol or 1)
	p.TimePosition = start
	p:Play()
	slot.t = os.clock()
	slot.stop = d[5] and os.clock() + d[5] / p.PlaybackSpeed or nil
	slot.v = p.Volume
end
local function oldest(pool)
	local b = pool[1]
	for _, s in pool do
		if not s.p.IsPlaying then
			return s
		end
		if s.t < b.t then
			b = s
		end
	end
	return b
end
function S.play(name, vol, pitch)
	local d = DEF[name]
	if d and out then
		run(oldest(flatPool), d, vol, pitch)
	end
end
function S.at(name, pos, vol, pitch)
	local d = DEF[name]
	if d and out and (pos - Ctx.cam.CFrame.Position).Magnitude < 600 then
		local s = oldest(spacePool)
		s.a.WorldPosition = pos
		run(s, d, (vol or 1) * 1.6, pitch)
	end
end
function S.loop(name, v, speed)
	if loops[name] then
		loops[name].want = v
		if speed and loops[name].p then
			loops[name].p.PlaybackSpeed = speed
		end
	end
end

local cur, active = nil, 1
function S.music(name)
	if name == cur then
		return
	end
	cur = name
	active = 3 - active
	local p = S["m" .. active]
	if name and p then
		p.Asset = asset(MUSIC[name])
		p.Looping = name ~= "win" and name ~= "fail"
		p.TimePosition = 0
		p:Play()
	end
end

function S.step(dt)
	local now = os.clock()
	for _, pool in { flatPool, spacePool } do
		for _, s in pool do
			if s.stop and now > s.stop then
				-- kurz ausblenden statt abschneiden, sonst knackt es
				local k = 1 - (now - s.stop) / 0.12
				if k <= 0 then
					s.p:Stop()
					s.stop = nil
				else
					s.p.Volume = s.v * k
				end
			end
		end
	end
	for _, l in loops do
		if l.now ~= l.want then
			l.now += math.clamp(l.want - l.now, -dt * 1.6, dt * 1.6)
			l.p.Volume = l.now * l.max
			if l.now > 0 and not l.p.IsPlaying then
				l.p:Play()
			elseif l.now <= 0 then
				l.p:Stop()
			end
		end
	end
	for i = 1, 2 do
		local p = S["m" .. i]
		if p then
			local w = (i == active and cur) and 0.5 or 0
			p.Volume += math.clamp(w - p.Volume, -dt * 0.5, dt * 0.5)
			if p.Volume <= 0 and w == 0 and p.IsPlaying then
				p:Stop()
			end
		end
	end
	if musicBus then
		musicBus.Volume = Ctx.set.music
	end
end
return S
