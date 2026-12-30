--!nonstrict
--[[ Signature features. Powers of one body plan never look alike: each later member of a plan carries its own large,
	readable shape (wings, horns, a clock ring, a parasol...). Units are those of PowerModels: body radius 1, front = -Z. ]]
local K = require(script.Parent.Kit)
local CF, ANG, V3 = CFrame.new, CFrame.Angles, Vector3.new
local sin, cos, pi, rad, abs = math.sin, math.cos, math.pi, math.rad, math.abs
local NEON, GLASS, SMOOTH, METAL = K.Neon, K.Glass, K.Smooth, K.Metal
local I = CF()
local M: { [string]: (any, Color3, Color3) -> () } = {}

function M.wings(b, c1, c2)
	for _, x in { -1, 1 } do
		for i = 0, 2 do
			b.egg(
				1.5 - i * 0.3,
				0.12,
				0.55,
				CF(x * 0.5, 0.35 - i * 0.28, 0.35),
				i % 2 == 0 and c2 or c1,
				SMOOTH,
				function(t, s) return ANG(0, x * -0.35, x * (0.5 - i * 0.32 + sin(t * 3.4 - i * 0.3) * 0.32)) * CF(x * 0.75 * s, 0, 0) end
			)
		end
	end
end
function M.horns(b, c1, c2)
	for _, x in { -1, 1 } do
		b.box(0.26, 0.6, 0.26, CF(x * 0.5, 0.95, 0) * ANG(0, 0, -x * 0.7), c2, SMOOTH)
		b.box(0.18, 0.62, 0.18, CF(x * 0.72, 1.38, 0) * ANG(0, 0, x * 0.15), c2, SMOOTH)
		b.ball(0.2, CF(x * 0.66, 1.72, 0), c1, NEON)
	end
end
function M.tophat(b, c1, c2)
	b.disc(1.25, 0.1, CF(0.12, 1.02, 0) * ANG(0, 0, -0.16), K.shade(c2, -0.35), SMOOTH)
	b.disc(0.78, 0.8, CF(0.2, 1.45, 0) * ANG(0, 0, -0.16), K.shade(c2, -0.35), SMOOTH)
	b.disc(0.82, 0.16, CF(0.15, 1.15, 0) * ANG(0, 0, -0.16), c1, NEON)
end
function M.halo(b, c1, c2)
	for i = 0, 11 do
		b.box(0.42, 0.12, 0.12, I, c2, NEON, function(t, s)
			local a = t * 0.5 + i / 12 * pi * 2
			return CF(0, 1.5 * s, 0) * ANG(0.22, 0, 0) * CF(cos(a) * 0.8 * s, 0, sin(a) * 0.8 * s) * ANG(0, -a + pi / 2, 0)
		end)
	end
end
function M.tail(b, c1, c2) -- a long swishing tail with a lamp at its end
	for i = 1, 6 do
		b.ball(
			0.46 - i * 0.045,
			I,
			i % 2 == 0 and c1 or c2,
			SMOOTH,
			function(t, s) return CF(sin(t * 2.6 - i * 0.6) * 0.12 * i * s, (-0.3 + i * 0.16) * s, (0.75 + i * 0.36) * s) end
		)
	end
	b.ball(0.5, I, c2, NEON, function(t, s) return CF(sin(t * 2.6 - 4.2) * 0.84 * s, 0.95 * s, 3.1 * s) end)
end
function M.cape(b, c1, c2)
	for i = 0, 4 do
		b.box(
			0.42,
			1.9,
			0.08,
			CF((i - 2) * 0.4, 0.55, 0.62),
			i % 2 == 0 and c2 or K.shade(c2, -0.18),
			SMOOTH,
			function(t, s) return ANG(-0.35 + sin(t * 2.2 + i * 0.6) * 0.13, 0, 0) * CF(0, -0.95 * s, 0) end
		)
	end
	b.disc(1.2, 0.16, CF(0, 0.6, 0.1), c1, METAL)
