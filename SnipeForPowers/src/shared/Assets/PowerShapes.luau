--!nonstrict
--[[ Simple, instantly readable bodies: a power called Magnet is a magnet. Same units as PowerModels (body radius 1, front = -Z).
	Every shape draws through `group`, which moves all its parts together so the picture never falls apart. ]]
local K = require(script.Parent.Kit)
local CF, ANG, V3 = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, pi, rad, abs = math.sin, math.cos, math.pi, math.rad, math.abs
local NEON, GLASS, SMOOTH, METAL = K.Neon, K.Glass, K.Smooth, K.Metal
local RGB = Color3.fromRGB
local I = CF()
local INK, WHITE, GOLD = RGB(24, 22, 48), RGB(255, 255, 255), RGB(255, 205, 84)
local WOOD, LEAF, STEEL = RGB(146, 98, 62), RGB(104, 196, 98), RGB(150, 160, 184)
local FLAT = ANG(rad(90), 0, 0) -- turns an upright disc to face the viewer
local F: { [string]: (any, Color3, Color3) -> () } = {}

local function float(t: number, s: number): CFrame return CF(0, sin(t * 2) * 0.06 * s, 0) * ANG(0, sin(t * 1.1) * 0.2, sin(t * 1.6) * 0.05) end
local function bobbing(t: number, s: number): CFrame return CF(0, sin(t * 2) * 0.06 * s, 0) end
local function turned(yaw: number, pitch: number?)
	return function(t: number, s: number) return float(t, s) * ANG(pitch or 0, yaw, 0) end
end
local function spinZ(speed: number)
	return function(t: number) return ANG(0, 0, t * speed) end
end
local function group(b: any, G: any?): any
	local g: any = {}
	local move = G or float
	local function wrap(base: CFrame, own: any?)
		local p = base.Position
		return function(t: number, s: number)
			local m = CF(p * s)
			local cf = CF(p * -s) * move(t, s) * m
			return own and cf * own(t, s) or cf
		end
	end
	function g.box(w, h, d, base, c, mat, own, props) return b.box(w, h, d, base, c, mat or SMOOTH, wrap(base, own), props) end
	function g.egg(w, h, d, base, c, mat, own, props) return b.egg(w, h, d, base, c, mat or SMOOTH, wrap(base, own), props) end
	function g.wedge(w, h, d, base, c, mat, own, props) return b.wedge(w, h, d, base, c, mat or SMOOTH, wrap(base, own), props) end
	function g.ball(d, base, c, mat, own, props) return b.ball(d, base, c, mat or SMOOTH, wrap(base, own), props) end
	function g.disc(d, h, base, c, mat, own, props) return b.disc(d, h, base, c, mat or SMOOTH, wrap(base, own), props) end
	-- a coin facing the viewer
	function g.coin(d, h, x, y, z, c, mat, props) return g.disc(d, h, CF(x, y, z) * FLAT, c, mat, nil, props) end
	-- an upright triangle, point on top
	function g.tri(w, h, d, base, c, mat, props)
		for _, m in { -1, 1 } do
			g.wedge(d, h, w / 2, base * CF(m * w / 4, 0, 0) * ANG(0, -m * pi / 2, 0), c, mat, nil, props)
		end
	end
	-- a straight bar between two points of the picture plane
	function g.bar(x1, y1, x2, y2, z, w, d, c, mat, props)
		local dx, dy = x2 - x1, y2 - y1
		return g.box(
			math.sqrt(dx * dx + dy * dy),
			w,
			d,
			CF((x1 + x2) / 2, (y1 + y2) / 2, z) * ANG(0, 0, math.atan2(dy, dx)),
			c,
			mat,
			nil,
			props
		)
	end
	-- part of a ring in the picture plane; angles in degrees
	function g.arc(r, a1, a2, n, thick, d, base, c, mat, props)
		local len = r * rad(abs(a2 - a1)) / n * 1.12 + thick * 0.12
		for i = 0, n - 1 do
			local a = rad(a1 + (a2 - a1) * (i + 0.5) / n)
			g.box(thick, len, d, base * ANG(0, 0, a) * CF(r, 0, 0), c, mat, nil, props)
		end
	end
	function g.eyes(y, z, gap, size, white)
		for _, x in { -gap, gap } do
			g.egg(size * 0.8, size, size * 0.5, CF(x, y, z), white and WHITE or INK, white and NEON or SMOOTH)
			if not white then g.ball(size * 0.3, CF(x + size * 0.14, y + size * 0.2, z - size * 0.22), WHITE, NEON) end
		end
	end
	function g.asleep(y, z, gap, size)
		for _, x in { -gap, gap } do
			g.box(size, size * 0.22, 0.05, CF(x, y, z) * ANG(0, 0, x > 0 and 0.18 or -0.18), INK)
		end
	end
	function g.smile(y, z, w) g.egg(w, w * 0.42, 0.08, CF(0, y, z), INK) end
	return g
end
local function orbit(b: any, n: number, size: number, r: number, speed: number, y: number, c: Color3, mat: any?, cube: boolean?)
	for i = 0, n - 1 do
		local function path(t: number, s: number)
			local a = t * speed + i / n * pi * 2
			return CF(cos(a) * r * s, (y + sin(t * 1.7 + i * 2) * 0.18) * s, sin(a) * r * s) * ANG(t, t * 0.7, 0)
		end
		if cube then
			b.box(size, size, size, I, c, mat or NEON, path)
		else
			b.ball(size, I, c, mat or NEON, path)
		end
	end
end
local function rising(b: any, n: number, size: number, x: number, y0: number, y1: number, c: Color3, mat: any?)
	for i = 0, n - 1 do
		b.ball(size, I, c, mat or NEON, function(t, s)
			local k = (t * 0.45 + i / n) % 1
			return CF((x + sin(k * 7 + i * 2) * 0.22) * s, (y0 + (y1 - y0) * k) * s, -0.1 * s)
		end)
	end
end

---------------------------------------------------------------- nature and weather
function F.droplet(b, c1, c2)
	local g = group(b)
	for _, d in
		{
			{ 1.6, -0.35 },
			{ 1.48, -0.1 },
			{ 1.3, 0.14 },
			{ 1.1, 0.36 },
			{ 0.9, 0.56 },
			{ 0.7, 0.75 },
			{ 0.51, 0.92 },
			{ 0.33, 1.08 },
			{ 0.17, 1.22 },
		}
	do
		g.ball(d[1], CF(0, d[2], 0), c1)
	end
	g.egg(0.3, 0.5, 0.12, CF(0.45, -0.02, -0.62) * ANG(0, 0, 0.35), WHITE, NEON)
	g.eyes(-0.3, -0.78, 0.26, 0.28)
	g.smile(-0.62, -0.76, 0.24)
	orbit(b, 3, 0.2, 1.25, 1.2, -0.2, c2)
end
function F.sprout(b, c1, c2)
	local g = group(b)
	g.disc(1.15, 0.9, CF(0, -0.75, 0), RGB(206, 116, 78))
	g.disc(1.4, 0.26, CF(0, -0.3, 0), RGB(226, 138, 96))
	g.disc(1.15, 0.06, CF(0, -0.15, 0), RGB(94, 64, 48))
	g.eyes(-0.72, -0.56, 0.24, 0.24)
	g.smile(-0.98, -0.56, 0.2)
	g.box(0.16, 0.95, 0.16, CF(0, 0.3, 0), LEAF)
	for i, d in { { -0.55, 0.45, 0.9 }, { 0.55, 0.6, -0.9 }, { -0.35, 1.05, 0.55 }, { 0.35, 1.15, -0.55 } } do
		g.egg(
			0.5,
			1.15,
			0.18,
			CF(d[1], d[2], 0) * ANG(0, 0, d[3]),
			i % 2 == 0 and c2 or c1,
			SMOOTH,
			function(t) return ANG(0, 0, sin(t * 2 + i) * 0.1) end
		)
	end
end
function F.mushroom(b, c1, c2)
	local g = group(b)
	g.egg(1.05, 1.5, 1, CF(0, -0.6, 0), RGB(255, 243, 222))
	g.egg(2.3, 1.35, 2.1, CF(0, 0.45, 0), c1)
	g.disc(1.9, 0.12, CF(0, 0.12, 0), K.shade(c1, 0.35))
	for _, d in { { -0.6, 0.55, -0.82, 0.42 }, { 0.15, 0.85, -0.82, 0.5 }, { 0.75, 0.42, -0.72, 0.34 }, { -0.1, 0.3, -1, 0.3 } } do
		g.egg(d[4], d[4] * 0.9, 0.16, CF(d[1], d[2], d[3]), WHITE)
	end
	g.asleep(-0.42, -0.5, 0.2, 0.22)
	g.smile(-0.66, -0.5, 0.16)
	rising(b, 5, 0.13, 0, 0.9, 2, c2)
end
function F.clover(b, c1, c2)
	local g = group(b)
	g.bar(0.05, -0.3, 0.35, -1.5, 0.1, 0.16, 0.16, K.shade(c1, -0.25))
	for i = 0, 3 do
		local arm = ANG(0, 0, rad(45 + i * 90))
		local c = i % 2 == 0 and c1 or K.shade(c1, 0.16)
		for _, x in { -0.24, 0.24 } do
			g.egg(0.72, 1, 0.34, arm * CF(x, 0.82, 0) * ANG(0, 0, x > 0 and -0.35 or 0.35), c)
		end
		g.box(0.06, 0.7, 0.05, arm * CF(0, 0.72, -0.18), K.shade(c1, 0.4))
	end
	g.ball(0.8, CF(0, 0, -0.08), c2)
	g.eyes(0.05, -0.45, 0.15, 0.2)
	g.smile(-0.14, -0.46, 0.14)
end
function F.tree(b, c1, c2)
	local g = group(b)
	g.disc(0.72, 1.5, CF(0, -0.75, 0), WOOD)
	for _, x in { -1, 1 } do
		g.bar(x * 0.2, -0.65, x * 0.85, -0.2, 0, 0.18, 0.18, WOOD)
		g.egg(0.5, 0.26, 0.6, CF(x * 0.3, -1.45, -0.1), K.shade(WOOD, -0.15))
	end
	for i, d in { { 0, 0.65, 1.6 }, { -0.75, 0.4, 1.1 }, { 0.75, 0.4, 1.1 }, { -0.3, 1.2, 1 }, { 0.4, 1.15, 0.95 } } do
		g.ball(d[3], CF(d[1], d[2], 0.05), i % 2 == 0 and K.shade(c1, 0.15) or c1)
	end
	for _, d in { { -0.5, 0.75 }, { 0.55, 0.6 }, { 0.05, 1.15 }, { 0.85, 0.2 } } do
		g.ball(0.24, CF(d[1], d[2], -0.72), c2)
	end
	g.eyes(-0.45, -0.38, 0.16, 0.22)
	g.smile(-0.72, -0.37, 0.18)
end
function F.metaltree(b, c1, c2)
	local g = group(b)
	g.disc(0.62, 1.4, CF(0, -0.8, 0), STEEL, METAL)
	g.disc(1.1, 0.2, CF(0, -1.45, 0), K.shade(STEEL, -0.25), METAL)
	for i, d in { { 0, 0.85, 1.05 }, { -0.75, 0.15, 0.8 }, { 0.75, 0.15, 0.8 } } do
		local c, way = i == 1 and c1 or c2, i == 1 and 1 or -1
		g.coin(d[3], 0.26, d[1], d[2], 0, c, METAL)
		g.coin(d[3] * 0.4, 0.32, d[1], d[2], 0, WHITE, METAL)
		for j = 0, 5 do
			g.box(
				0.24,
				0.24,
				0.24,
				CF(d[1], d[2], 0),
				c,
				METAL,
				function(t, s) return ANG(0, 0, t * way + j / 6 * pi * 2) * CF(0, d[3] * 0.56 * s, 0) end
			)
		end
	end
	g.eyes(-0.6, -0.33, 0.15, 0.2)
