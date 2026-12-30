-- Mirror Coast: pale sand, still water, standing mirrors. Light behaves like a second player.
return function(m, def, L)
	local sp = {
		R = 170,
		seed = 31,
		amp = 7,
		top = 22,
		colors = { C("FFE9DC"), C("FFF3E8"), C("EFE6FF") },
		path = C("C9D8F5"),
		rock = C("9FA8CC"),
		pathWidth = 7,
		hills = {
			{ -112, -58, 12, 50, 16 },
			{ 116, -88, 14, 50, 17 },
			{ -100, 74, 8, 34, 10 },
			{ 60, 30, -1.5, 34, 20 },
			{ -46, 6, -1.5, 32, 18 },
		},
		paths = {
			{ { 0, 150 }, { 0, 84 }, { 6, 34 }, { 4, -20 }, { 0, -120 } },
			{ { 4, 40 }, { -58, -26 }, { -106, -52 } },
			{ { 4, 40 }, { 62, -34 }, { 110, -80 } },
		},
	}
	local land = L.island(m, sp)
	local glass, frame, pink = C("CFEFFF"), C("E9C46A"), C("FFC9DD")
	L.returnGate(m, land, C("F4F0FF"), C("FFB3D6"))
	-- the still sea: reflective shallows in the two basins and all around the island
	for _, p in { { 60, 30, 34, 1.9 }, { -46, 6, 32, 1.9 } } do
		K.prism(
			m,
			8,
			p[3],
			0.6,
			CF(p[1], p[4] + 0.2, p[2]),
			C("A9DDF5"),
			K.Glass,
			{ Transparency = 0.25, Reflectance = 0.35, CanCollide = false }
		)
	end
	K.prism(m, 8, 252, 1.4, CF(0, -7.6, 0), C("9FD8F2"), K.Glass, { Transparency = 0.2, Reflectance = 0.4, CanCollide = false })
	K.prism(m, 8, 246, 1, CF(0, -9.4, 0), C("5E8FD0"), nil, { CanCollide = false })
	local function mirror(x, z, w, h, yaw, tilt, c)
		local y = land.ground(x, z)
		local cf = CF(x, y + h / 2 - 0.6, z) * ANG(0, yaw, 0) * ANG(tilt or 0, 0, 0)
		K.part(m, V3(w + 1.6, h + 1.6, 0.9), cf, c or frame, K.Metal)
		local g = K.part(m, V3(w, h, 1.2), cf, glass, K.Glass, { Transparency = 0.05, Reflectance = 0.6 })
		K.part(
			m,
			V3(w * 0.12, h * 0.8, 1.25),
			cf * CF(w * 0.2, 0, 0) * ANG(0, 0, -0.3),
			L.WHITE,
			K.Neon,
			{ Transparency = 0.65, CanCollide = false }
		)
		return g
	end
	-- landmark: the Shattered Pane, a mirror 90 studs tall, broken into floating pieces
	local by = land.ground(0, -128)
	for i = -1, 1, 2 do
		K.part(m, V3(4, 96, 5), CF(i * 34, by + 44, -132) * ANG(0, 0, i * 0.03), frame, K.Metal)
	end
	K.part(m, V3(74, 4, 5), CF(0, by + 92, -132) * ANG(0, 0, 0.04), frame, K.Metal)
	for i = 0, 25 do
		local a, r = i * 2.4, 4 + i * 1.25
		local s = 7 + i * 5 % 9
		local cf = CF(cos(a) * r, by + 48 + sin(a) * r * 1.3, -132 + (i % 5 - 2) * 1.6) * ANG(0, (i % 3 - 1) * 0.25, a)
		K.tag(
			K.wedge(
				m,
				V3(0.8, s * 1.3, s),
				cf * ANG(0, pi / 2, 0),
				i % 4 == 0 and pink or glass,
				K.Glass,
				{ Transparency = 0.12, Reflectance = 0.5, CanCollide = false }
			),
			"Bob",
			{ Speed = 0.5 + i % 4 * 0.12, Amp = 0.9 }
		)
	end
	-- Hall of Facets
	for i = 0, 6 do
		local a = -0.9 + i * 0.42
		mirror(-112 + cos(a) * 34, -58 + sin(a) * 34, 9, 18 + i % 3 * 6, -a + pi / 2, 0)
	end
	-- the three secret mirrors: tall, small, broken
	for i, d in { { 134, 28, 9, 26 }, { -142, 26, 4.5, 7 }, { 44, -110, 9, 14 } } do
		local g = mirror(d[1], d[2], d[3], d[4], math.atan2(d[1], d[2]) + pi, 0, C("C39BFF"))
		if i == 3 then
			K.part(m, V3(d[3] * 1.3, 0.5, 1.4), g.CFrame * ANG(0, 0, 0.7), L.INK, nil, { CanCollide = false })
			K.part(m, V3(d[3] * 0.8, 0.4, 1.4), g.CFrame * CF(1, 2, 0) * ANG(0, 0, -0.5), L.INK, nil, { CanCollide = false })
		end
		L.node(g, "Coast", "secret", math.max(3, d[4] * 0.36), { SecretId = "CoastMirrorAlign", Step = i })
	end
	-- prisms
	local function prism(x, z, up)
		local y = land.ground(x, z) + (up or 0)
		K.prism(m, 6, 3, 1.4, CF(x, y + 0.4, z), C("F4F0FF"))
		K.cyl(m, 5, 1, CF(x, y + 3.2, z), frame, K.Metal)
		local g = K.gem(m, 5, 5.4, 4, CF(x, y + 9.6, z), C("E3F6FF"), K.Glass, { Transparency = 0.15, Reflectance = 0.2 })
		for i, c in { C("FF8FB0"), C("FFE08A"), C("8FF0C0"), C("8FC0FF") } do
			K.part(
				m,
				V3(0.25, 0.25, 9),
				CF(x, y + 9.4, z) * ANG(0.25, i * 0.16 + x, 0) * CF(0, 0, -5),
				c,
				K.Neon,
				{ Transparency = 0.35, CanCollide = false }
			)
		end
		K.light(g[1], C("E3F6FF"), 22, 1)
		L.node(K.ball(m, 5, CF(x, y + 9.8, z), glass, nil, { Transparency = 1, CanCollide = false }), "Coast", "prism", 4.6)
	end
	prism(-20, 26)
	prism(34, -6)
	prism(-30, -36)
	prism(-84, -86)
	prism(-134, -28)
	prism(84, -108)
	prism(140, -56)
	prism(92, -40)
	-- lookouts of glass
	L.perch(m, land, -140, -92, land.ground(-112, -58) + 14, 10, { -118, -62 }, C("E3EEFF"), pink)
	L.perch(m, land, 144, -112, land.ground(116, -88) + 16, 10, { 122, -84 }, C("E3EEFF"), pink)
	L.platform(m, V3(12, 1.6, 12), CF(38, land.ground(38, 66) + 1, 66), C("F4F0FF"), V3(0, 24, 0), 13)
	K.prism(m, 8, 9, 1.4, CF(56, land.ground(38, 66) + 25, 62), C("E3EEFF"))
	-- the Glass Grotto: an arch of crystal under the far glass
	local gx, gz = 146, 74
	local gy = land.ground(gx, gz)
	for i = 0, 6 do
		local a = i / 6 * pi
		K.gem(
			m,
			6,
			11,
			4,
			CF(gx + cos(a) * 12, gy + 1 + sin(a) * 10, gz) * ANG(0, i, (cos(a)) * -0.6),
			i % 2 == 0 and C("B8E8FF") or C("E3C9FF"),
			K.Glass,
			{ Transparency = 0.18 }
		)
	end
	for i = 0, 4 do
		K.gem(
			m,
			5,
			9,
			3,
			CF(gx - 10 + i * 5, gy, gz + 13 + i % 2 * 3),
			i % 2 == 0 and C("9FE8FF") or C("FFC9DD"),
			K.Glass,
			{ Transparency = 0.15 }
		)
	end
	K.light(K.gem(m, 2, 3, 1.5, CF(gx, gy + 5, gz + 9), L.WHITE, K.Neon)[1], C("FFE3F3"), 26, 1.6)
	L.secret(m, "CoastGrotto", V3(gx, gy + 3, gz + 5), 8)
	L.altar(m, land, 34, -132, "MirrorKing", "The Mirror King", C("F4F0FF"), C("9FE8FF"))
	-- shells, glass palms, deck chairs
	local avoid = {
		{ -112, -58, 38 },
		{ -140, -92, 14 },
		{ 144, -112, 14 },
		{ gx, gz, 24 },
		{ 0, -128, 26 },
		{ 34, -132, 14 },
		{ 60, 30, 36 },
		{ -46, 6, 34 },
		{ 134, 28, 12 },
		{ -142, 26, 10 },
		{ 38, 66, 18 },
		{ 44, -110, 9 },
	}
	L.scatter(land, sp, 17, 9, avoid, function(x, y, z, i)
		for k = 0, 4 do
			K.cyl(
				m,
				3.6,
				1.5 - k * 0.16,
				CF(x + k * k * 0.22, y + 1.4 + k * 3.2, z) * ANG(0, 0, -0.1 * k),
				k % 2 == 0 and C("EAD9C6") or C("D9C4AE")
			)
		end
		local top = CF(x + 4.2, y + 17, z)
		for k = 0, 6 do
			K.tag(
				K.wedge(
					m,
					V3(3, 1, 9),
					top * ANG(0, k / 7 * pi * 2, 0) * ANG(-0.35, 0, 0) * CF(0, 0, -4.6),
					k % 2 == 0 and C("8FE3D6") or C("B8F0E4"),
					K.Glass,
					{ Transparency = 0.15, CanCollide = false }
				),
				"Sway",
				{ Amp = 0.06, Speed = 1.2 }
			)
		end
	end)
	L.scatter(land, sp, 38, 52, avoid, function(x, y, z, i)
		if i % 3 == 0 then
			K.gem(
				m,
				1.8 + i % 4,
				3 + i % 5,
				1,
				CF(x, y + 0.4, z) * ANG(0.2, i, 0.2),
				i % 2 == 0 and C("CFEFFF") or C("FFD6E8"),
				K.Glass,
				{ Transparency = 0.2 }
			)
		else
			for k = 0, 3 do
				K.wedge(
					m,
					V3(0.5, 1.7 - k * 0.2, 2.2),
					CF(x, y + 0.6, z) * ANG(0, i + k * 0.45, 0) * CF(0, 0, 0.7),
					k % 2 == 0 and C("FFC4B0") or L.WHITE,
					nil,
					{ CanCollide = false }
				)
			end
		end
	end)
	return land,
		{
			{ eye = { 0, 14, 152 }, at = { 0, 30, 0 } },
			{ eye = { -140, land.ground(-112, -58) + 20, -92 }, at = { 20, 10, 0 } },
			{ eye = { 200, 120, 200 }, at = { 0, 20, -20 } },
		}
end
