--!nonstrict
--[[ Signature features. Powers of one body plan never look alike: each later member of a plan carries its own large,
	readable shape (a parasol, a crown, trees...). Units are those of PowerModels: body radius 1, front = -Z. ]]
local K = require(script.Parent.Kit)
local CF, ANG, V3 = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, pi, rad, abs = math.sin, math.cos, math.pi, math.rad, math.abs
local NEON, GLASS, SMOOTH, METAL = K.Neon, K.Glass, K.Smooth, K.Metal
local I = CF()
local M: { [string]: (any, Color3, Color3) -> () } = {}

function M.parasol(b, c1, c2)
	b.box(0.08, 1.5, 0.08, CF(0, 1.2, 0.1), K.shade(c1, -0.4), SMOOTH)
	for i = 0, 7 do
		local a = i / 8 * pi * 2
		b.wedge(
			0.86,
			0.36,
			0.95,
			I,
			i % 2 == 0 and c2 or c1,
			SMOOTH,
			function(t, s) return CF(0, 1.85 * s, 0.1 * s) * ANG(0, a + t * 0.3, 0) * CF(0, 0, -0.48 * s) end
		)
	end
end
function M.crown(b, c1, c2)
	b.disc(1.15, 0.26, CF(0, 1.0, 0), Color3.fromRGB(255, 205, 100), METAL)
	for i = 0, 5 do
		local a = i / 6 * pi * 2
		b.wedge(0.3, 0.55, 0.16, CF(cos(a) * 0.5, 1.36, sin(a) * 0.5) * ANG(0, -a + pi / 2, 0), Color3.fromRGB(255, 205, 100), METAL)
		b.ball(0.17, CF(cos(a) * 0.56, 1.0, sin(a) * 0.56), i % 2 == 0 and c1 or c2, NEON)
	end
end
function M.icicles(b, c1, c2)
	for i = 0, 7 do
		local a = i / 8 * pi * 2
		b.box(
			0.2,
			0.7 + i % 2 * 0.45,
			0.2,
			CF(cos(a) * 0.85, -0.95 - i % 2 * 0.2, sin(a) * 0.85) * ANG(sin(a) * -0.15, rad(45), cos(a) * 0.15),
			i % 2 == 0 and c1 or c2,
			GLASS,
			nil,
			{ Transparency = 0.12 }
		)
	end
	b.box(
		1.15,
		1.15,
		0.1,
		CF(0, 1.35, 0.1) * ANG(0, 0, rad(45)),
		c1,
		GLASS,
		function(t) return ANG(0, sin(t) * 0.5, 0) end,
		{ Transparency = 0.2 }
	)
end
function M.trees(b, c1, c2)
	for i = 0, 3 do
		local x, z, h = ({ -0.6, 0.1, 0.65, -0.1 })[i + 1], ({ 0.15, 0.45, 0, -0.15 })[i + 1], 0.7 + i % 2 * 0.35
		b.box(0.12, h, 0.12, CF(x, 0.6 + h / 2, z), K.shade(c2, -0.35), SMOOTH)
		b.ball(
			0.68,
			CF(x, 0.75 + h, z),
			i % 2 == 0 and c1 or Color3.fromRGB(120, 200, 110),
			SMOOTH,
			function(t, s) return CF(sin(t * 1.3 + i) * 0.04 * s, 0, 0) end
		)
	end
end

-- which power wears what
local WEAR: { [string]: { string } } = {
	ReverseRain = { "parasol" },
	PermafrostClock = { "icicles" },
	MoonOrchard = { "trees" },
	DeepChoir = { "crown" },
}
return { marks = M, wear = WEAR }
