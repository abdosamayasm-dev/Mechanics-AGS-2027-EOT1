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
function F.pebbles(b, c1, c2)
	for i, d in { { 1.3, -0.65, 0 }, { 1, 0.15, 0.6 }, { 0.7, 0.8, 1.2 } } do
		b.box(
			d[1],
			d[1] * 0.62,
			d[1] * 0.85,
			CF(0, d[2], 0) * ANG(0.1, d[3], 0.06),
			K.shade(c1, i * 0.1 - 0.2),
			K.Slate,
			function(t, s) return CF(sin(t * 2 + i) * 0.08 * s, math.abs(sin(t * 2.4 + i * 0.7)) * 0.14 * s, 0) end
		)
	end
	b.eyes(0.2, -0.46, 0.18, 0.2, bob(2.4, 0.08, 1.4))
	for i = 0, 2 do
		b.ball(0.16, I, c2, NEON, around(1.15, 1.6, i * 2.1, -0.1))
	end
end
function F.moth(b, c1, c2)
	b.egg(0.55, 0.6, 1.2, CF(0, 0, 0), c2, SMOOTH)
	b.ball(0.62, CF(0, 0.02, 0.62), c1, NEON, function(t, s) return CF(0, 0, 0) end)
	b.eyes(0.1, -0.55, 0.15, 0.22)
	for _, x in { -1, 1 } do
		b.egg(
			1.5,
			0.08,
			1,
			CF(x * 0.2, 0.1, -0.05),
			c1,
			SMOOTH,
			function(t, s) return ANG(0, 0, x * (0.25 + 0.75 * math.abs(sin(t * 9)))) * CF(x * 0.75 * s, 0, 0) end
		)
		b.egg(
			0.95,
			0.07,
			0.75,
			CF(x * 0.2, 0.05, 0.42),
			c2,
			SMOOTH,
			function(t, s) return ANG(0, 0, x * (0.15 + 0.7 * math.abs(sin(t * 9 - 0.4)))) * CF(x * 0.55 * s, 0, 0) end
		)
		b.box(0.05, 0.5, 0.05, CF(x * 0.16, 0.42, -0.5) * ANG(-0.5, 0, x * -0.4), INK, SMOOTH)
	end
end
function F.origami(b, c1, c2)
	b.wedge(0.5, 0.7, 1.2, CF(0, 0, 0.1) * ANG(0, 0, 0), c1)
	b.wedge(0.34, 0.5, 0.8, CF(0, 0.45, -0.85) * ANG(0.6, 0, 0), c2)
	b.wedge(0.16, 0.8, 0.9, CF(0, 0.35, 0.95) * ANG(-2.4, 0, 0), K.shade(c1, -0.12))
	for _, x in { -1, 1 } do
		b.wedge(
			0.06,
			1.7,
			0.95,
			CF(x * 0.12, 0.2, 0.1),
			x > 0 and c1 or K.shade(c1, -0.08),
			SMOOTH,
			function(t, s) return ANG(0, 0, -x * (1.05 + sin(t * 6) * 0.5)) * CF(0, 0.85 * s, 0) end
		)
	end
	b.eyes(0.62, -1.05, 0.13, 0.13)
end
function F.droplet(b, c1, c2)
	b.ball(1.5, CF(0, -0.2, 0), c1, GLASS, function(t, s) return CF(0, sin(t * 4) * 0.05 * s, 0) end, { Transparency = 0.25 })
	b.egg(0.8, 1.3, 0.8, CF(0, 0.62, 0), c1, GLASS, sway(2, 0.14), { Transparency = 0.25 })
	b.egg(0.7, 0.62, 0.7, CF(0, -0.3, 0), c2, NEON, bob(3, 0.08))
	b.eyes(-0.05, -0.7, 0.24, 0.26)
	for i = 0, 2 do
		b.ball(0.2, I, c2, GLASS, around(1.2, 1.3, i * 2.1, sin(i) * 0.5))
	end
