--!nonstrict
-- Sanctuary decorations. Origin = centre of the footprint at ground level.
local Shared = script.Parent.Parent
local K = require(script.Parent.Kit)
local WeaponModels = require(script.Parent.WeaponModels)
local PowerModels = require(script.Parent.PowerModels)
local D = {}
local CF, ANG, V3 = CFrame.new, CFrame.Angles, Vector3.new
local pi, cos, sin = math.pi, math.cos, math.sin
local WHITE, GOLD, INK = Color3.fromRGB(246, 243, 255), Color3.fromRGB(255, 209, 102), Color3.fromRGB(43, 45, 82)
local function hex(s) return Color3.fromHex(s) end
local M = {}
D.models = M
function M.lanternTree(m)
	K.cyl(m, 7, 0.9, CF(0, 3.5, 0) * ANG(0, 0, 0.05), hex("8A6A55"))
	K.beam(m, V3(0, 5, 0), V3(2.4, 7.6, 0.4), 0.5, hex("8A6A55"))
	K.beam(m, V3(0, 4.4, 0), V3(-2.2, 6.8, -0.6), 0.45, hex("8A6A55"))
	for i, p in { { 0, 8.6, 0, 5.4 }, { 2.5, 8, 0.4, 3.8 }, { -2.3, 7.4, -0.6, 3.6 } } do
		K.ellipsoid(m, V3(p[4], p[4] * 0.72, p[4]), CF(p[1], p[2], p[3]), i == 1 and hex("7FC9A0") or hex("9FDDB4"))
	end
	for i = 0, 4 do
		local a = i * 1.26
		local p = K.ball(m, 0.6, CF(cos(a) * 2.2, 5.6 + i % 2, sin(a) * 2.2), GOLD, K.Neon)
		K.tag(p, "Sway", { Amp = 0.25, Speed = 1.4 })
		if i == 0 then K.light(p, GOLD, 16, 1) end
	end
end
function M.bench(m)
	for i = -3, 3 do
		local at = CF(0, 0, -5.4) * ANG(0, i * 0.24, 0) * CF(0, 0, 5.4)
		K.part(m, V3(1.5, 0.35, 1.7), at * CF(0, 1.4, 0), WHITE)
		K.part(m, V3(1.6, 1.7, 0.3), at * CF(0, 2.4, 0.8) * ANG(-0.12, 0, 0), hex("C7B8FF"))
	end
	for _, x in { -2.6, 2.6 } do
		K.part(m, V3(0.5, 1.3, 1.3), CF(x, 0.65, -0.5), INK)
	end
end
function M.pond(m)
	K.ring(m, 4.2, 14, 1.1, 0.9, CF(0, 0.35, 0), hex("8C8FB8"), K.Slate)
	K.cyl(m, 0.3, 8, CF(0, 0.3, 0), hex("1B2660"), K.Glass, { Transparency = 0.1, Reflectance = 0.2 })
	for i = 0, 11 do
		local a, r = i * 2.4, 0.8 + (i % 4) * 0.8
		K.ball(m, 0.18, CF(cos(a) * r, 0.52, sin(a) * r), i % 3 == 0 and hex("9FF3FF") or GOLD, K.Neon)
	end
	for i = 0, 2 do
		local a = i * 2.1
		K.cyl(m, 0.1, 1.2, CF(cos(a) * 2.6, 0.52, sin(a) * 2.6), hex("6FBF8A"))
	end
end
function M.crystals(m)
	for i, c in
		{
			{ 0, 0, 1.8, 5.2, 0 },
			{ 1.5, 0.4, 1.1, 3.2, 0.35 },
			{ -1.3, 0.6, 1.2, 3.6, -0.3 },
			{ 0.4, -1.4, 0.9, 2.4, 0.1 },
			{ -0.7, -1.2, 0.8, 1.9, -0.4 },
		}
	do
		K.gem(
			m,
			c[3],
			c[4],
			0.6,
			CF(c[1], 0.4, c[2]) * ANG(c[5] * 0.5, i, -c[5]),
			i % 2 == 0 and hex("C39BFF") or hex("7FD9FF"),
			K.Glass,
			{ Transparency = 0.15 }
		)
	end
	K.light(K.ball(m, 0.9, CF(0, 1.4, 0), hex("C39BFF"), K.Neon), hex("C39BFF"), 14, 1)
end
function M.arch(m)
	for i = 0, 10 do
		local a = i / 10 * pi
		K.part(m, V3(1.2, 1.7, 1), CF(cos(a) * 4, sin(a) * 6 + 0.4, 0) * ANG(0, 0, a), i % 2 == 0 and WHITE or hex("8CF0D2"))
	end
	for i = -3, 3 do
		local len = 1.2 + (3 - math.abs(i)) * 0.5
		K.tag(
			K.cyl(m, len, 0.28, CF(i * 0.8, 5 - len / 2 + (3 - math.abs(i)) * 0.3, 0), i % 2 == 0 and GOLD or hex("BFEFFF"), K.Metal),
			"Sway",
			{ Amp = 0.18, Speed = 1.8 + i * 0.1 }
		)
	end
