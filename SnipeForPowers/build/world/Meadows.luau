-- Whispering Meadows: rolling grass, a giant bell-flower, kites, falling rocks that never land, a waterfall with a room behind it.
return function(m, def, L)
	local sp = {
		R = 168,
		seed = 3,
		amp = 10,
		top = 30,
		colors = { C("7CC46F"), C("9BDB80"), C("D9EE9A") },
		path = C("E9D8A6"),
		rock = C("8E8AA6"),
		pathWidth = 7,
		hills = { { -98, -56, 22, 62, 17 }, { 104, -72, 13, 52, 16 }, { 96, 62, 10, 34, 9 }, { -108, 58, 8, 34, 10 } },
		paths = {
			{ { 0, 150 }, { 0, 90 }, { 0, 34 } },
			{ { 0, 60 }, { -50, 22 }, { -76, -22 }, { -96, -50 } },
			{ { 0, 60 }, { 52, 20 }, { 82, -28 }, { 100, -64 } },
			{ { 0, 34 }, { 0, -40 }, { 6, -112 } },
		},
	}
	local land = L.island(m, sp)
	local at = land.at
	L.returnGate(m, land, C("F2EAD8"), C("8CF0D2"))
	local stem, bloom, gold = C("5FA36A"), C("FF9EC4"), C("FFE58A")
	-- landmark: the Great Bellflower
	local bx, bz = 0, -128
	local by = land.ground(bx, bz)
	for i = 0, 8 do
		local a = i * 0.16
		K.cyl(
			m,
			9.4,
			6 - i * 0.42,
			CF(bx + sin(a) * 9 - 0, by + 3 + i * 8.6, bz) * ANG(0, 0, -0.12 + i * 0.05),
			K.shade(stem, i % 2 * 0.1),
			nil,
			{ Name = "Stem" }
		)
	end
	local head = CF(bx + 13, by + 78, bz)
	for i = 0, 7 do
		local a = i / 8 * pi * 2
		K.ellipsoid(
			m,
			V3(15, 34, 7),
			head * ANG(0, a, 0) * CF(0, -11, 12) * ANG(-0.42, 0, 0),
			i % 2 == 0 and bloom or C("FFC2DB"),
			nil,
			{ CanCollide = false }
		)
	end
	K.ellipsoid(m, V3(24, 16, 24), head * CF(0, 3, 0), C("7DBE6A"))
	K.tag(K.ball(m, 9, head * CF(0, -24, 0), gold, K.Neon), "Sway", { Amp = 0.12, Speed = 0.7 })
	for i, d in { { 20, 0.6, 30 }, { -22, -0.6, 44 } } do
		K.ellipsoid(m, V3(36, 2.4, 15), CF(bx + d[1], by + d[3], bz) * ANG(0, 0, d[2] * 0.5), C("8FD68A"))
	end
	-- lure nodes: glowing bell-flowers near every zone
	local function bell(x, z, s)
		local y = land.ground(x, z)
		K.beam(m, V3(x, y - 1, z), V3(x + 1.5, y + 8 * s, z), 0.7, stem)
		K.beam(m, V3(x + 1.5, y + 8 * s, z), V3(x + 4, y + 9.5 * s, z), 0.55, stem)
		for i = 0, 4 do
			K.wedge(
				m,
				V3(2.4 * s, 3.4 * s, 1.3),
				CF(x + 4, y + 7.6 * s, z) * ANG(0, i / 5 * pi * 2, 0) * CF(0, 0, -1.2 * s) * ANG(-0.3, pi, 0),
				C("C7A6FF"),
				nil,
				{ CanCollide = false }
			)
		end
		local core = K.ball(m, 2.6 * s, CF(x + 4, y + 6.6 * s, z), C("E9D0FF"), K.Neon)
		K.light(core, C("C7A6FF"), 24, 1.2)
		L.node(core, "Meadows", "lure", 4.2)
	end
	bell(-22, 26, 1.3)
	bell(30, 2, 1.2)
	bell(-74, -84, 1.2)
	bell(-120, -28, 1.1)
	bell(82, -100, 1.2)
	bell(128, -52, 1.1)
	-- Kite Hill: tethered kites and a lookout
	local ky = land.ground(-98, -56)
	for i, k in { { -112, -66, 26, "FF8E72" }, { -84, -70, 34, "7FB8FF" }, { -104, -36, 20, "FFD166" } } do
		local top = V3(k[1] + 10, ky + k[3], k[2] - 8)
		K.beam(m, V3(k[1], land.ground(k[1], k[2]), k[2]), top, 0.12, L.WHITE, nil, { CanCollide = false })
		for s = -1, 1, 2 do
			K.tag(
				K.wedge(
					m,
					V3(0.3, 5, 4),
					CF(top) * ANG(0, i, 0.3) * CF(0, 0, s * 2) * ANG(0, s == 1 and pi or 0, 0),
					C(k[4]),
					nil,
					{ CanCollide = false }
				),
				"Bob",
				{ Speed = 1.1, Amp = 0.8 }
			)
		end
		for t = 1, 4 do
			K.tag(
				K.part(m, V3(0.8, 0.5, 0.2), CF(top - V3(t * 0.9, t * 1.5, 0)) * ANG(0, 0, t), C(k[4]), nil, { CanCollide = false }),
				"Bob",
				{ Speed = 1.1 + t * 0.05, Amp = 0.8 }
			)
		end
	end
	L.perch(m, land, -128, -84, ky + 9, 9, { -106, -60 }, C("B98A5E"), C("8CF0D2"), K.Wood)
	-- Falling Rocks: boulders frozen mid-fall, two of them still moving
	for i = 0, 8 do
		local a = i * 2.4
		local x, z = 100 + cos(a) * (16 + i * 3), -66 + sin(a) * (14 + i * 3)
		K.tag(
			K.part(
				m,
				V3(6, 5, 5.4) * (0.7 + i % 3 * 0.35),
				CF(x, 30 + i * 6, z) * ANG(i, i * 1.7, i * 0.6),
				K.shade(sp.rock, i % 2 * 0.12),
				K.Slate,
				{ CanCollide = false }
			),
			"Bob",
			{ Speed = 0.35 + i * 0.03, Amp = 2 }
		)
	end
	L.platform(m, V3(12, 2.4, 12), CF(118, land.ground(118, -34) + 1, -34), sp.rock, V3(0, 26, 0), 14, K.Slate)
	L.perch(m, land, 136, -66, land.ground(118, -34) + 27, 9, { 110, -96 }, C("9A96B4"), C("8CF0D2"), K.Slate)
	-- waterfall wall with a hidden room (secret)
	local wx, wz = -128, 34
	local wy = land.ground(wx, wz)
	for i = -1, 1, 2 do
		L.rock(m, CF(wx - 6, wy + 9, wz + i * 13) * ANG(0, 0.3 * i, 0), 16, sp.rock)
		L.rock(m, CF(wx - 14, wy + 5, wz + i * 9), 13, K.shade(sp.rock, -0.1))
	end
	K.part(m, V3(20, 5, 34), CF(wx - 10, wy + 20, wz), sp.rock, K.Slate)
	K.part(m, V3(6, 24, 30), CF(wx - 20, wy + 9, wz), K.shade(sp.rock, -0.2), K.Slate)
	for i = 0, 3 do
		K.tag(
			K.part(
				m,
				V3(0.5, 19, 4.4),
				CF(wx + 1.4, wy + 9, wz - 6.6 + i * 4.4),
				i % 2 == 0 and C("BFEFFF") or C("8ED9F5"),
				K.Glass,
				{ Transparency = 0.35, CanCollide = false }
			),
			"Pulse",
			{ Low = 0.25, High = 0.5, Speed = 3 + i * 0.7 }
		)
	end
	K.cyl(m, 0.4, 22, CF(wx + 9, wy + 0.5, wz), C("7FD0F0"), K.Glass, { Transparency = 0.25, CanCollide = false })
	K.light(K.gem(m, 1.6, 2, 1, CF(wx - 10, wy + 5, wz), L.GOLD, K.Neon)[1], L.GOLD, 18, 1.5)
	L.secret(m, "MeadowWaterfall", V3(wx - 9, wy + 4, wz), 8)
	-- the planted lights (trail secret)
	for i, p in { { 40, 108 }, { 74, 92 }, { 100, 66 }, { 128, 40 }, { 140, 4 } } do
		local y = land.ground(p[1], p[2])
		K.cyl(m, 1.6, 0.3, CF(p[1], y + 0.7, p[2]), stem)
		K.light(K.ball(m, 0.9, CF(p[1], y + 2, p[2]), C("FFF3A8"), K.Neon, { CanCollide = false }), C("FFF3A8"), 10, 1)
		L.secret(m, "MeadowTrail", V3(p[1], y + 3, p[2]), 7, i)
	end
	-- a picnic nobody finished: story props
	local px, pz = 34, 62
	local py = land.ground(px, pz)
	K.part(m, V3(9, 0.2, 7), CF(px, py + 0.2, pz) * ANG(0, 0.4, 0), C("FF8E72"))
	K.part(m, V3(2, 1.4, 1.4), CF(px + 2, py + 1, pz), C("B98A5E"), K.Wood)
	K.cyl(m, 0.8, 0.8, CF(px - 2, py + 0.7, pz + 1), L.WHITE)
	K.cyl(m, 0.8, 0.8, CF(px - 1, py + 0.7, pz - 2), L.WHITE)
	-- vegetation
	local avoid = { { -98, -56, 26 }, { 100, -66, 26 }, { wx, wz, 24 }, { bx, bz, 16 }, { px, pz, 9 }, { 118, -34, 11 } }
	L.scatter(land, sp, 30, 11, avoid, function(x, y, z, i)
		local h = 6 + i % 4 * 1.5
		K.cyl(m, h, 1.3, CF(x, y + h / 2 - 1, z) * ANG(0, 0, (i % 3 - 1) * 0.07), C("8A6A55"))
		local c = ({ C("6FBF7A"), C("8ED97F"), C("FFB3CF"), C("B9E58A") })[i % 4 + 1]
		K.ellipsoid(m, V3(8, 6.4, 8), CF(x, y + h + 1, z), c)
		K.ellipsoid(m, V3(5.4, 4.6, 5.4), CF(x + 2.6, y + h - 0.6, z + 1.4), K.shade(c, 0.12))
		K.ellipsoid(m, V3(4.8, 4, 4.8), CF(x - 2.4, y + h - 0.2, z - 1.6), K.shade(c, -0.1))
	end)
	L.scatter(land, sp, 74, 29, avoid, function(x, y, z, i)
		local c = ({ C("FF9EC4"), C("FFE58A"), C("C7A6FF"), L.WHITE })[i % 4 + 1]
		for k = 0, 2 do
			local ox, oz = cos(k * 2.1 + i) * 1.3, sin(k * 2.1 + i) * 1.3
			K.part(m, V3(0.2, 1.7 + k * 0.3, 0.2), CF(x + ox, y + 0.7, z + oz), stem, nil, { CanCollide = false, CastShadow = false })
			K.tag(
				K.ellipsoid(m, V3(1.6, 0.6, 1.6), CF(x + ox, y + 1.7 + k * 0.3, z + oz), c, nil, { CanCollide = false, CastShadow = false }),
				"Sway",
				{ Amp = 0.2, Speed = 1.3 }
			)
		end
	end)
	for i = 0, 5 do
		local a = i * 1.05
		K.tag(
			K.ellipsoid(
				m,
				V3(34, 11, 20),
				CF(cos(a) * 250, 60 + i % 3 * 22, sin(a) * 250),
				L.WHITE,
				nil,
				{ Transparency = 0.12, CanCollide = false, CastShadow = false }
			),
			"Bob",
			{ Speed = 0.2, Amp = 4 }
		)
	end
	L.lamp(m, at(14, 124), 6, C("B98A5E"), C("FFE9A8"), true)
	L.lamp(m, at(-14, 124), 6, C("B98A5E"), C("FFE9A8"), true)
	return land,
		{
			{ eye = { 0, 14, 150 }, at = { 0, 26, 0 } },
			{ eye = { -128, ky + 15, -84 }, at = { 0, 14, 0 } },
			{ eye = { 190, 140, 190 }, at = { 0, 10, -20 } },
		}
end