end
function F.gear(b, c1, c2)
	b.disc(1.5, 0.34, CF(0, 0, 0) * ANG(rad(90), 0, 0), c1, METAL, spin(1.4))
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
function F.sprout(b, c1, c2)
	b.egg(1, 1.1, 0.95, CF(0, -0.25, 0), c1, SMOOTH)
	b.eyes(-0.1, -0.45, 0.2, 0.22)
	for i = 0, 4 do
		local a = i / 5 * pi * 2
		b.egg(
			0.24,
			1.15,
			0.5,
			CF(cos(a) * 0.12, 0.35, sin(a) * 0.12) * ANG(sin(a) * 0.8, 0, -cos(a) * 0.8),
			i % 2 == 0 and c2 or c1,
			SMOOTH,
			function(t, s) return ANG(sin(t * 1.5 + i) * 0.12, 0, 0) * CF(0, 0.45 * s, 0) end
		)
	end
	for i = 0, 3 do
		local a = i / 4 * pi * 2 + 0.4
		b.box(
			0.12,
			0.7,
			0.12,
			CF(cos(a) * 0.35, -0.95, sin(a) * 0.35) * ANG(sin(a) * -0.4, 0, cos(a) * 0.4),
			Color3.fromRGB(150, 110, 80),
			SMOOTH,
			sway(2, 0.15, "x", i)
		)
	end
end
function F.shard(b, c1, c2)
	b.box(0.9, 0.9, 0.9, ANG(rad(45), 0, rad(35.3)), c1, GLASS, spin(0.8), { Transparency = 0.2 })
	b.box(0.42, 0.42, 0.42, ANG(rad(45), 0, rad(35.3)), c2, NEON, spin(-1.4))
	for i = 0, 4 do
		b.box(0.18, 0.55, 0.12, I, c1, GLASS, function(t, s)
			local a = t * 1.1 + i / 5 * pi * 2
			return CF(cos(a) * 1.15 * s, sin(t * 2 + i) * 0.3 * s, sin(a) * 1.15 * s) * ANG(0.3, -a, 0.5)
		end)
	end
	b.eyes(0.1, -0.68, 0.18, 0.18)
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
function F.wisp(b, c1, c2)
	b.ball(0.95, I, c1, NEON, bob(3, 0.06))
	b.ball(1.5, I, c1, GLASS, nil, { Transparency = 0.7 })
	b.eyes(0.05, -0.46, 0.18, 0.22)
	for i = 1, 7 do
		b.ball(
			0.5 - i * 0.05,
			I,
			i % 2 == 0 and c2 or c1,
			NEON,
			function(t, s) return CF(sin(t * 3 - i * 0.55) * 0.28 * s, (0.1 + sin(t * 2 - i * 0.4) * 0.16) * s, (0.35 + i * 0.32) * s) end,
			{ Transparency = i * 0.1 }
		)
	end
	for i = 0, 1 do
		b.box(0.06, 0.5, 0.06, CF(i == 0 and -0.3 or 0.3, 0.62, 0) * ANG(0, 0, i == 0 and 0.4 or -0.4), c2, SMOOTH, sway(4, 0.2, nil, i))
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
function F.galaxy(b, c1, c2)
	b.ball(0.7, I, c2, NEON)
	b.eyes(0.03, -0.34, 0.13, 0.17)
	for arm = 0, 1 do
		for i = 1, 8 do
			b.ball(0.34 - i * 0.022, I, i % 3 == 0 and WHITE or c1:Lerp(c2, 1 - i / 8), NEON, function(t, s)
				local a = t * 0.9 + arm * pi + i * 0.42
				local r = (0.42 + i * 0.13) * s
				return ANG(0.45, 0, 0.2) * CF(cos(a) * r, sin(t * 2 + i) * 0.04 * s, sin(a) * r)
			end)
		end
	end
	b.disc(2.6, 0.04, ANG(0.45, 0, 0.2), c1, GLASS, nil, { Transparency = 0.75 })
