--!nonstrict
--[[ Fifteen original capture rifles. Forward is -Z. Every rifle is a stack of recognisable parts: grip, stock, body,
	barrel, lens, core. Workshop levels change the silhouette (scope, coils, core glow, path fins). ]]
local Shared = script.Parent.Parent
local K = require(script.Parent.Kit)
local Weapons = require(Shared.Data.WeaponDatabase)
local Upgrades = require(Shared.Data.UpgradeDatabase)
local Items = require(Shared.Data.ShopDatabase)

local W = {}
local CF, ANG, V3 = CFrame.new, CFrame.Angles, Vector3.new
local rad, pi = math.rad, math.pi
local DARK = Color3.fromRGB(38, 40, 62)
local Z = ANG(rad(90), 0, 0) -- turns upright cylinders to point forward

local function base(m, c1, c2, len) -- shared grip + stock so that hands always fit
	K.part(m, V3(0.16, 0.5, 0.24), CF(0, -0.32, 0.5) * ANG(rad(-18), 0, 0), DARK)
	K.part(m, V3(0.05, 0.06, 0.3), CF(0, -0.24, 0.24), DARK)
	K.part(m, V3(0.18, 0.34, 0.18), CF(0, -0.24, -len * 0.42) * ANG(rad(12), 0, 0), DARK)
end
local function scope(m, y, z, len, d, c1, c2)
	K.cyl(m, len, d, CF(0, y, z) * Z, DARK, K.Metal)
	K.cyl(m, 0.08, d * 1.25, CF(0, y, z - len / 2) * Z, c1)
	K.cyl(m, 0.03, d * 0.95, CF(0, y, z - len / 2 - 0.05) * Z, c2, K.Neon)
	K.cyl(m, 0.08, d * 1.2, CF(0, y, z + len / 2) * Z, c1)
	K.part(m, V3(0.08, y * 0.7, 0.1), CF(0, y * 0.6, z), DARK)
end
local B = {}
function B.SparkScout(m, a, b)
	base(m, a, b, 1.4)
	K.part(m, V3(0.3, 0.34, 1.2), CF(0, 0, 0), a)
	K.wedge(m, V3(0.24, 0.42, 0.6), CF(0, -0.05, 0.88) * ANG(0, pi, 0), a)
	K.cyl(m, 1.3, 0.14, CF(0, 0.05, -1.2) * Z, DARK, K.Metal)
	K.ball(m, 0.26, CF(0, 0.05, -1.85), b, K.Neon)
	K.cyl(m, 0.34, 0.36, CF(0, 0, -0.35), b, K.Glass, { Transparency = 0.3 })
	K.ball(m, 0.24, CF(0, 0.05, -0.35), b, K.Neon)
	scope(m, 0.36, 0.05, 0.6, 0.2, a, b)
end
function B.BreezeHunter(m, a, b)
	base(m, a, b, 1.2)
	K.ellipsoid(m, V3(0.32, 0.36, 1.5), CF(0, 0, 0.1), a)
	for _, x in { -1, 1 } do
		K.wedge(m, V3(0.05, 0.42, 0.8), CF(x * 0.2, 0.16, 0.3) * ANG(0, pi, x * -0.5), b)
		K.wedge(m, V3(0.04, 0.26, 0.5), CF(x * 0.16, 0.1, -0.5) * ANG(0, pi, x * -0.7), b)
	end
	K.cyl(m, 1, 0.12, CF(0, 0.02, -1.05) * Z, DARK, K.Metal)
	for i = 0, 2 do
		K.cyl(m, 0.05, 0.3 - i * 0.05, CF(0, 0.02, -0.85 - i * 0.24) * Z, b, K.Neon)
	end
	scope(m, 0.32, 0, 0.5, 0.18, a, b)