end
function F.island(b, c1, c2)
	local g = group(b)
	for i, d in { { 1.9, 0 }, { 1.5, -0.35 }, { 1, -0.7 }, { 0.5, -1.05 } } do
		g.disc(d[1], 0.4, CF(0, d[2], 0), i % 2 == 0 and WOOD or K.shade(WOOD, 0.12))
	end
	g.disc(2.1, 0.24, CF(0, 0.24, 0), LEAF)
	g.eyes(-0.12, -0.93, 0.28, 0.26)
	g.smile(-0.4, -0.8, 0.22)
	g.disc(0.18, 0.7, CF(-0.35, 0.65, 0.15), WOOD)
	g.ball(0.9, CF(-0.35, 1.25, 0.15), c1)
	g.ball(0.6, CF(0.02, 1.05, 0.2), K.shade(c1, 0.2))
	for i, x in { 0.35, 0.68, -0.75 } do
		g.box(0.06, 0.35, 0.06, CF(x, 0.5, -0.4), LEAF)
		g.ball(0.26, CF(x, 0.72, -0.4), i == 2 and WHITE or c2)
	end
end
function F.kite(b, c1, c2)
	local g = group(b)
	g.wedge(0.1, 0.85, 0.85, CF(-0.425, 0.55, 0) * ANG(0, pi / 2, 0), c1)
	g.wedge(0.1, 0.85, 0.85, CF(0.425, 0.55, 0) * ANG(0, -pi / 2, 0), c2)
	g.wedge(0.1, 1.35, 0.85, CF(-0.425, -0.55, 0) * ANG(0, 0, pi) * ANG(0, -pi / 2, 0), c2)
	g.wedge(0.1, 1.35, 0.85, CF(0.425, -0.55, 0) * ANG(0, 0, pi) * ANG(0, pi / 2, 0), c1)
	g.box(0.07, 2.2, 0.07, CF(0, -0.12, -0.07), WHITE)
	g.box(1.7, 0.07, 0.07, CF(0, 0.12, -0.07), WHITE)
	g.eyes(0.36, -0.1, 0.24, 0.26)
	for i = 0, 5 do
		b.box(
			i % 2 == 0 and 0.4 or 0.08,
			0.14,
			0.06,
			I,
			i % 2 == 0 and c1 or WHITE,
			SMOOTH,
			function(t, s)
				return CF(sin(t * 3 - i * 0.6) * (0.06 + i * 0.05) * s, (-1.35 - i * 0.2) * s, 0) * ANG(0, 0, sin(t * 3 - i * 0.6) * 0.5)
			end
		)
	end
end
function F.rainbow(b, c1, c2)
	local g = group(b)
	for i, c in { RGB(255, 98, 116), RGB(255, 214, 92), RGB(104, 220, 150), RGB(110, 170, 255) } do
		g.arc(1.45 - i * 0.2, 8, 172, 7, 0.22, 0.24, CF(0, -0.15, 0.15 + i * 0.01), c, NEON)
	end
	for i, d in { { 0, -0.55, 1 }, { -0.8, -0.5, 0.85 }, { 0.8, -0.5, 0.85 }, { -0.4, -0.35, 0.8 }, { 0.4, -0.35, 0.8 } } do
		g.egg(d[3], d[3] * 0.85, 0.8, CF(d[1], d[2], -0.15), i % 2 == 0 and WHITE or c1)
	end
	g.eyes(-0.48, -0.62, 0.22, 0.24)
	g.smile(-0.74, -0.6, 0.2)
	orbit(b, 4, 0.16, 1.6, 0.6, 0.6, c2, NEON, true)
end
function F.wave(b, c1, c2)
	local g = group(b)
	g.tri(2.6, 1.3, 1.3, CF(0.1, -0.7, 0), c1)
	g.arc(0.78, -80, 175, 9, 0.62, 1.2, CF(0, 0.35, 0), c1)
	g.arc(0.5, -60, 170, 6, 0.16, 1.24, CF(0, 0.35, 0), K.shade(c1, 0.3))
	for i = 0, 6 do
		local a = rad(35 + i * 24)
		g.ball(0.44 - i % 2 * 0.1, CF(cos(a) * 1.12, 0.35 + sin(a) * 1.12, -0.2 + i % 3 * 0.2), WHITE)
	end
	for i = 0, 3 do
		g.ball(0.36, CF(-0.72 + i * 0.12, 0.15 - i * 0.22, -0.3 + i * 0.15), i % 2 == 0 and WHITE or c2)
	end
	g.eyes(-0.6, -0.7, 0.25, 0.28)
	g.smile(-0.92, -0.68, 0.22)
end
local function funnel(b: any, rings: { { number } }, c1: Color3, c2: Color3, speed: number, bits: Color3)
	for i, r in rings do
		b.disc(r[1], r[2], I, i % 2 == 0 and c2 or c1, SMOOTH, function(t, s)
			local a = t * speed - i * 0.7
			return CF(cos(a) * 0.09 * i * s, r[3] * s, sin(a) * 0.09 * i * s) * ANG(sin(a) * 0.1, 0, cos(a) * 0.1)
		end)
		b.box(r[1] * 0.42, 0.08, 0.1, I, bits, NEON, function(t, s)
			local a = t * speed - i * 0.7
			return CF(cos(a) * 0.09 * i * s, r[3] * s, sin(a) * 0.09 * i * s) * ANG(0, t * speed * 1.6 + i, 0) * CF(0, 0, -r[1] * 0.49 * s)
		end)
	end
end
function F.whirl(b, c1, c2)
	funnel(
		b,
		{ { 2.3, 0.3, 0.5 }, { 1.85, 0.32, 0.18 }, { 1.4, 0.32, -0.15 }, { 0.95, 0.34, -0.5 }, { 0.5, 0.4, -0.88 } },
		c1,
		c2,
		3,
		WHITE
	)
	b.ball(0.95, CF(0, 0.85, 0), c1, SMOOTH, float)
	b.eyes(0.92, -0.44, 0.18, 0.24, float)
	orbit(b, 5, 0.24, 1.2, 3, 0.7, WHITE)
end
function F.tornado(b, c1, c2)
	funnel(b, {
		{ 2.2, 0.34, 1.05 },
		{ 1.85, 0.34, 0.7 },
		{ 1.5, 0.36, 0.34 },
		{ 1.15, 0.36, -0.04 },
		{ 0.82, 0.38, -0.42 },
		{ 0.52, 0.4, -0.82 },
		{ 0.24, 0.45, -1.24 },
	}, c1, c2, 4, WHITE)
	b.eyes(0.42, -0.86, 0.28, 0.32, bobbing)
	orbit(b, 3, 0.26, 1.45, 3, -0.3, WOOD, SMOOTH, true)
	orbit(b, 2, 0.24, 1.5, 2.4, 0.5, LEAF, SMOOTH, true)
end

---------------------------------------------------------------- ice and fire
function F.icecube(b, c1, c2)
	local g = group(b)
	g.box(1.7, 1.7, 1.5, CF(0, -0.05, 0), c1, GLASS, nil, { Transparency = 0.25 })
	g.box(1.1, 1.1, 0.9, CF(0, -0.05, 0), c2, NEON, nil, { Transparency = 0.35 })
	for _, x in { -0.82, 0.82 } do
		g.box(0.12, 1.7, 0.12, CF(x, -0.05, -0.72), WHITE)
		g.box(1.7, 0.12, 0.12, CF(0, x - 0.05, -0.72), WHITE)
	end
	g.box(0.14, 0.5, 0.04, CF(0.5, 0.35, -0.78) * ANG(0, 0, -0.7), WHITE, NEON)
	g.eyes(0.02, -0.82, 0.3, 0.32)
	g.smile(-0.36, -0.8, 0.26)
	for i, x in { -0.55, 0.05, 0.5 } do
		g.egg(0.34, 0.5 - i * 0.06, 0.4, CF(x, 0.75, -0.55), WHITE)
	end
	g.disc(2, 0.08, CF(0, -0.98, 0), c2, GLASS, nil, { Transparency = 0.35 })
	orbit(b, 3, 0.18, 1.45, 0.8, 0.3, WHITE, NEON, true)
end
function F.iceberg(b, c1, c2)
	local g = group(b)
	g.tri(1.7, 2.3, 1, CF(0, 0.25, 0.05), c1)
	g.tri(1.3, 1.5, 0.9, CF(-0.72, -0.15, -0.12), K.shade(c1, 0.14))
	g.tri(1.2, 1.2, 0.9, CF(0.78, -0.3, -0.16), K.shade(c1, -0.1))
	g.tri(0.62, 0.84, 1.06, CF(0, 0.99, 0.05), WHITE)
	g.tri(0.5, 0.58, 0.96, CF(-0.72, 0.32, -0.12), WHITE)
	g.tri(0.48, 0.48, 0.96, CF(0.78, 0.07, -0.16), WHITE)
	g.disc(2.8, 0.22, CF(0, -0.98, 0), c2)
	g.disc(2.3, 0.26, CF(0, -0.96, 0), WHITE)
	g.eyes(-0.3, -0.66, 0.26, 0.3)
	g.smile(-0.62, -0.64, 0.22)
end
function F.snowman(b, c1, c2)
	local g = group(b)
	g.ball(1.5, CF(0, -0.75, 0), WHITE)
	g.ball(1.12, CF(0, 0.2, 0), WHITE)
	g.ball(0.86, CF(0, 0.98, 0), WHITE)
	g.disc(1.05, 0.1, CF(0, 1.32, 0), INK)
	g.disc(0.7, 0.56, CF(0, 1.62, 0), INK)
	g.disc(0.74, 0.14, CF(0, 1.44, 0), c2)
	g.disc(0.92, 0.2, CF(0, 0.62, 0), c2)
	g.box(0.24, 0.62, 0.12, CF(0.3, 0.32, -0.52) * ANG(0.12, 0, 0.15), c2)
	g.egg(0.14, 0.14, 0.6, CF(0, 0.94, -0.62), RGB(255, 140, 50))
	g.eyes(1.08, -0.4, 0.17, 0.17)
	for i = 0, 2 do
		g.ball(0.14, CF(-0.04, 0.3 - i * 0.42, -0.57 - (i == 2 and 0.16 or i * 0.08)), INK)
	end
	for _, x in { -1, 1 } do
		g.bar(x * 0.48, 0.25, x * 1.2, 0.62, 0, 0.1, 0.1, WOOD)
		g.bar(x * 1, 0.52, x * 1.05, 0.85, 0, 0.08, 0.08, WOOD)
	end
	orbit(b, 4, 0.13, 1.5, 0.7, 0.2, c1)
end
function F.flame(b, c1, c2)
	local g = group(b)
	g.egg(1.6, 1.5, 1.3, CF(0, -0.5, 0), c1, NEON)
	for i, d in { { 0, 0.35, 1, 1.9, 0 }, { -0.48, 0.05, 0.62, 1.4, 0.28 }, { 0.48, 0.05, 0.62, 1.3, -0.28 } } do
		g.egg(
			d[3],
			d[4],
			0.8,
			CF(d[1], d[2], 0.05) * ANG(0, 0, d[5]),
			c1,
			NEON,
			function(t, s) return ANG(0, 0, sin(t * 6 + i * 2) * 0.1) * CF(0, sin(t * 8 + i) * 0.06 * s, 0) end
		)
	end
	g.egg(1.05, 1.15, 0.7, CF(0, -0.6, -0.42), c2, NEON)
	g.egg(0.5, 0.95, 0.5, CF(0, 0, -0.42), c2, NEON, function(t) return ANG(0, 0, sin(t * 7) * 0.14) end)
	g.eyes(-0.5, -0.78, 0.22, 0.28)
	g.smile(-0.8, -0.74, 0.22)
	rising(b, 5, 0.16, 0, 0.8, 2, c2)
end
function F.eclipse(b, c1, c2)
	local g = group(b)
	for i = 0, 7 do
		g.tri(0.42, 0.75, 0.12, ANG(0, 0, i * pi / 4) * CF(0, 1.32, 0.3), i % 2 == 0 and c1 or c2, NEON)
	end
	g.coin(2.15, 0.1, 0, 0, 0.3, c1, NEON)
	g.coin(1.85, 0.12, 0, 0, 0.26, c2, NEON)
	g.ball(1.6, CF(0, 0, 0), RGB(20, 14, 34))
	for _, x in { -0.3, 0.3 } do
		g.egg(0.26, 0.34, 0.12, CF(x, 0.08, -0.76), c1, NEON)
	end
	g.egg(0.4, 0.1, 0.1, CF(0, -0.28, -0.76), c1, NEON)
end