end
function F.mirror(b, c1, c2)
	b.disc(1.7, 0.14, ANG(rad(90), 0, 0), c2, METAL, sway(1.2, 0.3, "z"))
	b.disc(1.45, 0.18, ANG(rad(90), 0, 0), c1, GLASS, sway(1.2, 0.3, "z"), { Reflectance = 0.4 })
	b.eyes(0.1, -0.16, 0.28, 0.26)
	for i = 0, 7 do
		local a = i / 8 * pi * 2
		b.box(0.3, 0.3, 0.12, ANG(0, 0, a) * CF(0, 1.02, 0) * ANG(0, 0, pi / 4), i % 2 == 0 and c2 or c1, SMOOTH, sway(2, 0.25, "x", i))
	end
	b.box(0.2, 0.75, 0.16, CF(0, -1.35, 0), c2, METAL)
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
function F.heron(b, c1, c2)
	b.egg(0.85, 0.75, 1.3, CF(0, 0.1, 0.1), c1, METAL)
	for i = 0, 2 do
		b.box(
			0.18,
			0.42,
			0.18,
			CF(0, 0.45 + i * 0.32, -0.55 - (i == 1 and 0.12 or 0)) * ANG(i == 1 and 0 or 0.3, 0, 0),
			c2,
			SMOOTH,
			sway(1.8, 0.08, "x", i)
		)
	end
	b.ball(0.46, CF(0, 1.42, -0.6), c1, METAL)
	b.wedge(0.12, 0.14, 0.8, CF(0, 1.4, -1.15), c2, SMOOTH)
	b.eyes(1.5, -0.78, 0.17, 0.14)
	b.box(0.08, 1.3, 0.08, CF(0, -0.75, 0.1), c2, METAL)
	b.disc(0.42, 0.12, CF(0, -1.42, 0.1) * ANG(rad(90), 0, 0), c2, METAL, spin(2))
	b.box(0.07, 1, 0.07, CF(0.25, -0.2, 0.1), c2, METAL, function(t, s) return ANG(0, 0, sin(t * 3.9) * 0.5) * CF(0, -0.5 * s, 0) end)
	b.ball(0.26, CF(0.25, -0.2, 0.1), c1, NEON, function(t, s) return ANG(0, 0, sin(t * 3.9) * 0.5) * CF(0, -1.05 * s, 0) end)
	for _, x in { -1, 1 } do
		b.egg(0.1, 0.55, 1.1, CF(x * 0.44, 0.2, 0.25), c2, SMOOTH, sway(2, 0.12, "z", x))
	end
end
function F.ribbon(b, c1, c2)
	for i = 0, 13 do
		b.box(0.55 - math.abs(i - 5) * 0.028, 0.07, 0.36, I, c1:Lerp(c2, i / 13), i % 4 == 0 and NEON or SMOOTH, function(t, s)
			local u = i * 0.32 - 1.5
			return CF(sin(t * 2.2 - i * 0.45) * 0.42 * s, cos(t * 1.7 - i * 0.4) * 0.34 * s, u * 0.72 * s)
				* ANG(cos(t * 1.7 - i * 0.4) * 0.5, sin(t * 2.2 - i * 0.45) * 0.4, sin(t * 2 - i * 0.5) * 0.9)
		end)
	end
	b.ball(0.5, I, c2, SMOOTH, function(t, s) return CF(sin(t * 2.2 + 0.4) * 0.42 * s, cos(t * 1.7 + 0.4) * 0.34 * s, -1.35 * s) end)
	for _, x in { -0.13, 0.13 } do
		b.ball(
			0.14,
			I,
			INK,
			SMOOTH,
			function(t, s) return CF((sin(t * 2.2 + 0.4) * 0.42 + x) * s, (cos(t * 1.7 + 0.4) * 0.34 + 0.08) * s, -1.56 * s) end
		)
	end
end
function F.hourglass(b, c1, c2)
	local turn = function(t: number)
		local k = t % 6
		return ANG(0, 0, (math.floor(t / 6) + (k > 5.4 and (k - 5.4) / 0.6 or 0)) * pi)
	end
	for _, y in { -1, 1 } do
		b.disc(1.3, 0.2, I, c2, METAL, function(t, s) return turn(t) * CF(0, y * 1.05 * s, 0) end)
		b.egg(1.05, 1.1, 1.05, I, c1, GLASS, function(t, s) return turn(t) * CF(0, y * 0.5 * s, 0) end, { Transparency = 0.5 })
		b.egg(0.68, 0.5, 0.68, I, c1, NEON, function(t, s) return turn(t) * CF(0, y * 0.52 * s, 0) end)
	end
	for i = 0, 2 do
		local a = i / 3 * pi * 2
		b.box(0.1, 2, 0.1, I, c2, METAL, function(t, s) return turn(t) * CF(cos(a) * 0.55 * s, 0, sin(a) * 0.55 * s) end)
	end
	b.eyes(0.02, -0.62, 0.17, 0.2)
