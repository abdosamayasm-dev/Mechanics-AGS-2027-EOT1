--!nonstrict
--[[ Every living power, built from primitives. A form returns nodes: { part, base, anim } where the final position is
	root * scale(base) * anim(t). Units: a body of radius 1; `scale` turns that into studs. ]]
local Shared = script.Parent.Parent
local K = require(script.Parent.Kit)
local Marks = require(script.Parent.PowerMarks)
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Variants = require(Shared.Config.Variants)

local P = {}
local CF, ANG, V3 = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, pi, rad = math.sin, math.cos, math.pi, math.rad
local INK = Color3.fromRGB(24, 22, 48)
local WHITE = Color3.new(1, 1, 1)
local NEON, GLASS, SMOOTH, METAL = K.Neon, K.Glass, K.Smooth, K.Metal

type B = any -- builder
local function builder(model: any, s: number): B
	local b: any = { nodes = {}, s = s }
	local function add(p: any, base: CFrame, anim: any?): any
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		table.insert(b.nodes, { part = p, base = CF(base.Position * s) * base.Rotation, anim = anim })
		return p
	end
	local I = CF()
	function b.box(w, h, d, base, c, mat, anim, props) return add(K.part(model, V3(w, h, d) * s, I, c, mat, props), base, anim) end
	function b.ball(d, base, c, mat, anim, props) return add(K.ball(model, d * s, I, c, mat, props), base, anim) end
	function b.egg(w, h, d, base, c, mat, anim, props) return add(K.ellipsoid(model, V3(w, h, d) * s, I, c, mat, props), base, anim) end
	function b.disc(d, h, base, c, mat, anim, props) -- cylinder, axis Y
		return add(K.cyl(model, h * s, d * s, I, c, mat, props), base * ANG(0, 0, rad(90)), anim)
	end
	function b.wedge(w, h, d, base, c, mat, anim, props) return add(K.wedge(model, V3(w, h, d) * s, I, c, mat, props), base, anim) end
	function b.eyes(y, z, gap, size, anim)
		for _, x in { -gap, gap } do
			b.egg(size * 0.8, size, size * 0.5, CF(x, y, z), INK, SMOOTH, anim)
			b.ball(size * 0.3, CF(x + size * 0.14, y + size * 0.2, z - size * 0.22), WHITE, NEON, anim)
		end
	end
	return b
end
-- animation helpers
local function spin(speed: number, axis: string?)
	return function(t: number)
		local a = t * speed
		return axis == "x" and ANG(a, 0, 0) or axis == "z" and ANG(0, 0, a) or ANG(0, a, 0)
	end
end
local function sway(speed: number, amp: number, axis: string?, ph: number?)
	return function(t: number)
		local a = sin(t * speed + (ph or 0)) * amp
		return axis == "x" and ANG(a, 0, 0) or axis == "y" and ANG(0, a, 0) or ANG(0, 0, a)
	end
end
-- orbit around the root: base is replaced by a circular path
local function around(r: number, speed: number, ph: number, y: number?, tilt: number?) -- expects base = identity
	return function(t: number, s: number)
		local a = t * speed + ph
		return ANG(tilt or 0, 0, 0) * CF(cos(a) * r * s, (y or 0) * s, sin(a) * r * s) * ANG(0, -a, 0)
	end
end
local function bob(speed: number, amp: number, ph: number?)
	return function(t: number, s: number) return CF(0, sin(t * speed + (ph or 0)) * amp * s, 0) end
end

local F: { [string]: (B, Color3, Color3) -> () } = {}
P.forms = F
for name, shape in require(script.Parent.PowerShapes) do
	F[name] = shape
end
local I = CF()

