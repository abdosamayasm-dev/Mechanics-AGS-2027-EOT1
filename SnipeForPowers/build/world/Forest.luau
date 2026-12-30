-- The Upside Forest: trees hang from a second ground overhead, roots reach up, a creek climbs into the sky.
return function(m, def, L)
	local sp = {
		R = 166,
		seed = 17,
		amp = 12,
		top = 26,
		colors = { C("3F8F7E"), C("58B08D"), C("A8DDA0") },
		path = C("CFE8C8"),
		rock = C("4E6470"),
		pathWidth = 7,
		hills = { { -104, -60, 14, 48, 16 }, { 108, -76, 10, 46, 16 }, { 60, 96, 9, 30, 8 }, { -70, 92, 11, 32, 8 } },
		paths = {
			{ { 0, 150 }, { 0, 96 }, { 6, 40 }, { 0, -10 } },
			{ { 0, 20 }, { -52, -10 }, { -98, -52 } },
			{ { 0, 20 }, { 54, -14 }, { 102, -66 } },
			{ { 0, -10 }, { -4, -104 } },
		},
	}
	local land = L.island(m, sp)
	L.returnGate(m, land, C("6B5A4A"), C("8CF0D2"))
	local bark, root, lime = C("6B5A4A"), C("8A7460"), C("D8F5B0")
	local greens = { C("4FA98A"), C("7CCB8E"), C("BFE88A"), C("3F8F9E") }
	-- the ceiling: broken slabs of another forest, hanging upside down
	local sky = {
		{ 0, 104, -14, 40 },
		{ -84, 118, -78, 32 },
		{ 92, 112, -86, 36 },
		{ -106, 98, 34, 26 },
		{ 104, 104, 30, 28 },
		{ 20, 128, 84, 26 },
	}
	for i, s in sky do
		local base = CF(s[1], s[2], s[3])
		K.prism(m, 8, s[4], 5, base, K.shade(C("3F8F7E"), 0.05), nil, { CanCollide = false })
		K.prism(m, 8, s[4] * 0.72, 9, base * CF(0, 7, 0) * ANG(0, 0.4, 0), sp.rock, K.Slate, { CanCollide = false })
		K.prism(m, 6, s[4] * 0.4, 12, base * CF(0, 17, 0), K.shade(sp.rock, -0.15), K.Slate, { CanCollide = false })
		for k = 0, 4 do -- hanging trees: trunk down, crown at the bottom
			local a, r = k * 2.4 + i, s[4] * (0.2 + k * 0.14)
			local t, h = base * CF(cos(a) * r, -2, sin(a) * r), 9 + (k * 5 + i * 3) % 7
			K.cyl(m, h, 1.6, t * CF(0, -h / 2, 0), bark, nil, { CanCollide = false })
			for c = 0, 2 do
				K.pyramid(
					m,
					12 - c * 3,
					6,
					t * CF(0, -h * 0.55 - c * 3.6, 0) * ANG(pi, c * 0.6, 0),
					greens[(i + k + c) % 4 + 1],
					nil,
					{ CanCollide = false }
				)
			end
		end
		for k = 0, 5 do
			local a = k * 1.05 + i
			K.beam(
				m,
				(base * CF(cos(a) * s[4] * 0.5, 20, sin(a) * s[4] * 0.5)).Position,
				(base * CF(cos(a) * s[4] * 0.8, 38 + k % 3 * 8, sin(a) * s[4] * 0.8)).Position,
				1.2,
				root,
				nil,
				{ CanCollide = false }
			)
		end
	end
	-- landmark: the Buried Crown. A tree that grew down so hard its crown went into the ground.
	local bx, bz = -4, -124
	local by = land.ground(bx, bz)
	for i = 0, 9 do
		K.cyl(
			m,
			10.6,
			9 + math.abs(i - 5) * 1.2,
			CF(bx + sin(i * 0.7) * 2.4, by + 5 + i * 9.6, bz + cos(i * 0.6) * 2) * ANG(sin(i) * 0.06, i, cos(i) * 0.06),
			K.shade(bark, i % 2 * 0.1)
		)
	end
	for i = 0, 11 do
		local a = i / 12 * pi * 2
		local r1, r2 = 9, 26 + i % 3 * 9
		K.beam(
			m,
			V3(bx + cos(a) * 3, by + 96, bz + sin(a) * 3),
			V3(bx + cos(a) * r1 * 1.8, by + 108 + i % 2 * 5, bz + sin(a) * r1 * 1.8),
			3,
			root,
			nil,
			{ CanCollide = false }
		)
		K.beam(
			m,
			V3(bx + cos(a) * r1 * 1.8, by + 108 + i % 2 * 5, bz + sin(a) * r1 * 1.8),
			V3(bx + cos(a) * r2, by + 118 + i % 4 * 6, bz + sin(a) * r2),
			1.8,
			root,
			nil,
			{ CanCollide = false }
		)
	end
	for i = 0, 8 do
		local a = i / 9 * pi * 2 + 0.3
		if i ~= 2 then
			K.ellipsoid(m, V3(17, 9, 15), CF(bx + cos(a) * 17, by + 2, bz + sin(a) * 17) * ANG(0.2, a, 0.2), greens[i % 4 + 1])
		end
	end
	-- secret: inside the ring of buried leaves, reached from the path side
	for i = 0, 2 do
		K.light(K.ball(m, 0.8, CF(bx + 9 - i * 5, by + 3, bz + 9), lime, K.Neon, { CanCollide = false }), lime, 8, 1)
	end
	L.secret(m, "ForestCrown", V3(bx, by + 3, bz + 9), 9)
	-- the creek that climbs
	local pts = {}
	for i = 0, 13 do
		local t = i / 13
		pts[i + 1] = V3(-150 + t * 84 + sin(t * 5) * 14, land.ground(-120, -20) - 4 + t * t * 92, 10 - t * 92 + cos(t * 6) * 10)
	end
	for i = 1, 13 do
		local a, b = pts[i], pts[i + 1]
		local cf = CFrame.lookAt((a + b) / 2, b)
		K.tag(
			K.part(
				m,
				V3(9 - i * 0.35, 1.2, (b - a).Magnitude + 1),
				cf,
				i % 2 == 0 and C("6FD6E8") or C("9BE8F0"),
				K.Glass,
				{ Transparency = 0.3, CanCollide = false }
			),
			"Pulse",
			{ Low = 0.2, High = 0.45, Speed = 2 + i * 0.2 }
		)
	end
	for i = 0, 9 do
		local t = i / 10
		K.tag(
			K.ball(
				m,
				1 + i % 3 * 0.5,
				CF(pts[math.floor(t * 12) + 1] + V3(sin(i) * 5, 4, cos(i) * 4)),
				C("CFF7FF"),
				K.Glass,
				{ Transparency = 0.35, CanCollide = false }
			),
			"Bob",
			{ Speed = 1 + i * 0.1, Amp = 2 }
		)
	end
	-- lift nodes: roots with a caught light
	local function node(x, z)
		local y = land.ground(x, z)
		for i = 0, 4 do
			local a = i * 1.26
			K.beam(m, V3(x + cos(a) * 3.4, y - 1, z + sin(a) * 3.4), V3(x + cos(a + 0.7) * 1.1, y + 7, z + sin(a + 0.7) * 1.1), 0.7, root)
		end
		local core = K.gem(m, 2.4, 2.4, 2.4, CF(x, y + 9.4, z), C("9BE8C8"), K.Neon)
		local hit = K.ball(m, 3, CF(x, y + 9.4, z), C("9BE8C8"), K.Glass, { Transparency = 0.7, CanCollide = false })
		K.light(core[1], C("9BE8C8"), 24, 1.2)
		L.node(hit, "Forest", "lift", 4.4)
	end
	node(-26, 2)
	node(32, -20)
	node(-88, -92)
	node(-130, -44)
	node(84, -104)
	node(134, -58)
	-- lanterns: every one hangs down but one
	local lanterns = { { 28, 100 }, { -28, 84 }, { 24, 58 }, { -24, 44 }, { -66, 4 }, { 72, -4 }, { 128, -20 }, { -140, -8 } }
	for i, p in lanterns do
		local y = land.ground(p[1], p[2])
		local wrong = i == 7
		K.cyl(m, 14, 0.8, CF(p[1], y + 6.5, p[2]), bark)
		K.beam(m, V3(p[1], y + 13, p[2]), V3(p[1] + 4, y + 13.4, p[2]), 0.5, bark)
		local dy = wrong and 16.5 or 10.2
		K.beam(m, V3(p[1] + 3.6, y + 13.2, p[2]), V3(p[1] + 3.6, y + dy, p[2]), 0.14, L.GOLD)
		local lamp =
			K.part(m, V3(1.7, 2.4, 1.7), CF(p[1] + 3.6, y + (wrong and 17.6 or 9), p[2]), wrong and C("FFB3E0") or C("FFE9A8"), K.Neon)
		if i % 2 == 1 then K.light(lamp, lamp.Color, 22, 1) end
		if wrong then L.node(lamp, "Forest", "secret", 3, { SecretId = "ForestLantern", Step = 1 }) end
	end
	-- high ground: floating stepping stones (low gravity) and two lookouts
	L.perch(m, land, -134, -78, land.ground(-104, -60) + 18, 10, { -112, -48 }, C("7A6650"), C("8CF0D2"), K.Wood)
	for i = 0, 5 do
		K.tag(
			K.prism(m, 6, 5, 2, CF(48 + i * 11, land.ground(60, 96) + 4 + i * 5, 86 - i * 13), i % 2 == 0 and sp.colors[2] or sp.colors[3])[1],
			"Still",
			{}
		)
	end
	K.prism(m, 8, 12, 2, CF(122, land.ground(60, 96) + 36, 8), sp.colors[2])
	K.prism(m, 6, 8, 6, CF(122, land.ground(60, 96) + 32, 8), sp.rock, K.Slate)
	L.platform(m, V3(11, 2, 11), CF(122, land.ground(122, -30) + 1, -34), bark, V3(0, 34, 0), 12, K.Wood)
	-- undergrowth: ferns that lean upward, glowing mushrooms, root arches over the path
	for i = 0, 3 do
		local z = 104 - i * 30
		local y = land.ground(0, z)
		for s = -1, 1, 2 do
			K.beam(m, V3(s * 13, y - 2, z), V3(s * 9, y + 13, z + 2), 2, root)
		end
		K.beam(m, V3(-9.4, y + 12.6, z + 2), V3(9.4, y + 12.6, z + 2), 1.8, root)
		for k = 0, 3 do
			K.tag(
				K.part(m, V3(0.3, 2.6 + k % 2 * 1.4, 0.3), CF(-6 + k * 4, y + 10.6, z + 2), lime, K.Neon, { CanCollide = false }),
				"Sway",
				{ Amp = 0.2, Speed = 1 + k * 0.2 }
			)
		end
	end
	local avoid = { { -134, -78, 15 }, { bx, bz, 34 }, { 122, -34, 10 }, { -26, 2, 7 }, { 32, -20, 7 }, { -120, -10, 18 } }
	L.scatter(land, sp, 26, 5, avoid, function(x, y, z, i) -- upside-down trees on the ground: roots in the air
		local h = 10 + i % 4 * 3
		K.cyl(m, h, 1.8, CF(x, y + h / 2 - 1, z) * ANG(0, 0, (i % 3 - 1) * 0.1), bark)
		for k = 0, 4 do
			local a = k * 1.26 + i
			K.beam(m, V3(x, y + h - 2, z), V3(x + cos(a) * 5, y + h + 3.4, z + sin(a) * 5), 0.7, root, nil, { CanCollide = false })
		end
		K.ellipsoid(m, V3(8, 3.4, 8), CF(x, y + 0.6, z), greens[i % 4 + 1], nil, { CanCollide = false })
	end)
	L.scatter(land, sp, 44, 71, avoid, function(x, y, z, i)
		local c = i % 2 == 0 and C("8CF0D2") or C("C7A6FF")
		for k = 0, 2 do
			local h = 1.6 + k * 0.8
			local ox = (k - 1) * 1.4
			K.cyl(m, h, 0.45, CF(x + ox, y + h / 2, z + k % 2), C("EFEADD"), nil, { CanCollide = false })
			K.ellipsoid(m, V3(2.2, 1.1, 2.2), CF(x + ox, y + h, z + k % 2), c, k == 1 and K.Neon or K.Smooth, { CanCollide = false })
		end
	end)
	return land,
		{
			{ eye = { 0, 14, 152 }, at = { 0, 34, 0 } },
			{ eye = { -134, land.ground(-104, -60) + 24, -78 }, at = { 20, 40, -40 } },
			{ eye = { 200, 120, 200 }, at = { 0, 50, -20 } },
		}
end