end
function F.liquid(b, c1, c2)
	for i = 0, 6 do
		b.ball(
			0.95 - i * 0.09,
			I,
			i % 3 == 2 and c2 or c1,
			i % 3 == 2 and NEON or GLASS,
			function(t, s) return CF(sin(t * 1.3 + i * 1.9) * 0.5 * s, cos(t * 1.1 + i * 2.3) * 0.5 * s, sin(t * 0.9 + i * 1.1) * 0.5 * s) end,
			{ Transparency = 0.12 }
		)
	end
	b.eyes(0.1, -0.86, 0.2, 0.25)
	for i = 0, 2 do
		b.ball(0.18, I, c2, NEON, function(t, s)
			local k = (t * 0.6 + i / 3) % 1
			return CF(sin(i * 2.4) * 0.5 * s, (-0.4 + k * 2) * s, cos(i * 2.4) * 0.5 * s)
		end)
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
function F.fish(b, c1, c2)
	b.egg(0.75, 0.95, 1.6, I, c1, METAL, sway(3, 0.12, "y"))
	b.egg(0.8, 0.5, 0.9, CF(0, -0.18, -0.15), c2, SMOOTH, sway(3, 0.12, "y"))
	b.eyes(0.14, -0.66, 0.24, 0.2)
	for i = 0, 1 do
		b.wedge(
			0.08,
			0.7,
			0.6,
			CF(0, i == 0 and 0.28 or -0.28, 1.05) * ANG(i == 0 and -0.5 or 0.5 + pi, 0, 0),
			c2,
			SMOOTH,
			sway(6, 0.45, "y")
		)
	end
	b.wedge(0.08, 0.45, 0.8, CF(0, 0.6, 0.1), c2, SMOOTH, sway(3, 0.12, "y"))
	for _, x in { -1, 1 } do
		b.egg(0.65, 0.07, 0.4, CF(x * 0.55, -0.2, -0.1) * ANG(0, 0, -x * 0.5), c2, SMOOTH, sway(5, 0.4, "z", x))
	end
	for i = 0, 2 do
		b.disc(0.3, 0.86, CF(0, 0.12, -0.15 + i * 0.4) * ANG(0, 0, rad(90)), K.shade(c1, -0.2), METAL, spin(1.5 * (i % 2 == 0 and 1 or -1)))
	end
end
function F.kite(b, c1, c2)
	b.wedge(0.08, 0.95, 0.85, CF(0, 0.45, 0) * ANG(0, pi / 2, 0) * CF(0, 0, 0.42), c1, SMOOTH, sway(2, 0.08))
	b.wedge(0.08, 0.95, 0.85, CF(0, 0.45, 0) * ANG(0, -pi / 2, 0) * CF(0, 0, 0.42), c2, SMOOTH, sway(2, 0.08))
	b.wedge(0.08, 1.25, 0.85, CF(0, -0.65, 0) * ANG(0, pi / 2, 0) * CF(0, 0, 0.42) * ANG(0, 0, pi), c2, SMOOTH, sway(2, 0.08))
	b.wedge(0.08, 1.25, 0.85, CF(0, -0.65, 0) * ANG(0, -pi / 2, 0) * CF(0, 0, 0.42) * ANG(0, 0, pi), c1, SMOOTH, sway(2, 0.08))
	b.eyes(0.15, -0.1, 0.26, 0.24)
	for i = 0, 6 do
		b.box(
			i % 2 == 0 and 0.34 or 0.08,
			0.1,
			0.05,
			I,
			i % 2 == 0 and c1 or INK,
			SMOOTH,
			function(t, s)
				return CF(sin(t * 3 - i * 0.6) * (0.06 + i * 0.06) * s, (-1.4 - i * 0.24) * s, i * 0.08 * s)
					* ANG(0, 0, sin(t * 3 - i * 0.6) * 0.6)
			end
		)
	end
end
function F.mask(b, c1, c2)
	b.egg(1.45, 1.9, 0.6, I, c1, SMOOTH, sway(1.1, 0.14, "y"))
	b.box(1.05, 0.14, 0.3, CF(0, 0.52, -0.22), c2, SMOOTH, sway(1.1, 0.14, "y"))
	for _, x in { -0.32, 0.32 } do
		b.egg(0.36, 0.2, 0.2, CF(x, 0.2, -0.26) * ANG(0, 0, x > 0 and 0.25 or -0.25), INK, SMOOTH, sway(1.1, 0.14, "y"))
		b.ball(0.12, CF(x, 0.2, -0.37), c2, NEON, sway(1.1, 0.14, "y"))
	end
	b.box(0.5, 0.09, 0.2, CF(0, -0.42, -0.26), INK, SMOOTH, sway(1.1, 0.14, "y"))
	for i = 0, 4 do
		local a = -0.9 + i * 0.45
		b.egg(0.16, 0.8, 0.1, ANG(0, 0, a) * CF(0, 1.15, 0.1), i % 2 == 0 and c2 or c1, SMOOTH, sway(2, 0.12, "x", i))
	end
	for i = 0, 1 do
		b.ball(0.24, I, c2, NEON, around(1.2, 1.4, i * pi, 0))
	end