function F.flower(b, c1, c2)
	b.ball(0.9, CF(0, 0, 0), c2, SMOOTH)
	b.eyes(0.08, -0.4, 0.17, 0.2)
	for i = 0, 6 do
		local a = i / 7 * pi * 2
		b.egg(
			0.62,
			1.05,
			0.2,
			ANG(0, 0, a) * CF(0, 0.85, 0.1) * ANG(0.35, 0, 0),
			i % 2 == 0 and c1 or K.shade(c1, 0.25),
			SMOOTH,
			sway(1.6, 0.16, "x", i)
		)
	end
	b.box(0.12, 1.2, 0.12, CF(0, -1.3, 0.15), Color3.fromRGB(110, 180, 96), SMOOTH, sway(1.2, 0.12))
	b.egg(0.7, 0.14, 0.3, CF(0.35, -1.4, 0.15) * ANG(0, 0, 0.5), Color3.fromRGB(130, 205, 110), SMOOTH, sway(1.2, 0.2))
	b.egg(0.7, 0.14, 0.3, CF(-0.35, -1.15, 0.15) * ANG(0, 0, -0.5), Color3.fromRGB(130, 205, 110), SMOOTH, sway(1.2, 0.2, nil, 2))
end
function F.gear(b, c1, c2)
	b.disc(1.5, 0.34, CF(0, 0, 0) * ANG(rad(90), 0, 0), c1, METAL, spin(1.4, "z"))
	for i = 0, 7 do
		b.box(0.36, 0.36, 0.34, I, c1, METAL, function(t, s)
			local a = t * 1.4 + i / 8 * pi * 2
			return ANG(0, 0, a) * CF(0, 0.86 * s, 0)
		end)
	end
	b.disc(0.8, 0.44, ANG(rad(90), 0, 0), c2, SMOOTH)
	b.eyes(0.06, -0.26, 0.16, 0.2)
	for _, x in { -0.4, 0.4 } do
		b.box(0.14, 0.6, 0.14, CF(x, -1.05, 0), K.shade(c1, -0.3), METAL, sway(6, 0.4, "x", x * 4))
	end
end
function F.jelly(b, c1, c2)
	b.egg(1.7, 1.25, 1.7, CF(0, 0.3, 0), c1, GLASS, function(t, s) return CF(0, sin(t * 2.4) * 0.08 * s, 0) end, { Transparency = 0.35 })
	b.egg(0.9, 0.7, 0.9, CF(0, 0.3, 0), c2, NEON, bob(2.4, 0.1))
	b.disc(1.6, 0.1, CF(0, -0.12, 0), K.shade(c1, 0.3), GLASS, bob(2.4, 0.1), { Transparency = 0.3 })
	b.eyes(0.22, -0.78, 0.26, 0.24)
	for i = 0, 5 do
		local a = i / 6 * pi * 2
		for j = 0, 1 do
			b.box(
				0.1,
				0.62,
				0.1,
				CF(cos(a) * 0.5, -0.5 - j * 0.58, sin(a) * 0.5),
				j == 0 and c2 or c1,
				SMOOTH,
				function(t, s) return ANG(sin(t * 2.4 + i - j) * 0.3, 0, cos(t * 2 + i - j) * 0.2) end
			)
		end
	end
end
function F.snowheart(b, c1, c2)
	b.box(0.8, 0.8, 0.8, ANG(rad(45), 0, rad(35.3)), c1, GLASS, spin(0.5), { Transparency = 0.15 })
	b.ball(0.55, I, c2, NEON, function(t, s) return CF(0, 0, 0) end)
	for i = 0, 5 do
		local a = i / 6 * pi * 2
		local arm = function(t: number) return ANG(0, 0, t * 0.35 + a) end
		b.box(0.16, 1.15, 0.16, I, c1, SMOOTH, function(t, s) return arm(t) * CF(0, 0.95 * s, 0) end)
		b.box(0.1, 0.42, 0.1, I, c2, SMOOTH, function(t, s) return arm(t) * CF(0.14 * s, 1.1 * s, 0) * ANG(0, 0, -0.9) end)
		b.box(0.1, 0.42, 0.1, I, c2, SMOOTH, function(t, s) return arm(t) * CF(-0.14 * s, 1.1 * s, 0) * ANG(0, 0, 0.9) end)
	end
	b.eyes(0.06, -0.62, 0.17, 0.18)
