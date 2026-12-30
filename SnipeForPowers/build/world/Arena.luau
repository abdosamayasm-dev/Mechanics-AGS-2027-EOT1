-- The Resonance Arena: a wide ring floating in sunset, tiers of seats, moving light, cover that keeps fights honest.
return function(m, def, L)
	local INK, GOLD = L.INK, L.GOLD
	local floor, floor2, red, teal = C("E9D9F2"), C("CDB8E0"), C("FF6B4A"), C("4FD8E8")
	-- floor top is exactly y = 2, radius 100
	K.prism(m, 8, 106, 3, CF(0, 0.5, 0), floor2, K.Slate)
	K.cyl(m, 0.8, 196, CF(0, 1.62, 0), floor, K.Slate)
	K.ring(m, 98, 32, 1.4, 0.7, CF(0, 2, 0), GOLD, K.Neon)
	K.ring(m, 60, 24, 0.8, 0.12, CF(0, 2.02, 0), red, K.Neon, { CanCollide = false })
	K.ring(m, 22, 16, 0.8, 0.12, CF(0, 2.02, 0), teal, K.Neon, { CanCollide = false })
	for i = 0, 7 do
		K.part(
			m,
			V3(0.8, 0.1, 36),
			CF(0, 2.03, 0) * ANG(0, i * pi / 4, 0) * CF(0, 0, 41),
			i % 2 == 0 and red or teal,
			K.Neon,
			{ CanCollide = false }
		)
	end
	for i = 0, 3 do
		K.prism(m, 8, 92 - i * 20, 12, CF(0, -7 - i * 12, 0) * ANG(0, i * 0.3, 0), K.shade(C("5A4F8A"), -i * 0.08), K.Slate)
	end
	-- cover: low walls, pillars, ramps. Symmetric in four so that no side is better.
	for q = 0, 3 do
		local r = ANG(0, q * pi / 2, 0)
		K.part(m, V3(20, 8, 4), r * CF(0, 6, 40), INK, K.Slate)
		K.part(m, V3(20.4, 0.8, 4.4), r * CF(0, 10, 40), q % 2 == 0 and red or teal, K.Neon)
		K.prism(m, 6, 5, 18, r * CF(44, 11, 44), C("6A5FA8"), K.Slate)
		K.ring(m, 5, 6, 0.8, 1, r * CF(44, 16, 44), GOLD, K.Neon)
		K.wedge(m, V3(12, 5, 14), r * CF(-26, 4.5, 66), floor2, K.Slate)
		K.part(m, V3(12, 5, 8), r * CF(-26, 4.5, 77), floor2, K.Slate)
		K.part(m, V3(4, 6, 12), r * CF(24, 5, 70), INK, K.Slate)
		K.gem(m, 5, 6, 3, r * CF(16, 4.4, 16), q % 2 == 0 and teal or red, K.Glass, { Transparency = 0.15 })
	end
	K.prism(m, 8, 9, 3, CF(0, 3.5, 0), INK, K.Slate)
	K.ring(m, 8.4, 12, 0.7, 0.5, CF(0, 5, 0), GOLD, K.Neon)
	-- stands in tiers with an echo crowd
	for tier = 0, 2 do
		for i = 0, 27 do
			local a = i / 28 * pi * 2
			if cos(a) < 0.93 then -- leave the entrance open
				local cf = CF(0, 0, 0) * ANG(0, a, 0) * CF(0, 6 + tier * 6, 117 + tier * 11)
				K.part(m, V3((117 + tier * 11) * 0.228, 6, 11.4), cf, tier % 2 == 0 and C("5A4F8A") or C("6A5FA8"), K.Slate)
				if i % 2 == tier % 2 then K.part(m, V3(18, 0.5, 0.6), cf * CF(0, 3.1, -5.4), tier == 1 and red or teal, K.Neon) end
				if (i * 3 + tier) % 2 == 0 then
					local c = ({ C("FF9EC4"), C("FFE58A"), C("9FE8FF"), C("9BE870"), C("C39BFF") })[(i + tier) % 5 + 1]
					local p = cf * CF((i % 3 - 1) * 4, 5, 0)
					K.tag(
						K.ellipsoid(m, V3(2.4, 3.6, 2.2), p, c, nil, { CanCollide = false }),
						"Bob",
						{ Speed = 2 + i % 4 * 0.4, Amp = 0.5 }
					)
					for s = -1, 1, 2 do
						K.tag(
							K.ball(m, 0.4, p * CF(s * 0.5, 0.7, -1), INK, nil, { CanCollide = false }),
							"Bob",
							{ Speed = 2 + i % 4 * 0.4, Amp = 0.5 }
						)
					end
				end
			end
		end
	end
	-- banners of the twelve families
	local Fam = req and nil
	for i = 0, 9 do
		local a = (i + 1.5) / 12 * pi * 2
		local cf = ANG(0, a, 0) * CF(0, 34, 150)
		K.part(m, V3(1.4, 38, 1.4), cf * CF(0, -6, 0), INK)
		K.tag(
			K.part(
				m,
				V3(11, 20, 0.4),
				cf * CF(0, 2, -1),
				({ red, teal, GOLD, C("C39BFF"), C("9BE870") })[i % 5 + 1],
				nil,
				{ CanCollide = false }
			),
			"Sway",
			{ Amp = 0.05, Speed = 1.1 }
		)
		K.gem(m, 4, 5, 3, cf * CF(0, 16, 0), GOLD, K.Neon)
	end
	for i = 0, 5 do
		local a = i / 6 * pi * 2
		K.tag(K.part(m, V3(9, 3, 9), ANG(0, a, 0) * CF(0, 66, 70), INK, K.Metal, { CanCollide = false }), "Bob", { Speed = 0.6, Amp = 2 })
		K.light(
			K.tag(
				K.part(
					m,
					V3(7, 0.6, 7),
					ANG(0, a, 0) * CF(0, 64, 70),
					i % 2 == 0 and C("FFE9C9") or C("E9D0FF"),
					K.Neon,
					{ CanCollide = false }
				),
				"Bob",
				{ Speed = 0.6, Amp = 2 }
			),
			C("FFE9C9"),
			60,
			1.2
		)
	end
	-- landmark: twin horns holding the resonance star
	for s = -1, 1, 2 do
		for i = 0, 7 do
			local t = i / 7
			K.part(
				m,
				V3(12 - i, 17, 12 - i),
				CF(s * (86 - t * t * 66), 20 + i * 14, -142) * ANG(0, 0, s * (0.05 + t * 0.7)),
				i % 2 == 0 and C("5A4F8A") or C("7A6BC0"),
				K.Slate,
				{ CanCollide = i < 2 }
			)
		end
	end
	local star = K.gem(m, 26, 26, 26, CF(0, 128, -142), GOLD, K.Neon, { CanCollide = false })
	K.light(star[1], GOLD, 60, 2)
	-- arrival terrace: ground at y = 8, a ramp down to the ring
	K.prism(m, 8, 34, 2, CF(0, 7, 214), C("6A5FA8"), K.Slate)
	K.prism(m, 8, 30, 0.6, CF(0, 8, 214), floor)
	K.prism(m, 6, 24, 16, CF(0, -2, 214), C("5A4F8A"), K.Slate)
	K.ring(m, 11, 16, 0.8, 0.3, CF(0, 8.3, 212), red, K.Neon, { CanCollide = false })
	L.stairs(m, V3(0, 2, 98), V3(0, 8.2, 128), 20, floor2, K.Slate)
	K.part(m, V3(20, 1.6, 56), CF(0, 7.5, 156), floor2, K.Slate)
	for s = -1, 1, 2 do
		K.part(m, V3(0.8, 1, 56), CF(s * 9.6, 9, 156), GOLD, K.Neon)
	end
	local Chars, Npcs = asset("CharacterModels"), data("NpcDatabase")
	local host = Chars.npc(Npcs.byId.Blaze, 14)
	host:PivotTo(CFrame.lookAt(V3(-12, 10.8, 192), V3(0, 10.8, 212)))
	host.Parent = m
	K.tag(host, "Npc", { Npc = "Blaze" })
	L.prompt(host.PrimaryPart, "Talk", "Blaze", { Npc = "Blaze" }, 13)
	local px = 0
	K.prism(m, 8, 5, 1.2, CF(px, 8.8, 190), INK)
	K.cyl(m, 3, 2, CF(px, 10.8, 190), INK)
	K.tag(K.gem(m, 2.6, 3, 2, CF(px, 15, 190), red, K.Neon)[1], "Bob", { Speed = 2, Amp = 0.4 })
	L.prompt(
		K.part(m, V3(6, 6, 6), CF(px, 11, 190), INK, nil, { Transparency = 1, CanCollide = false, Name = "ArenaBell" }),
		"Enter the Ring",
		"Resonance Arena",
		{ Arena = true },
		13
	)
	-- return gate behind the terrace
	local cf = CF(0, 15.4, 240)
	K.ring(m, 7.5, 12, 1.6, 1.8, cf * L.Z, INK)
	K.ring(m, 6.7, 12, 0.4, 1, cf * L.Z, teal, K.Neon)
	K.tag(
		K.cyl(m, 0.3, 12.6, cf * L.Z, teal, K.Neon, { Transparency = 0.6, CanCollide = false }),
		"Pulse",
		{ Low = 0.45, High = 0.75, Speed = 1.4 }
	)
	L.prompt(
		K.part(m, V3(10, 8, 6), CF(0, 12, 237), INK, nil, { Transparency = 1, CanCollide = false, Name = "ReturnGate" }),
		"Travel",
		"Return to the Nexus",
		{ Gate = "Nexus" },
		13
	)
	return nil,
		{
			{ eye = { 0, 18, 226 }, at = { 0, 30, 0 } },
			{ eye = { 0, 9, 74 }, at = { 0, 16, 0 } },
			{ eye = { 190, 170, 220 }, at = { 0, 0, 0 } },
		}
end
