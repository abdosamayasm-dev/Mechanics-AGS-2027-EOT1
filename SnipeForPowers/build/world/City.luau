-- Fracture City: one evening, cut into pieces and put back slightly wrong.
return function(m, def, L)
	local sp = {
		R = 176,
		seed = 83,
		amp = 2.4,
		top = 12,
		colors = { C("4A4478"), C("5A5290"), C("7268AE") },
		path = C("2E2B52"),
		rock = C("2A2450"),
		pathWidth = 15,
		ragged = 0.3,
		hills = { { -118, -66, 9, 42, 24 }, { 120, -84, 11, 44, 26 } },
		paths = { { { 0, 152 }, { 0, 80 }, { 0, 0 }, { 0, -140 } }, { { -140, 20 }, { -60, 20 }, { 60, 20 }, { 140, 20 } } },
	}
	local land = L.island(m, sp)
	local pink, cyan, amber, wall = C("FF7FA8"), C("4FD8E8"), C("FFC65C"), C("6A60A8")
	L.returnGate(m, land, C("3A3468"), pink)
	for i = 0, 10 do
		K.part(m, V3(0.9, 0.2, 5), CF(0, land.ground(0, 128 - i * 24) + 0.5, 128 - i * 24), amber, K.Neon, { CanCollide = false })
		if i ~= 5 then
			K.part(m, V3(5, 0.2, 0.9), CF(-120 + i * 24, land.ground(-120 + i * 24, 20) + 0.5, 20), amber, K.Neon, { CanCollide = false })
		end
	end
	local rngi = 0
	local function windows(cf, w, h, d, n, c)
		for i = 1, n do
			rngi += 1
			local side = rngi % 4
			local face = side == 0 and CF(0, 0, -d / 2 - 0.1)
				or side == 1 and CF(0, 0, d / 2 + 0.1)
				or side == 2 and CF(-w / 2 - 0.1, 0, 0) * ANG(0, pi / 2, 0)
				or CF(w / 2 + 0.1, 0, 0) * ANG(0, pi / 2, 0)
			local span = side < 2 and w or d
			local cols, rows = math.max(1, math.floor(span / 5)), math.max(1, math.floor(h / 6))
			K.part(
				m,
				V3(2.6, 3.4, 0.3),
				cf * face * CF((rngi * 7 % cols - (cols - 1) / 2) * 5, (rngi * 5 % rows - (rows - 1) / 2) * 6, 0),
				rngi % 5 == 0 and pink or rngi % 3 == 0 and cyan or c or C("FFE3A8"),
				K.Neon,
				{ CanCollide = false }
			)
		end
	end
	-- a building cut in slices, each slice slipped sideways
	local function tower(x, z, w, d, h, cuts, c, yaw)
		local y = land.ground(x, z) - 1
		local sh = h / cuts
		for i = 0, cuts - 1 do
			local slip = i == 0 and 0 or sin(i * 2.7 + x) * 3.2
			local cf = CF(x, y, z)
				* ANG(0, yaw or 0, 0)
				* CF(slip, sh * (i + 0.5) + i * (i > 1 and 1.6 or 0), cos(i * 1.9 + z) * (i == 0 and 0 or 2.2))
				* ANG(0, i * 0.05, i > 0 and sin(i * 3 + z) * 0.05 or 0)
			K.part(m, V3(w, sh, d), cf, K.shade(c, (i % 2) * 0.1 - 0.05))
			K.part(m, V3(w + 1, 0.8, d + 1), cf * CF(0, sh / 2, 0), K.shade(c, -0.35))
			windows(cf, w, sh, d, 7)
		end
		return y + h + (cuts > 2 and (cuts - 1) * 1.6 or 0)
	end
	tower(-46, 82, 26, 24, 62, 3, wall)
	tower(48, 84, 24, 26, 48, 2, C("7D6FC0"))
	tower(-88, 74, 24, 24, 38, 2, C("574F92"))
	tower(92, 66, 22, 26, 74, 4, C("5F5AA0"))
	tower(-128, 62, 20, 24, 54, 3, C("7D6FC0"))
	tower(-52, -30, 26, 26, 44, 2, C("574F92"))
	tower(48, -34, 24, 24, 58, 3, wall)
	tower(-48, -92, 26, 28, 84, 4, C("7D6FC0"))
	tower(52, -104, 26, 24, 96, 5, C("574F92"))
	tower(136, 62, 20, 20, 44, 2, wall)
	-- landmark: the Tuesday Building, floating in three moments at once
	for i = 0, 4 do
		local cf = CF(0 + (i - 2) * 9, 92 + i * 17, -150 - i * 5) * ANG(0.05 * i, 0.3 * i, 0.12 * (i - 2))
		K.part(m, V3(34 - i * 2, 15, 26), cf, K.shade(wall, i * 0.08), nil, { CanCollide = false })
		K.part(m, V3(35 - i * 2, 0.8, 27), cf * CF(0, 7.6, 0), pink, K.Neon, { CanCollide = false, Transparency = 0.2 })
		windows(cf, 34 - i * 2, 15, 26, 12, amber)
		for k = 0, 3 do
			K.tag(
				K.part(m, V3(3, 2.4, 3), cf * CF(-20 - k * 5, -6 + k * 3, k * 2) * ANG(k, k, 0), wall, nil, { CanCollide = false }),
				"Bob",
				{ Speed = 0.6 + k * 0.1, Amp = 1.5 }
			)
		end
	end
	-- phase nodes: tall lit windows standing in the street with no building around them
	local function window(x, z, yaw)
		local y = land.ground(x, z)
		local cf = CF(x, y + 8, z) * ANG(0, yaw, 0)
		K.part(m, V3(9, 1, 2), cf * CF(0, -7, 0), C("3A3468"))
		for s = -1, 1, 2 do
			K.part(m, V3(0.8, 14, 1.2), cf * CF(s * 4.4, 0, 0), C("3A3468"))
			K.part(m, V3(9.6, 0.8, 1.2), cf * CF(0, s * 6.8, 0), C("3A3468"))
		end
		K.part(m, V3(0.5, 13, 0.7), cf, C("3A3468"), nil, { CanCollide = false })
		local pane = K.tag(
			K.part(m, V3(8, 13, 0.4), cf, cyan, K.Neon, { Transparency = 0.35, CanCollide = false }),
			"Pulse",
			{ Low = 0.2, High = 0.55, Speed = 1.7 }
		)
		K.light(pane, cyan, 22, 1)
		L.node(pane, "City", "phase", 5.4)
	end
	window(-22, 44, 0.4)
	window(24, -10, -0.5)
	window(-24, -62, 0.3)
	window(-92, -30, 0.9)
	window(-140, -44, 1.2)
	window(86, -44, -0.8)
	window(148, -70, -1.1)
	-- the slipped block and rooftop route: fire escape, platforms, lookouts
	L.perch(m, land, -142, -96, land.ground(-118, -66) + 22, 10, { -122, -48 }, C("4F478A"), pink, K.Metal)
	L.platform(m, V3(12, 1.8, 12), CF(104, land.ground(104, -20) + 1, -20), C("3A3468"), V3(0, 44, 0), 15, K.Metal)
	K.part(m, V3(34, 6, 26), CF(126, land.ground(104, -20) + 42, -34) * ANG(0, 0.1, 0), wall)
	K.part(m, V3(35, 0.6, 27), CF(126, land.ground(104, -20) + 45.2, -34) * ANG(0, 0.1, 0), C("4F478A"))
	windows(CF(126, land.ground(104, -20) + 42, -34) * ANG(0, 0.1, 0), 34, 6, 26, 8)
	-- billboard that sells yesterday (secret)
	local bx, bz = 92, 100
	local by = land.ground(bx, bz)
	for s = -1, 1, 2 do
		K.part(m, V3(1.4, 26, 1.4), CF(bx + s * 9, by + 12, bz) * ANG(0, 0.5, 0), C("3A3468"), K.Metal)
	end
	local board = K.part(m, V3(26, 13, 1.4), CF(bx, by + 28, bz) * ANG(0, pi + 0.5, 0), C("1B1740"))
	L.sign(board, "YESTERDAY\nNOW 50% OFF", Enum.NormalId.Front, C("FFC65C"), 120)
	L.sign(board, "YESTERDAY\nNOW 50% OFF", Enum.NormalId.Back, C("FFC65C"), 120)
	L.node(
		K.tag(
			K.ball(m, 3, board.CFrame * CF(11, -4.6, -1.4), pink, K.Neon, { CanCollide = false }),
			"Pulse",
			{ Low = 0, High = 0.6, Speed = 4 }
		),
		"City",
		"secret",
		3.4,
		{ SecretId = "CityBillboard", Step = 1 }
	)
	-- Floor Zero: an elevator shaft stuck between floors, entered from below street level
	local ex, ez = -104, 30
	local ey = land.ground(ex, ez)
	for i = 0, 3 do
		local a = i * pi / 2
		if i ~= 1 then K.part(m, V3(11, 26, 1.2), CF(ex, ey + 12, ez) * ANG(0, a, 0) * CF(0, 0, 5.4), C("3A3468"), K.Metal) end
	end
	K.part(m, V3(11, 1.2, 11), CF(ex, ey + 25, ez), C("3A3468"), K.Metal)
	K.part(m, V3(9, 0.8, 9), CF(ex, ey + 5.4, ez) * ANG(0, 0, 0.06), C("8F86C9"), K.Metal)
	K.part(m, V3(6, 1, 4), CF(ex + 8, ey + 2, ez), C("8F86C9"), K.Metal)
	K.part(m, V3(5, 1, 4), CF(ex + 6.4, ey + 4, ez), C("8F86C9"), K.Metal)
	local z0 = K.part(m, V3(5, 3, 0.4), CF(ex - 4.6, ey + 14, ez) * ANG(0, -pi / 2, 0), C("1B1740"))
	L.sign(z0, "0", Enum.NormalId.Front, pink, 70)
	K.light(z0, pink, 16, 1.4)
	L.secret(m, "CityElevator", V3(ex, ey + 8, ez), 6)
	-- traffic that never arrived: hovering cars, signs, streetlights
	for i = 0, 7 do
		local v = i < 4
		local cf = (
			v and CF(i % 2 == 0 and 5 or -5, land.ground(0, 100 - i * 52) + 3 + i % 3, 100 - i * 52)
			or CF(-130 + (i - 4) * 78, land.ground(-130 + (i - 4) * 78, 20) + 3 + i % 3, 20 + (i % 2 * 10 - 5)) * ANG(0, pi / 2, 0)
		) * ANG(0.05 * (i % 3 - 1), 0, 0.12 * (i % 2 * 2 - 1))
		local c = ({ pink, cyan, amber, C("8CF0D2") })[i % 4 + 1]
		K.ellipsoid(m, V3(6, 2.8, 11), cf, c)
		K.ellipsoid(m, V3(4.6, 2.8, 5.4), cf * CF(0, 1.4, 0.6), C("1B1740"), K.Glass, { Transparency = 0.15 })
		for s = -1, 1, 2 do
			K.ball(m, 0.9, cf * CF(s * 1.8, 0.2, -5), C("FFF6D8"), K.Neon)
		end
	end
	for i = 0, 5 do
		for s = -1, 1, 2 do
			local z = 116 - i * 46
			L.lamp(m, land.at(s * 13.5, z), 11, C("3A3468"), i % 2 == 0 and pink or amber, s == 1 and i % 2 == 0)
		end
	end
	local avoid = {
		{ -46, 82, 22 },
		{ 48, 84, 22 },
		{ -88, 74, 20 },
		{ 92, 66, 20 },
		{ -128, 62, 18 },
		{ -52, -30, 22 },
		{ 48, -34, 22 },
		{ -48, -92, 23 },
		{ 52, -104, 22 },
		{ 136, 62, 17 },
		{ bx, bz, 16 },
		{ ex, ez, 14 },
		{ 104, -20, 12 },
		{ -142, -96, 14 },
	}
	L.scatter(land, sp, 30, 23, avoid, function(x, y, z, i)
		if i % 3 == 0 then
			for k = 0, 2 do
				K.tag(
					K.part(
						m,
						V3(5, 4, 5) * (0.5 + k * 0.2),
						CF(x + k, y + 5 + k * 6, z) * ANG(k, i, k * 0.4),
						K.shade(wall, k * 0.1),
						nil,
						{ CanCollide = false }
					),
					"Bob",
					{ Speed = 0.7 + k * 0.1, Amp = 0.8 }
				)
			end
		elseif i % 3 == 1 then
			K.part(m, V3(4, 2, 4), CF(x, y + 0.6, z), C("3A3468"))
			K.cyl(m, 5, 0.6, CF(x, y + 3, z), C("574F92"))
			K.ellipsoid(m, V3(6, 5, 6), CF(x, y + 7, z), i % 2 == 0 and C("6FE0C0") or C("FF9EC4"))
		else
			K.part(m, V3(3, 5, 3), CF(x, y + 2, z) * ANG(0, i, 0.05), pink)
			K.part(m, V3(2.2, 2.4, 0.2), CF(x, y + 2.8, z) * ANG(0, i, 0.05) * CF(0, 0, -1.5), cyan, K.Neon, { CanCollide = false })
		end
	end)
	return land,
		{
			{ eye = { 0, 14, 152 }, at = { 0, 44, 0 } },
			{ eye = { -142, land.ground(-118, -66) + 28, -96 }, at = { 40, 40, -20 } },
			{ eye = { 210, 150, 210 }, at = { 0, 30, -20 } },
		}
end