end
function B.PrismRifle(m, a, b)
	base(m, a, b, 1.5)
	K.part(m, V3(0.26, 0.26, 1.5), CF(0, 0, 0.1) * ANG(0, 0, pi / 4), a)
	K.wedge(m, V3(0.2, 0.36, 0.6), CF(0, -0.05, 1) * ANG(0, pi, 0), b)
	K.wedge(m, V3(0.5, 0.42, 0.42), CF(0, 0.02, -0.8), b, K.Glass, { Transparency = 0.25 })
	K.wedge(m, V3(0.5, 0.42, 0.42), CF(0, 0.02, -1.22) * ANG(0, pi, 0), b, K.Glass, { Transparency = 0.25 })
	for i, c in
		{ Color3.fromRGB(255, 110, 130), Color3.fromRGB(255, 214, 102), Color3.fromRGB(110, 230, 170), Color3.fromRGB(110, 180, 255) }
	do
		K.part(m, V3(0.05, 0.05, 0.9), CF((i - 2.5) * 0.09, 0.02, -1.7), c, K.Neon)
	end
	scope(m, 0.38, 0.15, 0.7, 0.2, a, b)
end
function B.PulseRanger(m, a, b)
	base(m, a, b, 1.1)
	K.part(m, V3(0.42, 0.36, 1.1), CF(0, 0, 0.1), a)
	K.part(m, V3(0.36, 0.2, 0.5), CF(0, 0, 0.9), a)
	for i = 0, 2 do
		local r = ANG(0, 0, i / 3 * pi * 2)
		K.cyl(m, 0.9, 0.12, CF(0, 0.03, -0.9) * r * CF(0, 0.13, 0) * Z, DARK, K.Metal)
		K.ball(m, 0.15, CF(0, 0.03, -1.38) * r * CF(0, 0.13, 0), b, K.Neon)
	end
	for i = 0, 2 do
		K.part(m, V3(0.46, 0.06, 0.12), CF(0, 0.1, -0.25 + i * 0.26), b, K.Neon)
	end
	scope(m, 0.34, 0.15, 0.4, 0.2, a, b)
end
function B.CrystalWhisper(m, a, b)
	base(m, a, b, 1.7)
	K.part(m, V3(0.2, 0.28, 1.6), CF(0, 0, 0.1), a)
	K.wedge(m, V3(0.16, 0.4, 0.8), CF(0, -0.04, 1.2) * ANG(0, pi, 0), a)
	for i = 0, 4 do
		K.part(
			m,
			V3(0.2 - i * 0.02, 0.2 - i * 0.02, 0.62),
			CF(0, 0.02, -0.95 - i * 0.36) * ANG(0, 0, i * 0.5),
			i % 2 == 0 and b or a,
			K.Glass,
			{ Transparency = 0.2 }
		)
	end
	K.gem(m, 0.24, 0.5, 0.2, CF(0, 0.02, -2.55) * ANG(-pi / 2, 0, 0), b, K.Neon)
	for _, x in { -1, 1 } do
		K.gem(m, 0.16, 0.4, 0.15, CF(x * 0.2, 0.05, -0.45) * ANG(-0.9, 0, x * -0.5), b, K.Glass, { Transparency = 0.2 })
	end
	scope(m, 0.4, 0.2, 0.9, 0.2, a, b)
end
function B.GravityLance(m, a, b)
	base(m, a, b, 1.3)
	K.part(m, V3(0.36, 0.4, 1), CF(0, 0, 0.35), a)
	K.part(m, V3(0.28, 0.24, 0.4), CF(0, 0, 1), DARK)
	for _, x in { -1, 1 } do
		K.part(m, V3(0.12, 0.32, 2), CF(x * 0.24, 0.02, -1) * ANG(0, x * 0.05, 0), a)
		K.wedge(m, V3(0.1, 0.32, 0.5), CF(x * 0.19, 0.02, -2.2), b, K.Neon)
	end
	K.ball(m, 0.34, CF(0, 0.02, -1), b, K.Neon)
	K.ball(m, 0.52, CF(0, 0.02, -1), b, K.Glass, { Transparency = 0.6 })
	for i = 0, 1 do
		K.ball(m, 0.16, CF(0, 0.02, -0.55 - i * 0.9), b, K.Neon)
	end
	scope(m, 0.4, 0.3, 0.5, 0.24, a, b)