end
function M.clock(m)
	K.prism(m, 8, 1.6, 1, CF(0, 0.5, 0), INK)
	K.part(m, V3(1.2, 5.4, 1.2), CF(0, 3.4, 0), hex("B9804A"), K.Wood)
	K.cyl(m, 0.9, 3.6, CF(0, 7, 0) * ANG(pi / 2, 0, 0), GOLD, K.Metal)
	K.cyl(m, 1, 3, CF(0, 7, 0) * ANG(pi / 2, 0, 0), hex("FFF6E3"))
	K.tag(K.part(m, V3(0.2, 1.3, 1.16), CF(0, 7.5, 0), INK), "Hand", { Speed = -0.3, Hub = V3(0, -0.5, 0), Axis = V3(0, 0, 1) })
	K.tag(
		K.part(m, V3(0.14, 1.1, 1.2), CF(0.5, 7, 0) * ANG(0, 0, pi / 2), hex("FF7A5C")),
		"Hand",
		{ Speed = -1, Hub = V3(0, 0.5, 0), Axis = V3(0, 0, 1) }
	)
	K.pyramid(m, 2.4, 1.4, CF(0, 8.7, 0), hex("B9804A"))
end
function M.paper(m)
	K.prism(m, 6, 3, 0.4, CF(0, 0.2, 0), hex("E8DCC8"))
	for i = 0, 6 do
		local a, r = i * 2.4, 0.5 + i * 0.32
		local x, z, h = cos(a) * r, sin(a) * r, 1.4 + (i % 3) * 0.8
		K.part(m, V3(0.12, h, 0.12), CF(x, h / 2 + 0.3, z), hex("9BE870"))
		for k = 0, 3 do
			K.wedge(
				m,
				V3(0.06, 0.8, 0.6),
				CF(x, h + 0.4, z) * ANG(0, k * pi / 2, 0) * ANG(-0.7, 0, 0) * CF(0, 0.3, 0),
				i % 2 == 0 and hex("FF8E72") or hex("FFF1DE")
			)
		end
	end
end
function M.stones(m)
	for i = 0, 6 do
		local a = i * 2.4
		K.tag(
			K.part(
				m,
				V3(1.8 - i * 0.14, 1 - i * 0.06, 1.5 - i * 0.1),
				CF(cos(a) * i * 0.35, 1 + i * 1.15, sin(a) * i * 0.35) * ANG(i * 0.2, i, 0.1),
				i % 2 == 0 and hex("8C8FB8") or hex("A9ADD0"),
				K.Slate
			),
			"Bob",
			{ Speed = 0.8 + i * 0.1, Amp = 0.3 }
		)
	end
	K.cyl(m, 0.1, 3.4, CF(0, 0.1, 0), hex("A98BFF"), K.Neon, { Transparency = 0.4 })
end
function M.telescope(m)
	for i = 0, 2 do
		local a = i / 3 * pi * 2
		K.beam(m, V3(cos(a) * 1.6, 0, sin(a) * 1.6), V3(0, 3.6, 0), 0.24, hex("8A5A3B"), K.Wood)
	end
	local cf = CF(0, 4.2, 0) * ANG(0.55, 0, 0)
	K.cyl(m, 3, 1, cf * CF(0, 0, -0.6) * ANG(pi / 2, 0, 0), GOLD, K.Metal)
	K.cyl(m, 1.8, 0.7, cf * CF(0, 0, 1.6) * ANG(pi / 2, 0, 0), hex("B9804A"), K.Metal)
	K.cyl(m, 0.2, 1.24, cf * CF(0, 0, -2.1) * ANG(pi / 2, 0, 0), INK, K.Metal)
	K.cyl(m, 0.1, 0.9, cf * CF(0, 0, -2.24) * ANG(pi / 2, 0, 0), hex("9FF3FF"), K.Neon)
end
function M.rack(m, o)
	K.part(m, V3(6, 0.5, 2), CF(0, 0.25, 0), INK)
	for _, x in { -2.4, 2.4 } do
		K.part(m, V3(0.4, 4.4, 0.6), CF(x, 2.4, 0.4), hex("B9804A"), K.Wood)
	end
	K.part(m, V3(5.4, 3, 0.3), CF(0, 2.9, 0.7), hex("3A4468"))
	local w = WeaponModels.build(o.weapon or "SparkScout", o.skin)
	w:ScaleTo(1.7)
	w:PivotTo(CF(-0.6, 3, 0.1) * ANG(0, pi / 2, 0))
	w.Parent = m
