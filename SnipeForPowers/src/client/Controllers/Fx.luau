--!nonstrict
-- Short-lived visuals drawn with a fixed pool of parts, so a busy fight costs the same as a quiet one.
local RunService = game:GetService("RunService")
local F = {}
local C: any
local folder: any
local free: { [string]: { any } } = { Ball = {}, Block = {}, Cylinder = {} }
local live: { any } = {}
local texts: { any } = {}
local shake = 0
local NEON, FIELD = Enum.Material.Neon, Enum.Material.ForceField
local HIDDEN = CFrame.new(0, -5000, 0)
local LIMIT = 170
local V3, CF = Vector3.new, CFrame.new
F.count = 0
local function take(shape: string, color: Color3, mat: any?): any?
	local list = free[shape]
	local p = table.remove(list)
	if not p then
		if F.count >= LIMIT then return nil end
		F.count += 1
		p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Shape = Enum.PartType[shape]
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = folder
	end
	p.Color, p.Material, p.Transparency = color, mat or NEON, 0
	return p
end
-- step(part, 0..1)
function F.item(shape: string, color: Color3, dur: number, step: (any, number) -> (), mat: any?): any?
	local p = take(shape, color, mat)
	if not p then return nil end
	step(p, 0)
	local it = { p = p, shape = shape, t0 = os.clock(), dur = dur, step = step }
	table.insert(live, it)
	return it
end
local function density(): number
	if C.State.data == nil then return 1 end
	return C.State.setting("ReducedParticles", false) and 0.3 or 0.45 + 0.28 * C.State.setting("Quality", 2)
end
function F.beam(a: Vector3, b: Vector3, color: Color3, width: number, dur: number)
	local len = (b - a).Magnitude
	if len < 0.5 then return end
	local cf = CFrame.lookAt((a + b) / 2, b)
	F.item("Block", color, dur, function(p, f)
		p.Size, p.CFrame, p.Transparency = V3(width * (1 - f * 0.8), width * (1 - f * 0.8), len), cf, 0.15 + f * 0.85
	end)
end
function F.burst(at: Vector3, color: Color3, n: number, speed: number, size: number, dur: number, fall: number?)
	for i = 1, math.max(1, math.floor(n * density())) do
		local a, u = math.random() * math.pi * 2, math.random() * 1.7 - 0.7
		local h = math.sqrt(math.max(0, 1 - math.min(1, u * u)))
		local v = V3(math.cos(a) * h, u, math.sin(a) * h) * speed * (0.5 + math.random() * 0.7)
		F.item(i % 3 == 0 and "Ball" or "Block", color, dur * (0.7 + math.random() * 0.5), function(p, f)
			local t = f * dur
			local s = size * (1 - f * 0.9)
			p.Size = V3(s, s, s)
			p.CFrame = CF(at + v * t * (1 - f * 0.4) - V3(0, (fall or 0) * t * t, 0)) * CFrame.Angles(t * 5 + i, t * 4, 0)
			p.Transparency = f * f
		end)
	end
end
function F.ring(at: Vector3, color: Color3, from: number, to: number, dur: number)
	F.item("Cylinder", color, dur, function(p, f)
		local e = 1 - (1 - f) * (1 - f)
		local r = from + (to - from) * e
		p.Size, p.CFrame, p.Transparency = V3(0.25, r * 2, r * 2), CF(at) * CFrame.Angles(0, 0, math.rad(90)), 0.55 + 0.45 * f
	end)
end
function F.dome(at: Vector3, color: Color3, r: number, dur: number, grow: boolean?)
	F.item("Ball", color, dur, function(p, f)
		local k = grow == false and 1 or math.min(1, f * 5)
		p.Size, p.CFrame = V3(r * 2 * k, r * 2 * k, r * 2 * k) + V3(0.05, 0.05, 0.05), CF(at)
		p.Transparency = f > 0.75 and (f - 0.75) * 4 or 0
	end, FIELD)
end
function F.disc(at: Vector3, color: Color3, r: number, dur: number, alpha: number?) -- a warning or a zone on the floor
	F.item("Cylinder", color, dur, function(p, f)
		p.Size, p.CFrame = V3(0.2, r * 2, r * 2), CF(at) * CFrame.Angles(0, 0, math.rad(90))
		p.Transparency = (alpha or 0.6) + 0.12 * math.sin(f * dur * 9) + (f > 0.85 and (f - 0.85) * 2 or 0)
	end)