end
function B.EchoBreaker(m, a, b)
	base(m, a, b, 1.4)
	K.part(m, V3(0.32, 0.32, 1.3), CF(0, 0, 0.15), a)
	K.wedge(m, V3(0.28, 0.4, 0.5), CF(0, -0.04, 1.02) * ANG(0, pi, 0), a)
	K.cyl(m, 1.4, 0.1, CF(0, 0.02, -1.15) * Z, DARK, K.Metal)
	for i = 0, 4 do
		K.ring(
			m,
			0.13 + i * 0.05,
			8,
			0.05,
			0.06,
			CF(0, 0.02, -0.75 - i * 0.26) * Z,
			i % 2 == 0 and b or a,
			i % 2 == 0 and K.Neon or K.Smooth
		)
	end
	scope(m, 0.36, 0.2, 0.6, 0.2, a, b)
end
function B.AstralNeedle(m, a, b)
	base(m, a, b, 1.9)
	K.part(m, V3(0.16, 0.24, 1.9), CF(0, 0, 0.2), a)
	K.part(m, V3(0.12, 0.36, 0.12), CF(0, -0.08, 1.3), a)
	K.part(m, V3(0.12, 0.1, 0.8), CF(0, 0.08, 1.1), a)
	K.cyl(m, 2.6, 0.08, CF(0, 0.02, -2) * Z, b, K.Metal)
	K.cyl(m, 1.2, 0.16, CF(0, 0.02, -1.2) * Z, a)
	for i = 0, 3 do
		K.part(m, V3(0.14, 0.14, 0.14), CF(0, 0.02, -1.5 - i * 0.5) * ANG(pi / 4, 0, 0.615), b, K.Neon)
	end
	for _, x in { -1, 1 } do
		K.beam(m, V3(0, -0.05, -1.4), V3(x * 0.35, -0.5, -1.65), 0.04, a, K.Metal)
	end
	scope(m, 0.4, 0.1, 1.2, 0.22, a, b)
end
function B.RiftCatcher(m, a, b)
	base(m, a, b, 1.2)
	K.part(m, V3(0.34, 0.36, 1.1), CF(0, 0, 0.3), a)
	K.part(m, V3(0.24, 0.26, 0.5), CF(0, 0, 1), a)
	K.ring(m, 0.4, 10, 0.12, 0.14, CF(0, 0.05, -0.95) * Z, a)
	K.cyl(m, 0.04, 0.68, CF(0, 0.05, -0.95) * Z, b, K.Neon, { Transparency = 0.35 })
	for i = 0, 3 do
		local r = ANG(0, 0, i / 4 * pi * 2 + 0.78)
		K.beam(
			m,
			(CF(0, 0.05, -0.3) * r * CF(0, 0.12, 0)).Position,
			(CF(0, 0.05, -0.95) * r * CF(0, 0.38, 0)).Position,
			0.06,
			DARK,
			K.Metal
		)
	end
	K.ball(m, 0.2, CF(0, 0.05, -0.95), Color3.new(1, 1, 1), K.Neon)
	scope(m, 0.42, 0.35, 0.4, 0.2, a, b)
end
function B.HorizonSplitter(m, a, b)
	base(m, a, b, 1.6)
	K.part(m, V3(0.3, 0.2, 1.4), CF(0, 0.12, 0.1), a)
	K.part(m, V3(0.3, 0.2, 1.4), CF(0, -0.12, 0.1), b)
	K.wedge(m, V3(0.2, 0.36, 0.6), CF(0, 0, 1.1) * ANG(0, pi, 0), DARK)
	K.wedge(m, V3(0.5, 0.1, 1.9), CF(0, 0.12, -1.5), a)
	K.wedge(m, V3(0.5, 0.1, 1.9), CF(0, -0.12, -1.5) * ANG(0, 0, pi), b)
	K.part(m, V3(0.42, 0.05, 2), CF(0, 0, -1.4), Color3.fromRGB(255, 245, 215), K.Neon)
	scope(m, 0.4, 0.15, 0.8, 0.2, a, b)