---------------------------------------------------------------- energy
function F.bulb(b, c1, c2)
	local g = group(b)
	g.ball(1.7, CF(0, 0.3, 0), c1, GLASS, nil, { Transparency = 0.35 })
	g.ball(1, CF(0, 0.3, 0), c1, NEON)
	g.disc(0.9, 0.3, CF(0, -0.58, 0), STEEL, METAL)
	g.disc(0.78, 0.2, CF(0, -0.82, 0), K.shade(STEEL, -0.25), METAL)
	g.disc(0.66, 0.2, CF(0, -1.02, 0), STEEL, METAL)
	g.ball(0.4, CF(0, -1.18, 0), INK)
	g.eyes(0.34, -0.84, 0.26, 0.28)
	g.smile(0.04, -0.82, 0.24)
	for i = 0, 6 do
		g.box(
			0.12,
			0.42,
			0.12,
			ANG(0, 0, (i - 3) * 0.62) * CF(0, 1.5, 0),
			c2,
			NEON,
			function(t, s) return ANG(0, 0, (i - 3) * 0.62) * CF(0, sin(t * 4 + i) * 0.07 * s, 0) * ANG(0, 0, (3 - i) * 0.62) end
		)
	end
end
function F.bolt(b, c1, c2)
	local g = group(b)
	for k = 0, 1 do
		local z, w, c = k * 0.16, k * 0.2, k == 0 and c1 or c2
		local m = k == 0 and NEON or SMOOTH
		g.bar(0.5, 1.45, -0.28, 0.1, z, 0.62 + w, 0.3, c, m)
		g.bar(-0.5, 0.05, 0.6, 0.05, z, 0.42 + w, 0.3, c, m)
		g.bar(0.36, 0.1, -0.1, -0.75, z, 0.46 + w, 0.3, c, m)
		g.tri(0.44 + w, 1, 0.3, CF(-0.3, -1.12, z) * ANG(0, 0, pi - 0.42), c, m)
	end
	g.eyes(0.14, -0.22, 0.24, 0.32)
	for i = 0, 3 do
		b.box(0.4, 0.08, 0.08, I, c1, NEON, function(t, s)
			local k = math.floor(t * 5 + i * 1.3)
			local a = sin(k * 12.9 + i * 4) * 3
			return CF(cos(a) * 1.25 * s, sin(a) * 1.1 * s, 0) * ANG(0, 0, a * 2)
		end)
	end
end
function F.battery(b, c1, c2)
	local g = group(b)
	g.disc(1.35, 1.5, CF(0, -0.35, 0), INK)
	g.disc(1.4, 0.95, CF(0, -0.55, 0), c1)
	g.disc(1.4, 0.34, CF(0, 0.45, 0), GOLD, METAL)
	g.disc(0.55, 0.3, CF(0, 0.75, 0), STEEL, METAL)
	g.eyes(-0.42, -0.68, 0.24, 0.28)
	g.smile(-0.74, -0.68, 0.24)
	g.box(0.5, 0.14, 0.06, CF(0, 0.12, -0.7), c2, NEON)
	g.box(0.14, 0.5, 0.06, CF(0, 0.12, -0.7), c2, NEON)
	for _, x in { -1, 1 } do
		g.box(0.16, 0.6, 0.16, CF(x * 0.35, -1.35, 0), K.shade(c1, -0.35))
		g.bar(x * 0.68, -0.4, x * 1.15, -0.1, 0, 0.16, 0.16, K.shade(c1, -0.35))
	end
	orbit(b, 4, 0.15, 1.35, 1.6, 0.5, c2, NEON, true)
end
function F.laser(b, c1, c2)
	local g = group(b)
	for i = 0, 1 do
		for _, w in { 0.1, 0.26 } do
			b.box(
				3.2,
				w,
				w,
				CF(0, 0, 0.35),
				w < 0.2 and WHITE or c1,
				w < 0.2 and NEON or GLASS,
				function(t) return ANG(0, 0, t * 0.7 + i * pi / 2) end,
				w > 0.2 and { Transparency = 0.45 } or nil
			)
		end
	end
	g.ball(1.55, I, c2, METAL)
	g.coin(1.2, 0.3, 0, 0, -0.62, INK)
	g.coin(0.92, 0.36, 0, 0, -0.62, c1, NEON)
	g.coin(0.42, 0.42, 0, 0, -0.62, WHITE, NEON)
	for _, x in { -1, 1 } do
		g.box(0.5, 0.14, 0.2, CF(x * 0.34, 0.58, -0.6) * ANG(0, 0, x * 0.35), INK)
		g.box(0.3, 0.7, 0.7, CF(x * 0.86, 0, 0), K.shade(c2, -0.25), METAL)
	end
end
function F.magnet(b, c1, c2)
	local g = group(b)
	g.arc(0.78, 180, 360, 8, 0.58, 0.56, CF(0, -0.25, 0), c1)
	for _, x in { -0.78, 0.78 } do
		g.box(0.58, 0.8, 0.56, CF(x, 0.12, 0), c1)
		g.box(0.6, 0.46, 0.58, CF(x, 0.74, 0), c2, METAL)
	end
	g.eyes(-0.92, -0.3, 0.26, 0.3)
	for i = 0, 2 do -- pull lines
		b.box(0.62, 0.07, 0.07, I, RGB(130, 220, 255), NEON, function(t, s)
			local k = (t * 0.9 + i / 3) % 1
			return CF(0, (1.9 - k * 1.2) * s, 0)
		end)
	end
	orbit(b, 4, 0.2, 1.5, 1.3, 0.3, STEEL, METAL, true)
end
function F.blackhole(b, c1, c2)
	b.ball(1.35, I, RGB(8, 6, 18), SMOOTH)
	for r = 0, 2 do
		local R, n = 1.05 + r * 0.26, 10
		for j = 0, n - 1 do
			b.box(R * 0.7, 0.07, 0.24, I, r == 0 and WHITE or r == 1 and c2 or c1, NEON, function(t, s)
				local a = t * (2.2 - r * 0.5) + j / n * pi * 2
				return ANG(-0.42, 0, 0.22) * CF(cos(a) * R * s, 0, sin(a) * R * s) * ANG(0, -a + pi / 2, 0)
			end)
		end
	end
	for _, x in { -0.24, 0.24 } do
		b.egg(0.24, 0.32, 0.12, CF(x, 0.28, -0.62), c2, NEON)
	end
	for i = 0, 5 do -- things falling in
		b.box(0.16, 0.16, 0.16, I, i % 2 == 0 and c1 or WHITE, NEON, function(t, s)
			local k = (t * 0.35 + i / 6) % 1
			local a, r = i * 1.05 + k * 5, (1 - k) * 1.5 + 0.5
			return CF(cos(a) * r * s, sin(a) * r * s, 0) * ANG(t, t, 0)
		end)
	end
end
function F.radiance(b, c1, c2)
	local g = group(b)
	g.ball(1.35, I, WHITE, NEON)
	g.coin(1.85, 0.08, 0, 0, 0.25, c1, NEON, { Transparency = 0.35 })
	for i = 0, 11 do
		local long = i % 3 == 0
		g.tri(
			long and 0.36 or 0.26,
			long and 1.15 or 0.55,
			0.12,
			ANG(0, 0, i * pi / 6) * CF(0, long and 1.35 or 1.1, 0.2),
			long and c1 or c2,
			NEON
		)
	end
	g.eyes(0.06, -0.66, 0.24, 0.3)
	g.smile(-0.26, -0.64, 0.24)
	orbit(b, 5, 0.14, 1.75, 0.6, 0, c1)
end
function F.darkness(b, c1, c2)
	local g = group(b)
	g.egg(1.7, 1.9, 1.2, CF(0, -0.35, 0.1), c1)
	g.ball(1.45, CF(0, 0.65, 0), c1)
	g.tri(0.7, 0.8, 0.5, CF(0, 1.45, 0.1), c1)
	g.egg(1.05, 1.1, 0.5, CF(0, 0.58, -0.52), RGB(6, 4, 14))
	for _, x in { -0.24, 0.24 } do
		g.egg(0.24, 0.32, 0.14, CF(x, 0.62, -0.78) * ANG(0, 0, x * 0.8), c2, NEON)
	end
	for i = 0, 4 do
		g.tri(0.46, 0.75, 0.4, CF((i - 2) * 0.36, -1.35, 0.1) * ANG(0, 0, pi), i % 2 == 0 and c1 or K.shade(c1, 0.12))
	end
	for _, x in { -1, 1 } do
		g.egg(0.5, 1.2, 0.5, CF(x * 0.88, -0.3, -0.1) * ANG(0, 0, x * 0.45), K.shade(c1, 0.12))
	end
	g.box(0.5, 0.14, 0.1, CF(0, -0.12, -0.62), c2, NEON)
	orbit(b, 5, 0.3, 1.5, -0.8, -0.5, c2, GLASS)
end
function F.swirl(b, c1, c2)
	for i = 0, 21 do
		b.ball(0.16 + i * 0.016, I, c1:Lerp(c2, i / 21), NEON, function(t, s)
			local a = -t * 1.8 + i * 0.52
			local r = 0.42 + i * 0.047
			return CF(cos(a) * r * s, sin(a) * r * s, 0.1 * s)
		end)
	end
	local g = group(b)
	g.ball(0.95, CF(0, 0, -0.05), WHITE)
	g.eyes(0.05, -0.5, 0.17, 0.24)
	g.smile(-0.18, -0.5, 0.16)
	b.disc(1.9, 0.08, CF(0, -1.65, 0), c1, NEON, nil, { Transparency = 0.3 })
	b.disc(1.3, 0.12, CF(0, -1.65, 0), WHITE, NEON, nil, { Transparency = 0.2 })
end

---------------------------------------------------------------- things
function F.paper(b, c1, c2)
	local g = group(b)
	g.box(1.5, 1.95, 0.1, I, c1)
	g.tri(0.62, 0.32, 0.16, CF(-0.58, 0.82, -0.04) * ANG(0, 0, pi / 4 - pi), c2)
	for i = 0, 2 do
		g.box(1.05 - i * 0.2, 0.09, 0.04, CF(i * 0.1, -0.3 - i * 0.24, -0.06), c2)
	end
	g.eyes(0.32, -0.08, 0.27, 0.32)
	g.smile(0.02, -0.06, 0.22)
	for _, x in { -1, 1 } do
		g.box(0.14, 0.5, 0.12, CF(x * 0.35, -1.2, 0), INK, SMOOTH, function(t) return ANG(sin(t * 5 + x) * 0.4, 0, 0) end)
		g.bar(x * 0.75, 0, x * 1.15, 0.3 * x, 0, 0.12, 0.1, INK)
	end
end
function F.magnifier(b, c1, c2)
	local g = group(b)
	g.arc(0.86, 0, 360, 14, 0.24, 0.3, CF(0, 0.3, 0), c2, METAL)
	g.coin(1.6, 0.1, 0, 0.3, 0, c1, GLASS, { Transparency = 0.35 })
	g.bar(-0.66, -0.4, -1.25, -1.2, 0, 0.36, 0.34, WOOD)
	g.bar(-0.6, -0.32, -0.72, -0.48, 0, 0.42, 0.4, GOLD, METAL)
	g.eyes(0.35, -0.12, 0.3, 0.36)
	g.smile(-0.02, -0.1, 0.26)
	g.box(0.12, 0.42, 0.05, CF(0.42, 0.72, -0.1) * ANG(0, 0, -0.75), WHITE, NEON)
	orbit(b, 3, 0.16, 1.4, 1, 0.4, WHITE, NEON, true)
end
function F.bubble(b, c1, c2)
	local g = group(b)
	g.ball(2, I, c1, GLASS, nil, { Transparency = 0.5 })
	g.ball(1.5, I, c2, GLASS, nil, { Transparency = 0.65 })
	g.egg(0.32, 0.55, 0.12, CF(0.55, 0.5, -0.66) * ANG(0, 0, 0.6), WHITE, NEON)
	g.ball(0.16, CF(0.66, 0.08, -0.74), WHITE, NEON)
	g.eyes(0.05, -0.92, 0.28, 0.32)
	g.smile(-0.28, -0.92, 0.24)
	for i, d in { { -1.2, 0.8, 0.5 }, { 1.25, -0.7, 0.62 }, { -1.05, -0.85, 0.36 } } do
		b.ball(
			d[3],
			CF(d[1], d[2], 0),
			i == 2 and c2 or c1,
			GLASS,
			function(t, s) return CF(0, sin(t * 1.8 + i * 2) * 0.16 * s, 0) end,
			{ Transparency = 0.4 }
		)
	end