end
function M.spikes(b, c1, c2)
	for i = 0, 8 do
		local a = i / 9 * pi * 2
		b.box(
			0.2,
			0.75,
			0.2,
			I,
			i % 3 == 0 and c1 or c2,
			i % 3 == 0 and NEON or SMOOTH,
			function(t, s)
				return ANG(0, 0, a + sin(t * 0.7) * 0.1) * CF(0, (1.28 + sin(t * 2 + i * 2) * 0.08) * s, 0.12 * s) * ANG(0, rad(45), 0)
			end
		)
	end
end
function M.moons(b, c1, c2)
	for i = 0, 1 do
		local r, sp, tilt = 1.75 + i * 0.3, 0.8 - i * 0.35, i == 0 and 0.35 or -0.5
		b.ball(0.55 - i * 0.12, I, i == 0 and c2 or c1, i == 0 and SMOOTH or NEON, function(t, s)
			local a = t * sp + i * pi
			return ANG(tilt, 0, 0) * CF(cos(a) * r * s, 0, sin(a) * r * s)
		end)
	end
	b.disc(2.7, 0.05, ANG(0.35, 0, 0), c2, GLASS, nil, { Transparency = 0.6 })
end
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
function M.clockring(b, c1, c2)
	for i = 0, 11 do
		local a = i / 12 * pi * 2
		b.box(i % 3 == 0 and 0.2 or 0.1, 0.34, 0.12, ANG(0, 0, a) * CF(0, 1.55, 0.4), i % 3 == 0 and c2 or c1, i % 3 == 0 and NEON or METAL)
	end
	b.box(0.14, 1.15, 0.08, CF(0, 0, 0.5), c2, NEON, function(t, s) return ANG(0, 0, -math.floor(t) * pi / 6) * CF(0, 0.75 * s, 0) end)
	b.box(0.18, 0.8, 0.08, CF(0, 0, 0.55), c1, METAL, function(t, s) return ANG(0, 0, -t * 0.12) * CF(0, 0.65 * s, 0) end)
end
function M.antlers(b, c1, c2)
	for _, x in { -1, 1 } do
		b.box(0.14, 1.1, 0.14, CF(x * 0.45, 1.25, 0) * ANG(0, 0, -x * 0.5), c2, SMOOTH)
		for i = 0, 2 do
			b.box(0.1, 0.55, 0.1, CF(x * (0.5 + i * 0.24), 1.35 + i * 0.28, -0.12) * ANG(-0.7, 0, x * 0.35), c2, SMOOTH)
			b.ball(0.18, CF(x * (0.42 + i * 0.26), 1.55 + i * 0.3, -0.32), c1, NEON)
		end
	end
end
function M.crest(b, c1, c2) -- a flame that never goes out
	for i = 0, 4 do
		b.egg(
			0.5 - abs(i - 2) * 0.1,
			1.2 - abs(i - 2) * 0.28,
			0.3,
			CF((i - 2) * 0.3, 0.85, 0.1),
			i % 2 == 0 and c2 or c1,
			NEON,
			function(t, s) return ANG(0, 0, -(i - 2) * 0.22 + sin(t * 5 + i * 1.7) * 0.14) * CF(0, 0.4 * s, 0) end
		)
	end
end
function M.propeller(b, c1, c2)
	b.box(0.12, 0.6, 0.12, CF(0, 1.1, 0), K.shade(c1, -0.35), METAL)
	for i = 0, 2 do
		b.egg(
			1.5,
			0.08,
			0.36,
			I,
			i == 0 and c1 or c2,
			SMOOTH,
			function(t, s) return CF(0, 1.45 * s, 0) * ANG(0.12, t * 5 + i / 3 * pi * 2, 0.1) * CF(0.78 * s, 0, 0) end
		)
	end
	b.ball(0.26, CF(0, 1.46, 0), c1, NEON)