end
function B.PhantomLens(m, a, b)
	base(m, a, b, 1.4)
	K.part(m, V3(0.24, 0.3, 1.5), CF(0, 0, 0.15), a)
	K.wedge(m, V3(0.18, 0.36, 0.6), CF(0, -0.03, 1.15) * ANG(0, pi, 0), a)
	for i = 0, 2 do
		K.ring(m, 0.32 - i * 0.07, 8, 0.05, 0.08, CF(0, 0.05, -0.85 - i * 0.42) * Z, i == 1 and b or a)
		K.cyl(m, 0.02, 0.58 - i * 0.14, CF(0, 0.05, -0.85 - i * 0.42) * Z, b, K.Glass, { Transparency = 0.55 })
	end
	K.cyl(m, 1.2, 0.08, CF(0, 0.05, -1.2) * Z, DARK, K.Metal)
	K.ball(m, 0.14, CF(0, 0.05, -1.85), b, K.Neon)
	scope(m, 0.44, 0.2, 0.7, 0.3, a, b)
end
function B.ChronoPiercer(m, a, b)
	base(m, a, b, 1.5)
	K.part(m, V3(0.28, 0.32, 1.3), CF(0, 0, 0.15), a, K.Wood)
	K.wedge(m, V3(0.24, 0.42, 0.7), CF(0, -0.05, 1.12) * ANG(0, pi, 0), a, K.Wood)
	K.cyl(m, 0.3, 0.46, CF(0, 0.05, -0.2) * ANG(0, 0, pi / 2), b, K.Metal)
	K.cyl(m, 0.34, 0.34, CF(0, 0.05, -0.2) * ANG(0, 0, pi / 2), Color3.fromRGB(255, 250, 235))
	for i = 0, 7 do
		K.part(m, V3(0.12, 0.1, 0.1), CF(0, 0.05, -0.2) * ANG(i / 8 * pi * 2, 0, 0) * CF(0, 0.27, 0), b, K.Metal)
	end
	K.cyl(m, 1.7, 0.12, CF(0, 0.05, -1.4) * Z, b, K.Metal)
	for i = 0, 2 do
		K.cyl(m, 0.08, 0.22, CF(0, 0.05, -1 - i * 0.5) * Z, a, K.Wood)
	end
	K.cyl(m, 0.06, 0.16, CF(0, 0.05, -2.28) * Z, Color3.fromRGB(255, 226, 150), K.Neon)
	scope(m, 0.42, 0.15, 0.7, 0.2, b, b)
end
function B.NovaHarvester(m, a, b)
	base(m, a, b, 1.2)
	K.part(m, V3(0.46, 0.46, 1.1), CF(0, 0, 0.3), a)
	K.part(m, V3(0.34, 0.3, 0.5), CF(0, 0, 1.05), DARK)
	K.cyl(m, 1, 0.5, CF(0, 0.04, -0.75) * Z, a)
	K.cyl(m, 0.12, 0.64, CF(0, 0.04, -1.2) * Z, b, K.Metal)
	K.cyl(m, 0.04, 0.44, CF(0, 0.04, -1.28) * Z, b, K.Neon)
	for i = 0, 5 do
		K.wedge(m, V3(0.08, 0.2, 0.7), CF(0, 0.04, -0.75) * ANG(0, 0, i / 6 * pi * 2) * CF(0, 0.32, 0), b)
	end
	for _, x in { -1, 1 } do
		K.ball(m, 0.26, CF(x * 0.3, 0.06, 0.3), b, K.Neon)
	end
	scope(m, 0.46, 0.4, 0.4, 0.24, a, b)
end
function B.DimensionWeaver(m, a, b)
	base(m, a, b, 1.7)
	K.part(m, V3(0.24, 0.32, 1.5), CF(0, 0, 0.2), a)
	K.wedge(m, V3(0.2, 0.44, 0.7), CF(0, -0.03, 1.25) * ANG(0, pi, 0), a)
	for i = 0, 6 do
		local r = ANG(0, 0, i * 0.8)
		for s = 0, 1 do
			K.part(
				m,
				V3(0.07, 0.07, 0.4),
				CF(0, 0.02, -0.75 - i * 0.27) * r * ANG(0, 0, s * pi) * CF(0, 0.18, 0) * ANG(0, 0.55, 0),
				s == 0 and b or Color3.fromRGB(255, 107, 180),
				K.Neon
			)
		end
	end
	K.cyl(m, 2, 0.08, CF(0, 0.02, -1.5) * Z, DARK, K.Metal)
	for i = 0, 2 do
		K.part(m, V3(0.26, 0.05, 0.05), CF(0, 0.06, -0.3 + i * 0.3), b, K.Neon)
	end
	scope(m, 0.42, 0.25, 0.9, 0.22, a, b)