end
function F.spring(b, c1, c2)
	local function squash(t: number): number return 1 + sin(t * 4) * 0.14 end
	b.disc(1.5, 0.2, CF(0, -1.45, 0), c2, METAL)
	for i = 0, 27 do
		local a, y = i * 0.72, i * 0.068
		b.box(
			0.46,
			0.15,
			0.15,
			I,
			c1,
			METAL,
			function(t, s)
				return CF(cos(a) * 0.55 * s, (-1.3 + y * squash(t)) * s, sin(a) * 0.55 * s) * ANG(0, -a + pi / 2, 0) * ANG(0, 0, -0.17)
			end
		)
	end
	local top = function(t: number, s: number) return CF(0, (squash(t) - 1) * 1.9 * s, 0) end
	b.disc(1.3, 0.16, CF(0, 0.62, 0), c2, METAL, top)
	b.ball(1.25, CF(0, 1.15, 0), c2, SMOOTH, top)
	b.eyes(1.2, -0.6, 0.24, 0.3, top)
	b.egg(0.26, 0.13, 0.08, CF(0, 0.88, -0.57), INK, SMOOTH, top)
end
function F.pair(b, c1, c2)
	local g = group(b)
	for k = 0, 1 do
		local x, y, z = k == 0 and -0.42 or 0.5, k == 0 and -0.1 or 0.22, k == 0 and -0.3 or 0.4
		local c = k == 0 and c1 or c2
		g.egg(1.3, 1.6, 1.1, CF(x, y, z), c)
		for _, e in { -0.24, 0.24 } do
			g.egg(0.24, 0.32, 0.12, CF(x + e, y + 0.22, z - 0.54), INK)
			g.ball(0.1, CF(x + e + 0.04, y + 0.3, z - 0.62), WHITE, NEON)
			g.egg(0.34, 0.24, 0.5, CF(x + e, y - 0.82, z - 0.1), K.shade(c, -0.25))
		end
		g.egg(0.24, 0.1, 0.08, CF(x, y - 0.08, z - 0.56), INK)
	end
end
function F.brain(b, c1, c2)
	local g = group(b)
	for _, x in { -1, 1 } do
		g.egg(1.05, 1.35, 1.6, CF(x * 0.44, 0.15, 0.05), c1)
		for i, d in { { 0.3, 0.72, -0.35 }, { 0.72, 0.5, -0.3 }, { 0.4, 0.3, -0.68 }, { 0.85, 0.05, -0.3 }, { 0.55, 0.7, 0.35 } } do
			g.egg(
				0.5,
				0.3,
				0.42,
				CF(x * d[1], d[2], d[3]) * ANG(0, 0, x * (i % 2 == 0 and 0.9 or -0.3)),
				K.shade(c1, i % 2 == 0 and 0.18 or -0.1)
			)
		end
	end
	g.box(0.07, 1.2, 1.5, CF(0, 0.2, 0.05), K.shade(c1, -0.35))
	g.egg(0.5, 0.6, 0.5, CF(0, -0.65, 0.3), K.shade(c1, -0.15))
	g.eyes(-0.08, -0.76, 0.27, 0.32)
	for i = 0, 2 do
		b.box(0.36, 0.36, 0.36, I, i == 1 and WHITE or c2, NEON, function(t, s)
			local a = t * 0.9 + i * 2.1
			return CF(cos(a) * 1.5 * s, (0.2 + sin(t * 1.5 + i) * 0.5) * s, sin(a) * 1.1 * s) * ANG(t, t, 0)
		end)
	end
	for r = 0, 1 do -- mind waves
		b.disc(1.6 + r * 0.8, 0.05, CF(0, -1.05 - r * 0.22, 0), c2, NEON, nil, { Transparency = 0.45 + r * 0.25 })
	end
end
function F.camera(b, c1, c2)
	local g = group(b)
	g.box(1.95, 1.3, 0.7, I, c1)
	g.box(1.98, 0.36, 0.72, CF(0, -0.42, 0), K.shade(c1, -0.35))
	g.box(0.7, 0.3, 0.5, CF(0, 0.78, 0), K.shade(c1, -0.35))
	g.disc(0.26, 0.2, CF(-0.68, 0.72, 0), RGB(255, 92, 92))
	g.coin(1.06, 0.4, 0, -0.08, -0.4, STEEL, METAL)
	g.coin(0.8, 0.46, 0, -0.08, -0.4, INK)
	g.coin(0.5, 0.5, 0, -0.08, -0.4, c2, NEON)
	g.ball(0.16, CF(0.12, 0.06, -0.66), WHITE, NEON)
	g.box(0.36, 0.24, 0.08, CF(0.68, 0.4, -0.36), WHITE, NEON, nil)
	g.box(0.75, 0.9, 0.05, CF(0, -1.05, -0.1) * ANG(0.12, 0, 0.06), WHITE)
	g.box(0.58, 0.55, 0.06, CF(0.01, -1.02, -0.13) * ANG(0.12, 0, 0.06), c2)
end
function F.telescope(b, c1, c2)
	local g = group(b)
	local tilt = CF(0, 0.35, 0) * ANG(0, 0.55, 0) * ANG(rad(72), 0, 0)
	g.disc(1.1, 0.95, tilt * CF(0, -0.75, 0), c1)
	g.disc(0.86, 0.9, tilt * CF(0, 0.1, 0), K.shade(c1, 0.15))
	g.disc(0.6, 0.8, tilt * CF(0, 0.85, 0), c1)
	g.disc(1.24, 0.2, tilt * CF(0, -1.2, 0), GOLD, METAL)
	g.disc(1, 0.16, tilt * CF(0, -0.3, 0), GOLD, METAL)
	g.disc(1, 0.24, tilt * CF(0, -1.22, 0), c2, NEON)
	for _, x in { -0.2, 0.2 } do
		g.ball(0.24, tilt * CF(x, -1.32, -0.02), INK)
	end
	for i = 0, 2 do
		local a = i / 3 * pi * 2 + 0.5
		g.box(0.13, 1.5, 0.13, CF(cos(a) * 0.4, -0.85, sin(a) * 0.4) * ANG(sin(a) * -0.45, 0, cos(a) * 0.45), WOOD)
	end
	g.ball(0.34, CF(0, -0.15, 0), GOLD, METAL)
	orbit(b, 3, 0.16, 1.5, 0.7, 1, c2, NEON, true)
end
function F.cards(b, c1, c2)
	local g = group(b)
	for i = 0, 4 do
		local k = i - 2
		local at = CF(0, -1.1, k * 0.07) * ANG(0, 0, k * 0.36) * CF(0, 1.15, 0)
		local c = i % 2 == 0 and c1 or c2
		g.box(1.02, 1.5, 0.04, at, c)
		g.box(0.9, 1.38, 0.05, at, WHITE)
		g.box(0.2, 0.2, 0.08, at * CF(-0.28, 0.5, 0) * ANG(0, 0, pi / 4), c)
		g.box(0.2, 0.2, 0.08, at * CF(0.28, -0.5, 0) * ANG(0, 0, pi / 4), c)
	end
	local front = CF(0, -1.1, -0.24) * CF(0, 1.15, 0)
	g.box(1.04, 1.5, 0.05, front, c2)
	g.box(0.92, 1.38, 0.07, front, WHITE)
	g.box(0.62, 0.62, 0.05, front * CF(0, 0, -0.03) * ANG(0, 0, pi / 4), c1)
	g.eyes(0.1, -0.34, 0.17, 0.24)
	g.smile(-0.15, -0.33, 0.16)
end
function F.robot(b, c1, c2)
	local g = group(b)
	g.box(1.35, 1, 1, CF(0, 0.6, 0), c1, METAL)
	g.box(1.1, 0.56, 0.1, CF(0, 0.62, -0.5), INK)
	for _, x in { -1, 1 } do
		g.box(0.24, 0.26, 0.08, CF(x * 0.26, 0.64, -0.55), c2, NEON)
		g.disc(0.4, 0.18, CF(x * 0.74, 0.6, 0) * ANG(0, 0, pi / 2), K.shade(c1, -0.3), METAL)
		g.box(
			0.28,
			0.9,
			0.3,
			CF(x * 0.82, -0.5, 0) * ANG(0, 0, x * 0.2),
			K.shade(c1, -0.2),
			METAL,
			function(t) return ANG(sin(t * 3 + x) * 0.3, 0, 0) end
		)
		g.box(0.36, 0.5, 0.44, CF(x * 0.32, -1.3, -0.05), K.shade(c1, -0.35), METAL)
	end
	g.box(1.15, 0.95, 0.8, CF(0, -0.5, 0), c1, METAL)
	g.box(0.7, 0.42, 0.08, CF(0, -0.45, -0.42), K.shade(c1, -0.4))
	g.ball(0.2, CF(-0.16, -0.45, -0.46), c2, NEON)
	g.ball(0.2, CF(0.16, -0.45, -0.46), RGB(255, 98, 98), NEON)
	g.box(0.1, 0.4, 0.1, CF(0, 1.28, 0), STEEL, METAL)
	g.ball(0.3, CF(0, 1.55, 0), RGB(255, 98, 98), NEON)
end
function F.shoe(b, c1, c2)
	local g = group(b)
	g.box(2.1, 0.26, 0.86, CF(0.05, -0.85, 0), WHITE)
	g.egg(1.25, 0.95, 0.86, CF(0.5, -0.5, 0), c1)
	g.box(1.2, 0.6, 0.78, CF(-0.25, -0.46, 0), c1)
	g.box(0.85, 0.95, 0.76, CF(-0.5, 0.05, 0), c1)
	g.disc(0.86, 0.2, CF(-0.5, 0.56, 0), WHITE)
	for i = 0, 2 do
		g.bar(-0.05 + i * 0.2, 0.05 - i * 0.16, 0.2 + i * 0.22, 0.12 - i * 0.18, -0.36, 0.1, 0.12, WHITE)
	end
	for _, x in { 0.42, 0.82 } do
		g.egg(0.22, 0.3, 0.14, CF(x, -0.42, -0.4), INK)
		g.ball(0.09, CF(x + 0.04, -0.34, -0.48), WHITE, NEON)
	end
	for i = 0, 2 do -- wing
		g.egg(
			1.1 - i * 0.22,
			0.3,
			0.16,
			CF(-1.05, 0.5 - i * 0.3, -0.36) * ANG(0, 0, -0.5 + i * 0.22),
			i % 2 == 0 and WHITE or c2,
			SMOOTH,
			function(t) return ANG(0, 0, sin(t * 7) * 0.2) end
		)
	end
	for i = 0, 2 do -- speed lines
		b.box(0.6, 0.07, 0.07, I, c2, NEON, function(t, s)
			local k = (t * 1.6 + i / 3) % 1
			return CF((-0.9 - k * 1.1) * s, (-0.9 + i * 0.42) * s, 0.1 * s)
		end)
	end
end
local function arrows(dir: number)
	return function(b, c1, c2)
		local g = group(b)
		g.coin(2.4, 0.26, 0, 0, 0.12, c2, METAL)
		g.coin(2.1, 0.3, 0, 0, 0.1, INK)
		for i = 0, 1 do
			g.tri(1.25, 0.86, 0.24, CF(dir * (i == 0 and -0.42 or 0.42), 0, -0.12) * ANG(0, 0, -dir * pi / 2), c1, NEON)
		end
		for _, x in { -0.42, 0.42 } do
			g.egg(0.2, 0.3, 0.12, CF(x - dir * 0.14, 0.04, -0.27), INK)
			g.ball(0.09, CF(x - dir * 0.14 + 0.03, 0.12, -0.34), WHITE, NEON)
		end
		for i = 0, 7 do -- clock ticks racing round the rim
			b.box(
				0.1,
				0.24,
				0.1,
				I,
				i % 2 == 0 and c1 or WHITE,
				NEON,
				function(t, s) return ANG(0, 0, -dir * t * 1.4 + i * pi / 4) * CF(0, 1.42 * s, 0) end
			)
		end
	end
end
F.rewind, F.forward = arrows(1), arrows(-1) -- the viewer sees +X on the left
function F.crystalball(b, c1, c2)
	local g = group(b)
	g.ball(1.8, CF(0, 0.25, 0), c1, GLASS, nil, { Transparency = 0.4 })
	g.ball(1.1, CF(0, 0.25, 0), c2, NEON, nil, { Transparency = 0.35 })
	g.disc(1.3, 0.22, CF(0, -0.75, 0), GOLD, METAL)
	g.disc(0.85, 0.3, CF(0, -0.95, 0), K.shade(GOLD, -0.2), METAL)
	g.disc(1.6, 0.24, CF(0, -1.2, 0), GOLD, METAL)
	g.egg(0.28, 0.5, 0.1, CF(0.5, 0.68, -0.64) * ANG(0, 0, 0.6), WHITE, NEON)
	g.eyes(0.28, -0.84, 0.27, 0.32)
	g.smile(-0.06, -0.84, 0.24)
	for i = 0, 4 do
		b.box(0.2, 0.2, 0.2, I, i % 2 == 0 and GOLD or WHITE, NEON, function(t, s)
			local a = t * 0.6 + i * 1.26
			return CF(cos(a) * 1.45 * s, (0.4 + sin(a * 2) * 0.5) * s, sin(a) * 1.1 * s) * ANG(t, 0, pi / 4)
		end)
	end
