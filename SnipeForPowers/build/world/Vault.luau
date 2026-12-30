-- The Origin Vault: white stone, gold seams, and the place where the Engine let go.
return function(m, def, L)
	local sp = {
		R = 178,
		seed = 97,
		amp = 6,
		top = 40,
		colors = { C("D9D2EA"), C("EFE9F7"), C("FFF9EC") },
		path = C("FFE3A0"),
		rock = C("5A4F8A"),
		pathWidth = 8,
		cliff = 0.78,
		hills = {
			{ -124, -70, 22, 50, 22 },
			{ 124, -86, 24, 52, 22 },
			{ -116, 60, 12, 36, 12 },
			{ 116, 56, 12, 36, 12 },
			{ 0, -14, -2, 44, 28 },
		},
		paths = {
			{ { 0, 150 }, { 0, 80 }, { 0, 30 } },
			{ { 0, 30 }, { -40, 0 }, { -36, -44 }, { 0, -58 }, { 0, -124 } },
			{ { 0, 30 }, { 40, 0 }, { 36, -44 }, { 0, -58 } },
			{ { -40, 0 }, { -80, -30 }, { -108, -52 } },
			{ { 40, 0 }, { 80, -40 }, { 108, -70 } },
		},
	}
	local land = L.island(m, sp)
	local gold, void, light, cyan = C("FFD166"), C("1A1030"), C("FFF3C4"), C("4FD8E8")
	L.returnGate(m, land, C("EFE9F7"), gold)
	-- landmark: the Broken Ring, a wheel 200 studs across with a piece missing
	local center = CF(0, 96, -70) * ANG(1.15, 0, 0.18)
	for i = 0, 33 do
		if i < 25 or i > 29 then
			local cf = center * ANG(0, i / 34 * pi * 2, 0) * CF(0, 0, 98)
			K.part(m, V3(18.6, 9, 11), cf, i % 2 == 0 and C("EFE9F7") or C("D9D2EA"), K.Slate, { CanCollide = false })
			K.part(m, V3(18.8, 1.6, 11.6), cf, gold, K.Neon, { CanCollide = false })
			if i % 4 == 0 then K.gem(m, 8, 9, 6, cf * CF(0, 7, 0), light, K.Neon, { CanCollide = false }) end
		end
	end
	for i = 0, 13 do
		local a = (25 + (i % 5)) / 34 * pi * 2
		K.tag(
			K.part(
				m,
				V3(7, 5, 6) * (0.5 + i % 3 * 0.4),
				center * ANG(0, a, 0) * CF((i % 3 - 1) * 9, (i % 4 - 2) * 7, 98 + i * 2) * ANG(i, i, 0),
				C("D9D2EA"),
				K.Slate,
				{ CanCollide = false }
			),
			"Bob",
			{ Speed = 0.4 + i * 0.03, Amp = 3 }
		)
	end
	-- the quiet core: a floating heart over the hollow
	local hy = land.ground(0, -14)
	K.prism(m, 8, 25, 1, CF(0, hy + 0.2, -14), void)
	K.ring(m, 25, 16, 1.4, 1.4, CF(0, hy + 0.6, -14), gold, K.Neon)
	for i = 0, 2 do
		K.ring(m, 9 + i * 5, 12, 0.6, 0.4, CF(0, hy + 0.9, -14), i == 1 and cyan or light, K.Neon, { CanCollide = false })
	end
	for i = 0, 5 do
		local a = i / 6 * pi * 2
		K.part(
			m,
			V3(3.6, 16, 3.6),
			CF(cos(a) * 31, land.ground(cos(a) * 31, -14 + sin(a) * 31) + 7, -14 + sin(a) * 31) * ANG(0, -a, 0.1),
			C("EFE9F7"),
			K.Slate
		)
		K.gem(
			m,
			3,
			3.6,
			2,
			CF(cos(a) * 31 - cos(a) * 1.6, land.ground(cos(a) * 31, -14 + sin(a) * 31) + 18.5, -14 + sin(a) * 31),
			i % 2 == 0 and gold or cyan,
			K.Neon
		)
	end
	-- seals: gold, cyan, and the one with no colour
	local function seal(x, z, step, c)
		local y = land.ground(x, z)
		K.prism(m, 6, 5, 1.6, CF(x, y + 0.4, z), C("EFE9F7"))
		for s = -1, 1, 2 do
			K.beam(m, V3(x + s * 4, y, z), V3(x + s * 2.6, y + 13, z), 1.4, C("D9D2EA"), K.Slate)
		end
		local disc = K.cyl(m, 1.4, 9, CF(x, y + 9.4, z) * L.Z, void)
		K.ring(m, 4.7, 12, 0.8, 1.8, CF(x, y + 9.4, z) * L.Z, c, K.Neon)
		K.gem(m, 3, 3, 3, CF(x, y + 9.4, z), c, K.Neon)
		K.light(disc, c, 26, 1.3)
		L.node(disc, "Vault", "seal", 5, { Step = step })
	end
	seal(-52, 58, 1, gold)
	seal(58, 44, 2, cyan)
	seal(0, -96, 3, C("F7F5FF"))
	-- Unfinished Stair
	for i = 0, 15 do
		local a = i * 0.36 + 2.4
		local r = 30 - i * 0.5
		K.part(
			m,
			V3(9, 1.6, 6),
			CF(-124 + cos(a) * r, land.ground(-124, -70) + 2 + i * 2.1, -70 + sin(a) * r) * ANG(0, -a, 0),
			i % 2 == 0 and C("EFE9F7") or C("FFF9EC"),
			K.Slate
		)
		if i % 3 == 0 then
			K.part(
				m,
				V3(9.2, 0.4, 0.6),
				CF(-124 + cos(a) * r, land.ground(-124, -70) + 2.9 + i * 2.1, -70 + sin(a) * r) * ANG(0, -a, 0),
				gold,
				K.Neon,
				{ CanCollide = false }
			)
		end
	end
	local ea = 15 * 0.36 + 2.4
	K.prism(m, 8, 9, 1.8, CF(-124 + cos(ea + 0.42) * 26, land.ground(-124, -70) + 35, -70 + sin(ea + 0.42) * 26), C("EFE9F7"), K.Slate)
	for i = 0, 6 do
		K.tag(
			K.part(
				m,
				V3(9, 1.6, 6),
				CF(-124 + i * 6, land.ground(-124, -70) + 44 + i * 5, -96 - i * 5) * ANG(i * 0.1, i * 0.4, i * 0.12),
				C("FFF9EC"),
				K.Slate,
				{ CanCollide = false }
			),
			"Bob",
			{ Speed = 0.5 + i * 0.05, Amp = 1.6 }
		)
	end
	L.perch(m, land, 148, -112, land.ground(124, -86) + 14, 10, { 124, -84 }, C("EFE9F7"), gold, K.Slate)
	L.platform(m, V3(13, 2, 13), CF(84, land.ground(84, 2) + 1, 2), C("EFE9F7"), V3(0, 38, 0), 14, K.Slate)
	K.prism(m, 8, 9, 2, CF(100, land.ground(84, 2) + 39, 8), C("FFF9EC"), K.Slate)
	L.altar(m, land, 0, -146, "UnfinishedGod", "The Unfinished God", C("EFE9F7"), light)
	-- memories: a piece of each world caught in crystal
	local bits = {
		{ C("8FD18B"), C("FF9EC4") },
		{ C("3F8F7E"), C("D8F5B0") },
		{ C("BFEFFF"), C("FFC9DD") },
		{ C("E0A45E"), C("A85C3C") },
		{ C("2E7FBF"), C("5FD6E8") },
		{ C("6A60A8"), C("FF7FA8") },
	}
	for i, b in bits do
		local a = i / 6 * pi * 2 + 0.4
		local x, z = cos(a) * 108, 12 + sin(a) * 92
		local y = land.ground(x, z)
		if math.abs(x) > 24 or z < 80 then
			K.prism(m, 6, 5, 2, CF(x, y + 0.6, z), C("D9D2EA"), K.Slate)
			K.ball(m, 11, CF(x, y + 9.4, z), light, K.Glass, { Transparency = 0.75, CanCollide = false })
			K.cyl(m, 1.6, 7, CF(x, y + 7.2, z), b[1])
			K.pyramid(m, 3, 4.6, CF(x + 1, y + 8, z), b[2])
			K.pyramid(m, 2.2, 3, CF(x - 1.6, y + 8, z + 1), K.shade(b[2], 0.2))
			K.light(K.ball(m, 0.8, CF(x, y + 12, z), light, K.Neon), b[2], 14, 1)
		end
	end
	local avoid = {
		{ 0, -14, 38 },
		{ -52, 58, 9 },
		{ 58, 44, 9 },
		{ 0, -96, 9 },
		{ -124, -70, 38 },
		{ 148, -112, 14 },
		{ 84, 2, 14 },
		{ 0, -146, 14 },
		{ 108, 12, 12 },
	}
	L.scatter(land, sp, 34, 41, avoid, function(x, y, z, i)
		if i % 2 == 0 then
			local h = 8 + i % 5 * 4
			K.prism(m, 6, 2.6, h, CF(x, y + h / 2 - 1.5, z) * ANG(0.06 * (i % 3 - 1), i, 0.08), C("E3DCF2"), K.Slate)
			K.ring(m, 2.5, 6, 0.5, 0.6, CF(x, y + h * 0.6, z) * ANG(0, i, 0), gold, K.Neon, { CanCollide = false })
		else
			for k = 0, 2 do
				K.gem(
					m,
					2.6 - k * 0.5,
					5 - k,
					1,
					CF(x + k * 1.8, y + 0.3, z + k % 2 * 2) * ANG(0.15 * k, i, 0.2 * k),
					k == 1 and cyan or C("C39BFF"),
					K.Glass,
					{ Transparency = 0.15 }
				)
			end
		end
	end)
	L.scatter(
		land,
		sp,
		30,
		63,
		avoid,
		function(x, y, z, i)
			K.part(m, V3(6 + i % 3 * 3, 0.3, 0.7), CF(x, y + 0.2, z) * ANG(0, i * 1.3, 0), gold, K.Neon, { CanCollide = false })
		end
	)
	return land,
		{
			{ eye = { 0, 14, 152 }, at = { 0, 50, 0 } },
			{ eye = { 148, land.ground(124, -86) + 20, -112 }, at = { -40, 40, -10 } },
			{ eye = { 210, 150, 210 }, at = { 0, 40, -20 } },
		}
end