end
function F.shade(b, c1, c2)
	b.egg(1.25, 1.7, 1, CF(0, 0.1, 0), c1, SMOOTH, bob(2, 0.06), { Transparency = 0.1 })
	b.egg(1.45, 0.5, 1.25, CF(0, -0.85, 0), c1, SMOOTH, nil, { Transparency = 0.35 })
	for _, x in { -0.24, 0.24 } do
		b.egg(0.2, 0.32, 0.12, CF(x, 0.3, -0.48), c2, NEON, function(t, s) return CF(0, 0, 0) * ANG(0, 0, 0) end)
	end
	for _, x in { -1, 1 } do
		b.wedge(0.3, 0.55, 0.3, CF(x * 0.38, 0.95, 0) * ANG(0, x > 0 and pi / 2 or -pi / 2, 0), c1, SMOOTH, sway(3, 0.1, nil, x))
		b.egg(0.3, 0.8, 0.3, CF(x * 0.72, -0.1, -0.1) * ANG(0, 0, x * 0.5), c1, SMOOTH, sway(2.5, 0.35, nil, x))
	end
	for i = 0, 3 do
		b.ball(0.18, I, c2, NEON, around(1.15, -1, i * 1.6, -0.6), { Transparency = 0.3 })
	end
end
function F.compass(b, c1, c2)
	b.disc(1.8, 0.26, ANG(rad(90), 0, 0), c1, METAL)
	b.disc(1.5, 0.3, ANG(rad(90), 0, 0), Color3.fromRGB(255, 250, 235), SMOOTH)
	b.wedge(
		0.12,
		0.65,
		0.24,
		CF(0, 0, -0.24),
		c2,
		NEON,
		function(t, s) return ANG(0, 0, sin(t * 0.7) * 2 + sin(t * 3.1) * 0.4) * CF(0, 0.33 * s, 0) * ANG(0, pi / 2, 0) end
	)
	b.wedge(
		0.12,
		0.65,
		0.24,
		CF(0, 0, -0.24),
		INK,
		SMOOTH,
		function(t, s) return ANG(0, 0, sin(t * 0.7) * 2 + sin(t * 3.1) * 0.4 + pi) * CF(0, 0.33 * s, 0) * ANG(0, pi / 2, 0) end
	)
	b.ball(0.26, CF(0, 0, -0.26), c1, METAL)
	b.eyes(0.28, -0.2, 0.34, 0.17)
	for i = 0, 3 do
		local a = i / 4 * pi * 2
		b.box(0.26, 0.26, 0.2, ANG(0, 0, a) * CF(0, 1.02, 0) * ANG(0, 0, pi / 4), c2, SMOOTH)
	end
end
function F.portal(b, c1, c2)
	for i = 0, 11 do
		local a = i / 12 * pi * 2
		b.box(
			0.5,
			0.24,
			0.3,
			I,
			i % 3 == 0 and c2 or c1,
			i % 3 == 0 and NEON or SMOOTH,
			function(t, s) return ANG(0, 0, a + t * 0.6) * CF(0, 0.95 * s, 0) end
		)
	end
	b.disc(1.65, 0.05, ANG(rad(90), 0, 0), c2, NEON, nil, { Transparency = 0.45 })
	b.disc(1, 0.07, ANG(rad(90), 0, 0), INK, NEON, nil, { Transparency = 0.2 })
	for _, x in { -0.22, 0.22 } do
		b.ball(0.2, CF(x, 0.08, -0.08), WHITE, NEON)
	end
	for _, x in { -0.4, 0.4 } do
		b.box(0.16, 0.6, 0.16, CF(x, -1.15, 0), K.shade(c1, -0.3), SMOOTH, sway(7, 0.6, "x", x > 0 and pi or 0))
		b.egg(0.26, 0.14, 0.4, CF(x, -1.42, -0.08), K.shade(c1, -0.3), SMOOTH, sway(7, 0.6, "x", x > 0 and pi or 0))
	end
