-- Clockwork Canyon: orange mesas, gears the size of houses, pendulums keeping the day in order.
return function(m, def, L)
	local sp = {
		R = 172,
		seed = 47,
		amp = 9,
		top = 40,
		colors = { C("D98A4E"), C("E8A866"), C("F6CE93") },
		path = C("8F6B52"),
		rock = C("A85C3C"),
		pathWidth = 7,
		pathMat = K.Wood,
		cliff = 0.8,
		hills = {
			{ -116, -66, 26, 48, 30 },
			{ 118, -84, 34, 50, 28 },
			{ -126, 40, 18, 34, 22 },
			{ 128, 34, 16, 32, 20 },
			{ 0, -10, -1.5, 46, 26 },
		},
		paths = {
			{ { 0, 150 }, { 0, 86 }, { 0, 20 }, { 0, -40 }, { 0, -124 } },
			{ { 0, 50 }, { -44, 12 }, { -66, -22 }, { -100, -34 } },
			{ { 0, 50 }, { 46, 6 }, { 72, -34 }, { 100, -52 } },
		},
	}
	local land = L.island(m, sp)
	local brass, dark, cream = C("E0A45E"), C("6B3F2A"), C("FFF0D2")
	L.returnGate(m, land, dark, C("FFC98A"))
	local function gear(cf, r, h, teeth, c, speed, hub)
		local g = K.model("Gear", m)
		local ax = K.cyl(g, h, r * 1.7, cf, c, K.Metal, { CanCollide = false })
		g.PrimaryPart = ax
		for i = 0, teeth - 1 do
			K.part(
				g,
				V3(r * 0.26, h * 0.9, r * 0.34),
				cf * ANG(0, i / teeth * pi * 2, 0) * CF(0, 0, r * 0.95),
				c,
				K.Metal,
				{ CanCollide = false }
			)
		end
		for i = 0, 2 do
			K.part(g, V3(r * 1.3, h * 1.12, r * 0.16), cf * ANG(0, i / 3 * pi, 0), K.shade(c, -0.3), K.Metal, { CanCollide = false })
		end
		K.cyl(g, h * 1.4, r * 0.5, cf, hub or dark, K.Metal, { CanCollide = false })
		if speed ~= 0 then K.tag(g, "SpinModel", { Speed = speed }) end
		return g
	end
	-- landmark: the Hour Tower, split in half by its own minute hand
	local tx, tz = 118, -96
	local ty = land.ground(tx, tz)
	K.prism(m, 8, 17, 8, CF(tx, ty + 2, tz), dark, K.Slate)
	for i = 0, 4 do
		K.prism(
			m,
			6,
			12 - i * 0.8,
			17,
			CF(tx + (i > 2 and 3 or 0), ty + 14 + i * 16.6, tz) * ANG(0, i * 0.2, i > 2 and -0.08 or 0),
			i % 2 == 0 and brass or K.shade(brass, -0.15),
			K.Wood
		)
		K.ring(m, 12.4 - i * 0.8, 6, 1, 1.2, CF(tx + (i > 2 and 3 or 0), ty + 22 + i * 16.6, tz) * ANG(0, i * 0.2 + 0.52, 0), dark, K.Metal)
	end
	local fy = ty + 74
	for s = 0, 1 do
		local f = CF(tx + 3, fy, tz) * ANG(0, s * pi / 2 - 0.6, 0) * CF(0, 0, 11.6) * ANG(pi / 2, 0, 0)
		K.cyl(m, 1.4, 24, f, dark, K.Metal)
		K.cyl(m, 1.6, 21, f, cream)
		for i = 0, 11 do
			K.part(m, V3(1, 1.8, 2.6), f * ANG(0, i / 12 * pi * 2, 0) * CF(0, 0, 8.6), dark, nil, { CanCollide = false })
		end
		K.tag(K.part(m, V3(0.9, 1.9, 8), f * CF(0, 0, -4), dark, nil, { CanCollide = false }), "Hand", { Speed = -0.6, Hub = V3(0, 0, 4) })
		K.tag(
			K.part(m, V3(0.7, 2, 6), f * ANG(0, 1.4, 0) * CF(0, 0, -3), C("FF7A5C"), nil, { CanCollide = false }),
			"Hand",
			{ Speed = -0.1, Hub = V3(0, 0, 3) }
		)
	end
	K.pyramid(m, 26, 20, CF(tx + 5, ty + 95, tz) * ANG(0, 0.3, -0.1), dark, K.Slate)
	-- Gearworks: a meshing train of floor gears around the hollow
	gear(CF(0, land.ground(0, -8) + 1.2, -8), 21, 2, 14, brass, 0.16)
	gear(CF(34, land.ground(34, -26) + 2, -26), 13, 2, 9, C("C98A4A"), -0.25)
	gear(CF(-32, land.ground(-32, -26) + 2, -26), 13, 2, 9, C("C98A4A"), -0.25)
	gear(CF(-34, 26, 34) * ANG(pi / 2, 0, 0) * ANG(0, 0, 0.3), 16, 3, 12, brass, 0.3)
	gear(CF(46, 30, 60) * ANG(pi / 2, 0, 0) * ANG(0, 0, -0.4), 14, 3, 10, K.shade(brass, -0.2), -0.34)
	for _, p in { { -34, 34 }, { 46, 60 } } do
		local y = land.ground(p[1], p[2])
		K.beam(m, V3(p[1] - 5, y - 2, p[2] + 6), V3(p[1], 28, p[2] + 3), 2, dark, K.Wood)
		K.beam(m, V3(p[1] + 5, y - 2, p[2] + 6), V3(p[1], 28, p[2] + 3), 2, dark, K.Wood)
	end
	-- the cog that doesn't: small, still, on a rock shelf behind the west mesa (secret)
	local sx, sz = -152, -18
	local sy = land.ground(sx, sz)
	gear(CF(sx, sy + 7, sz) * ANG(pi / 2, 0, 0) * ANG(0, 0, 1.1), 7, 2, 10, C("8FA0A8"), 0, C("8CF0D2"))
	K.light(K.ball(m, 1, CF(sx, sy + 7, sz), C("8CF0D2"), K.Neon, { CanCollide = false }), C("8CF0D2"), 14, 1)
	L.secret(m, "CanyonCog", V3(sx + 4, sy + 4, sz), 9)
	-- Pendulum Pass
	for i = 0, 3 do
		local x, z = -78 - i * 17, -84 + i * 11
		local y = land.ground(x, z)
		for s = -1, 1, 2 do
			K.beam(m, V3(x, y - 3, z + s * 11), V3(x, y + 44, z + s * 3), 2, dark, K.Wood)
		end
		K.part(m, V3(2.4, 2.4, 10), CF(x, y + 44, z), dark, K.Wood)
		local p = K.model("Pendulum", m)
		local piv = K.part(p, V3(1, 1, 1), CF(x, y + 43, z), brass, nil, { CanCollide = false })
		p.PrimaryPart = piv
		K.part(p, V3(0.9, 28, 0.9), CF(x, y + 29, z), brass, K.Metal, { CanCollide = false })
		K.cyl(p, 2, 10, CF(x, y + 14, z) * ANG(pi / 2, 0, 0), brass, K.Metal, { CanCollide = false })
		K.cyl(p, 2.4, 5, CF(x, y + 14, z) * ANG(pi / 2, 0, 0), C("FFE2A8"), K.Neon, { CanCollide = false })
		K.tag(p, "SwingModel", { Amp = 0.7, Speed = 1.3, Phase = i * 0.8 })
	end
	-- bells: action nodes hang in arches; the four secret bells climb in size
	local function bell(x, z, s, up, c, kind, step)
		local y = land.ground(x, z) + (up or 0)
		for q = -1, 1, 2 do
			K.part(m, V3(1.2 * s, 9 * s, 1.2 * s), CF(x + q * 3.6 * s, y + 4 * s, z), dark, K.Wood)
		end
		K.part(m, V3(9.4 * s, 1.2 * s, 1.6 * s), CF(x, y + 8.8 * s, z), dark, K.Wood)
		K.cyl(m, 2.6 * s, 2.6 * s, CF(x, y + 6.4 * s, z), c, K.Metal)
		K.cyl(m, 1 * s, 3.7 * s, CF(x, y + 4.9 * s, z), c, K.Metal)
		K.tag(K.ball(m, 1.1 * s, CF(x, y + 4.1 * s, z), C("FFE2A8"), K.Neon), "Sway", { Amp = 0.2, Speed = 2 })
		local hit = K.ball(m, 5 * s, CF(x, y + 5.6 * s, z), c, nil, { Transparency = 1, CanCollide = false })
		if kind == "bell" then
			K.light(hit, C("FFC98A"), 22, 1)
			L.node(hit, "Canyon", "bell", 4.4)
		else
			L.node(hit, "Canyon", "secret", math.max(2.4, 2.4 * s), { SecretId = "CanyonBells", Step = step })
		end
	end
	bell(-24, 48, 1.1, 0, brass, "bell")
	bell(56, -58, 1.1, 0, brass, "bell")
	bell(-116, -84, 1.1, 0, brass, "bell")
	bell(88, -110, 1.1, 0, brass, "bell")
	bell(18, -78, 1.1, 0, brass, "bell")
	bell(-60, 86, 0.6, 0, C("8CF0D2"), "secret", 1)
	bell(74, 88, 0.95, 0, C("8CF0D2"), "secret", 2)
	bell(136, 30, 1.4, 0, C("8CF0D2"), "secret", 3)
	bell(-126, 40, 1.9, 0, C("8CF0D2"), "secret", 4)
	-- mesas and lookouts, a cargo lift, rope bridge
	L.perch(m, land, -138, -92, land.ground(-116, -66) + 12, 10, { -118, -64 }, C("B9804A"), C("FFC98A"), K.Wood)
	L.platform(
		m,
		V3(12, 2, 12),
		CF(80, land.ground(80, -14) + 1, -14),
		dark,
		V3(0, land.ground(118, -70) - land.ground(80, -14) + 3, 0),
		12,
		K.Wood
	)
	K.prism(m, 8, 9, 2, CF(97, land.ground(118, -70) + 2, -22), C("B9804A"), K.Wood)
	L.stairs(m, V3(100, land.ground(118, -70) + 1, -30), V3(108, land.ground(112, -56) + 1, -48), 8, C("B9804A"), K.Wood)
	for _, q in { { -60, -120, 26, 50 }, { 60, 118, 14, 30 }, { -96, 104, 16, 34 }, { 158, -20, 13, 44 }, { -40, -146, 12, 62 } } do
		local y = land.ground(q[1], q[2])
		for i = 0, 3 do
			K.prism(
				m,
				8,
				q[3] * (1 - i * 0.12),
				q[4] / 4 + 0.4,
				CF(q[1], y - 2 + (i + 0.5) * q[4] / 4, q[2]) * ANG(0, i * 0.5, 0),
				({ C("A85C3C"), C("C9764A"), C("E09A60"), C("F0BE85") })[i + 1],
				K.Slate
			)
		end
	end
	L.altar(m, land, 0, -136, "ClockEater", "The Clock Eater", dark, C("FFC98A"))
	-- pipes, barrels, cactus-clocks
	local avoid = {
		{ 0, -8, 30 },
		{ 34, -26, 18 },
		{ -32, -26, 18 },
		{ tx, tz, 26 },
		{ -112, -62, 40 },
		{ sx, sz, 12 },
		{ 0, -136, 14 },
		{ 80, -14, 12 },
		{ 97, -28, 16 },
		{ -60, -120, 30 },
		{ 60, 118, 18 },
		{ -96, 104, 20 },
		{ 158, -20, 17 },
		{ -40, -146, 16 },
		{ -34, 36, 10 },
		{ 46, 62, 10 },
	}
	L.scatter(land, sp, 22, 13, avoid, function(x, y, z, i)
		local h = 6 + i % 3 * 3
		K.cyl(m, h, 2.6, CF(x, y + h / 2 - 0.6, z), C("6FA878"))
		for s = -1, 1, 2 do
			K.cyl(m, 3.2, 1.5, CF(x + s * 2.4, y + h * 0.6 + s, z), C("7FBE86"))
			K.beam(m, V3(x, y + h * 0.5 + s, z), V3(x + s * 2.4, y + h * 0.5 + s, z), 1.4, C("7FBE86"))
		end
		K.cyl(m, 0.5, 2.8, CF(x, y + h - 0.6, z), brass, K.Metal)
		K.tag(K.part(m, V3(0.3, 0.3, 2), CF(x, y + h, z), L.WHITE, nil, { CanCollide = false }), "Hand", { Speed = 1 + i % 3 })
	end)
	L.scatter(land, sp, 36, 77, avoid, function(x, y, z, i)
		if i % 3 == 0 then
			L.rock(m, CF(x, y + 0.6, z) * ANG(0, i, 0), 3 + i % 4, sp.rock)
		elseif i % 3 == 1 then
			K.cyl(m, 3, 2.6, CF(x, y + 1.3, z), C("B9804A"), K.Wood)
			K.cyl(m, 0.3, 2.8, CF(x, y + 0.8, z), dark, K.Metal)
			K.cyl(m, 0.3, 2.8, CF(x, y + 2, z), dark, K.Metal)
		else
			for k = 0, 3 do
				K.part(
					m,
					V3(0.7, 0.5, 0.7),
					CF(x + cos(k * 1.6) * 1.2, y + 0.4, z + sin(k * 1.6) * 1.2) * ANG(0, k, 0),
					brass,
					K.Metal,
					{ CanCollide = false }
				)
			end
		end
	end)
	return land,
		{
			{ eye = { 0, 14, 152 }, at = { 0, 36, 0 } },
			{ eye = { -138, land.ground(-116, -66) + 18, -92 }, at = { 30, 30, -20 } },
			{ eye = { 200, 130, 200 }, at = { 0, 20, -20 } },
		}
end
