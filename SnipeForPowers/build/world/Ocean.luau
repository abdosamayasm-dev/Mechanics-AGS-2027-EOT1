-- The Sleeping Ocean: the seabed without the drowning. Coral terraces, a whale road, a moon that sank.
return function(m, def, L)
	local sp = {
		R = 174,
		seed = 61,
		amp = 13,
		top = 34,
		colors = { C("3F7FB0"), C("5FA8C4"), C("A8DDE0") },
		path = C("F2E6C9"),
		rock = C("2F4F7E"),
		pathWidth = 7,
		hills = { { -112, -64, 20, 48, 16 }, { 116, -84, 18, 50, 18 }, { -110, 62, 12, 36, 10 }, { 104, 56, 10, 34, 9 } },
		paths = {
			{ { 0, 150 }, { 0, 90 }, { -8, 40 }, { 0, -10 }, { 0, -118 } },
			{ { 0, 40 }, { -52, 0 }, { -84, -38 }, { -106, -58 } },
			{ { 0, 30 }, { 52, -14 }, { 86, -52 }, { 108, -76 } },
		},
	}
	local land = L.island(m, sp)
	local coral = { C("FF8FA8"), C("FFB37A"), C("C39BFF"), C("5FE8D6"), C("FFE08A") }
	local glow, bone = C("9FF3FF"), C("EAF2F5")
	L.returnGate(m, land, C("5B7CB0"), glow)
	-- the surface, far above, rippling
	for i = 0, 11 do
		local a = i / 12 * pi * 2
		K.tag(
			K.part(
				m,
				V3(120, 1, 70),
				CF(cos(a) * 120, 168 + i % 3 * 3, sin(a) * 120) * ANG(0, a, 0.04),
				C("8FE3FF"),
				K.Glass,
				{ Transparency = 0.72, CanCollide = false, CastShadow = false }
			),
			"Bob",
			{ Speed = 0.4 + i * 0.02, Amp = 3 }
		)
	end
	for i = 0, 7 do
		local a = i * 0.8
		K.tag(
			K.part(
				m,
				V3(5 + i % 3 * 3, 170, 5),
				CF(cos(a) * (40 + i * 14), 84, sin(a) * (40 + i * 14)) * ANG(0.12, a, 0.14),
				C("BFF3FF"),
				K.Neon,
				{ Transparency = 0.93, CanCollide = false, CastShadow = false, CanQuery = false }
			),
			"Pulse",
			{ Low = 0.9, High = 0.97, Speed = 0.6 + i * 0.1 }
		)
	end
	-- landmark: the Drowned Moon, half buried, with an eye
	local mx, mz = 122, -112
	local my = land.ground(mx, mz) + 22
	K.ball(m, 74, CF(mx, my, mz), C("DCE6F5"), K.Slate)
	for i = 0, 9 do
		local d = V3(sin(i * 2.1) - 0.5, cos(i * 1.3) * 0.8 + 0.2, cos(i * 2.7) + 0.4).Unit
		K.cyl(
			m,
			1.4,
			8 + i % 4 * 5,
			CFrame.lookAt(V3(mx, my, mz) + d * 36.4, V3(mx, my, mz) + d * 60) * ANG(pi / 2, 0, 0),
			C("B4C2DC"),
			K.Slate,
			{ CanCollide = false }
		)
	end
	local look = (V3(20, 40, 40) - V3(mx, my, mz)).Unit
	local eye = CFrame.lookAt(V3(mx, my, mz) + look * 36.6, V3(mx, my, mz) + look * 80)
	K.cyl(m, 1.6, 17, eye * ANG(pi / 2, 0, 0), C("1B2660"), nil, { CanCollide = false })
	local pearl = K.ball(m, 7, eye * CF(0, 0, -1), C("FFF6FB"), K.Neon)
	K.light(pearl, C("FFE3F3"), 40, 1.6)
	L.node(pearl, "Ocean", "secret", 4.4, { SecretId = "OceanPearl", Step = 1 })
	-- Whale Road: a spine you can walk under, still breathing light
	for i = 0, 12 do
		local x, z = -60 - i * 7.4, -118 + i * 8.4
		local y = land.ground(x, z)
		local k = sin(i / 12 * pi)
		local r = 7 + k * 13
		local cf = CF(x, y, z) * ANG(0, 0.72, 0)
		K.part(m, V3(4.4, 3.2, 5.4), cf * CF(0, r * 1.9 + 2, 0), bone)
		if k > 0.25 then
			for s = -1, 1, 2 do
				local p0, p1, p2 = V3(0, r * 1.9 + 2, 0), V3(s * r, r * 1.35, 0), V3(s * r * 0.9, -1, 0)
				K.beam(m, (cf * CF(p0)).Position, (cf * CF(p1)).Position, 1.9, bone)
				K.beam(m, (cf * CF(p1)).Position, (cf * CF(p2)).Position, 1.6, bone)
			end
		end
		if i % 3 == 1 then
			K.tag(K.ball(m, 2.4, cf * CF(0, r * 1.5, 0), glow, K.Neon, { CanCollide = false }), "Bob", { Speed = 0.9, Amp = 1.4 })
		end
	end
	-- bubbles: the action node
	local function bubble(x, z, s)
		local y = land.ground(x, z)
		for i = 0, 5 do
			local a = i * 1.05
			K.cyl(m, 3 + i % 3 * 1.6, 2, CF(x + cos(a) * 2.6, y + 1, z + sin(a) * 2.6), i % 2 == 0 and coral[3] or C("4F6FB0"), K.Slate)
		end
		local b = K.ball(m, 7 * s, CF(x, y + 11, z), C("CFF7FF"), K.Glass, { Transparency = 0.55, CanCollide = false })
		K.tag(
			K.ball(m, 2.2, CF(x + 1.4, y + 12.6, z - 1.4), L.WHITE, K.Neon, { Transparency = 0.3, CanCollide = false }),
			"Bob",
			{ Speed = 1, Amp = 0.4 }
		)
		K.light(b, glow, 24, 1.1)
		L.node(b, "Ocean", "bubble", 4.8)
		for i = 0, 3 do
			K.tag(
				K.ball(
					m,
					0.8 + i * 0.3,
					CF(x + sin(i * 2) * 2, y + 16 + i * 3, z + cos(i * 2) * 2),
					C("CFF7FF"),
					K.Glass,
					{ Transparency = 0.5, CanCollide = false }
				),
				"Bob",
				{ Speed = 1.2 + i * 0.2, Amp = 1.6 }
			)
		end
	end
	bubble(-34, 20, 1)
	bubble(34, -4, 1)
	bubble(-20, -56, 1)
	bubble(-134, -36, 1)
	bubble(-78, -14, 0.9)
	bubble(70, -90, 1)
	bubble(140, -40, 1)
	-- Coral Steps: broad terraces that climb to lookouts
	for i = 0, 4 do
		local a = 2.5 + i * 0.32
		local x, z = cos(a) * 124, sin(a) * 124
		K.prism(m, 6, 10 - i, 3, CF(x, land.ground(x, z) + 1 + i * 3, z) * ANG(0, i, 0), coral[i % 5 + 1], K.Slate)
	end
	L.perch(m, land, -140, -86, land.ground(-112, -64) + 14, 10, { -116, -56 }, C("4F6FB0"), glow, K.Slate)
	L.platform(m, V3(12, 1.8, 12), CF(84, land.ground(84, 10) + 1, 10), C("FFB37A"), V3(0, 34, 0), 15)
	K.prism(m, 8, 9, 1.8, CF(102, land.ground(84, 10) + 35, 12), C("FF8FA8"))
	L.altar(m, land, -4, -136, "SleepingLeviathan", "The Sleeping Leviathan", C("2F4F7E"), C("5FD6E8"))
	-- a sunken lamp-post street: somebody lived here once
	for i = 0, 5 do
		L.lamp(m, land.at(i % 2 == 0 and 11 or -11, 112 - i * 17), 7, C("2F4F7E"), i % 2 == 0 and C("FFE9A8") or glow, i % 2 == 0)
	end
	K.part(m, V3(7, 0.9, 2.6), land.at(20, 98, 1.8) * ANG(0, -0.6, 0), C("B98A5E"), K.Wood)
	K.part(m, V3(7, 2, 0.5), land.at(21, 99.2, 3) * ANG(0, -0.6, 0), C("B98A5E"), K.Wood)
	local avoid = {
		{ mx, mz, 46 },
		{ -110, -70, 46 },
		{ -140, -86, 14 },
		{ -4, -136, 14 },
		{ 84, 10, 11 },
		{ -34, 20, 7 },
		{ 34, -4, 7 },
		{ -20, -56, 7 },
		{ -78, -14, 7 },
		{ 70, -90, 7 },
		{ 140, -40, 7 },
	}
	L.scatter(land, sp, 30, 19, avoid, function(x, y, z, i) -- branching coral
		local c = coral[i % 5 + 1]
		K.cyl(m, 5, 1.8, CF(x, y + 2, z), c)
		for k = 0, 4 do
			local a, h = k * 1.26 + i, 4 + k % 3 * 2
			local p = V3(x + cos(a) * 3, y + 4 + h * 0.6, z + sin(a) * 3)
			K.beam(m, V3(x, y + 3, z), p, 1.1, c)
			K.beam(m, p, p + V3(cos(a) * 0.8, h * 0.7, sin(a) * 0.8), 0.9, K.shade(c, 0.2))
			K.ball(m, 1.3, CF(p + V3(cos(a) * 0.8, h * 0.7, sin(a) * 0.8)), K.shade(c, 0.35), k % 2 == 0 and K.Neon or K.Smooth)
		end
	end)
	L.scatter(land, sp, 26, 37, avoid, function(x, y, z, i) -- kelp ribbons
		for k = 0, 2 do
			for s = 0, 4 do
				K.tag(
					K.part(
						m,
						V3(1.4, 4.6, 0.3),
						CF(x + k * 1.8, y + 1.8 + s * 4, z + sin(s + i) * 0.9) * ANG(sin(s * 1.3 + i) * 0.16, k + i, 0),
						s % 2 == 0 and C("3FAF8E") or C("57C9A0"),
						nil,
						{ CanCollide = false }
					),
					"Sway",
					{ Amp = 0.08, Speed = 0.8 }
				)
			end
		end
	end)
	L.scatter(land, sp, 26, 91, avoid, function(x, y, z, i)
		if i % 2 == 0 then
			L.rock(m, CF(x, y + 0.6, z), 3 + i % 4, C("4F6F9E"))
		else
			for k = 0, 4 do
				K.wedge(
					m,
					V3(0.6, 2, 1.4),
					CF(x, y + 0.7, z) * ANG(0, k / 5 * pi * 2, 0) * CF(0, 0, 1) * ANG(-0.5, 0, 0),
					coral[(i + 2) % 5 + 1],
					nil,
					{ CanCollide = false }
				)
			end
		end
	end)
	for i = 0, 6 do
		local a = i * 0.9
		local p = CF(cos(a) * 130, 80 + i % 3 * 16, sin(a) * 130)
		K.tag(
			K.ellipsoid(m, V3(11, 7, 11), p, coral[i % 5 + 1], K.Glass, { Transparency = 0.35, CanCollide = false }),
			"Bob",
			{ Speed = 0.5, Amp = 5 }
		)
		for k = 0, 3 do
			K.tag(
				K.part(
					m,
					V3(0.5, 11, 0.5),
					p * CF(cos(k * 1.6) * 2.6, -7, sin(k * 1.6) * 2.6),
					glow,
					K.Neon,
					{ Transparency = 0.45, CanCollide = false }
				),
				"Bob",
				{ Speed = 0.5, Amp = 5 }
			)
		end
	end
	return land,
		{
			{ eye = { 0, 14, 152 }, at = { 0, 34, 0 } },
			{ eye = { -140, land.ground(-112, -64) + 20, -86 }, at = { 40, 40, -40 } },
			{ eye = { 200, 130, 200 }, at = { 0, 30, -20 } },
		}
end