end
function F.pillar(at: Vector3, color: Color3, r: number, h: number, dur: number)
	F.item("Cylinder", color, dur, function(p, f)
		p.Size, p.CFrame, p.Transparency =
			V3(h, r * 2 * (1 - f * 0.6), r * 2 * (1 - f * 0.6)),
			CF(at + V3(0, h / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			0.35 + f * 0.65
	end)
end
function F.bolt(from: Vector3, dir: Vector3, speed: number, range: number, color: Color3, size: number)
	local dur = range / speed
	F.item("Ball", color, dur, function(p, f)
		p.Size = V3(size, size, size)
		p.CFrame = CF(from + dir * range * f)
		p.Transparency = f > 0.9 and (f - 0.9) * 10 or 0
	end)
	F.item("Block", color, dur, function(p, f)
		p.Size = V3(size * 0.5, size * 0.5, math.min(9, range * f + 0.1))
		p.CFrame = CFrame.lookAt(from + dir * math.max(0, range * f - 4), from + dir * (range * f + 5))
		p.Transparency = 0.4 + f * 0.5
	end)
end
-- a mote that curves home to a moving target
function F.home(from: Vector3, target: () -> Vector3, color: Color3, size: number, dur: number, bend: number?)
	local side = V3(math.random() - 0.5, math.random(), math.random() - 0.5) * (bend or 14)
	F.item("Ball", color, dur, function(p, f)
		local e = f * f * (3 - 2 * f)
		p.Size = V3(size, size, size) * (1.1 - f * 0.7)
		p.CFrame = CF(from:Lerp(target(), e) + side * math.sin(f * math.pi))
		p.Transparency = 0.1
	end)
end
function F.text(at: Vector3, text: string, color: Color3, size: number?)
	local it
	for _, x in texts do
		if not x.on then
			it = x
			break
		end
	end
	if not it then
		if #texts >= 14 then return end
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.CFrame =
			true, false, false, false, 1, V3(0.2, 0.2, 0.2), HIDDEN
		local g = Instance.new("BillboardGui")
		g.Size, g.AlwaysOnTop, g.LightInfluence, g.MaxDistance = UDim2.fromOffset(180, 40), true, 0, 500
		local l = C.U.text(g, "", { size = 22, weight = "heavy", w = UDim2.fromScale(1, 1), align = "Center", shadow = true })
		g.Parent = p
		p.Parent = folder
		it = { p = p, g = g, l = l }
		table.insert(texts, it)
	end
	it.on, it.t0, it.at = true, os.clock(), at
	it.l.Text, it.l.TextColor3, it.l.TextSize = text, color, size or 22
	it.g.Enabled = true
end
function F.shake(n: number)
	if C.State.setting("CameraShake", true) and not C.U.reduced() then shake = math.min(1, shake + n) end
end
function F.shakeOffset(): CFrame
	if shake <= 0.01 then return CF() end
	local t = os.clock() * 34
	return CFrame.Angles(math.sin(t) * 0.012 * shake, math.sin(t * 1.3 + 1) * 0.012 * shake, 0)
end
function F.clear()
	for _, it in live do
		it.t0 = -1e9
	end
end
function F.init(c: any)
	C = c
	folder = Instance.new("Folder")
	folder.Name = "ClientFx"
	folder.Parent = workspace
	F.folder = folder
	RunService.RenderStepped:Connect(function(dt)
		shake = math.max(0, shake - dt * 2.6)
		local now = os.clock()
		for i = #live, 1, -1 do
			local it = live[i]
			local f = (now - it.t0) / it.dur
			if f >= 1 then
				it.p.CFrame = HIDDEN
				table.insert(free[it.shape], it.p)
				live[i] = live[#live]
				live[#live] = nil
			else
				it.step(it.p, f)
			end
		end
		for _, x in texts do
			if x.on then
				local f = (now - x.t0) / 1
				if f >= 1 then
					x.on = false
					x.g.Enabled = false
					x.p.CFrame = HIDDEN
				else
					x.p.CFrame = CF(x.at + V3(0, 2 + f * 4, 0))
					x.l.TextTransparency = f > 0.6 and (f - 0.6) * 2.5 or 0
					x.l.TextStrokeTransparency = 0.45 + f * 0.55
				end
			end
		end
	end)
end
return F