end
function M.trophy(m, o)
	K.prism(m, 8, 1.8, 0.6, CF(0, 0.3, 0), INK)
	K.prism(m, 8, 1.3, 2, CF(0, 1.6, 0), WHITE)
	K.prism(m, 8, 1.6, 0.3, CF(0, 2.7, 0), GOLD, K.Metal)
	if o.power then
		local v = PowerModels.build(o.power, "Golden", { scale = 1.3, aura = false })
		PowerModels.pose(v, CF(0, 4.9, 0), 1)
		v.model.Parent = m
	else
		K.gem(m, 1.2, 1.4, 0.8, CF(0, 4.2, 0), GOLD, K.Metal)
	end
end
local function dish(m, ground)
	K.prism(m, 8, 3.4, 1, CF(0, 0.5, 0), INK)
	K.prism(m, 8, 3.1, 0.4, CF(0, 1.1, 0), ground)
	K.ellipsoid(m, V3(6, 5, 6), CF(0, 1.6, 0), hex("DFF6FF"), K.Glass, { Transparency = 0.82, CanCollide = false })
end
function M.minimeadow(m)
	dish(m, hex("8FD18B"))
	for i = 0, 8 do
		local a, r = i * 2.4, 0.4 + i * 0.24
		K.cyl(m, 0.7, 0.16, CF(cos(a) * r, 1.6, sin(a) * r), hex("8A6A55"))
		K.ellipsoid(m, V3(0.9, 0.8, 0.9), CF(cos(a) * r, 2.1, sin(a) * r), i % 3 == 0 and hex("FF9EC4") or hex("6FBF8A"))
	end
	K.tag(
		K.ellipsoid(m, V3(1, 0.4, 0.5), CF(0.8, 3.2, 0), WHITE, nil, { Transparency = 0.1 }),
		"Orbit",
		{ Speed = 0.4, Pivot = V3(0, 3.2, 0) }
	)
end
function M.miniocean(m)
	dish(m, hex("2E7FBF"))
	for i = 0, 5 do
		local a = i * 1.05
		K.ellipsoid(m, V3(1.4, 0.4, 0.8), CF(cos(a) * 1.8, 1.35, sin(a) * 1.8) * ANG(0, a, 0), hex("5FD6E8"))
	end
	K.tag(K.ellipsoid(m, V3(0.7, 0.5, 1.4), CF(1.3, 2.1, 0), hex("5B7CFF")), "Orbit", { Speed = 0.6, Pivot = V3(0, 2.1, 0) })
end
function M.engineshard(m)
	K.prism(m, 6, 2.2, 0.6, CF(0, 0.3, 0), INK)
	K.gem(m, 2, 3, 1.6, CF(0, 3.2, 0), hex("FFF3C4"), K.Neon)
	for i = 0, 9 do
		K.tag(
			K.part(m, V3(1.6, 0.3, 0.4), CF(0, 3.4, 0) * ANG(0.3, i / 10 * pi * 2, 0) * CF(0, 0, 2.6), i % 5 == 0 and GOLD or INK, K.Metal),
			"Orbit",
			{ Speed = 0.5, Pivot = V3(0, 3.4, 0) }
		)
	end
end
function M.totem(m)
	for i = 0, 3 do
		K.prism(m, 6, 1.4 - i * 0.16, 1.5, CF(0, 0.75 + i * 1.5, 0) * ANG(0, i * 0.4, 0), i % 2 == 0 and hex("3A4468") or hex("7C9BFF"))
	end
	K.tag(K.gem(m, 1.4, 1.4, 0.8, CF(0, 7.4, 0), hex("FF6B4A"), K.Neon)[1], "Bob", { Speed = 2, Amp = 0.2 })
end
function M.hammock(m)
	for _, x in { -4, 4 } do
		K.beam(m, V3(x, 0, 0), V3(x * 1.1, 5, 0), 0.5, hex("8A5A3B"), K.Wood)
	end
	for i = -5, 5 do
		K.part(
			m,
			V3(0.8, 0.16, 2.2),
			CF(i * 0.72, 2.2 + i * i * 0.08, 0) * ANG(0, 0, i * 0.16),
			i % 2 == 0 and hex("F6B6FF") or hex("FFF1DE")
		)
	end
	K.ellipsoid(m, V3(1.2, 0.6, 1.8), CF(-2.6, 3, 0) * ANG(0, 0, -0.4), WHITE)
end
function D.build(kind, opts)
	local m = K.model("Decor_" .. kind)
	local root = K.part(m, V3(1, 0.2, 1), CF(0, 0.1, 0), WHITE, nil, { Transparency = 1, CanCollide = false, Name = "Root" })
	m.PrimaryPart = root
	M[kind](m, opts or {})
	return m
end
D.shared = Shared
return D