end
function F.cloud(b, c1, c2)
	for i, d in
		{ { 0, 0, 0, 1.35 }, { -0.75, -0.1, 0.1, 0.95 }, { 0.78, -0.08, 0, 1 }, { 0.3, 0.42, 0.15, 0.95 }, { -0.35, 0.38, 0.1, 0.85 } }
	do
		b.egg(d[4], d[4] * 0.8, d[4], CF(d[1], d[2], d[3]), i % 2 == 0 and K.shade(c1, 0.15) or c1, SMOOTH, bob(1.5, 0.05, i))
	end
	b.eyes(0, -0.64, 0.22, 0.22)
	for i = 0, 3 do
		b.egg(0.12, 0.3, 0.12, I, c2, NEON, function(t, s)
			local k = (t * 0.5 + i / 4) % 1
			return CF((-0.6 + i * 0.4) * s, (-0.5 - k * 0.9) * s, 0)
		end, { Transparency = 0.2 })
	end
end
function F.star(b, c1, c2)
	b.ball(1.1, I, c1, NEON)
	for i = 0, 4 do
		local a = i / 5 * pi * 2
		for _, m in { -1, 1 } do
			b.wedge(
				0.5,
				1,
				0.36,
				I,
				m > 0 and c1 or c2,
				m > 0 and SMOOTH or NEON,
				function(t, s) return ANG(0, 0, a + t * 0.25) * CF(m * 0.18 * s, 0.85 * s, 0) * ANG(0, m * pi / 2, 0) end
			)
		end
	end
	b.eyes(0.06, -0.56, 0.2, 0.24)
	for j = 0, 7 do
		b.box(0.3, 0.05, 0.05, I, c2, NEON, function(t, s)
			local a = -t * 0.9 + j / 8 * pi * 2
			return ANG(0.5, 0, 0.3) * CF(cos(a) * 1.7 * s, 0, sin(a) * 1.7 * s) * ANG(0, -a + pi / 2, 0)
		end)
	end
end
function F.glitchcube(b, c1, c2)
	for i = 0, 7 do
		local o = V3((i % 2) * 0.66 - 0.33, (math.floor(i / 2) % 2) * 0.66 - 0.33, math.floor(i / 4) * 0.66 - 0.33)
		b.box(0.62, 0.62, 0.62, CF(o), i % 3 == 0 and c1 or i % 3 == 1 and c2 or INK, i % 3 == 2 and SMOOTH or NEON, function(t, s)
			local k = math.floor(t * 5 + i * 1.7)
			local j = (sin(k * 91.7 + i * 13) * 43758.5) % 1
			return j > 0.72 and CF((j - 0.86) * 3 * s, 0, 0) or CF()
		end)
	end
	b.eyes(0.12, -0.72, 0.24, 0.24)
end
function F.moon(b, c1, c2)
	b.ball(1.8, I, c1, K.Slate, spin(0.2))
	for i = 0, 5 do
		b.disc(0.24 + (i % 3) * 0.1, 0.08, ANG(i * 1.3, i * 2.1, 0) * CF(0, 0.87, 0), K.shade(c1, -0.2), SMOOTH)
	end
	for _, x in { -0.28, 0.28 } do
		b.egg(0.3, 0.12, 0.16, CF(x, 0.12, -0.84), INK, SMOOTH)
	end
	for j = 0, 11 do
		b.box(0.62, 0.05, 0.28, I, j % 2 == 0 and c2 or c1, SMOOTH, function(t, s)
			local a = t * 0.4 + j / 12 * pi * 2
			return ANG(0.4, 0, 0.35) * CF(cos(a) * 1.45 * s, 0, sin(a) * 1.45 * s) * ANG(0, -a + pi / 2, 0)
		end)
	end