end
function F.radar(b, c1, c2)
	local g = group(b)
	local dish = CF(0, 0.45, 0) * ANG(-0.35, 0, 0)
	g.disc(2.1, 0.16, dish * FLAT, c1)
	g.disc(1.7, 0.2, dish * CF(0, 0, -0.03) * FLAT, K.shade(c1, 0.35))
	g.disc(1.2, 0.24, dish * CF(0, 0, -0.04) * FLAT, WHITE)
	g.box(0.1, 0.1, 0.75, dish * CF(0, -0.42, -0.45), STEEL, METAL)
	g.ball(0.32, dish * CF(0, -0.42, -0.85), c2, NEON)
	for _, x in { -0.32, 0.32 } do
		g.egg(0.24, 0.32, 0.12, dish * CF(x, 0.12, -0.2), INK)
		g.ball(0.1, dish * CF(x + 0.04, 0.2, -0.28), WHITE, NEON)
	end
	g.tri(1.2, 1.15, 0.6, CF(0, -0.95, 0.2), STEEL, METAL)
	g.disc(1.5, 0.16, CF(0, -1.5, 0.1), K.shade(STEEL, -0.25), METAL)
	for i = 0, 1 do -- signal arcs
		for j = -1, 1 do
			b.box(0.4, 0.08, 0.08, I, c2, NEON, function(t, s)
				local r = (1.2 + ((t * 0.7 + i / 2) % 1) * 0.8) * s
				return CF(0, 0.6 * s, -0.3 * s) * ANG(0, 0, j * 0.42) * CF(0, r, 0)
			end)
		end
	end
end
function F.palette(b, c1, c2)
	local g = group(b)
	g.egg(2.3, 1.85, 0.36, I, RGB(224, 170, 112))
	for i, c in { RGB(255, 84, 100), RGB(255, 206, 70), RGB(92, 214, 128), RGB(80, 160, 255), RGB(186, 110, 255) } do
		local a = rad(200 - i * 38)
		g.egg(0.44, 0.44, 0.22, CF(cos(a) * 0.8, 0.12 + sin(a) * 0.58, -0.16), c, NEON)
	end
	g.eyes(-0.02, -0.2, 0.24, 0.3)
	g.smile(-0.38, -0.18, 0.28)
	g.bar(0.65, -1.15, 1.1, 0.5, -0.3, 0.14, 0.14, WOOD)
	g.bar(1.1, 0.5, 1.15, 0.7, -0.3, 0.2, 0.2, STEEL, METAL)
	g.egg(0.3, 0.55, 0.26, CF(1.22, 0.95, -0.3) * ANG(0, 0, -0.26), c1, NEON)
	rising(b, 3, 0.16, 1.2, 1.1, 1.9, c2)
end
function F.door(b, c1, c2)
	local g = group(b)
	g.box(1.3, 2.3, 0.1, CF(0, 0, 0.2), c2, NEON)
	for _, x in { -0.75, 0.75 } do
		g.box(0.22, 2.5, 0.4, CF(x, 0, 0.1), c1)
	end
	g.box(1.72, 0.24, 0.4, CF(0, 1.3, 0.1), c1)
	g.box(1.9, 0.2, 0.5, CF(0, -1.28, 0.05), K.shade(c1, -0.25))
	local hinge = group(
		b,
		function(t, s) return float(t, s) * CF(0.62 * s, 0, 0) * ANG(0, -0.38 - sin(t * 1.2) * 0.16, 0) * CF(-0.62 * s, 0, 0) end
	)
	hinge.box(1.26, 2.2, 0.14, CF(0, 0, -0.05), WOOD)
	for _, y in { 0.62, -0.62 } do
		hinge.box(0.9, 0.72, 0.18, CF(0, y, -0.05), K.shade(WOOD, 0.16))
	end
	hinge.ball(0.22, CF(-0.46, -0.02, -0.2), GOLD, METAL)
	hinge.eyes(0.6, -0.18, 0.2, 0.28)