end
function F.stitch(b, c1, c2)
	for i = 0, 9 do
		b.box(0.12, 0.12, 0.5, I, i % 2 == 0 and c1 or c2, NEON, function(t, s)
			local a = t * 1.2 + i * 0.63
			return CF(cos(a) * 1 * s, sin(a * 2) * 0.55 * s, sin(a) * 1 * s) * ANG(0, -a, 0.6)
		end)
	end
	for _, x in { -0.55, 0.55 } do
		b.box(
			0.7,
			0.7,
			0.7,
			CF(x, 0, 0) * ANG(rad(45), 0, rad(35.3)),
			x < 0 and c1 or c2,
			GLASS,
			spin(x < 0 and 1 or -1),
			{ Transparency = 0.15 }
		)
	end
	b.eyes(0.02, -0.55, 0.55, 0.22)
end
function F.anchor(b, c1, c2)
	b.box(0.26, 1.9, 0.26, I, c1, METAL, sway(1.1, 0.16))
	b.box(1.15, 0.2, 0.2, CF(0, 0.55, 0), c1, METAL, sway(1.1, 0.16))
	for i = 0, 5 do
		local a = i / 6 * pi * 2
		b.box(0.34, 0.14, 0.14, CF(0, 1.15, 0) * ANG(0, 0, a) * CF(0, 0.26, 0), c2, NEON, nil)
	end
	for i = -2, 2 do
		b.box(0.5, 0.24, 0.24, ANG(0, 0, i * 0.42) * CF(0, -1, 0), c1, METAL, nil)
	end
	for _, x in { -1, 1 } do
		b.wedge(0.24, 0.42, 0.42, CF(x * 0.92, -0.42, 0) * ANG(0, x * -pi / 2, 0), c2, SMOOTH)
	end
	b.eyes(0.15, -0.2, 0.2, 0.22)
	for i = 0, 3 do
		b.ball(0.2, I, c2, GLASS, around(1.3, 0.8, i * 1.57, 0.2))
	end
end
function F.lantern(b, c1, c2)
	for i = 0, 3 do
		local a = i / 4 * pi * 2 + pi / 4
		b.box(0.1, 1.2, 0.1, CF(cos(a) * 0.55, 0, sin(a) * 0.55), INK, METAL, sway(1.4, 0.1))
	end
	b.box(1, 0.14, 1, CF(0, -0.62, 0), INK, METAL, sway(1.4, 0.1))
	b.box(1.05, 0.14, 1.05, CF(0, 0.62, 0), INK, METAL, sway(1.4, 0.1))
	b.box(0.6, 0.35, 0.6, CF(0, 0.84, 0) * ANG(0, pi / 4, 0), INK, METAL, sway(1.4, 0.1))
	b.box(0.82, 1.1, 0.82, I, c2, GLASS, sway(1.4, 0.1), { Transparency = 0.65 })
	b.egg(
		0.5,
		0.72,
		0.5,
		CF(0, -0.05, 0),
		c1,
		NEON,
		function(t, s) return CF(0, sin(t * 7) * 0.03 * s, 0) * ANG(0, 0, sin(t * 5) * 0.1) end
	)
	b.eyes(0.04, -0.36, 0.14, 0.17)
	for i = 0, 3 do
		b.ball(0.12, I, c1, NEON, function(t, s)
			local k = (t * 0.35 + i / 4) % 1
			return CF(sin(k * 9 + i) * 0.4 * s, (0.9 + k * 1.1) * s, 0)
		end)
	end
end
function F.ray(b, c1, c2)
	b.egg(1, 0.4, 1.5, I, c1, SMOOTH, bob(1.8, 0.08))
	for _, x in { -1, 1 } do
		b.wedge(
			0.12,
			1.3,
			1.25,
			CF(x * 0.35, 0, 0.05),
			c1,
			SMOOTH,
			function(t, s) return ANG(0, 0, -x * (1.5 + sin(t * 1.8) * 0.35)) * CF(0, 0.6 * s, 0) end
		)
		b.wedge(
			0.08,
			0.6,
			0.6,
			CF(x * 0.5, 0.05, -0.1),
			c2,
			NEON,
			function(t, s) return ANG(0, 0, -x * (1.5 + sin(t * 1.8) * 0.35)) * CF(0, 0.6 * s, 0) end
		)
	end
	b.eyes(0.12, -0.68, 0.24, 0.17)
	for i = 0, 4 do
		b.box(
			0.09,
			0.07,
			0.34,
			I,
			i % 2 == 0 and c1 or c2,
			SMOOTH,
			function(t, s) return CF(sin(t * 2.4 - i * 0.5) * 0.08 * i * s, 0, (0.9 + i * 0.3) * s) end
		)
	end
	for i = 0, 3 do
		b.ball(0.1, CF((i - 1.5) * 0.22, 0.2, 0.15 + (i % 2) * 0.25), WHITE, NEON, bob(1.8, 0.08))
	end