end
function F.key(b, c1, c2)
	for i = 0, 7 do
		local a = i / 8 * pi * 2
		b.box(0.42, 0.22, 0.22, CF(0, 0.75, 0) * ANG(0, 0, a) * CF(0, 0.5, 0), c1, METAL, nil)
	end
	b.box(0.22, 1.7, 0.22, CF(0, -0.55, 0), c1, METAL)
	b.box(0.5, 0.2, 0.18, CF(0.3, -1.25, 0), c1, METAL)
	b.box(0.36, 0.2, 0.18, CF(0.24, -0.92, 0), c1, METAL)
	b.ball(0.5, CF(0, 0.75, 0), c2, NEON, bob(2, 0.04))
	b.eyes(0.78, -0.26, 0.12, 0.15)
	for i = 0, 2 do
		b.egg(
			0.16,
			0.45,
			0.08,
			CF(0, -0.1 - i * 0.35, 0) * ANG(0, i * 2, 1),
			c2,
			SMOOTH,
			function(t, s) return CF(0, 0.26 * s, 0) * ANG(sin(t * 2 + i) * 0.2, 0, 0) end
		)
	end
end
function F.clockface(b, c1, c2)
	b.disc(2, 0.28, ANG(rad(90), 0, 0), c2, METAL)
	b.disc(1.75, 0.34, ANG(rad(90), 0, 0), c1, SMOOTH)
	for i = 0, 12 do
		local a = i / 13 * pi * 2
		b.box(0.08, 0.2, 0.06, ANG(0, 0, a) * CF(0, 0.74, -0.19), i == 0 and Color3.fromRGB(255, 90, 90) or INK, i == 0 and NEON or SMOOTH)
	end
	b.box(0.1, 0.5, 0.06, CF(0, 0, -0.22), INK, SMOOTH, function(t, s) return ANG(0, 0, -t * 0.4) * CF(0, 0.22 * s, 0) end)
	b.box(0.07, 0.72, 0.06, CF(0, 0, -0.25), c2, NEON, function(t, s) return ANG(0, 0, -math.floor(t * 2) * 0.48) * CF(0, 0.33 * s, 0) end)
	b.eyes(0.3, -0.24, 0.3, 0.18)
	for _, x in { -0.45, 0.45 } do
		b.box(0.16, 0.5, 0.16, CF(x, -1.15, 0) * ANG(0, 0, x * 0.6), c2, METAL, sway(5, 0.25, "x", x * 7))
	end
	b.ball(0.4, CF(0, 1.15, 0), c2, METAL)
end