end
function F.megaphone(b, c1, c2)
	local g = group(b, turned(0.45))
	for i = 0, 4 do
		g.disc(0.6 + i * 0.34, 0.34, CF(0, 0.15, 0.85 - i * 0.32) * FLAT, i % 2 == 0 and c1 or K.shade(c1, 0.2))
	end
	g.disc(2.1, 0.12, CF(0, 0.15, -0.62) * FLAT, c2)
	g.disc(1.8, 0.14, CF(0, 0.15, -0.63) * FLAT, INK)
	g.egg(0.95, 0.75, 0.12, CF(0, -0.18, -0.7), RGB(170, 36, 60))
	g.egg(0.6, 0.34, 0.14, CF(0, -0.36, -0.73), RGB(255, 130, 140))
	for _, x in { -0.32, 0.32 } do
		g.egg(0.3, 0.38, 0.12, CF(x, 0.55, -0.7), WHITE, NEON)
		g.ball(0.14, CF(x, 0.55, -0.78), INK)
	end
	g.box(0.24, 0.8, 0.3, CF(0, -0.55, 0.65) * ANG(-0.2, 0, 0), INK)
	for i = 0, 5 do
		b.box(0.09, 0.5, 0.09, I, c2, NEON, function(t, s)
			local a = (i % 2 == 0 and 1 or -1) * (0.35 + i // 2 * 0.45)
			local r = (1.35 + ((t * 1.4 + i * 0.3) % 1) * 0.35) * s
			return CF(0, 0.15 * s, -0.7 * s) * ANG(0, 0, a) * CF(0, r, 0)
		end)
	end
end
function F.top(b, c1, c2)
	local G = function(t: number, s: number) return CF(0, 0.05 * s, 0) * ANG(sin(t * 3) * 0.12, 0, cos(t * 3) * 0.16) end
	local g = group(b, G)
	g.disc(0.24, 0.7, CF(0, 1.1, 0), GOLD, METAL)
	g.ball(0.34, CF(0, 1.45, 0), c2)
	for i, d in { { 0.95, 0.7 }, { 1.7, 0.42 }, { 2.1, 0.14 }, { 1.75, -0.14 }, { 1.25, -0.42 }, { 0.75, -0.7 }, { 0.32, -0.98 } } do
		g.disc(d[1], 0.29, CF(0, d[2], 0), i % 2 == 0 and c1 or c2)
	end
	g.disc(0.12, 0.35, CF(0, -1.25, 0), STEEL, METAL)
	g.eyes(0.12, -1.04, 0.28, 0.3)
	for i = 0, 2 do -- spin lines
		b.box(
			0.8,
			0.07,
			0.07,
			I,
			WHITE,
			NEON,
			function(t, s) return CF(0, (0.45 - i * 0.4) * s, 0) * ANG(0, t * 7 + i * 2, 0) * CF(0, 0, (1.35 - i * 0.12) * s) end
		)
	end
end
function F.magichat(b, c1, c2)
	local g = group(b)
	g.disc(2.2, 0.16, CF(0, -0.85, 0), c1)
	g.disc(1.35, 1.5, CF(0, -0.05, 0), c1)
	g.disc(1.42, 0.34, CF(0, -0.58, 0), c2)
	g.disc(1.5, 0.12, CF(0, 0.72, 0), K.shade(c1, 0.15))
	g.eyes(0.12, -0.66, 0.26, 0.32)
	g.smile(-0.2, -0.66, 0.24)
	for _, x in { -0.24, 0.24 } do -- rabbit ears
		g.egg(
			0.3,
			0.95,
			0.22,
			CF(x, 1.2, 0) * ANG(0, 0, -x * 0.7),
			WHITE,
			SMOOTH,
			function(t) return ANG(0, 0, sin(t * 3 + x * 9) * 0.1) end
		)
		g.egg(
			0.16,
			0.65,
			0.24,
			CF(x, 1.2, -0.02) * ANG(0, 0, -x * 0.7),
			RGB(255, 170, 190),
			SMOOTH,
			function(t) return ANG(0, 0, sin(t * 3 + x * 9) * 0.1) end
		)
	end
	g.bar(-1.05, -1, -1.5, 0.4, -0.4, 0.14, 0.14, INK)
	g.bar(-1.5, 0.4, -1.58, 0.65, -0.4, 0.16, 0.16, WHITE, NEON)
	orbit(b, 6, 0.17, 1.6, 1, 0.8, GOLD, NEON, true)
end
function F.diamond(b, c1, c2)
	local g = group(b)
	g.tri(2.2, 1.4, 0.7, CF(0, -0.55, 0) * ANG(0, 0, pi), c1)
	g.tri(1, 1.42, 0.78, CF(0, -0.55, 0) * ANG(0, 0, pi), K.shade(c1, 0.35))
	g.box(1.3, 0.56, 0.7, CF(0, 0.43, 0), c1)
	g.wedge(0.7, 0.56, 0.45, CF(-0.875, 0.43, 0) * ANG(0, pi / 2, 0), K.shade(c1, -0.12))
	g.wedge(0.7, 0.56, 0.45, CF(0.875, 0.43, 0) * ANG(0, -pi / 2, 0), K.shade(c1, 0.2))
	g.tri(0.95, 0.57, 0.76, CF(0, 0.43, 0), K.shade(c1, 0.45))
	g.box(2.2, 0.07, 0.8, CF(0, 0.15, 0), WHITE, NEON)
	g.eyes(-0.18, -0.42, 0.25, 0.3)
	g.smile(-0.5, -0.41, 0.22)
	for i, d in { { 1.2, 0.95, 0.36 }, { -1.25, 0.6, 0.26 }, { 1.05, -0.8, 0.24 } } do -- twinkles
		for k = 0, 1 do
			b.box(
				d[3],
				0.07,
				0.07,
				CF(d[1], d[2], -0.2),
				k == 0 and WHITE or c2,
				NEON,
				function(t) return ANG(0, 0, k * pi / 2 + sin(t * 2 + i) * 0.6) end
			)
		end
	end
end
function F.note(b, c1, c2)
	local g = group(b)
	for _, x in { -0.62, 0.62 } do
		local y = x > 0 and -0.85 or -0.65
		g.egg(0.95, 0.72, 0.5, CF(x, y, 0) * ANG(0, 0, 0.3), c1)
		g.box(0.17, 1.95, 0.17, CF(x - 0.36, y + 0.95, 0), c1)
		g.egg(0.2, 0.28, 0.1, CF(x - 0.13, y + 0.05, -0.25), INK)
		g.egg(0.2, 0.28, 0.1, CF(x + 0.17, y + 0.05, -0.25), INK)
		g.ball(0.09, CF(x - 0.1, y + 0.13, -0.31), WHITE, NEON)
		g.ball(0.09, CF(x + 0.2, y + 0.13, -0.31), WHITE, NEON)
	end
	g.bar(-1.06, 1.25, 0.34, 1.05, 0, 0.4, 0.2, c1)
	g.bar(-1.06, 0.82, 0.34, 0.62, 0, 0.16, 0.2, c2, NEON)
	for i = 0, 4 do -- a little equaliser underneath
		b.box(
			0.2,
			0.36,
			0.2,
			CF((i - 2) * 0.42, -1.55, 0),
			i % 2 == 0 and c2 or WHITE,
			NEON,
			function(t, s) return CF(0, abs(sin(t * 4 + i * 1.4)) * 0.24 * s, 0) end
		)
	end
end
function F.crescent(b, c1, c2)
	local g = group(b)
	for i = 0, 14 do
		local a = rad(48 + i / 14 * 264)
		local d = 0.2 + sin(i / 14 * pi) * 0.72
		g.ball(d, CF(cos(a) * 0.98 + 0.12, sin(a) * 0.98, 0), c1, SMOOTH)
	end
	g.egg(0.2, 0.26, 0.12, CF(-0.78, 0.24, -0.42), INK)
	g.egg(0.2, 0.26, 0.12, CF(-1.08, 0.24, -0.36), INK)
	g.ball(0.09, CF(-0.75, 0.31, -0.49), WHITE, NEON)
	g.ball(0.09, CF(-1.05, 0.31, -0.43), WHITE, NEON)
	g.egg(0.26, 0.1, 0.1, CF(-0.88, -0.08, -0.45), INK)
	g.box(0.04, 0.75, 0.04, CF(0.45, 0.65, 0), WHITE)
	g.tri(0.5, 0.42, 0.14, CF(0.45, 0.28, 0), c2, NEON)
	g.tri(0.5, 0.42, 0.14, CF(0.45, 0.14, 0) * ANG(0, 0, pi), c2, NEON)
	orbit(b, 4, 0.13, 1.6, 0.5, 0, WHITE)
end
function F.invisible(b, c1, c2)
	local g = group(b)
	g.ball(1.15, CF(0, 0.55, 0), c1, GLASS, nil, { Transparency = 0.78 })
	g.disc(1.75, 0.1, CF(0, 1, 0), c2)
	g.disc(1.05, 0.55, CF(0, 1.3, 0), c2)
	g.disc(1.1, 0.16, CF(0, 1.12, 0), INK)
	for _, x in { -0.28, 0.28 } do
		g.coin(0.46, 0.1, x, 0.58, -0.56, INK)
		g.box(0.05, 0.2, 0.04, CF(x + 0.08, 0.64, -0.63) * ANG(0, 0, -0.6), WHITE, NEON)
		g.box(0.36, 0.95, 0.12, CF(x * 1.2, -0.62, -0.46) * ANG(0, 0, x * 0.5), K.shade(c2, 0.16))
		g.wedge(0.5, 0.5, 0.3, CF(x * 1.5, 0.02, -0.12) * ANG(0, x > 0 and -pi / 2 or pi / 2, 0), c2)
	end
	g.box(0.24, 0.07, 0.07, CF(0, 0.6, -0.58), INK)
	g.box(1.4, 1.35, 0.8, CF(0, -0.72, 0), c2)
	g.box(1.46, 0.2, 0.86, CF(0, -0.85, 0), INK)
	g.box(0.3, 0.24, 0.9, CF(0, -0.85, 0), GOLD, METAL)
	for _, x in { -1, 1 } do
		g.egg(0.4, 1.1, 0.42, CF(x * 0.92, -0.55, 0) * ANG(0, 0, x * 0.3), c2)
		g.ball(0.36, CF(x * 1.12, -1.15, -0.05), WHITE)
	end
end
function F.castle(b, c1, c2)
	local g = group(b)
	g.box(1.6, 1.15, 0.9, CF(0, -0.5, 0.05), c1)
	for _, x in { -0.95, 0.95 } do
		g.disc(0.72, 1.75, CF(x, -0.25, 0), K.shade(c1, 0.14))
		g.tri(0.95, 0.75, 0.6, CF(x, 1, 0), c2)
		g.box(0.2, 0.32, 0.1, CF(x, 0.15, -0.36), INK)
	end
	g.box(0.8, 0.95, 0.7, CF(0, 0.35, 0.1), K.shade(c1, 0.14))
	for i = -1, 1 do
		g.box(0.22, 0.24, 0.74, CF(i * 0.29, 0.92, 0.1), c1)
	end
	g.box(0.06, 0.75, 0.06, CF(0, 1.3, 0.1), WHITE)
	g.wedge(0.06, 0.36, 0.5, CF(-0.27, 1.5, 0.1) * ANG(0, pi / 2, 0), c2, NEON)
	g.box(0.5, 0.55, 0.1, CF(0, -0.8, -0.42), WOOD)
	g.coin(0.5, 0.1, 0, -0.52, -0.42, WOOD)
	g.eyes(0.02, -0.44, 0.24, 0.3)
	for i, d in { { -0.7, 0.8 }, { 0, 1 }, { 0.7, 0.8 } } do
		g.egg(d[2] * 1.2, 0.5, d[2], CF(d[1], -1.25, i == 2 and -0.1 or 0.1), WHITE)
	end
end
function F.doubleportal(b, c1, c2)
	for k = 0, 1 do
		local at = CF(k == 0 and -0.72 or 0.72, k == 0 and -0.25 or 0.3, k == 0 and -0.25 or 0.35)
		local c = k == 0 and c1 or c2
		b.disc(1.4, 0.06, at * FLAT, c, NEON, nil, { Transparency = 0.3 })
		b.disc(0.95, 0.09, at * FLAT, INK, SMOOTH)
		for i = 0, 9 do
			b.box(
				0.24,
				0.5,
				0.26,
				at,
				i % 2 == 0 and c or K.shade(c, 0.3),
				i % 2 == 0 and SMOOTH or NEON,
				function(t, s) return ANG(0, 0, (k == 0 and 1 or -1) * t * 0.9 + i / 10 * pi * 2) * CF(0.76 * s, 0, 0) end
			)
		end
		for _, x in { -0.18, 0.18 } do
			b.egg(0.2, 0.28, 0.08, at * CF(x, 0.06, -0.08), WHITE, NEON)
		end
	end
	for i = 0, 3 do -- a ball travelling through
		b.ball(0.22, I, i % 2 == 0 and c1 or c2, NEON, function(t, s)
			local u = (t * 0.6 + i / 4) % 1
			return CF((u * 2 - 1) * 0.9 * s, (0.9 + sin(u * pi) * 0.55) * s, -0.3 * s)
		end)
	end
end
function F.pillow(b, c1, c2)
	local g = group(b)
	g.box(1.7, 1, 0.6, CF(0, -0.35, 0), c1)
	g.egg(2.1, 1.4, 1.1, CF(0, -0.35, 0), c1)
	for _, x in { -1, 1 } do
		for _, y in { -0.88, 0.2 } do
			g.ball(0.36, CF(x * 0.92, y, 0), K.shade(c1, 0.25))
		end
	end
	g.asleep(-0.28, -0.56, 0.32, 0.32)
	g.smile(-0.58, -0.52, 0.18)
	g.disc(1.2, 0.26, CF(0.1, 0.4, 0), WHITE) -- nightcap
	g.tri(1.05, 0.95, 0.8, CF(0.1, 0.95, 0), c2)
	g.bar(0.1, 1.35, 0.75, 1.05, 0, 0.3, 0.3, c2)
	g.ball(0.36, CF(0.85, 0.92, 0), WHITE)
	for k = 0, 1 do -- Z z
		local size = 0.5 - k * 0.16
		local z = group(b, function(t, s)
			local u = (t * 0.35 + k * 0.5) % 1
			return CF((-0.75 - u * 0.5) * s, (0.7 + u * 0.9) * s, -0.2 * s)
		end)
		z.box(size, size * 0.2, 0.08, CF(0, size * 0.45, 0), WHITE, NEON)
		z.box(size, size * 0.2, 0.08, CF(0, -size * 0.45, 0), WHITE, NEON)
		z.bar(-size * 0.4, size * 0.4, size * 0.4, -size * 0.4, 0, size * 0.2, 0.08, WHITE, NEON)
	end
end
function F.echo(b, c1, c2)
	local g = group(b)
	g.ball(1.05, I, c1)
	g.eyes(0.06, -0.52, 0.2, 0.26)
	g.egg(0.3, 0.26, 0.1, CF(0, -0.24, -0.5), INK)
	for r = 0, 2 do
		for i = 0, 11 do
			b.box(0.34 + r * 0.1, 0.13 - r * 0.02, 0.12, I, r % 2 == 0 and c2 or c1, NEON, function(t, s)
				local R = (0.86 + r * 0.32 + sin(t * 3 - r * 1.2) * 0.06) * s
				return ANG(0, 0, i * pi / 6) * CF(0, R, 0.1 * s)
			end, { Transparency = r * 0.22 })
		end
	end
end
function F.heart(b, c1, c2)
	local g = group(b, function(t, s) return float(t, s) * CF(0, 0, -abs(sin(t * 2.4)) * 0.16 * s) end)
	g.box(1.3, 1.3, 0.7, CF(0, -0.1, 0) * ANG(0, 0, pi / 4), c1)
	for _, x in { -0.46, 0.46 } do
		g.egg(1.3, 1.3, 0.9, CF(x, 0.36, 0), c1)
	end
	g.egg(0.34, 0.24, 0.12, CF(0.62, 0.72, -0.42) * ANG(0, 0, -0.5), WHITE, NEON)
	g.eyes(0.16, -0.5, 0.27, 0.32)
	g.smile(-0.18, -0.48, 0.26)
	for i, x in { -0.28, 0.28 } do -- a sprout on top
		g.egg(
			0.55,
			0.26,
			0.16,
			CF(x, 1.25, 0) * ANG(0, 0, x * 1.4),
			LEAF,
			SMOOTH,
			function(t) return ANG(0, 0, sin(t * 2 + i * 3) * 0.14) end
		)
	end
	g.box(0.1, 0.5, 0.1, CF(0, 0.98, 0), LEAF)
	for i = 0, 3 do -- healing plus signs
		for k = 0, 1 do
			b.box(0.34, 0.11, 0.1, I, c2, NEON, function(t, s)
				local u = (t * 0.4 + i / 4) % 1
				return CF(((i % 2 == 0 and -1 or 1) * (1.15 + i * 0.1)) * s, (-0.7 + u * 1.8) * s, 0) * ANG(0, 0, k * pi / 2)
			end)
		end
	end
end
function F.infinity(b, c1, c2)
	for i = 0, 23 do
		local function at(u: number): (number, number)
			local d = 1 + sin(u) ^ 2
			return 1.75 * cos(u) / d, 2.1 * sin(u) * cos(u) / d
		end
		local u = i / 24 * pi * 2
		local x, y = at(u)
		local x2, y2 = at(u + 0.1)
		b.box(
			0.52,
			0.4,
			0.4,
			CF(x, y, (i % 12 < 6) and 0.08 or -0.08) * ANG(0, 0, math.atan2(y2 - y, x2 - x)),
			x < 0 and c1 or c2,
			NEON,
			bobbing
		)
	end
	for k = 0, 2 do
		b.ball(0.5, I, WHITE, NEON, function(t, s)
			local u = t * 1.5 + k * 2.1
			local d = 1 + sin(u) ^ 2
			return CF(1.75 * cos(u) / d * s, 2.1 * sin(u) * cos(u) / d * s, -0.12 * s)
		end)
	end
	local g = group(b)
	g.ball(0.8, CF(0, 0, -0.12), WHITE)
	g.eyes(0.04, -0.5, 0.15, 0.22)
end
function F.plane(b, c1, c2)
	local g = group(b, function(t, s) return float(t, s) * ANG(-0.95, 0, 0) * ANG(0, pi + 0.45, 0) end)
	for _, x in { -1, 1 } do
		g.wedge(0.08, 1.35, 2.8, CF(x * 0.675, 0.06, 0) * ANG(0, 0, -x * pi / 2), x > 0 and c1 or K.shade(c1, 0.3))
		g.wedge(0.09, 0.5, 2.7, CF(x * 0.25, 0.09, 0.02) * ANG(0, 0, -x * pi / 2), x > 0 and c2 or K.shade(c2, 0.2))
		g.ball(0.3, CF(x * 0.42, 0.12, 0.7), INK)
		g.ball(0.12, CF(x * 0.42 + 0.05, 0.27, 0.62), WHITE, NEON)
	end
	g.wedge(0.08, 0.55, 2.8, CF(0, -0.27, 0) * ANG(0, 0, pi), K.shade(c1, -0.2))
	for i = 0, 2 do
		b.box(0.09, 0.6, 0.09, I, c2, NEON, function(t, s)
			local k = (t * 1.3 + i / 3) % 1
			return ANG(0, 0, -0.4) * CF((i - 1) * 0.6 * s, (-1 - k * 0.8) * s, 0.2 * s)
		end)
	end
end
function F.shuriken(b, c1, c2)
	local g = group(b, spinZ(-2.2))
	for i = 0, 3 do
		local a = ANG(0, 0, i * pi / 2)
		g.tri(0.95, 1.25, 0.18, a * CF(0, 1.02, 0), i % 2 == 0 and c1 or c2)
		g.tri(0.4, 1.0, 0.22, a * CF(0, 0.98, 0), WHITE)
	end
	g.box(1, 1, 0.3, CF(0, 0, 0) * ANG(0, 0, pi / 4), c2)
	b.disc(0.95, 0.42, FLAT, c1, SMOOTH)
	b.eyes(0.04, -0.24, 0.18, 0.26)
	for i = 0, 3 do -- wind
		b.box(
			0.7,
			0.07,
			0.07,
			I,
			WHITE,
			NEON,
			function(t, s) return ANG(0, 0, -t * 2.2 - 0.5 + i * pi / 2) * CF(0, 1.45 * s, 0.1 * s) end,
			{ Transparency = 0.2 }
		)
	end
end
function F.train(b, c1, c2)
	local g = group(b, turned(-0.5))
	g.disc(1.3, 1.5, CF(0, -0.05, 0) * FLAT, c1, METAL)
	g.disc(1.42, 0.16, CF(0, -0.05, -0.75) * FLAT, GOLD, METAL)
	g.disc(1.2, 0.2, CF(0, -0.05, -0.76) * FLAT, INK)
	g.eyes(0.08, -0.88, 0.26, 0.34, true)
	g.box(0.55, 0.12, 0.08, CF(0, -0.34, -0.88), WHITE)
	g.box(1.4, 1.5, 0.9, CF(0, 0.25, 1), c2)
	g.box(1.65, 0.18, 1.15, CF(0, 1.08, 1), INK)
	g.disc(0.36, 0.7, CF(0, 0.85, -0.35), INK)
	g.disc(0.6, 0.18, CF(0, 1.2, -0.35), GOLD, METAL)
	g.wedge(1.2, 0.5, 0.5, CF(0, -0.95, -0.85), RGB(255, 98, 98))
	g.box(1.2, 0.22, 2.4, CF(0, -0.72, 0.3), K.shade(c1, -0.3))
	for _, x in { -0.66, 0.66 } do
		for z = 0, 2 do
			g.disc(0.6, 0.16, CF(x, -0.92, -0.25 + z * 0.62) * ANG(0, 0, pi / 2), GOLD, METAL)
		end
	end
	for i = 0, 4 do
		b.ball(0.34 + i * 0.09, I, WHITE, SMOOTH, function(t, s)
			local k = (t * 0.5 + i / 5) % 1
			return CF((-0.15 + sin(k * 5 + i) * 0.2) * s, (1.4 + k * 0.9) * s, (-0.2 + k * 0.8) * s)
		end, { Transparency = 0.2 + i * 0.1 })
	end
end

---------------------------------------------------------------- creatures and people
function F.cat(b, c1, c2)
	local g = group(b)
	g.egg(1.1, 1.3, 1, CF(0, -0.75, 0.15), c1)
	g.egg(0.7, 0.9, 0.3, CF(0, -0.75, -0.3), WHITE)
	g.ball(1.5, CF(0, 0.45, 0), c1)
	for _, x in { -1, 1 } do
		g.tri(0.62, 0.62, 0.3, CF(x * 0.46, 1.2, 0) * ANG(0, 0, -x * 0.2), c1)
		g.tri(0.34, 0.36, 0.34, CF(x * 0.45, 1.14, -0.02) * ANG(0, 0, -x * 0.2), RGB(255, 170, 190))
		for i = 0, 1 do
			g.box(0.55, 0.04, 0.04, CF(x * 0.72, 0.28 - i * 0.14, -0.62) * ANG(0, 0, x * (0.12 - i * 0.24)), WHITE)
		end
		g.egg(0.36, 0.26, 0.5, CF(x * 0.32, -1.32, -0.3), c1)
	end
	g.box(1.42, 0.42, 0.3, CF(0, 0.55, -0.6), c2) -- a copycat wears a mask
	for _, x in { -0.32, 0.32 } do
		g.egg(0.32, 0.34, 0.12, CF(x, 0.55, -0.76), WHITE, NEON)
		g.ball(0.17, CF(x, 0.55, -0.82), INK)
	end
	g.egg(0.18, 0.13, 0.12, CF(0, 0.26, -0.76), RGB(255, 140, 165))
	g.smile(0.1, -0.7, 0.22)
	for i = 0, 5 do
		b.ball(
			0.32,
			I,
			i == 5 and WHITE or c1,
			SMOOTH,
			function(t, s) return CF((0.5 + i * 0.13 + sin(t * 2 + i * 0.4) * 0.05 * i) * s, (-1.1 + i * 0.24) * s, 0.45 * s) end
		)
	end
end
function F.shark(b, c1, c2)
	local g = group(b, function(t, s) return float(t, s) * ANG(0, 0.85 + sin(t * 3) * 0.08, 0) end)
	g.egg(1.2, 1.2, 2.9, I, c1)
	g.egg(1.05, 0.85, 2.5, CF(0, -0.24, -0.08), WHITE)
	g.wedge(0.14, 0.85, 0.85, CF(0, 0.85, 0.15), c1)
	g.box(0.82, 0.3, 0.5, CF(0, -0.3, -1.02), RGB(150, 32, 52))
	for i = 0, 4 do
		g.tri(0.17, 0.2, 0.08, CF((i - 2) * 0.17, -0.2, -1.29) * ANG(0, 0, pi), WHITE)
	end
	for _, x in { -1, 1 } do
		g.egg(0.14, 0.3, 0.26, CF(x * 0.47, 0.18, -0.85), INK)
		g.ball(0.1, CF(x * 0.54, 0.26, -0.92), WHITE, NEON)
		g.egg(
			1,
			0.1,
			0.5,
			CF(x * 0.8, -0.3, 0) * ANG(0, x * -0.4, -x * 0.45),
			c2,
			SMOOTH,
			function(t) return ANG(0, 0, sin(t * 3) * x * 0.18) end
		)
	end
	local tail = group(
		b,
		function(t, s)
			return float(t, s) * ANG(0, 0.85 + sin(t * 3) * 0.08, 0) * CF(0, 0, 1.2 * s) * ANG(0, sin(t * 5) * 0.4, 0) * CF(0, 0, -1.2 * s)
		end
	)
	tail.egg(0.4, 0.45, 0.8, CF(0, 0, 1.4), c1)
	tail.wedge(0.12, 0.8, 0.6, CF(0, 0.4, 1.9), c1)
	tail.wedge(0.12, 0.6, 0.55, CF(0, -0.3, 1.88) * ANG(0, 0, pi), c1)
end
function F.octopus(b, c1, c2)
	local g = group(b)
	g.egg(1.7, 1.8, 1.6, CF(0, 0.55, 0.05), c1)
	g.egg(1.3, 0.7, 1.2, CF(0, -0.2, 0), c1)
	for _, d in { { -0.4, 1.05, 0.3 }, { 0.3, 1.2, 0.24 }, { 0.6, 0.8, 0.2 } } do
		g.egg(d[3], d[3], 0.1, CF(d[1], d[2], -0.62), c2)
	end
	for _, x in { -0.34, 0.34 } do
		g.ball(0.52, CF(x, 0.32, -0.62), WHITE)
		g.ball(0.28, CF(x * 0.94, 0.32, -0.8), INK)
		g.ball(0.1, CF(x * 0.94 + 0.05, 0.4, -0.93), WHITE, NEON)
	end
	g.smile(-0.1, -0.64, 0.3)
	for i = 0, 7 do
		local a = i / 8 * pi * 2 + 0.2
		for j = 0, 3 do
			b.ball(0.44 - j * 0.07, I, j == 3 and c2 or j % 2 == 0 and c1 or K.shade(c1, 0.12), SMOOTH, function(t, s)
				local r = (0.5 + j * 0.27) * s
				return CF(cos(a) * r, (-0.5 - j * 0.24 + sin(t * 2.6 - j * 0.8 + i) * 0.08 * j + j * j * 0.035) * s, sin(a) * r)
			end)
		end
	end
end
function F.bat(b, c1, c2)
	local g = group(b)
	g.ball(1.35, I, c1)
	for _, x in { -1, 1 } do
		g.tri(0.52, 0.75, 0.24, CF(x * 0.42, 0.82, 0) * ANG(0, 0, -x * 0.25), c1)
		g.tri(0.26, 0.42, 0.28, CF(x * 0.41, 0.76, 0) * ANG(0, 0, -x * 0.25), c2)
		g.egg(0.32, 0.38, 0.14, CF(x * 0.25, 0.12, -0.6), WHITE, NEON)
		g.ball(0.18, CF(x * 0.24, 0.1, -0.69), INK)
		g.box(0.3, 0.09, 0.1, CF(x * 0.26, 0.36, -0.64) * ANG(0, 0, x * 0.4), INK)
		g.tri(0.13, 0.24, 0.08, CF(x * 0.13, -0.34, -0.64) * ANG(0, 0, pi), WHITE)
		g.egg(0.2, 0.3, 0.2, CF(x * 0.25, -0.72, 0), c2)
		local wing = group(
			b,
			function(t, s)
				return float(t, s)
					* CF(x * 0.5 * s, 0.1 * s, 0)
					* ANG(0, x * 0.25, x * (0.12 + sin(t * 5) * 0.42))
					* CF(-x * 0.5 * s, -0.1 * s, 0)
			end
		)
		wing.bar(x * 0.5, 0.25, x * 1.9, 0.75, 0.1, 0.13, 0.13, c1)
		for i = 0, 2 do
			wing.tri(
				0.62,
				1 - i * 0.12,
				0.07,
				CF(x * (0.82 + i * 0.44), -0.02 + i * 0.2, 0.1) * ANG(0, 0, pi),
				i % 2 == 0 and c2 or K.shade(c2, -0.15)
			)
		end
	end
	g.smile(-0.22, -0.64, 0.34)
end
function F.dragon(b, c1, c2)
	local g = group(b)
	g.box(1.1, 1.2, 0.9, CF(0, -0.6, 0.1), c1)
	g.box(0.7, 1.02, 0.1, CF(0, -0.6, -0.37), c2)
	for i = 0, 2 do
		g.box(0.72, 0.06, 0.04, CF(0, -0.35 - i * 0.26, -0.44), WHITE)
	end
	g.box(0.55, 0.6, 0.5, CF(0, 0.2, 0), c1)
	g.box(1.1, 0.8, 0.95, CF(0, 0.75, -0.15), c1)
	g.box(0.76, 0.4, 0.5, CF(0, 0.58, -0.8), K.shade(c1, 0.25))
	for _, x in { -1, 1 } do
		g.ball(0.11, CF(x * 0.18, 0.7, -1.06), INK)
		g.tri(0.3, 0.7, 0.22, CF(x * 0.36, 1.4, 0.05) * ANG(0, 0, -x * 0.3), c2)
		g.box(0.34, 0.3, 0.6, CF(x * 0.42, -1.3, -0.12), K.shade(c1, -0.15))
		g.egg(0.24, 0.3, 0.1, CF(x * 0.32, 0.92, -0.64), INK)
		g.ball(0.1, CF(x * 0.32 + 0.04, 1, -0.71), WHITE, NEON)
		local wing = group(
			b,
			function(t, s)
				return float(t, s)
					* CF(x * 0.45 * s, 0, 0.3 * s)
					* ANG(0, x * 0.2, x * (0.2 + sin(t * 3) * 0.28))
					* CF(-x * 0.45 * s, 0, -0.3 * s)
			end
		)
		wing.wedge(0.08, 1.35, 1.5, CF(x * 1.25, 0.35, 0.35) * ANG(0, -x * pi / 2, 0), c1)
		wing.wedge(0.1, 0.85, 0.95, CF(x * 1.05, 0.5, 0.34) * ANG(0, -x * pi / 2, 0), c2)
	end
	for i = 0, 5 do
		b.box(
			0.46 - i * 0.055,
			0.3,
			0.34,
			I,
			i % 2 == 0 and c1 or K.shade(c1, -0.1),
			SMOOTH,
			function(t, s)
				return CF((0.35 + i * 0.26) * s, (-1.15 + sin(t * 2 - i * 0.6) * 0.1 + i * i * 0.028) * s, 0.55 * s) * ANG(0, 0, 0.15 * i)
			end
		)
	end
end
function F.angel(b, c1, c2)
	local g = group(b)
	g.egg(1.15, 1.5, 1, CF(0, -0.6, 0), WHITE)
	g.ball(1.2, CF(0, 0.5, 0), RGB(255, 226, 196))
	g.egg(1.3, 0.75, 1.2, CF(0, 0.88, 0.1), GOLD)
	g.eyes(0.46, -0.58, 0.22, 0.26)
	g.smile(0.2, -0.56, 0.2)
	g.box(0.5, 0.12, 0.1, CF(0, -0.3, -0.46), c2)
	for i = 0, 11 do
		local a = i * pi / 6
		g.box(0.36, 0.13, 0.13, CF(cos(a) * 0.62, 1.6, sin(a) * 0.34) * ANG(0, -a + pi / 2, 0), GOLD, NEON)
	end
	for _, x in { -1, 1 } do
		local wing = group(
			b,
			function(t, s)
				return float(t, s) * CF(x * 0.4 * s, 0, 0.35 * s) * ANG(0, x * 0.2, x * sin(t * 3) * 0.2) * CF(-x * 0.4 * s, 0, -0.35 * s)
			end
		)
		for i = 0, 3 do
			wing.egg(
				1.5 - i * 0.22,
				0.42,
				0.2,
				CF(x * (1.1 - i * 0.08), 0.25 - i * 0.28, 0.4) * ANG(0, 0, x * (0.6 - i * 0.28)),
				i % 2 == 0 and WHITE or c1
			)
		end
		g.egg(0.28, 0.7, 0.3, CF(x * 0.45, -0.5, -0.35) * ANG(0.4, 0, -x * 0.5), WHITE)
	end
end
function F.ghost(b, c1, c2)
	local g = group(b)
	g.ball(1.5, CF(0, 0.45, 0), c1)
	g.disc(1.5, 1.1, CF(0, -0.1, 0), c1)
	for i = 0, 5 do
		local a = i / 6 * pi * 2 + 0.3
		b.ball(
			0.58,
			I,
			c1,
			SMOOTH,
			function(t, s) return float(t, s) * CF(cos(a) * 0.48 * s, (-0.72 + sin(t * 4 + i * 1.7) * 0.09) * s, sin(a) * 0.48 * s) end
		)
	end
	for _, x in { -1, 1 } do
		g.egg(0.34, 0.5, 0.16, CF(x * 0.29, 0.5, -0.68), INK)
		g.ball(0.13, CF(x * 0.29 + 0.06, 0.62, -0.78), WHITE, NEON)
		g.egg(0.26, 0.15, 0.1, CF(x * 0.52, 0.22, -0.62), RGB(255, 170, 190))
		g.egg(
			0.36,
			0.7,
			0.36,
			CF(x * 0.85, 0.1, -0.2) * ANG(0, 0, x * 0.9),
			c1,
			SMOOTH,
			function(t) return ANG(0, 0, sin(t * 3 + x) * 0.25) end
		)
	end
	g.egg(0.26, 0.32, 0.12, CF(0, 0.12, -0.73), INK)
	orbit(b, 4, 0.3, 1.45, 1, -0.2, c2)
end
function F.clone(b, c1, c2)
	for k = 0, 1 do
		local x, z = k == 0 and -0.5 or 0.62, k == 0 and -0.35 or 0.45
		local mat, props = k == 0 and SMOOTH or GLASS, k == 1 and { Transparency = 0.45 } or nil
		local c = k == 0 and c1 or c2
		local g = group(b, function(t, s) return CF(0, sin(t * 2 - k * 0.7) * 0.07 * s, 0) end)
		g.box(0.8, 0.8, 0.5, CF(x, -0.35, z), c, mat, nil, props)
		g.box(0.72, 0.68, 0.68, CF(x, 0.42, z), k == 0 and RGB(255, 214, 170) or c, mat, nil, props)
		g.box(0.8, 0.28, 0.76, CF(x, 0.82, z), K.shade(c, -0.3), mat, nil, props)
		g.box(0.8, 0.09, 0.4, CF(x, 0.72, z - 0.45), K.shade(c, -0.3), mat, nil, props)
		for _, e in { -1, 1 } do
			g.box(0.28, 0.75, 0.34, CF(x + e * 0.56, -0.35, z), K.shade(c, 0.14), mat, nil, props)
			g.box(0.36, 0.62, 0.42, CF(x + e * 0.2, -1.05, z), K.shade(c, -0.35), mat, nil, props)
			g.egg(0.16, 0.24, 0.08, CF(x + e * 0.17, 0.44, z - 0.35), INK)
		end
	end
end
---------------------------------------------------------------- redrawn classics
function F.pebbles(b, c1, c2)
	for i, d in { { 1.7, -0.85, 0 }, { 1.35, 0.05, 0.1 }, { 0.9, 0.78, 0.35 } } do
		local hop = function(t: number, s: number) return CF(sin(t * 2 + i) * 0.05 * s, abs(sin(t * 2.4 + i * 0.6)) * 0.1 * s, 0) end
		b.egg(d[1], d[1] * 0.66, d[1] * 0.85, CF(0, d[2], 0) * ANG(0, d[3], (i - 2) * 0.08), K.shade(c1, i * 0.12 - 0.24), K.Slate, hop)
		if i == 2 then
			b.eyes(0.1, -0.58, 0.24, 0.3, hop)
			b.egg(0.26, 0.11, 0.08, CF(0, -0.16, -0.54), INK, SMOOTH, hop)
		end
	end
	b.egg(0.5, 0.2, 0.4, CF(-0.1, 1.08, 0), LEAF, SMOOTH)
	orbit(b, 3, 0.17, 1.35, 1.4, -0.1, c2)
end
function F.mirror(b, c1, c2)
	local g = group(b)
	g.egg(1.9, 2.2, 0.3, CF(0, 0.35, 0.05), GOLD, METAL)
	g.egg(1.55, 1.85, 0.34, CF(0, 0.35, -0.01), c1, NEON)
	g.bar(0.28, 0.98, 0.55, 0.62, -0.2, 0.12, 0.04, WHITE, NEON)
	g.bar(0.02, 0.98, 0.5, 0.36, -0.2, 0.07, 0.04, WHITE, NEON)
	g.eyes(0.35, -0.24, 0.28, 0.34)
	g.smile(-0.04, -0.22, 0.3)
	g.box(0.3, 1, 0.26, CF(0, -1.15, 0.05), GOLD, METAL)
	g.ball(0.42, CF(0, -1.65, 0.05), c2, NEON)
	for _, x in { -0.6, 0, 0.6 } do
		g.ball(x == 0 and 0.36 or 0.26, CF(x, 1.42 - abs(x) * 0.5, 0), c2, NEON)
	end
end
function F.sun(b, c1, c2)
	for i = 0, 9 do
		b.box(
			i % 2 == 0 and 0.3 or 0.2,
			i % 2 == 0 and 0.62 or 0.42,
			0.16,
			I,
			i % 2 == 0 and c1 or c2,
			NEON,
			function(t, s) return ANG(0, 0, i / 10 * pi * 2 + t * 0.4) * CF(0, (1.22 + sin(t * 3 + i) * 0.06) * s, 0.1 * s) end
		)
	end
	local g = group(b)
	g.ball(1.75, I, c1, NEON)
	g.eyes(0.12, -0.84, 0.3, 0.34)
	g.smile(-0.3, -0.82, 0.42)
	for _, x in { -0.56, 0.56 } do
		g.egg(0.26, 0.16, 0.1, CF(x, -0.12, -0.7), RGB(255, 120, 110))
	end
end
function F.galaxy(b, c1, c2)
	for arm = 0, 1 do
		for i = 1, 11 do
			b.ball(0.46 - i * 0.026, I, i % 4 == 0 and WHITE or c1:Lerp(c2, 1 - i / 11), NEON, function(t, s)
				local a = t * 0.8 + arm * pi + i * 0.36
				local r = (0.5 + i * 0.115) * s
				return ANG(-0.95, 0, 0.25) * CF(cos(a) * r, 0, sin(a) * r)
			end)
		end
	end
	b.disc(3.3, 0.04, ANG(-0.95, 0, 0.25), c1, GLASS, nil, { Transparency = 0.6 })
	local g = group(b)
	g.ball(1.05, I, c2, NEON)
	g.eyes(0.06, -0.52, 0.2, 0.28)
	g.smile(-0.2, -0.5, 0.2)
end
function F.stag(b, c1, c2)
	local g = group(b, turned(0.35))
	g.egg(1.05, 0.95, 1.5, CF(0, -0.35, 0.35), c1)
	g.egg(0.7, 0.75, 0.5, CF(0, -0.38, -0.28), WHITE)
	g.egg(0.55, 0.95, 0.6, CF(0, 0.2, -0.25), c1)
	g.egg(1.05, 0.95, 0.95, CF(0, 0.8, -0.4), c1)
	g.egg(0.6, 0.42, 0.5, CF(0, 0.6, -0.84), WHITE)
	g.ball(0.24, CF(0, 0.7, -1.08), RGB(255, 98, 110))
	g.eyes(0.95, -0.84, 0.27, 0.28)
	for _, x in { -1, 1 } do
		g.egg(0.5, 0.24, 0.16, CF(x * 0.66, 1, -0.3) * ANG(0, 0, x * 0.35), K.shade(c1, 0.2))
		g.bar(x * 0.22, 1.15, x * 0.62, 1.85, -0.3, 0.12, 0.12, c2, NEON)
		g.bar(x * 0.45, 1.55, x * 0.95, 1.7, -0.3, 0.1, 0.1, c2, NEON)
		g.bar(x * 0.42, 1.5, x * 0.28, 1.95, -0.3, 0.1, 0.1, c2, NEON)
		for z = 0, 1 do
			g.box(
				0.22,
				0.85,
				0.22,
				CF(x * 0.3, -1.05, z * 0.85 - 0.05),
				c1,
				SMOOTH,
				function(t) return ANG(sin(t * 4 + x + z * pi) * 0.25, 0, 0) end
			)
			g.box(0.25, 0.2, 0.26, CF(x * 0.3, -1.45, z * 0.85 - 0.05), K.shade(c1, -0.4), SMOOTH, nil)
		end
	end
	orbit(b, 5, 0.14, 1.5, 0.7, 0.2, WHITE)
end
function F.book(b, c1, c2)
	local g = group(b)
	g.box(1.75, 2.1, 0.12, CF(0, 0, -0.24), c2)
	g.box(1.75, 2.1, 0.12, CF(0, 0, 0.3), c2)
	g.box(0.16, 2.1, 0.62, CF(0.85, 0, 0.03), K.shade(c2, -0.2))
	g.box(1.6, 1.95, 0.44, CF(-0.05, 0, 0.03), WHITE)
	for _, x in { -0.72, 0.72 } do
		for _, y in { -0.9, 0.9 } do
			g.box(0.36, 0.36, 0.16, CF(x, y, -0.24), GOLD, METAL)
		end
	end
	g.tri(0.62, 0.5, 0.1, CF(0, 0.66, -0.31), GOLD, NEON)
	g.tri(0.62, 0.5, 0.1, CF(0, 0.5, -0.31) * ANG(0, 0, pi), GOLD, NEON)
	g.eyes(-0.05, -0.34, 0.28, 0.36, true)
	for _, x in { -0.28, 0.28 } do
		g.ball(0.18, CF(x, -0.05, -0.42), INK)
	end
	g.egg(0.34, 0.14, 0.08, CF(0, -0.45, -0.31), WHITE)
	g.box(0.2, 0.7, 0.05, CF(-0.35, -1.25, 0.03), RGB(255, 92, 110))
	rising(b, 6, 0.16, 0, 1, 2, c1)
end
function F.crown(b, c1, c2)
	local g = group(b)
	g.egg(1.5, 1.35, 1.2, CF(0, -0.85, 0), c2)
	g.ball(1.45, CF(0, 0.15, 0), RGB(255, 214, 170))
	g.egg(1.2, 0.7, 0.6, CF(0, -0.32, -0.42), WHITE) -- a king's beard
	g.eyes(0.28, -0.7, 0.26, 0.3)
	g.egg(0.24, 0.2, 0.2, CF(0, 0.08, -0.74), RGB(255, 180, 140))
	g.disc(1.35, 0.34, CF(0, 0.78, 0), c1, METAL)
	for i = 0, 5 do
		local a = i / 6 * pi * 2 + pi / 6
		g.tri(0.5, 0.55, 0.16, CF(cos(a) * 0.56, 1.2, sin(a) * 0.56) * ANG(0, -a + pi / 2, 0), c1, METAL)
		g.ball(0.2, CF(cos(a) * 0.57, 1.5, sin(a) * 0.57), c2, NEON)
	end
	g.coin(0.8, 0.14, 0, -1, -0.58, GOLD, METAL) -- his clock
	g.coin(0.64, 0.18, 0, -1, -0.58, WHITE)
	g.box(0.06, 0.26, 0.05, CF(0, -0.9, -0.7), INK)
	g.box(0.2, 0.06, 0.05, CF(-0.08, -1, -0.7), INK)
end
return F