end
function M.roots(b, c1, c2)
	for i = 0, 5 do
		local a = i / 6 * pi * 2
		b.box(
			0.2,
			1.1,
			0.2,
			CF(cos(a) * 0.55, -0.95, sin(a) * 0.55) * ANG(sin(a) * -0.5, 0, cos(a) * 0.5),
			K.shade(c2, -0.2),
			SMOOTH,
			function(t) return ANG(sin(t * 1.8 + i * 1.1) * 0.22, 0, 0) end
		)
		b.box(
			0.14,
			0.8,
			0.14,
			CF(cos(a) * 1.0, -1.65, sin(a) * 1.0) * ANG(sin(a) * 0.25, 0, cos(a) * -0.25),
			c2,
			SMOOTH,
			function(t) return ANG(sin(t * 1.8 + i * 1.1 - 0.5) * 0.3, 0, 0) end
		)
	end
end
function M.shell(b, c1, c2)
	for i = 0, 3 do
		b.disc(
			1.9 - i * 0.42,
			0.3,
			CF(0, 0.25 + i * 0.05, 0.62 + i * 0.26) * ANG(rad(78), 0, 0),
			i % 2 == 0 and c2 or c1,
			SMOOTH,
			function(t, s) return CF(0, 0, sin(t * 1.5) * 0.03 * i * s) end
		)
	end
	b.ball(0.32, CF(0, 0.45, 1.62), c1, NEON)
end
function M.sails(b, c1, c2)
	b.box(0.1, 2.3, 0.1, CF(0, 1.1, 0.3), K.shade(c2, -0.4), SMOOTH)
	b.wedge(0.06, 1.7, 1.3, CF(0, 1.3, 1.0), c1, SMOOTH, function(t) return ANG(0, sin(t * 1.4) * 0.2, 0) end)
	b.wedge(0.06, 1.2, 0.9, CF(0, 1.15, -0.25) * ANG(0, pi, 0), c2, SMOOTH, function(t) return ANG(0, sin(t * 1.4 + 1) * 0.2, 0) end)
end
function M.crown(b, c1, c2)
	b.disc(1.15, 0.26, CF(0, 1.0, 0), Color3.fromRGB(255, 205, 100), METAL)
	for i = 0, 5 do
		local a = i / 6 * pi * 2
		b.wedge(0.3, 0.55, 0.16, CF(cos(a) * 0.5, 1.36, sin(a) * 0.5) * ANG(0, -a + pi / 2, 0), Color3.fromRGB(255, 205, 100), METAL)
		b.ball(0.17, CF(cos(a) * 0.56, 1.0, sin(a) * 0.56), i % 2 == 0 and c1 or c2, NEON)
	end
end
function M.tower(b, c1, c2)
	for i = 0, 2 do
		b.box(
			0.95 - i * 0.26,
			0.55,
			0.95 - i * 0.26,
			CF(0, 1.0 + i * 0.52, 0.1) * ANG(0, i * 0.4, 0),
			i % 2 == 0 and c2 or c1,
			i == 2 and NEON or SMOOTH
		)
	end
	for i = 0, 3 do
		local a = i * pi / 2
		b.box(
			0.16,
			0.7,
			0.16,
			CF(cos(a) * 0.85, 0.95, sin(a) * 0.85),
			c1,
			SMOOTH,
			function(t, s) return CF(0, sin(t * 1.6 + i) * 0.12 * s, 0) end
		)
	end
end
function M.drips(b, c1, c2)
	for i = 0, 6 do
		b.egg(0.24, 0.6, 0.24, I, i % 2 == 0 and c1 or c2, i % 3 == 0 and NEON or GLASS, function(t, s)
			local f = (t * 0.45 + i / 7) % 1
			local a = i * 2.4
			return CF(cos(a) * 0.85 * s, (1.5 - f * 3.2) * s, sin(a) * 0.85 * s)
		end)
	end
	b.egg(1.7, 0.4, 1.7, CF(0, 1.55, 0), K.shade(c1, -0.1), SMOOTH)
