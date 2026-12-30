-- The Nexus: a town that grew around a broken machine. Ten real shops, a range, gates to everywhere.
return function(m, def, L)
	local Npcs, Chars, Items = data("NpcDatabase"), asset("CharacterModels"), data("ShopDatabase")
	local Weapon, Decor, Power = asset("WeaponModels"), asset("DecorModels"), asset("PowerModels")
	local WHITE, INK, GOLD, CYAN = L.WHITE, L.INK, L.GOLD, L.CYAN
	local stone, stone2, grass = C("CFC8E6"), C("B4ACD6"), C("7FBF9A")
	local function h(x, z)
		local r = math.sqrt(x * x + z * z)
		return r < 148 and 1.4 or 1.4 + sin(math.atan2(x, z) * 5) * 1.4
	end
	local land = L.island(
		m,
		{
			R = 172,
			seed = 5,
			amp = 0,
			top = 6,
			ragged = 0.1,
			height = h,
			colors = { C("6FB08F"), grass, C("A8DDA8") },
			path = stone,
			rock = C("5E5788"),
			rings = { { 0.3, 12 }, { 0.6, 24 }, { 0.86, 36 }, { 1, 40 } },
			under = { { 0.96, -16, 20 }, { 0.7, -52, 20 }, { 0.36, -96, 20 } },
		}
	)
	local TOP = 2.4
	K.prism(m, 8, 140, 1.2, CF(0, TOP - 0.6, 0), stone)
	K.prism(m, 8, 98, 0.4, CF(0, TOP + 0.05, 0) * ANG(0, 0.2, 0), stone2)
	K.prism(m, 8, 60, 0.4, CF(0, TOP + 0.2, 0), stone)
	K.ring(m, 78, 32, 1, 0.3, CF(0, TOP + 0.2, 0), CYAN, K.Neon, { CanCollide = false, Transparency = 0.25 })
	for i = 0, 15 do
		local a = i / 16 * pi * 2
		K.part(
			m,
			V3(1, 0.24, 17),
			CF(0, TOP + 0.32, 0) * ANG(0, a, 0) * CF(0, 0, 69),
			i % 4 == 0 and GOLD or K.shade(CYAN, -0.2),
			K.Neon,
			{ CanCollide = false, Transparency = i % 4 == 0 and 0 or 0.4 }
		)
	end
	-------------------------------------------------------------- the fractured Origin Engine
	K.prism(m, 8, 40, 2.4, CF(0, TOP + 1, 0), INK)
	K.prism(m, 8, 33, 2, CF(0, TOP + 2.4, 0), K.shade(INK, 0.12))
	K.ring(m, 36, 16, 1, 0.5, CF(0, TOP + 2.4, 0), GOLD, K.Neon)
	for i = 0, 3 do
		local a = i * pi / 2 + pi / 4
		local x, z = sin(a) * 34, cos(a) * 34
		for k = 0, 3 do
			K.part(
				m,
				V3(6 - k * 0.8, 15, 6 - k * 0.8),
				CF(x * (1 - k * 0.06), TOP + 8 + k * 13, z * (1 - k * 0.06)) * ANG(0, a + k * 0.24, 0),
				k % 2 == 0 and INK or C("3F4276"),
				K.Metal
			)
		end
		K.gem(m, 7, 9, 5, CF(x * 0.78, TOP + 66, z * 0.78), GOLD, K.Neon)
	end
	local core = CF(0, 46, 0)
	local heart = K.gem(m, 15, 17, 15, core, C("FFF3C4"), K.Neon, { CanCollide = false })
	K.light(heart[1], C("FFE9A8"), 60, 2)
	for _, p in heart do
		p.Name = "EngineHeart"
	end
	for i = 0, 4 do
		K.tag(
			K.wedge(
				m,
				V3(3, 12, 6),
				core * ANG(0, i * 1.26, 0) * CF(0, sin(i) * 5, 13) * ANG(0.3, i, 0.6),
				i % 2 == 0 and GOLD or C("FFF3C4"),
				K.Neon,
				{ CanCollide = false }
			),
			"Bob",
			{ Speed = 0.7 + i * 0.1, Amp = 2 }
		)
	end
	for r, d in
		{
			{ 25, 0.5, 0.22, INK, GOLD, 18, 5 },
			{ 33, 1.35, -0.16, C("EDE8FF"), CYAN, 24, 7 },
			{ 42, -0.7, 0.1, C("4A4F8E"), C("C39BFF"), 28, 9 },
		}
	do
		local ring = K.model("EngineRing", m)
		local ax = K.part(ring, V3(1, 1, 1), core * ANG(d[2], 0, d[2] * 0.6), INK, nil, { Transparency = 1, CanCollide = false })
		ring.PrimaryPart = ax
		for i = 0, d[6] - 1 do
			if i % d[7] ~= 0 then
				local cf = ax.CFrame * ANG(0, i / d[6] * pi * 2, 0) * CF(0, 0, d[1])
				local w = d[1] * 2 * pi / d[6] + 0.6
				K.part(ring, V3(w, 4.4, 3), cf, d[4], K.Metal, { CanCollide = false })
				if i % 2 == 0 then K.part(ring, V3(w * 0.7, 0.9, 3.3), cf, d[5], K.Neon, { CanCollide = false }) end
			end
		end
		K.tag(ring, "SpinModel", { Speed = d[3] })
	end
	L.node(K.ball(m, 30, core, WHITE, nil, { Transparency = 1, CanCollide = false, Name = "EngineNode" }), "Nexus", "engine", 17)
	for i = 0, 11 do
		local a = i * 2.4
		K.tag(
			K.part(
				m,
				V3(5, 3.4, 4) * (0.6 + i % 3 * 0.35),
				CF(cos(a) * (46 + i * 4), 62 + i * 5 % 40, sin(a) * (46 + i * 4)) * ANG(i, i * 2, 0),
				i % 3 == 0 and GOLD or C("4A4F8E"),
				i % 3 == 0 and K.Neon or K.Metal,
				{ CanCollide = false }
			),
			"Bob",
			{ Speed = 0.4 + i * 0.04, Amp = 3 }
		)
	end

	-------------------------------------------------------------- people
	local index = 0
	local function person(id, cf)
		index += 1
		local p = Chars.npc(Npcs.byId[id], index)
		p:PivotTo(cf * CF(0, 2.5, 0))
		p.Parent = m
		K.tag(p, "Npc", { Npc = id })
		L.prompt(p.PrimaryPart, "Talk", id, { Npc = id }, 13)
		return p
	end
	local function spot(deg, r)
		local a = rad(deg)
		return CFrame.lookAt(V3(sin(a) * r, TOP, cos(a) * r), V3(0, TOP, 0))
	end

	-------------------------------------------------------------- shops: every one built differently, every one open at the front (-Z)
	local function shell(cf, w, d, hh, wall, floor, trim, sign, signColor)
		K.part(m, V3(w + 3, 0.7, d + 3), cf * CF(0, 0.2, 0), floor)
		K.part(m, V3(w, hh, 1.2), cf * CF(0, hh / 2, d / 2), wall)
		for s = -1, 1, 2 do
			K.part(m, V3(1.2, hh, d), cf * CF(s * w / 2, hh / 2, 0), wall)
			K.part(m, V3(1.8, hh + 0.6, 1.8), cf * CF(s * w / 2, hh / 2, -d / 2), trim)
			K.part(m, V3(0.5, 1, d - 3), cf * CF(s * (w / 2 - 0.7), hh * 0.62, 0), trim, K.Neon)
		end
		local lintel = K.part(m, V3(w + 2, 4.6, 1.4), cf * CF(0, hh + 0.6, -d / 2 - 0.2), trim)
		L.sign(lintel, sign, Enum.NormalId.Front, signColor or WHITE, 96)
		local lamp = K.part(m, V3(w * 0.5, 0.3, 1.2), cf * CF(0, hh - 0.6, 0), C("FFF3D8"), K.Neon)
		K.light(lamp, C("FFE9C9"), 30, 1.1)
	end
	local function counter(cf, w, z, c, top)
		K.part(m, V3(w, 3.2, 2.4), cf * CF(0, 1.9, z), c)
		K.part(m, V3(w + 0.8, 0.4, 3), cf * CF(0, 3.7, z), top or WHITE)
	end
	local shops = {
		{
			36,
			"Nova",
			"GUN SHOP",
			function(cf) -- long gabled hall with a rifle over the door
				shell(cf, 34, 24, 13, C("3A4468"), C("8A6A55"), C("FF7A5C"), "GUN SHOP", C("FFF3D8"))
				for s = -1, 1, 2 do
					K.wedge(m, V3(28, 9, 20), cf * CF(s * 9.6, 17.6, 0) * ANG(0, s * -pi / 2, 0), C("FF7A5C"))
				end
				local big = Weapon.build("PulseRanger")
				big:ScaleTo(5)
				big:PivotTo(cf * CF(0, 22, -13) * ANG(0, pi / 2, 0))
				big.Parent = m
				for i, id in { "SparkScout", "PrismRifle", "CrystalWhisper", "EchoBreaker", "AstralNeedle", "HorizonSplitter" } do
					local w = Weapon.build(id)
					w:ScaleTo(1.7)
					w:PivotTo(cf * CF(((i - 1) % 3 - 1) * 9.4, 5.6 + (i - 1) // 3 * 3.4, 10.6) * ANG(0, pi / 2, 0))
					w.Parent = m
					K.part(m, V3(7.4, 0.3, 1), cf * CF(((i - 1) % 3 - 1) * 9.4, 4.4 + (i - 1) // 3 * 3.4, 11), GOLD, K.Neon)
				end
				counter(cf, 20, 5, C("8A6A55"), C("FFD166"))
			end,
			8,
		},
		{
			62,
			"Bolt",
			"WORKSHOP",
			function(cf) -- round forge with chimneys and turning gears
				shell(cf, 30, 24, 12, C("B9804A"), C("6B5A4A"), C("3A4468"), "WORKSHOP", C("FF9E5E"))
				K.prism(m, 8, 18, 3, cf * CF(0, 13.8, 1), C("6B3F2A"))
				K.prism(m, 8, 12, 4, cf * CF(0, 17, 1), C("8A5A3B"))
				for i = 0, 2 do
					K.cyl(m, 12 - i * 2, 2.6, cf * CF(-8 + i * 5, 22 - i, 5), C("3A4468"), K.Metal)
					K.cyl(m, 0.6, 3.2, cf * CF(-8 + i * 5, 28 - i * 2, 5), C("FF9E5E"), K.Neon)
				end
				for i, g in { { 11, 18, 6, 0.4 }, { 6.6, 23.6, 4, -0.6 } } do
					local gm = K.model("Gear", m)
					local at = cf * CF(g[1], g[2], -11.6) * ANG(pi / 2, 0, 0)
					gm.PrimaryPart = K.cyl(gm, 1.2, g[3] * 1.6, at, GOLD, K.Metal, { CanCollide = false })
					for k = 0, 8 do
						K.part(
							gm,
							V3(g[3] * 0.3, 1.1, g[3] * 0.36),
							at * ANG(0, k / 9 * pi * 2, 0) * CF(0, 0, g[3] * 0.9),
							GOLD,
							K.Metal,
							{ CanCollide = false }
						)
					end
					K.tag(gm, "SpinModel", { Speed = g[4] })
				end
				K.part(m, V3(5, 2.4, 3), cf * CF(-9, 1.7, -2), INK, K.Metal)
				K.part(m, V3(6, 1, 2), cf * CF(-9, 3.3, -2), INK, K.Metal)
				K.part(m, V3(2, 0.4, 1.2), cf * CF(-9, 4, -2), C("FF7A5C"), K.Neon)
				for i = 0, 5 do
					K.beam(
						m,
						(cf * CF(4 + i * 1.6, 5, 11.2)).Position,
						(cf * CF(4 + i * 1.6, 8 + i % 2, 11.2)).Position,
						0.4,
						C("9AA6C4"),
						K.Metal
					)
				end
				counter(cf, 14, 5, C("6B3F2A"), C("9AA6C4"))
			end,
			8,
		},
		{
			88,
			"Weaver",
			"FUSION LAB",
			function(cf) -- glass dome over two linked chambers
				shell(cf, 30, 26, 11, C("5B4FA0"), C("DAD4F2"), C("8CF0D2"), "FUSION LAB", INK)
				K.ellipsoid(m, V3(31, 24, 28), cf * CF(0, 12, 1), C("BFF7E6"), K.Glass, { Transparency = 0.45, CanCollide = false })
				K.gem(m, 5, 6, 4, cf * CF(0, 26, 1), C("7A5CFF"), K.Neon)
				for s = -1, 1, 2 do
					K.cyl(m, 1.2, 7, cf * CF(s * 8, 1, 0), INK)
					K.cyl(m, 8, 5.6, cf * CF(s * 8, 5.4, 0), s == 1 and C("FFB3D6") or C("9FE8FF"), K.Glass, { Transparency = 0.5 })
					K.cyl(m, 1, 6.6, cf * CF(s * 8, 9.8, 0), INK)
					K.tag(
						K.ball(m, 2.6, cf * CF(s * 8, 5.4, 0), s == 1 and C("FF7FA8") or C("4FD8E8"), K.Neon, { CanCollide = false }),
						"Bob",
						{ Speed = 1.6, Amp = 1 }
					)
					K.beam(m, (cf * CF(s * 8, 10, 0)).Position, (cf * CF(0, 12.6, 0)).Position, 0.9, C("8CF0D2"), K.Neon)
				end
				K.tag(K.gem(m, 3, 3, 3, cf * CF(0, 11, 0), WHITE, K.Neon)[1], "Bob", { Speed = 2, Amp = 0.4 })
			end,
			9,
		},
		{
			116,
			"Professor Luma",
			"RESEARCH CENTER",
			function(cf) -- observatory with a slit dome and telescope
				shell(cf, 32, 24, 13, C("F2EAF8"), C("C9B8E8"), C("8A5CC4"), "RESEARCH CENTER", C("FFF3C4"))
				K.ellipsoid(m, V3(28, 20, 24), cf * CF(0, 13.4, 1), C("F6B6FF"))
				K.part(m, V3(3.4, 12, 14), cf * CF(0, 18, -4) * ANG(0.4, 0, 0), INK, nil, { CanCollide = false })
				K.cyl(m, 14, 4, cf * CF(0, 22, -10) * ANG(-0.95, 0, 0), GOLD, K.Metal)
				K.cyl(m, 0.4, 3.4, cf * CF(0, 26.1, -15.8) * ANG(-0.95, 0, 0), CYAN, K.Neon)
				for s = -1, 1, 2 do
					for k = 0, 2 do
						K.part(m, V3(9, 0.4, 1.8), cf * CF(s * 9.6, 3.4 + k * 3, 10.6), C("8A6A55"), K.Wood)
						for b = 0, 5 do
							K.part(
								m,
								V3(0.9, 2 + b % 3 * 0.3, 1.3),
								cf * CF(s * 9.6 - 3.4 + b * 1.3, 4.7 + k * 3, 10.6),
								({ C("FF8E72"), C("7FB8FF"), C("FFD166"), C("9BE870") })[(b + k) % 4 + 1]
							)
						end
					end
				end
				counter(cf, 14, 4, C("8A5CC4"), C("FFF3C4"))
			end,
			7.4,
		},
		{
			142,
			"The Archivist",
			"ARTIFACTS",
			function(cf) -- a small temple with floating pages
				for i = 0, 2 do
					K.part(m, V3(34 - i * 3, 0.8, 26 - i * 3), cf * CF(0, 0.2 + i * 0.7, 0), i % 2 == 0 and C("DAD4F2") or C("7C9BFF"))
				end
				for s = -1, 1, 2 do
					for k = 0, 2 do
						K.cyl(m, 13, 2.6, cf * CF(s * 12, 8.4, -8 + k * 8), C("E9E4FF"), K.Slate)
						K.part(m, V3(3.6, 0.9, 3.6), cf * CF(s * 12, 14.8, -8 + k * 8), C("7C9BFF"))
					end
					K.wedge(m, V3(26, 7, 15.4), cf * CF(s * 7.6, 20, 0) * ANG(0, s * -pi / 2, 0), C("4A5CB8"))
				end
				local l = K.part(m, V3(30, 3.4, 25), cf * CF(0, 15.8, 0), C("E9E4FF"), K.Slate)
				L.sign(l, "ARTIFACTS", Enum.NormalId.Front, C("4A5CB8"), 80)
				K.part(m, V3(24, 12, 1), cf * CF(0, 8, 10.6), C("4A5CB8"))
				for i = 0, 3 do
					K.prism(m, 6, 1.5, 3, cf * CF(-9 + i * 6, 3.2, 7.6), INK)
					K.tag(
						K.gem(m, 1.5, 1.7, 1.2, cf * CF(-9 + i * 6, 6.4, 7.6), ({ GOLD, CYAN, C("FF7FA8"), C("9BE870") })[i + 1], K.Neon)[1],
						"Bob",
						{ Speed = 1.2 + i * 0.1, Amp = 0.3 }
					)
				end
				for i = 0, 6 do
					K.tag(
						K.part(
							m,
							V3(2, 0.1, 2.8),
							cf * CF(cos(i) * 10, 25 + i % 3 * 3, sin(i) * 7) * ANG(0.3, i, 0.2),
							WHITE,
							nil,
							{ CanCollide = false }
						),
						"Bob",
						{ Speed = 0.8 + i * 0.07, Amp = 1 }
					)
				end
				K.light(K.ball(m, 1, cf * CF(0, 13, 0), C("BFD0FF"), K.Neon), C("BFD0FF"), 28, 1)
			end,
			3,
		},
		{
			-36,
			"Fern",
			"THE DECORATOR",
			function(cf) -- greenhouse cottage
				shell(cf, 30, 24, 11, C("BFE8D4"), C("8A6A55"), C("FF9EC4"), "THE DECORATOR", WHITE)
				for s = -1, 1, 2 do
					K.wedge(
						m,
						V3(26, 9, 17),
						cf * CF(s * 8, 15.8, 0) * ANG(0, s * -pi / 2, 0),
						C("DFF7FF"),
						K.Glass,
						{ Transparency = 0.35 }
					)
				end
				K.part(m, V3(1.4, 1, 27), cf * CF(0, 20.4, 0), C("5FA36A"))
				for i = 0, 6 do
					K.ellipsoid(m, V3(4, 3, 3), cf * CF(-14 + i * 4.7, 1.6, -14.4), i % 2 == 0 and C("6FBF7A") or C("FF9EC4"))
				end
				for i, k in { "lanternTree", "crystals", "bench" } do
					local d = Decor.build(k)
					d:ScaleTo(0.62)
					d:PivotTo(cf * CF(-10 + (i - 1) * 10, 0.7, 6.6))
					d.Parent = m
				end
				counter(cf, 8, 1.4, C("8A6A55"), C("FF9EC4"))
			end,
			4.4,
		},
		{
			-62,
			"Velvet",
			"BOUTIQUE",
			function(cf) -- giant hat box with a bow
				shell(cf, 28, 24, 13, C("F3E1FF"), C("FFF6FB"), C("C39BFF"), "BOUTIQUE", INK)
				K.cyl(m, 6, 33, cf * CF(0, 16.4, 0), C("FF9EDB"))
				K.cyl(m, 1.4, 35, cf * CF(0, 19.6, 0), C("C39BFF"))
				for s = -1, 1, 2 do
					K.ellipsoid(m, V3(11, 6, 5), cf * CF(s * 6, 23, 0) * ANG(0, 0, s * 0.4), GOLD)
					K.wedge(m, V3(3, 6, 4), cf * CF(s * 3.4, 20.4, -4) * ANG(0, 0, s * 0.5), GOLD)
				end
				K.ball(m, 4, cf * CF(0, 22, 0), GOLD)
				for i = 0, 2 do
					local x = -8 + i * 8
					K.cyl(m, 0.8, 5, cf * CF(x, 0.9, 6.6), WHITE)
					local g = Weapon.build(
						({ "BreezeHunter", "PrismRifle", "SparkScout" })[i + 1],
						({ "SkinCoral", "SkinOrchid", "SkinPorcelain" })[i + 1]
					)
					g:ScaleTo(1.8)
					g:PivotTo(cf * CF(x, 5, 6.6) * ANG(0, pi / 2, 0.16))
					g.Parent = m
					K.part(m, V3(5, 9, 0.4), cf * CF(x, 6.4, 11), C("DFF0FF"), K.Glass, { Reflectance = 0.4 })
				end
			end,
			1,
		},
		{
			-88,
			"Sable",
			"TRAVELER'S MARKET",
			function(cf) -- striped tents and crates, open on all sides
				K.part(m, V3(36, 0.5, 28), cf * CF(0, 0.2, 0), C("C79A5B"), K.Wood)
				for t, x in { -10, 10 } do
					for i = 0, 7 do
						K.wedge(
							m,
							V3(2.3, 6, 10),
							cf * CF(x - 8 + i * 2.3, 13.6, -5),
							i % 2 == 0 and (t == 1 and C("FF7A5C") or C("4FAFC4")) or C("FFF6E3")
						)
						K.wedge(
							m,
							V3(2.3, 6, 10),
							cf * CF(x - 8 + i * 2.3, 13.6, 5) * ANG(0, pi, 0),
							i % 2 == 0 and (t == 1 and C("FF7A5C") or C("4FAFC4")) or C("FFF6E3")
						)
					end
					for sx = -1, 1, 2 do
						for sz = -1, 1, 2 do
							K.cyl(m, 10.6, 0.7, cf * CF(x + sx * 8.6, 5.6, sz * 9.4), C("8A5A3B"), K.Wood)
						end
					end
				end
				local s = K.part(m, V3(24, 4, 0.8), cf * CF(0, 14.4, -12), C("8A5A3B"), K.Wood)
				L.sign(s, "TRAVELER'S MARKET", Enum.NormalId.Front, C("FFE2A8"), 80)
				for i = 0, 5 do
					local x = -14 + i * 5.6
					K.part(m, V3(3.6, 3, 3.6), cf * CF(x, 1.8, 8 + i % 2) * ANG(0, i * 0.3, 0), C("B98A5E"), K.Wood)
					for k = 0, 3 do
						K.ball(
							m,
							1.3,
							cf * CF(x - 0.8 + k % 2 * 1.6, 3.7, 7.2 + k // 2 * 1.6 + i % 2),
							({ C("FF9EC4"), GOLD, CYAN, C("9BE870") })[(i + k) % 4 + 1]
						)
					end
				end
				counter(cf, 14, 0, C("8A5A3B"), C("FFE2A8"))
				K.light(K.ball(m, 1.4, cf * CF(0, 11, 0), GOLD, K.Neon), GOLD, 26, 1)
			end,
			3,
		},
		{
			-116,
			"Tumble",
			"EVENT MERCHANT",
			function(cf) -- a balloon basket tethered to a platform
				K.prism(m, 8, 16, 0.8, cf * CF(0, 0.3, 0), C("8ECBFF"))
				K.cyl(m, 4, 13, cf * CF(0, 2.4, 5), C("B98A5E"), K.Wood)
				K.cyl(m, 1, 14, cf * CF(0, 4.4, 5), C("FF6B4A"))
				for i = 0, 7 do
					local a = i / 8 * pi * 2
					K.beam(
						m,
						(cf * CF(cos(a) * 6.4, 4.6, 5 + sin(a) * 6.4)).Position,
						(cf * CF(cos(a) * 9, 20, 5 + sin(a) * 9)).Position,
						0.3,
						C("FFF6E3")
					)
					K.tag(
						K.wedge(
							m,
							V3(8, 14, 6),
							cf * CF(0, 38, 5) * ANG(0, -a, 0) * CF(0, -8, 9) * ANG(0.25, 0, 0),
							i % 2 == 0 and C("5C7CFA") or C("FFE27A"),
							nil,
							{ CanCollide = false }
						),
						"Still",
						{}
					)
				end
				K.ellipsoid(m, V3(30, 28, 30), cf * CF(0, 34, 5), C("5C7CFA"), nil, { CanCollide = false })
				K.ring(m, 14.6, 16, 1, 3, cf * CF(0, 34, 5), C("FFE27A"), K.Neon, { CanCollide = false })
				local s = K.part(m, V3(22, 4, 0.8), cf * CF(0, 13, -9), C("3A4468"))
				L.sign(s, "EVENT MERCHANT", Enum.NormalId.Front, C("FFE27A"), 80)
				for q = -1, 1, 2 do
					K.cyl(m, 13, 0.7, cf * CF(q * 10, 6.6, -9), C("3A4468"))
				end
				counter(cf, 12, -1.4, C("5C7CFA"), C("FFE27A"))
			end,
			2,
		},
		{
			-142,
			"Gritt",
			"RECYCLING",
			function(cf) -- a cheerful machine with a mouth
				shell(cf, 28, 22, 12, C("7FA0A8"), C("5E6F78"), C("9BE870"), "RECYCLING", INK)
				K.part(m, V3(24, 9, 16), cf * CF(0, 16.6, 1), C("5E7F88"), K.Metal)
				for i = 0, 2 do
					K.cyl(m, 9, 3.4, cf * CF(-7 + i * 7, 24, 3), i == 1 and C("9BE870") or C("7FA0A8"), K.Metal)
				end
				for s = -1, 1, 2 do
					K.cyl(m, 0.8, 4.6, cf * CF(s * 5, 18.4, -7.4) * ANG(pi / 2, 0, 0), WHITE)
					K.cyl(m, 0.9, 2, cf * CF(s * 5 + 0.4, 18, -7.6) * ANG(pi / 2, 0, 0), INK)
				end
				K.part(m, V3(9, 6, 7), cf * CF(-7, 3.4, 6), C("9BE870"), K.Metal)
				K.part(m, V3(6.6, 2.8, 0.6), cf * CF(-7, 4.4, 2.4), INK)
				for i = 0, 2 do
					K.gem(m, 1.4, 1.6, 1, cf * CF(5 + i * 2.4, 2 + i % 2, 6), C("4FD8E8"), K.Neon)
				end
				counter(cf, 10, 1, C("5E7F88"), C("9BE870"))
			end,
			4,
		},
	}
	for _, s in shops do
		local cf = spot(s[1], 114)
		s[4](cf)
		person(s[2], cf * CF(0, 0.5, s[5]))
		-- a short path from the ring to the door
		K.part(m, V3(9, 0.5, 22), cf * CF(0, 0.02, -25), C("E6DFF5"))
	end

	-------------------------------------------------------------- arrivals, guides, home pad
	K.ring(m, 12, 16, 0.9, 0.3, CF(0, TOP + 0.3, 118), CYAN, K.Neon, { CanCollide = false })
	person("Orbit", CFrame.lookAt(V3(-13, TOP, 100), V3(0, TOP, 118)))
	person("Mido", CFrame.lookAt(V3(14, TOP, 104), V3(0, TOP, 118)))
	person("The Sleeper", CFrame.lookAt(V3(-60, TOP + 0.2, 44), V3(0, TOP, 118)))
	local hx, hz = 28, 122
	K.prism(m, 8, 7, 1, CF(hx, TOP + 0.3, hz), INK)
	K.ring(m, 6, 12, 0.7, 0.5, CF(hx, TOP + 0.8, hz), C("9BE870"), K.Neon, { CanCollide = false })
	for i = 0, 2 do
		K.tag(
			K.pyramid(m, 4 - i, 2.4, CF(hx, TOP + 5 + i * 2, hz), i % 2 == 0 and C("9BE870") or WHITE, K.Neon, { CanCollide = false })[1],
			"Still",
			{}
		)
	end
	local hs = K.part(m, V3(9, 2.6, 0.5), CF(hx, TOP + 11.6, hz), INK)
	L.sign(hs, "MY SANCTUARY", Enum.NormalId.Back, C("9BE870"), 60)
	L.sign(hs, "MY SANCTUARY", Enum.NormalId.Front, C("9BE870"), 60)
	L.prompt(
		K.part(m, V3(9, 6, 9), CF(hx, TOP + 3, hz), INK, nil, { Transparency = 1, CanCollide = false, Name = "HomePad" }),
		"Go home",
		"My Sanctuary",
		{ Gate = "Home" },
		12
	)

	-------------------------------------------------------------- dimension gates on the north terrace
	local list = Dims.list
	K.prism(m, 8, 62, 1.4, CF(0, TOP - 0.2, -160), stone2)
	K.prism(m, 8, 54, 1.2, CF(0, TOP + 0.4, -160), stone)
	K.part(m, V3(34, 1, 40), CF(0, TOP - 0.1, -116), stone2)
	for i = 1, 3 do
		K.prism(m, 6, 40 - i * 10, 16, CF(0, -4 - i * 15, -160), C("5E5788"), K.Slate)
	end
	for i, d in list do
		if d.id ~= "Nexus" then
			local k = i - 2 -- 0..7
			local a = rad(90 + 12 + k * 22.3)
			local x, z = cos(a - pi / 2 - pi / 2) * 43, -160 - math.abs(sin(a - pi / 2 - pi / 2)) * 36
			local t = (k / 7) * pi
			x, z = -cos(t) * 45, -156 - sin(t) * 42
			local cf = CFrame.lookAt(V3(x, TOP + 1, z), V3(0, TOP + 1, -140))
			local c1, c2 = d.look.fog, d.look.bottom
			K.prism(m, 6, 7.4, 0.8, cf * CF(0, 0.3, 0), K.shade(c1, -0.35))
			K.ring(m, 6.4, 12, 1.5, 1.8, cf * CF(0, 8, 0) * L.Z, K.shade(d.look.decay, 0.1))
			K.ring(m, 5.7, 12, 0.4, 2, cf * CF(0, 8, 0) * L.Z, c1, K.Neon)
			local pane =
				K.cyl(m, 0.3, 10.8, cf * CF(0, 8, 0) * L.Z, c2, K.Neon, { Transparency = 0.45, CanCollide = false, Name = "GatePane" })
			K.tag(pane, "Pulse", { Low = 0.3, High = 0.65, Speed = 1.2 + k * 0.1 })
			K.tag(pane, "GatePane", { Gate = d.id })
			local s = K.part(m, V3(12, 2.4, 0.6), cf * CF(0, 16, 0), INK)
			L.sign(s, d.icon .. " " .. d.name, Enum.NormalId.Front, c1, 60)
			L.prompt(
				K.part(m, V3(9, 9, 5), cf * CF(0, 5, -2), INK, nil, { Transparency = 1, CanCollide = false, Name = "Gate_" .. d.id }),
				"Travel",
				d.name,
				{ Gate = d.id },
				11
			)
			if k % 2 == 0 then K.light(pane, c1, 24, 1) end
		end
	end
	person("Iris", CFrame.lookAt(V3(-15, TOP + 1, -132), V3(0, TOP + 1, -112)))
	person("Blaze", CFrame.lookAt(V3(34, TOP + 1, -150), V3(0, TOP + 1, -130)))

	-------------------------------------------------------------- training range (west wing)
	local dir = rad(-75)
	local function west(r, side, y) return CF(sin(dir) * r + cos(dir) * (side or 0), y or TOP, cos(dir) * r - sin(dir) * (side or 0)) end
	local yaw = ANG(0, dir, 0) -- local -Z points back to the plaza, +Z outward
	for r = 134, 208, 8 do
		K.part(m, V3(15, 1, 8.4), west(r, 0, TOP - 0.3) * yaw, r % 16 == 6 and stone or stone2)
		for s = -1, 1, 2 do
			K.part(m, V3(0.7, 3, 0.7), west(r, s * 7, TOP + 1.6) * yaw, INK)
			K.part(m, V3(0.5, 0.4, 8.4), west(r, s * 7, TOP + 3) * yaw, CYAN, K.Neon)
		end
	end
	K.prism(m, 8, 27, 1.6, west(228, 0, TOP - 0.4) * yaw, INK)
	K.prism(m, 8, 24, 1.4, west(228, 0, TOP) * yaw, C("4A4F8E"))
	K.prism(m, 6, 16, 14, west(228, 0, TOP - 8), C("5E5788"), K.Slate)
	local pad = K.cyl(m, 0.5, 9, west(224, 0, TOP + 0.9), CYAN, K.Neon, { Transparency = 0.3 })
	local rp = K.part(
		m,
		V3(8, 0.4, 8),
		west(224, 0, TOP + 0.9) * yaw * ANG(0, pi, 0),
		CYAN,
		nil,
		{ Transparency = 1, CanCollide = false, Name = "RangePad" }
	)
	K.tag(rp, "RangePad")
	K.shade(pad.Color, 0)
	local rs = K.part(m, V3(20, 4, 0.8), west(204, 0, TOP + 13) * yaw, INK)
	L.sign(rs, "TRAINING RANGE", Enum.NormalId.Front, CYAN, 90)
	for s = -1, 1, 2 do
		K.part(m, V3(1, 14, 1), west(204, s * 9.4, TOP + 6.5) * yaw, INK)
	end
	local n = 0
	for _, d in { { 262, -14, 9 }, { 272, 12, 15 }, { 288, -4, 24 }, { 304, 22, 12 }, { 318, -24, 20 }, { 322, 6, 32 } } do
		n += 1
		local cf = west(d[1], d[2], d[3]) * yaw * ANG(pi / 2, 0, 0)
		K.prism(m, 6, 6, 2.4, west(d[1], d[2], d[3] - 9) * yaw, C("4A4F8E"), K.Slate)
		K.cyl(m, 5, 0.8, west(d[1], d[2], d[3] - 6), INK)
		local face = K.cyl(m, 1, 7, cf, WHITE)
		K.cyl(m, 1.1, 5, cf, C("FF7A5C"))
		K.cyl(m, 1.2, 3, cf, WHITE)
		K.cyl(m, 1.3, 1.3, cf, GOLD, K.Neon)
		L.node(face, "Nexus", "target", 3.7, { Step = n })
	end

	-------------------------------------------------------------- boards and event stage (east wing)
	local e = rad(75)
	local function east(r, side, y) return CF(sin(e) * r + cos(e) * (side or 0), y or TOP, cos(e) * r - sin(e) * (side or 0)) end
	local ey = ANG(0, e, 0)
	for r = 134, 190, 8 do
		K.part(m, V3(15, 1, 8.4), east(r, 0, TOP - 0.3) * ey, r % 16 == 6 and stone or stone2)
	end
	K.prism(m, 8, 40, 1.6, east(222, 0, TOP - 0.4) * ey, stone2)
	K.prism(m, 8, 35, 1.4, east(222, 0, TOP) * ey, stone)
	K.prism(m, 6, 24, 16, east(222, 0, TOP - 9), C("5E5788"), K.Slate)
	local boards = { "unique", "longest", "crits", "recipes", "coop", "arenaWins" }
	for i, id in boards do
		local a = (i - 3.5) * 0.42
		local cf = east(222, 0, TOP + 9) * ey * ANG(0, a, 0) * CF(0, 0, 29)
		K.part(m, V3(12.6, 16.6, 1), cf, INK)
		K.part(m, V3(13.2, 1.2, 1.4), cf * CF(0, 8.6, 0), GOLD, K.Neon)
		K.tag(K.part(m, V3(11.6, 15.4, 0.4), cf * CF(0, 0, -0.5), C("1B1F4A"), nil, { Name = "Board" }), "Board", { Board = id })
	end
	local ev = K.part(m, V3(20, 9, 1), east(196, 13, TOP + 9) * ey * ANG(0, -0.5, 0), INK)
	K.tag(K.part(m, V3(19, 8, 0.4), ev.CFrame * CF(0, 0, -0.5), C("1B1F4A"), nil, { Name = "EventBoard" }), "EventBoard", {})
	for s = -1, 1, 2 do
		K.part(m, V3(1, 9, 1), ev.CFrame * CF(s * 9, -5, 0.4), INK)
	end
	K.prism(m, 8, 9, 1.4, east(222, 0, TOP + 1), INK)
	K.ring(m, 8, 12, 0.6, 0.4, east(222, 0, TOP + 1.8), GOLD, K.Neon, { CanCollide = false })
	L.prompt(
		K.part(m, V3(8, 6, 8), east(222, 0, TOP + 4), INK, nil, { Transparency = 1, CanCollide = false, Name = "EventStage" }),
		"View",
		"World Events",
		{ Screen = "Events" },
		14
	)
	L.prompt(
		K.part(m, V3(30, 10, 3), east(246, 0, TOP + 5) * ey, INK, nil, { Transparency = 1, CanCollide = false, Name = "BoardsPrompt" }),
		"View",
		"Leaderboards",
		{ Screen = "Leaderboards" },
		16
	)

	-------------------------------------------------------------- gardens, benches, light, secrets
	for i = 0, 11 do
		local a = rad(i * 30 + 15)
		local x, z = sin(a) * 88, cos(a) * 88
		if math.abs(x) > 14 or z < 0 then
			K.prism(m, 6, 4.6, 1.6, CF(x, TOP + 0.7, z), INK)
			K.prism(m, 6, 4, 1.8, CF(x, TOP + 0.8, z), C("5FA36A"))
			K.cyl(m, 6, 1, CF(x, TOP + 4, z), C("8A6A55"))
			K.ellipsoid(m, V3(7, 6, 7), CF(x, TOP + 9, z), i % 3 == 0 and C("FFB3D6") or i % 3 == 1 and C("A7F0D0") or C("C7B8FF"))
			K.ellipsoid(m, V3(4.6, 4, 4.6), CF(x + 1.8, TOP + 7.4, z + 1), i % 3 == 0 and C("FFC9E3") or C("CFF7E6"))
		end
		local b = rad(i * 30)
		local lx, lz = sin(b) * 84, cos(b) * 84
		if math.abs(lx) > 5 then L.lamp(m, CF(lx, TOP, lz), 8, INK, i % 2 == 0 and C("FFE9A8") or CYAN, i % 3 == 0) end
	end
	for i = 0, 5 do
		local a = rad(i * 60 + 45)
		local bench = Decor.build("bench")
		bench:PivotTo(spot(i * 60 + 45, 56) * CF(0, 0.3, 0))
		bench.Parent = m
		if a > 100 then break end
	end
	-- under the plaza: a ledge below the south rim, reached by hopping down outside the arrival ring
	for i, q in { { -22, 178 }, { -29, 181 }, { -36, 182 }, { -43, 182 } } do
		K.prism(m, 6, 5.4, 1.6, CF(q[1], TOP + 1 - i * 5, q[2]), C("7D76AC"), K.Slate)
	end
	K.part(m, V3(30, 2, 22), CF(-54, -28, 180), C("7D76AC"), K.Slate)
	K.light(K.gem(m, 2, 3, 2, CF(-54, -24, 178), CYAN, K.Neon)[1], CYAN, 22, 1.4)
	K.part(m, V3(6, 3, 3), CF(-60, -25.6, 176), C("8A6A55"), K.Wood)
	L.secret(m, "NexusUnderside", V3(-54, -25, 180), 8)
	-- the quiet roof: crates behind the Decorator lead up to a chair
	local dcf = spot(-36, 114)
	for i = 0, 6 do
		K.part(m, V3(5, 2.6, 5), dcf * CF(18.6, 1.4 + i * 2.9, 13 - i * 4.4), C("B98A5E"), K.Wood)
	end
	K.part(m, V3(12, 0.8, 9), dcf * CF(11, 21.6, -13), C("8A6A55"), K.Wood)
	K.part(m, V3(2.4, 0.5, 2.4), dcf * CF(9, 23.4, -13), C("FF9EC4"))
	K.part(m, V3(2.4, 3, 0.5), dcf * CF(9, 24.8, -12), C("FF9EC4"))
	for s = -1, 1, 2 do
		K.part(m, V3(0.4, 1.4, 0.4), dcf * CF(9 + s, 22.6, -14), C("8A6A55"))
	end
	L.secret(m, "NexusTreehouse", (dcf * CF(9, 24, -13)).Position, 6)
	-- distant drifting rocks
	for i = 0, 9 do
		local a = i * 0.63 + 0.3
		K.tag(
			K.part(
				m,
				V3(18, 9, 14) * (0.6 + i % 3 * 0.4),
				CF(sin(a) * (300 + i % 4 * 24), -20 + i * 37 % 90, cos(a) * (300 + i % 4 * 24)) * ANG(i, i, 0.2),
				i % 2 == 0 and C("6A629C") or C("7FBF9A"),
				K.Slate,
				{ CanCollide = false }
			),
			"Bob",
			{ Speed = 0.3, Amp = 4 }
		)
	end

	-------------------------------------------------------------- the Wandering Island (event template)
	local isl = Instance.new("Model")
	isl.Name = "WanderingIsland"
	local o = east(300, 60, 26)
	K.prism(isl, 8, 34, 4, o, C("8FD18B"))
	K.prism(isl, 6, 28, 12, o * CF(0, -8, 0), C("8E8AA6"), K.Slate)
	K.prism(isl, 6, 15, 16, o * CF(0, -22, 0), C("7D76AC"), K.Slate)
	for i = 0, 6 do
		local a = i * 0.9
		K.cyl(isl, 9, 1.6, o * CF(cos(a) * 24, 6, sin(a) * 24), C("8A6A55"))
		K.ellipsoid(isl, V3(10, 8, 10), o * CF(cos(a) * 24, 13, sin(a) * 24), i % 2 == 0 and C("FFB3D6") or C("6FBF7A"))
	end
	for i = 1, 3 do
		local a = i * 2.1
		local x, z = cos(a) * 13, sin(a) * 13
		K.cyl(isl, 11, 1.2, o * CF(x, 7, z), INK)
		local l = K.ball(isl, 5, o * CF(x, 15, z), C("6A6E9C"))
		K.tag(l, "ShootNode", { Dim = "Nexus", NodeKind = "lamp", HitRadius = 4, Step = i })
	end
	return land,
		{
			{ eye = { 0, 13, 136 }, at = { 0, 34, 0 } },
			{ eye = { 60, 60, 170 }, at = { -10, 10, -10 } },
			{ eye = { 0, 12, -100 }, at = { 0, 14, -170 } },
			{ eye = { 40, 16, 56 }, at = { 90, 8, 100 } },
			{ eye = { -150, 20, 40 }, at = { -300, 14, 90 } },
			{ eye = { 330, 230, 330 }, at = { 0, 0, 0 } },
			{ eye = { 170, 14, 46 }, at = { 250, 12, 66 } },
			{ eye = { -30, 14, 20 }, at = { -110, 10, -10 } },
		},
		{ isl }
end