---------------------------------------------------------------- variants
local function applyVariant(id: string, b: B, model: any, c1: Color3, c2: Color3, s: number)
	local n = #b.nodes
	for i, node in table.clone(b.nodes) do
		local p = node.part
		if id == "Golden" then
			p.Color, p.Material = p.Color:Lerp(Color3.fromRGB(255, 200, 70), 0.82), p.Material == NEON and NEON or METAL
			p.Reflectance = 0.15
		elseif id == "Transparent" then
			p.Material, p.Transparency = GLASS, math.max(p.Transparency, 0.72)
		elseif id == "Inverted" then
			local c = p.Color
			p.Color = Color3.new(1 - c.R, 1 - c.G, 1 - c.B)
			local a, flip = node.anim, ANG(0, 0, pi) * CF(node.base.Position)
			node.base = node.base.Rotation
			node.anim = function(t, sc) return a and flip * a(-t, sc) or flip end
		elseif id == "Glitched" then
			local a = node.anim
			node.anim = function(t, sc)
				local k = math.floor(t * 7)
				local j = (sin(k * 12.98 + i * 7.1) * 43758.5) % 1
				return CF(j > 0.85 and (j - 0.92) * 9 * sc or 0, 0, 0) * (a and a(math.floor(t * 9) / 9, sc) or CF())
			end
			if i % 4 == 0 then
				p.Color, p.Material = i % 8 == 0 and Color3.fromRGB(60, 240, 255) or Color3.fromRGB(255, 70, 170), NEON
			end
		elseif id == "Ancient" then
			p.Material = K.Slate
			p.Color = p.Color:Lerp(Color3.fromRGB(150, 140, 120), 0.55)
			local a = node.anim
			if a then node.anim = function(t, sc) return a(t * 0.45, sc) end end
		elseif id == "Fractured" then
			local pos = node.base.Position
			local dir = pos.Magnitude > 0.05 and pos.Unit or V3(sin(i * 2.4), cos(i * 1.7), sin(i))
			local a = node.anim
			node.anim = function(t, sc) return CF(dir * (0.16 + 0.1 * sin(t * 1.4 + i)) * sc) * (a and a(t, sc) or CF()) end
		elseif id == "Dreamborn" then
			p.Color = p.Color:Lerp(i % 2 == 0 and Color3.fromRGB(255, 205, 245) or Color3.fromRGB(200, 225, 255), 0.7)
			p.Transparency = math.max(p.Transparency, 0.15)
		elseif id == "Astral" then
			p.Color, p.Material = i % 3 == 0 and Color3.fromRGB(150, 170, 255) or Color3.fromRGB(26, 24, 70), i % 3 == 0 and NEON or SMOOTH
		elseif id == "LivingConstellation" then
			if i % 2 == 1 then
				p.Transparency = 0.93
				p.Material = GLASS
			else
				p.Color, p.Material = Color3.fromRGB(255, 246, 210), NEON
				p.Size = p.Size * 0.45
			end
		elseif id == "RealityShifted" and i <= 14 then
			local ghost = p:Clone()
			ghost.Transparency, ghost.Material, ghost.Color = 0.6, NEON, c2
			ghost.Parent = model
			local a = node.anim
			table.insert(b.nodes, {
				part = ghost,
				base = node.base,
				anim = function(t, sc) return CF(0.85 * sc * sin(t * 0.7), 0.25 * sc, 0.5 * sc) * (a and a(t - 0.8, sc) or CF()) end,
			})
		end
	end
	if id == "Dreamborn" or id == "Astral" or id == "Golden" then
		for i = 0, 4 do
			b.ball(0.12, I, id == "Golden" and Color3.fromRGB(255, 224, 130) or c2, NEON, around(1.7, 0.7, i * 1.26, sin(i * 2) * 0.6))
		end
	end
	return n
end