end
function F.needle(b, c1, c2)
	b.box(0.2, 2.7, 0.2, ANG(0, pi / 4, 0), c2, METAL, spin(2))
	for _, p in { 0.55, -0.55 } do
		b.box(0.5, 0.5, 0.5, CF(0, p, 0) * ANG(rad(45), 0, rad(35.3)), c1, GLASS, spin(p * 3), { Transparency = 0.2 })
	end
	b.ball(0.5, I, c1, NEON)
	b.eyes(0.02, -0.26, 0.12, 0.15)
	for i = 0, 2 do
		for j = 0, 5 do
			b.box(0.26, 0.05, 0.05, I, c1, NEON, function(t, s)
				local a = t * (0.8 + i * 0.3) + j / 6 * pi * 2
				return ANG(i * 0.6, 0, i * 0.5)
					* CF(cos(a) * (0.7 + i * 0.22) * s, 0, sin(a) * (0.7 + i * 0.22) * s)
					* ANG(0, -a + pi / 2, 0)
			end)
		end
	end
end
function F.impossible(b, c1, c2)
	for i = 0, 2 do
		local a = i / 3 * pi * 2
		b.box(0.36, 2, 0.36, ANG(0, 0, a) * CF(0.62, 0, 0), i == 0 and c1 or i == 1 and c2 or c1:Lerp(c2, 0.5), SMOOTH, nil)
		b.box(0.36, 0.36, 0.9, ANG(0, 0, a) * CF(0.62, 0.95, 0.3), i == 0 and c2 or c1, SMOOTH, nil)
	end
	b.ball(0.5, I, c2, NEON, bob(2, 0.1))
	b.eyes(0.02, -0.26, 0.13, 0.16, bob(2, 0.1))
	for i = 0, 3 do
		b.box(0.22, 0.22, 0.22, I, i % 2 == 0 and c1 or c2, NEON, around(1.5, 0.9, i * 1.57, 0.3, 0.4))
	end
end
function F.sun(b, c1, c2)
	b.ball(1.3, I, c2, SMOOTH)
	for i = 0, 3 do
		local a = i / 4 * pi * 2
		b.box(1.02, 0.1, 1.02, I, c1, NEON, function(t, s) return ANG(a * 0.5, t * 0.8 + a, a) end, { Transparency = 0.1 })
	end
	for i = 0, 9 do
		b.wedge(
			0.12,
			0.55,
			0.24,
			I,
			c1,
			NEON,
			function(t, s)
				return ANG(0, 0, i / 10 * pi * 2 + t * 0.4) * CF(0, (1.05 + sin(t * 3 + i) * 0.08) * s, 0) * ANG(0, i % 2 * pi, 0)
			end
		)
	end
	for _, x in { -0.22, 0.22 } do
		b.egg(0.2, 0.28, 0.1, CF(x, 0.08, -0.62), c1, NEON)
	end
end
function F.shardchoir(b, c1, c2)
	for i = 0, 6 do
		local y = (i % 3 - 1) * 0.35
		b.wedge(0.16, 0.95 - i * 0.04, 0.42, I, i % 2 == 0 and c1 or c2, i % 2 == 0 and GLASS or NEON, function(t, s)
			local a = i / 7 * pi * 2 + t * 0.5
			return CF(cos(a) * 0.85 * s, (y + sin(t * 2.2 + i) * 0.16) * s, sin(a) * 0.85 * s) * ANG(0, -a, sin(t + i) * 0.2)
		end)
	end
	b.ball(0.7, I, c1, NEON, bob(2.2, 0.08))
	b.eyes(0.04, -0.36, 0.15, 0.2, bob(2.2, 0.08))
	b.egg(0.16, 0.2, 0.1, CF(0, -0.17, -0.34), INK, SMOOTH, bob(2.2, 0.08))
