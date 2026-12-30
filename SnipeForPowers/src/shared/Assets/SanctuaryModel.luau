--!nonstrict
--[[ A personal floating island that grows with its owner. Built around the origin (ground at y = 0); local -Z faces the Nexus.
	Children: Pads (attributes Pad, Open, PowerId...), DecorSpots (attribute Slot), Decor (empty). ]]
local K = require(script.Parent.Kit)
local S = {}
local CF, ANG, V3 = CFrame.new, CFrame.Angles, Vector3.new
local pi, cos, sin = math.pi, math.cos, math.sin
local INK = Color3.fromRGB(43, 45, 82)

function S.build(level, theme, openPads, decorSlots)
	local m = K.model("Sanctuary")
	local root = K.part(m, V3(4, 1, 4), CF(0, -0.5, 0), theme.c1, nil, { Transparency = 1, CanCollide = false, Name = "Root" })
	m.PrimaryPart = root
	local R = 38 + level * 4
	-- terraces: a faceted island with a tapering rock heart
	K.prism(m, 8, R, 3, CF(0, -1.5, 0), theme.c1)
	K.prism(m, 8, R + 1.6, 1.4, CF(0, -3.4, 0), K.shade(theme.c1, -0.25))
	for i, d in { { 0.86, 6 }, { 0.66, 8 }, { 0.44, 9 }, { 0.22, 10 } } do
		local y = -4
		for j = 1, i - 1 do
			y -= ({ 6, 8, 9, 10 })[j]
		end
		K.prism(
			m,
			i % 2 == 0 and 6 or 8,
			R * d[1],
			d[2],
			CF(0, y - d[2] / 2, 0) * ANG(0, i * 0.35, 0),
			K.shade(theme.rock, -0.06 * i),
			K.Slate
		)
	end
	for i = 0, 5 do
		local a = i * 1.05
		K.tag(
			K.part(
				m,
				V3(5, 3.6, 4.4) * (0.7 + (i % 3) * 0.3),
				CF(cos(a) * (R + 12), -14 - (i % 3) * 6, sin(a) * (R + 12)) * ANG(i, i * 2, 0.3),
				theme.rock,
				K.Slate
			),
			"Bob",
			{ Speed = 0.5 + i * 0.06, Amp = 1.2 }
		)
	end
	-- arrival terrace and path
	K.part(m, V3(16, 0.3, 14), CF(0, 0.12, -R + 6), Color3.fromRGB(240, 236, 226))
	K.part(m, V3(9, 0.26, R - 18), CF(0, 0.1, -R / 2 - 3), Color3.fromRGB(240, 236, 226))
	for _, x in { -1, 1 } do
		for i = 0, 1 do
			local z = -R + 4 + i * 14
			K.cyl(m, 5, 0.6, CF(x * 9, 2.5, z), INK)
			local lamp = K.ball(m, 1.5, CF(x * 9, 5.6, z), theme.light, K.Neon)
			K.light(lamp, theme.light, 22, 0.9)
		end
	end
	-- a softer lawn: lighter patches, a ring path, tufts and boulders
	K.ring(m, 28, 20, 2.4, 0.24, CF(0, 0.06, 0), Color3.fromRGB(240, 236, 226))
	for i = 0, 6 do
		local a = i * 2.4 + 0.5
		K.cyl(
			m,
			0.12,
			9 + i % 3 * 4,
			CF(cos(a) * (R - 14), 0.05 + i * 0.004, sin(a) * (R - 14)),
			K.shade(theme.c1, i % 2 == 0 and 0.16 or -0.12),
			nil,
			{ CanCollide = false }
		)
	end
	for i = 0, 15 do
		local a, r = i * 2.399 + 0.3, 15 + (i * 7 % 11) / 11 * (R - 19)
		local x, z = cos(a) * r, sin(a) * r
		if math.abs(x) > 7 or z > 6 then
			for k = -1, 1 do
				K.wedge(
					m,
					V3(0.22, 1.1 + (i + k) % 3 * 0.35, 0.5),
					CF(x + k * 0.45, 0.6, z + k * k * 0.3) * ANG(0, a + k, 0) * ANG(-0.25, 0, 0),
					K.shade(theme.c2, i % 2 == 0 and -0.1 or 0.15),
					nil,
					{ CanCollide = false, CastShadow = false }
				)
			end
		end
	end
	for i = 0, 4 do
		local a = i * 1.26 + 0.9
		K.part(
			m,
			V3(3.4, 2.4, 2.8) * (0.7 + i % 2 * 0.4),
			CF(cos(a) * (R - 5), 0.6, sin(a) * (R - 5)) * ANG(0.3, i * 1.7, 0.2),
			K.shade(theme.rock, 0.2),
			K.Slate
		)
	end
	-- central dais with the collector
	K.prism(m, 8, 13, 0.8, CF(0, 0.4, 0), Color3.fromRGB(240, 236, 226))
	K.prism(m, 8, 9, 0.7, CF(0, 1.1, 0), K.shade(theme.c2, 0.2))
	K.cyl(m, 2.4, 5, CF(0, 2.6, 0), INK)
	K.ring(m, 2.6, 10, 0.5, 0.5, CF(0, 3.7, 0), theme.c2, K.Neon)
	local core = K.gem(m, 2.6, 2.6, 1.8, CF(0, 6.8, 0), theme.c2, K.Neon)
	core[1].Name = "CollectorCore"
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight =
		"Open Sanctuary", "Collector", 0, 14, false
	prompt:SetAttribute("Screen", "Sanctuary")
	local collector = K.part(m, V3(5, 5, 5), CF(0, 3, 0), INK, nil, { Transparency = 1, CanCollide = false, Name = "Collector" })
	prompt.Parent = collector
	-- pads: an inner ring of eight, then an outer ring
	local pads = Instance.new("Folder")
	pads.Name = "Pads"
	pads.Parent = m
	for i = 1, 22 do
		local inner = i <= 8
		local n, r = inner and 8 or 14, inner and 22 or 33
		local a = (inner and i - 1 or i - 9) / n * pi * 2 + pi / n
		if i <= openPads or i <= openPads + 2 then
			local open = i <= openPads
			local at = CF(sin(a) * r, 0, cos(a) * r)
			local group = K.model("Pad" .. i, pads)
			if open then
				K.prism(group, 6, 3.6, 0.9, at * CF(0, 0.45, 0), INK)
				K.prism(group, 6, 3, 0.4, at * CF(0, 1, 0), K.shade(theme.c2, 0.1))
				K.ring(group, 3.2, 12, 0.22, 0.3, at * CF(0, 1.05, 0), theme.c2, K.Neon)
			else
				K.prism(group, 6, 3, 0.3, at * CF(0, 0.2, 0), K.shade(theme.c1, -0.3))
			end
			local anchor = K.part(
				group,
				V3(1, 1, 1),
				at * CF(0, open and 4.8 or 1, 0),
				INK,
				nil,
				{ Transparency = 1, CanCollide = false, Name = "Anchor" }
			)
			group.PrimaryPart = anchor
			group:SetAttribute("Pad", i)
			group:SetAttribute("Open", open)
			K.tag(group, "SanctuaryPad")
		end
	end
	local spots, decor = Instance.new("Folder"), Instance.new("Folder")
	spots.Name, decor.Name = "DecorSpots", "Decor"
	spots.Parent, decor.Parent = m, m
	for i = 1, decorSlots do
		local a = (i - 0.5) / decorSlots * pi * 1.72 - pi * 0.86
		local spot = K.part(
			spots,
			V3(5, 0.2, 5),
			CF(sin(a) * (R - 8), 0.1, cos(a) * (R - 8)) * ANG(0, a, 0),
			K.shade(theme.c1, -0.15),
			nil,
			{ Shape = Enum.PartType.Block, CanCollide = false, Transparency = 0.4 }
		)
		spot:SetAttribute("Slot", i)
	end
	-- landscape that arrives with levels
	local function tree(x, z, h)
		K.cyl(m, h, 0.8, CF(x, h / 2, z), Color3.fromRGB(138, 106, 85))
		for k = 0, 2 do
			K.pyramid(m, 6 - k * 1.5, 4, CF(x, h * 0.55 + k * 2.4, z) * ANG(0, k * 0.5, 0), K.shade(theme.c1, -0.18 + k * 0.12))
		end
	end
	for i = 1, math.min(6, level + 1) do
		local a = i * 2.1 + 0.6
		tree(sin(a) * (R - 3.5), cos(a) * (R - 3.5), 4 + i % 3)
	end
	if level >= 3 then
		for i = 0, 5 do
			K.tag(
				K.part(
					m,
					V3(3.2, 3.2, 3.2),
					CF(-R - 4 - i * 0.3, 6 + i * 4, 10 - i * 5) * ANG(0.6, i, 0.6),
					theme.c2,
					K.Glass,
					{ Transparency = 0.25 }
				),
				"Bob",
				{ Speed = 0.7, Amp = 0.8 }
			)
		end
	end
	if level >= 5 then
		for i = 0, 15 do
			local a = i / 16 * pi * 2
			K.tag(
				K.part(
					m,
					V3(6, 1, 2),
					CF(cos(a) * (R + 10), 16, sin(a) * (R + 10)) * ANG(0, -a + pi / 2, 0),
					i % 4 == 0 and theme.c2 or INK,
					i % 4 == 0 and K.Neon or K.Metal
				),
				"Orbit",
				{ Speed = 0.06, Pivot = V3(0, 16, 0) }
			)
		end
	end
	if level >= 7 then
		for i = 0, 3 do
			local a = i / 4 * pi * 2 + 0.78
			K.gem(m, 5, 9, 4, CF(cos(a) * (R + 5), 14, sin(a) * (R + 5)), theme.c2, K.Glass, { Transparency = 0.2 })
		end
	end
	return m
end
return S