end
function B.OriginResonator(m, a, b)
	base(m, a, b, 1.6)
	K.part(m, V3(0.26, 0.3, 1.5), CF(0, 0, 0.2), a)
	K.wedge(m, V3(0.2, 0.46, 0.8), CF(0, -0.02, 1.3) * ANG(0, pi, 0), a)
	K.part(m, V3(0.28, 0.05, 1.5), CF(0, 0.06, 0.2), b, K.Neon)
	K.gem(m, 0.34, 0.34, 0.34, CF(0, 0.04, -0.9), b, K.Neon)
	for i = 0, 2 do
		K.ring(m, 0.34 + i * 0.05, 8, 0.05, 0.07, CF(0, 0.04, -0.9) * ANG(i * 1.05, 0, i * 0.8), i == 1 and b or a, K.Metal)
	end
	for _, x in { -1, 1 } do
		K.wedge(m, V3(0.06, 0.24, 1.3), CF(x * 0.16, 0.04, -1.85), a)
		K.part(m, V3(0.03, 0.05, 1.2), CF(x * 0.2, 0.0, -1.8), b, K.Neon)
	end
	K.ball(m, 0.16, CF(0, 0.04, -2.45), Color3.new(1, 1, 1), K.Neon)
	scope(m, 0.46, 0.2, 0.9, 0.24, a, b)
end
W.builders = B

function W.build(id: string, skinId: string?, w: any?): any
	local g = Weapons.byId[id] or Weapons.list[1]
	local skin = skinId and Items.byId[skinId]
	local a, b = skin and skin.c1 or g.c1, skin and skin.c2 or g.c2
	local m = Instance.new("Model")
	m.Name = g.id
	local root = K.part(m, V3(0.1, 0.1, 0.1), CF(), a, nil, { Transparency = 1, Name = "Handle" })
	m.PrimaryPart = root
	B[g.id](m, a, b)
	-- visible workshop milestones
	local up = w and w.up or {}
	local total = 0
	for _, l in up do
		total += l
	end
	if (up.core or 0) >= 3 then K.ring(m, 0.3, 8, 0.05, 0.08, CF(0, 0, 0.35) * Z, b, K.Neon) end
	if (up.recharge or 0) >= 3 then
		for i = 0, 2 do
			K.part(m, V3(0.06, 0.16, 0.1), CF(0.24, 0, 0.1 + i * 0.18), b, K.Neon)
			K.part(m, V3(0.06, 0.16, 0.1), CF(-0.24, 0, 0.1 + i * 0.18), b, K.Neon)
		end
	end
	if (up.stability or 0) >= 3 then K.part(m, V3(0.5, 0.06, 0.18), CF(0, -0.24, -0.35), DARK, K.Metal) end
	if (up.scope or 0) >= 3 then
		K.cyl(m, 0.06, 0.38, CF(0, 0.42, -0.35) * Z, a)
		K.cyl(m, 0.03, 0.3, CF(0, 0.42, -0.4) * Z, b, K.Neon)
	end
	if total >= 15 then
		for _, x in { -1, 1 } do
			K.wedge(m, V3(0.04, 0.3, 0.7), CF(x * 0.26, 0.12, 0.55) * ANG(0, pi, x * -0.4), b, K.Neon)
		end
	end
	if w and w.path and (w.tier or 0) >= 1 then
		local c = Upgrades.pathById[w.path].color
		for i = 1, w.tier do
			K.part(m, V3(0.12, 0.12, 0.12), CF(0, 0.24, 0.25 + i * 0.18) * ANG(pi / 4, 0, 0.615), c, K.Neon)
		end
	end
	return m
end
return W