end
function F.stag(b, c1, c2)
	b.egg(0.75, 0.85, 1.5, CF(0, 0, 0.1), c1, SMOOTH)
	b.egg(0.42, 1, 0.45, CF(0, 0.55, -0.68) * ANG(-0.5, 0, 0), c1, SMOOTH)
	b.egg(0.44, 0.46, 0.72, CF(0, 1.02, -1), K.shade(c1, 0.2), SMOOTH)
	b.eyes(1.1, -1.18, 0.2, 0.15)
	for _, x in { -1, 1 } do
		for z = 0, 1 do
			b.box(0.14, 1, 0.14, CF(x * 0.24, -0.75, z * 0.95 - 0.4), K.shade(c1, -0.15), SMOOTH, sway(4, 0.35, "x", x + z * pi))
		end
		b.box(0.09, 0.9, 0.09, CF(x * 0.32, 1.6, -0.85) * ANG(0, 0, -x * 0.45), c2, NEON)
		b.box(0.08, 0.5, 0.08, CF(x * 0.62, 1.75, -0.95) * ANG(-0.7, 0, -x * 1), c2, NEON)
		b.box(0.08, 0.45, 0.08, CF(x * 0.42, 1.45, -1) * ANG(-1.1, 0, -x * 0.3), c2, NEON)
	end
	for i = 0, 3 do
		b.egg(0.1, 0.5, 0.26, CF(0, 0.45 - i * 0.05, -0.3 + i * 0.4), c2, NEON, sway(2, 0.4, "x", i), { Transparency = 0.25 })
	end
end
function F.carousel(b, c1, c2)
	b.disc(1.8, 0.2, CF(0, -0.8, 0), c1, SMOOTH, spin(0.8))
	b.disc(1.9, 0.14, CF(0, 0.75, 0), c1, SMOOTH, spin(0.8))
	b.egg(1.7, 0.7, 1.7, CF(0, 0.85, 0), c2, SMOOTH)
	b.ball(0.3, CF(0, 1.35, 0), c1, NEON)
	b.disc(0.5, 1.5, I, c2, METAL)
	b.eyes(1, -0.72, 0.22, 0.2)
	for i = 0, 4 do
		local arm = function(t: number, s: number)
			local a = t * 0.8 + i / 5 * pi * 2
			return CF(cos(a) * 0.68 * s, 0, sin(a) * 0.68 * s) * ANG(0, -a, 0)
		end
		b.box(0.05, 1.5, 0.05, I, c2, METAL, arm)
		b.egg(
			0.2,
			0.3,
			0.48,
			I,
			i % 2 == 0 and c1 or WHITE,
			SMOOTH,
			function(t, s) return arm(t, s) * CF(0, sin(t * 3 + i * 1.3) * 0.28 * s, 0) end
		)
	end
end
function F.book(b, c1, c2)
	for _, x in { -1, 1 } do
		b.box(
			1,
			0.1,
			1.35,
			CF(0, -0.1, 0),
			c2,
			SMOOTH,
			function(t, s) return ANG(0, 0, x * (0.35 + sin(t * 1.6) * 0.12)) * CF(x * 0.5 * s, 0, 0) end
		)
		b.box(
			0.92,
			0.18,
			1.22,
			CF(0, 0.04, 0),
			c1,
			SMOOTH,
			function(t, s) return ANG(0, 0, x * (0.35 + sin(t * 1.6) * 0.12)) * CF(x * 0.47 * s, 0, 0) end
		)
	end
	for i = 0, 2 do
		b.box(0.9, 0.02, 1.18, CF(0, 0.12, 0), WHITE, SMOOTH, function(t, s)
			local k = (t * 0.35 + i / 3) % 1
			return ANG(0, 0, 0.4 + k * (pi - 0.8)) * CF(0.46 * s, 0, 0)
		end)
	end
	b.eyes(0.62, -0.5, 0.24, 0.24, bob(1.6, 0.08))
	for i = 0, 4 do
		b.box(0.12, 0.04, 0.12, I, c2, NEON, function(t, s)
			local k = (t * 0.3 + i / 5) % 1
			return CF(sin(k * 7 + i * 2) * 0.6 * s, (0.3 + k * 1.5) * s, cos(k * 5 + i) * 0.4 * s) * ANG(t, t, 0)
		end)
	end