---------------------------------------------------------------- rarity aura
local function aura(kind: string, b: B, color: Color3)
	local function ring(r: number, n: number, tilt: number, speed: number, size: number)
		for i = 0, n - 1 do
			b.box(size * 2.4, size * 0.5, size * 0.5, I, color, NEON, function(t, s)
				local a = t * speed + i / n * pi * 2
				return ANG(tilt, 0, tilt * 0.6) * CF(cos(a) * r * s, 0, sin(a) * r * s) * ANG(0, -a + pi / 2, 0)
			end, { Transparency = 0.15 })
		end
	end
	if kind == "motes" then
		for i = 0, 3 do
			b.ball(0.12, I, color, NEON, around(1.6, 0.8, i * 1.57, 0))
		end
	elseif kind == "ring" then
		ring(1.8, 6, 0.3, 0.6, 0.13)
	elseif kind == "doublering" then
		ring(1.8, 6, 0.4, 0.6, 0.13)
		ring(2, 6, -0.5, -0.5, 0.11)
	elseif kind == "rays" then
		for i = 0, 7 do
			b.box(
				0.09,
				0.7,
				0.09,
				I,
				color,
				NEON,
				function(t, s) return ANG(0, 0, i / 8 * pi * 2 + t * 0.25) * CF(0, (2 + sin(t * 2 + i) * 0.12) * s, 0.3 * s) end,
				{ Transparency = 0.25 }
			)
		end
	elseif kind == "petals" then
		for i = 0, 7 do
			b.egg(0.3, 0.08, 0.5, I, color, NEON, function(t, s)
				local a = t * 0.5 + i / 8 * pi * 2
				return CF(cos(a) * 1.9 * s, sin(t * 1.3 + i * 2) * 0.7 * s, sin(a) * 1.9 * s) * ANG(t, a, 0)
			end, { Transparency = 0.1 })
		end
	elseif kind == "stars" then
		for i = 0, 8 do
			b.box(0.17, 0.17, 0.17, I, i % 2 == 0 and color or WHITE, NEON, function(t, s)
				local a = t * 0.35 + i * 2.4
				return CF(cos(a) * (1.7 + i % 3 * 0.25) * s, sin(i * 1.9 + t * 0.6) * 1.2 * s, sin(a) * (1.7 + i % 3 * 0.25) * s)
					* ANG(t, t, 0)
			end)
		end
	elseif kind == "shards" then
		for i = 0, 7 do
			b.wedge(0.12, 0.5, 0.22, I, i % 2 == 0 and color or INK, i % 2 == 0 and NEON or SMOOTH, function(t, s)
				local a = math.floor(t * 3 + i * 0.4) / 3 * 0.8 + i / 8 * pi * 2
				return CF(cos(a) * 1.9 * s, sin(i * 2.2) * 0.9 * s, sin(a) * 1.9 * s) * ANG(i, a, t)
			end)
		end
	elseif kind == "veil" then
		for i = 0, 9 do
			b.box(0.1, 1.4, 0.32, I, color, GLASS, function(t, s)
				local a = t * 0.3 + i / 10 * pi * 2
				return CF(cos(a) * 1.9 * s, sin(t + i) * 0.3 * s, sin(a) * 1.9 * s) * ANG(0, -a, 0)
			end, { Transparency = 0.6 })
		end
	elseif kind == "engine" then
		ring(1.9, 8, 0.2, 0.5, 0.17)
		ring(2.2, 8, 1.3, -0.4, 0.15)
		ring(2.4, 8, -0.9, 0.3, 0.13)
	end
end

-- opts: scale (studs per unit), aura (bool, default true), decoy (bool), light (bool)
function P.build(powerId: string, variant: string?, opts: any?): any
	local o: any = opts or {}
	local p = Powers.byId[powerId]
	local r = Rarity.byId[p.rarity]
	local model = Instance.new("Model")
	model.Name = powerId
	local s = o.scale or 2.2
	local b = builder(model, s)
	F[p.form](b, p.c1, p.c2)
	for _, mark in Marks.wear[powerId] or {} do
		Marks.marks[mark](b, p.c1, p.c2)
	end
	if variant and Variants.byId[variant] then applyVariant(variant, b, model, p.c1, p.c2, s) end
	if o.aura ~= false then aura(r.aura, b, r.color) end
	model.PrimaryPart = b.nodes[1].part
	if o.light ~= false then K.light(b.nodes[1].part, p.c1, 9 + r.order, 0.8) end
	local view = { model = model, nodes = b.nodes, scale = s, power = powerId }
	return view
end
function P.pose(view: any, root: CFrame, t: number, parts: { any }?, cframes: { CFrame }?)
	local s = view.scale
	for _, n in view.nodes do
		local cf = root * n.base
		if n.anim then cf = root * CF(n.base.Position) * n.anim(t, s) * n.base.Rotation end
		if parts and cframes then
			table.insert(parts, n.part)
			table.insert(cframes, cf)
		else
			n.part.CFrame = cf
		end
	end
end
return P