end
function M.pages(b, c1, c2)
	for i = 0, 7 do
		b.box(0.8, 1.05, 0.05, I, i % 2 == 0 and K.shade(c1, 0.35) or c2, SMOOTH, function(t, s)
			local a = t * 0.45 + i / 8 * pi * 2
			return CF(cos(a) * 1.7 * s, sin(t * 1.2 + i * 1.9) * 0.5 * s, sin(a) * 1.7 * s) * ANG(sin(t + i) * 0.25, -a + pi / 2, 0.15)
		end)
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
function M.twins(b, c1, c2) -- two small copies that arrive late
	for i = 0, 1 do
		local x = i == 0 and -1.75 or 1.75
		b.ball(0.75, CF(x, 0.1, 0.5), i == 0 and c1 or c2, SMOOTH, function(t, s) return CF(0, sin(t * 1.8 - 0.7 - i) * 0.4 * s, 0) end)
		b.ball(
			0.14,
			CF(x - 0.13, 0.18, 0.13),
			Color3.new(1, 1, 1),
			NEON,
			function(t, s) return CF(0, sin(t * 1.8 - 0.7 - i) * 0.4 * s, 0) end
		)
		b.ball(
			0.14,
			CF(x + 0.13, 0.18, 0.13),
			Color3.new(1, 1, 1),
			NEON,
			function(t, s) return CF(0, sin(t * 1.8 - 0.7 - i) * 0.4 * s, 0) end
		)
	end
end
function M.rifle(b, c1, c2)
	b.box(0.22, 0.28, 2.3, CF(0.95, -0.1, -0.5), K.shade(c1, -0.3), METAL, function(t) return ANG(sin(t * 1.3) * 0.12, 0, 0) end)
	b.box(0.26, 0.4, 0.8, CF(0.95, -0.2, 0.55), c2, SMOOTH, function(t) return ANG(sin(t * 1.3) * 0.12, 0, 0) end)
	b.ball(0.28, CF(0.95, -0.1, -1.7), c2, NEON, function(t) return ANG(sin(t * 1.3) * 0.12, 0, 0) end)
	b.disc(1.5, 0.12, CF(0, 0.95, 0), K.shade(c2, -0.3), SMOOTH)
	b.disc(0.8, 0.42, CF(0, 1.2, 0), K.shade(c2, -0.3), SMOOTH)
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
	SilenceGarden = { "drips" },
	ProbabilityBloom = { "twins" },
	GravityBlossom = { "moons" },
	FloatingGarden = { "trees", "roots" },
	LivingShadow = { "wings" },
	ReflectedOne = { "halo" },
	ParallelHunter = { "rifle" },
	WanderingDoor = { "roots" },
	ImpossiblePassage = { "spikes" },
	FrostFern = { "icicles" },
	ClockworkForest = { "trees", "clockring" },
	SleepingGalaxy = { "tophat" },
	SilentStorm = { "drips" },
	KiteOfHours = { "clockring" },
	FinalSilence = { "cape" },
	SecondGenesis = { "roots", "trees" },
	OriginChord = { "wings" },
	PaperUniverse = { "moons" },
	ReflectionBeast = { "spikes" },
	ForgottenSeconds = { "wings" },
	BorrowedTomorrow = { "propeller" },
	SecretFrequency = { "halo" },
	BlackSunrise = { "spikes" },
	EchoThief = { "tophat" },
	ColorEater = { "horns" },
	StaticSaint = { "halo" },
	TheLongNote = { "sails" },
	CogCricket = { "horns" },
	GhostLantern = { "cape" },
	CompassRose = { "parasol" },
	SkyArchitect = { "tower" },
	FoldedStar = { "pages" },
	ReverseRain = { "parasol" },
	TideEngine = { "sails" },
	PermafrostClock = { "icicles" },
	GlacierHeart = { "icicles" },
	FrozenEcho = { "twins" },
	NightLibrary = { "pages" },
	EchoColony = { "shell" },
	DeepChoir = { "crown" },
	PaperLeviathan = { "sails" },
	DreamLeak = { "drips" },
	LostDream = { "wings" },
	GlassTide = { "spikes" },
	MirrorHunger = { "horns" },
	MoonOrchard = { "trees" },
}
return { marks = M, wear = WEAR }