end
function F.serpent(b, c1, c2)
	for i = 0, 11 do
		b.egg(
			0.8 - i * 0.045,
			0.72 - i * 0.042,
			0.55,
			I,
			i % 2 == 0 and c1 or K.shade(c1, 0.14),
			SMOOTH,
			function(t, s)
				return CF(sin(t * 1.8 - i * 0.55) * 0.55 * s, sin(t * 1.3 - i * 0.4) * 0.3 * s, (-1.2 + i * 0.34) * s)
					* ANG(0, cos(t * 1.8 - i * 0.55) * -0.6, 0)
			end
		)
		if i % 3 == 1 then
			b.wedge(
				0.06,
				0.45,
				0.4,
				I,
				c2,
				NEON,
				function(t, s)
					return CF(sin(t * 1.8 - i * 0.55) * 0.55 * s, (sin(t * 1.3 - i * 0.4) * 0.3 + 0.5) * s, (-1.2 + i * 0.34) * s)
				end
			)
		end
	end
	local head = function(t: number, s: number) return CF(sin(t * 1.8 + 0.55) * 0.55 * s, sin(t * 1.3 + 0.4) * 0.3 * s, -1.6 * s) end
	b.egg(0.85, 0.68, 0.95, I, c1, SMOOTH, head)
	for _, x in { -0.3, 0.3 } do
		b.ball(0.2, I, c2, NEON, function(t, s) return head(t, s) * CF(x * s, 0.14 * s, -0.3 * s) end)
	end
end
function F.crown(b, c1, c2)
	for i = 0, 9 do
		local a = i / 10 * pi * 2
		b.box(0.56, 0.4, 0.14, I, c1, METAL, function(t, s) return ANG(0, a + t * 0.5, 0) * CF(0, -0.35 * s, 0.82 * s) end)
	end
	for i = 0, 4 do
		local a = i / 5 * pi * 2
		b.wedge(
			0.14,
			0.85,
			0.3,
			I,
			c1,
			METAL,
			function(t, s) return ANG(0, a + t * 0.5, 0) * CF(0, 0.22 * s, 0.82 * s) * ANG(0, pi / 2, 0) end
		)
		b.ball(0.24, I, c2, NEON, function(t, s) return ANG(0, a + t * 0.5, 0) * CF(0, (0.75 + sin(t * 3 + i) * 0.08) * s, 0.82 * s) end)
	end
	b.ball(0.85, CF(0, 0, 0), c2, SMOOTH, bob(2, 0.06))
	b.eyes(0.08, -0.42, 0.19, 0.24, bob(2, 0.06))
	for i = 0, 2 do
		b.box(0.14, 0.14, 0.14, I, WHITE, NEON, around(1.35, -0.7, i * 2.1, 0.5, 0.3))
	end
end
function F.cathedral(b, c1, c2)
	for i, d in { { 0, 1.9, 0.6 }, { -0.62, 1.25, 0.46 }, { 0.62, 1.25, 0.46 }, { 0, 1.1, 0.46, 0.55 } } do
		b.box(
			d[3],
			d[2],
			d[3],
			CF(d[1], d[2] / 2 - 1, d[4] or 0),
			i % 2 == 1 and c1 or K.shade(c1, 0.2),
			GLASS,
			nil,
			{ Transparency = 0.15 }
		)
		b.box(
			d[3] * 0.7,
			d[3] * 0.7,
			d[3] * 0.7,
			CF(d[1], d[2] - 0.9, d[4] or 0) * ANG(rad(45), 0, rad(35.3)),
			c2,
			NEON,
			spin(0.6 + i * 0.2)
		)
	end
	b.disc(0.44, 0.1, CF(0, 0.2, -0.32) * ANG(rad(90), 0, 0), c2, NEON, spin(0.5))
	b.eyes(-0.3, -0.34, 0.14, 0.17)
	for i = 0, 5 do
		b.box(0.05, 0.6, 0.3, I, i % 2 == 0 and c1 or c2, GLASS, around(1.4, 0.5, i * 1.05, sin(i * 2) * 0.4), { Transparency = 0.2 })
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
function F.engineheart(b, c1, c2)
	b.box(0.75, 0.75, 0.75, ANG(rad(45), 0, rad(35.3)), c1, NEON, spin(0.9))
	b.ball(1.35, I, c2, GLASS, nil, { Transparency = 0.65 })
	for r = 0, 2 do
		for j = 0, 7 do
			b.box(0.5 + r * 0.14, 0.12, 0.16, I, r % 2 == 0 and c1 or c2, j % 4 == 0 and NEON or METAL, function(t, s)
				local a = t * (0.5 + r * 0.25) * (r % 2 == 0 and 1 or -1) + j / 8 * pi * 2
				local R = 0.95 + r * 0.28
				return ANG(r * 1.05 + sin(t * 0.4) * 0.2, 0, r * 0.7) * CF(cos(a) * R * s, 0, sin(a) * R * s) * ANG(0, -a + pi / 2, 0)
			end)
		end
	end
	b.eyes(0.04, -0.6, 0.18, 0.22)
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
			node.base = ANG(0, 0, pi) * node.base
			local a = node.anim
			if a then node.anim = function(t, sc) return a(-t, sc) end end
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
