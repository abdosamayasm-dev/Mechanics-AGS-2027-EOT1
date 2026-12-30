--!nonstrict
-- Original stylised NPCs and arena echo fighters. Feet at y = 0, facing -Z.
local K = require(script.Parent.Kit)
local C = {}
local CF, ANG, V3 = CFrame.new, CFrame.Angles, Vector3.new
local pi = math.pi
local INK = Color3.fromRGB(30, 28, 54)
local SKIN = { Color3.fromRGB(236, 188, 150), Color3.fromRGB(180, 126, 92), Color3.fromRGB(122, 82, 60), Color3.fromRGB(250, 214, 184) }

local function face(m, y, z, s)
	for _, x in { -0.28, 0.28 } do
		K.ellipsoid(m, V3(0.22, 0.32, 0.12) * s, CF(x * s, y, z), INK)
		K.ball(m, 0.08 * s, CF(x * s + 0.05 * s, y + 0.08 * s, z - 0.07 * s), Color3.new(1, 1, 1), K.Neon)
	end
	K.part(m, V3(0.26, 0.05, 0.06) * s, CF(0, y - 0.3 * s, z), INK)
end
local function humanoid(m, c1, c2, skin, h)
	h = h or 1
	for _, x in { -0.42, 0.42 } do
		K.part(m, V3(0.55, 1.5, 0.6) * h, CF(x * h, 0.85 * h, 0), INK)
		K.ellipsoid(m, V3(0.66, 0.42, 1) * h, CF(x * h, 0.2 * h, -0.14 * h), K.shade(c1, -0.35))
	end
	K.part(m, V3(1.5, 1.5, 0.9) * h, CF(0, 2.35 * h, 0), c1)
	K.ellipsoid(m, V3(1.8, 0.8, 1.15) * h, CF(0, 3.05 * h, 0), c1)
	K.part(m, V3(1.56, 0.2, 0.96) * h, CF(0, 1.75 * h, 0), c2)
	for _, x in { -1, 1 } do
		K.part(m, V3(0.42, 1.35, 0.46) * h, CF(x * 1.05 * h, 2.4 * h, -0.05) * ANG(0, 0, x * 0.16), c1)
		K.ball(m, 0.46 * h, CF(x * 1.17 * h, 1.62 * h, -0.05), skin)
	end
	K.ellipsoid(m, V3(1.55, 1.5, 1.4) * h, CF(0, 4.1 * h, 0), skin)
	face(m, 4.12 * h, -0.67 * h, h)
end
local SHAPE = {}
function SHAPE.scholar(m, c1, c2, i)
	humanoid(m, c1, c2, SKIN[i % 4 + 1])
	K.ellipsoid(m, V3(1.75, 1.2, 1.6), CF(0, 4.45, 0.16), c2)
	K.ball(m, 0.8, CF(0, 5.2, 0.3), c2)
	for _, x in { -0.28, 0.28 } do
		K.ring(m, 0.2, 8, 0.05, 0.05, CF(x, 4.12, -0.76) * ANG(pi / 2, 0, 0), Color3.fromRGB(255, 209, 102), K.Metal)
	end
	K.wedge(m, V3(1.9, 1.6, 0.6), CF(0, 1.3, 0.35), c1)
	K.part(m, V3(0.7, 0.9, 0.14), CF(-1.1, 2, -0.55) * ANG(0.4, 0.3, 0), Color3.fromRGB(255, 248, 230))
end
function SHAPE.engineer(m, c1, c2, i)
	humanoid(m, c2, c1, SKIN[i % 4 + 1], 1.05)
	K.ellipsoid(m, V3(1.7, 0.9, 1.55), CF(0, 4.75, 0.05), c1)
	K.part(m, V3(1.5, 0.12, 0.7), CF(0, 4.62, -0.85), c1)
	for _, x in { -0.3, 0.3 } do
		K.cyl(m, 0.2, 0.46, CF(x, 4.85, -0.72) * ANG(pi / 2, 0, 0), K.shade(c1, -0.4), K.Metal)
		K.cyl(m, 0.05, 0.34, CF(x, 4.85, -0.84) * ANG(pi / 2, 0, 0), Color3.fromRGB(127, 217, 255), K.Neon)
	end
	K.beam(m, V3(1.25, 1.2, -0.3), V3(1.25, 2.6, -0.3), 0.18, Color3.fromRGB(170, 178, 200), K.Metal)
	K.part(m, V3(0.5, 0.36, 0.2), CF(1.25, 2.75, -0.3), Color3.fromRGB(170, 178, 200), K.Metal)
end
function SHAPE.explorer(m, c1, c2, i)
	humanoid(m, c1, c2, SKIN[i % 4 + 1])
	K.cyl(m, 0.14, 2.5, CF(0, 4.75, 0), K.shade(c1, -0.3))
	K.cyl(m, 0.7, 1.45, CF(0, 5.1, 0), K.shade(c1, -0.3))
	K.cyl(m, 0.16, 1.5, CF(0, 4.9, 0), c2)
	K.part(m, V3(1.2, 1.4, 0.7), CF(0, 2.6, 0.75), K.shade(c2, -0.2))
	K.cyl(m, 1.4, 0.36, CF(0, 3.45, 0.75) * ANG(0, 0, pi / 2), c2)
	K.wedge(m, V3(1.7, 0.6, 0.5), CF(0, 3.2, -0.45), c2)
end
function SHAPE.kid(m, c1, c2, i)
	humanoid(m, c1, c2, SKIN[i % 4 + 1], 0.74)
	for k = 0, 4 do
		K.wedge(m, V3(0.36, 0.6, 0.4), CF((k - 2) * 0.24, 3.55, 0.05) * ANG(-0.3, 0, (k - 2) * -0.25), Color3.fromRGB(120, 72, 48))
	end
	K.part(m, V3(0.16, 0.2, 1.3), CF(0.9, 1.6, -0.5), c2)
	K.ball(m, 0.24, CF(0.9, 1.6, -1.2), Color3.fromRGB(79, 216, 232), K.Neon)
end
function SHAPE.archivist(m, c1, c2, i)
	K.ellipsoid(m, V3(2.4, 1, 2.2), CF(0, 0.5, 0), c1)
	for k = 0, 3 do
		K.cyl(m, 1.1, 2.1 - k * 0.24, CF(0, 0.9 + k * 0.8, 0), k % 2 == 0 and c1 or K.shade(c1, -0.12))
	end
	K.ellipsoid(m, V3(1.9, 2.1, 1.7), CF(0, 4.6, 0.12), c1)
	K.ellipsoid(m, V3(1.35, 1.5, 1.1), CF(0, 4.5, -0.3), INK)
	for _, x in { -0.26, 0.26 } do
		K.ellipsoid(m, V3(0.24, 0.14, 0.1), CF(x, 4.6, -0.84), c2, K.Neon)
	end
	for k = 0, 2 do
		K.tag(
			K.part(m, V3(0.8, 0.12, 1), CF(math.cos(k * 2.1) * 2.1, 3 + k * 0.5, math.sin(k * 2.1) * 2.1) * ANG(0.2, k, 0.1), c2),
			"Bob",
			{ Speed = 1 + k * 0.2, Amp = 0.3 }
		)
	end
end
function SHAPE.robot(m, c1, c2)
	K.tag(K.ball(m, 2.1, CF(0, 3.4, 0), c2), "Bob", { Speed = 1.6, Amp = 0.25 })
	K.tag(K.ellipsoid(m, V3(1.5, 0.95, 0.6), CF(0, 3.5, -0.8), INK), "Bob", { Speed = 1.6, Amp = 0.25 })
	for _, x in { -0.32, 0.32 } do
		K.tag(K.ellipsoid(m, V3(0.28, 0.4, 0.14), CF(x, 3.52, -1.08), c1, K.Neon), "Bob", { Speed = 1.6, Amp = 0.25 })
	end
	for k = 0, 9 do
		K.tag(
			K.part(
				m,
				V3(0.8, 0.14, 0.2),
				CF(0, 3.3, 0) * ANG(0.35, k / 10 * pi * 2, 0) * CF(0, 0, 1.6),
				k % 5 == 0 and c1 or K.shade(c1, 0.4),
				k % 5 == 0 and K.Neon or K.Smooth
			),
			"Orbit",
			{ Speed = 0.7, Pivot = V3(0, 0.8, 0) }
		)
	end
	K.tag(K.beam(m, V3(0, 4.4, 0), V3(0.2, 5, 0), 0.08, INK), "Bob", { Speed = 1.6, Amp = 0.25 })
	K.tag(K.ball(m, 0.3, CF(0.2, 5.1, 0), c1, K.Neon), "Bob", { Speed = 1.6, Amp = 0.25 })
end
function SHAPE.sleeper(m, c1, c2, i)
	K.ellipsoid(m, V3(3.8, 1.1, 2.6), CF(0, 1.9, 0), Color3.fromRGB(240, 236, 255))
	K.ellipsoid(m, V3(2, 1, 1.8), CF(-1.3, 2.1, 0.2), Color3.fromRGB(240, 236, 255))
	K.ellipsoid(m, V3(1.8, 0.9, 1.6), CF(1.4, 2, -0.2), Color3.fromRGB(240, 236, 255))
	K.ellipsoid(m, V3(1.6, 1.7, 1.3), CF(0, 3, 0), c1)
	K.ellipsoid(m, V3(1.4, 1.35, 1.3), CF(0, 4.3, 0), SKIN[i % 4 + 1])
	for _, x in { -0.26, 0.26 } do
		K.part(m, V3(0.3, 0.06, 0.06), CF(x, 4.3, -0.65) * ANG(0, 0, x * 0.5), INK)
	end
	K.wedge(m, V3(1.2, 1.5, 1.2), CF(0.1, 5.2, 0.25), c2)
	K.ball(m, 0.4, CF(0.1, 5.9, 0.85), c1, K.Neon)
	K.cyl(m, 0.3, 1.6, CF(0, 4.75, 0), Color3.new(1, 1, 1))
end
function SHAPE.keeper(m, c1, c2, i)
	humanoid(m, c1, c2, SKIN[i % 4 + 1])
	K.ellipsoid(m, V3(1.8, 1.3, 1.7), CF(0, 4.4, 0.18), c2)
	for _, x in { -0.95, 0.95 } do
		K.ball(m, 0.7, CF(x, 4.4, 0.2), c2)
	end
	K.part(m, V3(1.1, 1.5, 0.1), CF(0, 1.95, -0.5), Color3.fromRGB(255, 248, 235))
	K.part(m, V3(0.5, 0.3, 0.12), CF(0, 2.75, -0.5), c2, K.Neon)
end
function C.npc(def, index)
	local m = K.model(def.id)
	local root = K.part(m, V3(3, 5, 2), CF(0, 2.5, 0), def.c1, nil, { Transparency = 1, CanCollide = false, Name = "Root" })
	m.PrimaryPart = root
	SHAPE[def.shape](m, def.c1, def.c2, index)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p ~= root then
			p.CanCollide = false
			p.CanTouch = false
			p.CastShadow = p.Size.Magnitude > 1.5
		end
	end
	return m
end
-- a hovering hooded echo, physically simulated through AlignPosition so it glides smoothly for every client
function C.echoFighter(c1, c2)
	local m = K.model("Echo")
	local root = K.part(m, V3(2, 4, 2), CF(0, 0, 0), c1, nil, { Transparency = 1, CanCollide = false, Name = "HumanoidRootPart" })
	m.PrimaryPart = root
	K.ellipsoid(m, V3(1.9, 2.6, 1.5), CF(0, -0.2, 0), c1)
	K.ellipsoid(m, V3(2.3, 0.9, 1.9), CF(0, -1.4, 0), K.shade(c1, -0.3), nil, { Transparency = 0.3 })
	K.ellipsoid(m, V3(1.7, 1.7, 1.6), CF(0, 1.5, 0.05), c1)
	K.ellipsoid(m, V3(1.15, 1.15, 0.9), CF(0, 1.45, -0.42), INK)
	for _, x in { -0.24, 0.24 } do
		K.ellipsoid(m, V3(0.24, 0.36, 0.12), CF(x, 1.5, -0.86), c2, K.Neon)
	end
	for _, x in { -1, 1 } do
		K.ball(m, 0.6, CF(x * 1.4, 0.2, -0.5), c2, K.Neon)
		K.wedge(m, V3(0.3, 0.9, 0.6), CF(x * 0.55, 2.5, 0.1) * ANG(-0.4, 0, -x * 0.3), c2)
	end
	for i = 0, 2 do
		K.ellipsoid(
			m,
			V3(0.8 - i * 0.2, 0.5, 0.7 - i * 0.18),
			CF(math.sin(i) * 0.3, -2 - i * 0.42, i * 0.2),
			c2,
			K.Neon,
			{ Transparency = 0.3 + i * 0.2 }
		)
	end
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, p ~= root
			if p ~= root then
				local w = Instance.new("Weld")
				w.Part0, w.Part1, w.C0 = root, p, root.CFrame:ToObjectSpace(p.CFrame)
				w.Parent = p
			end
			p.Anchored = false
		end
	end
	local at = Instance.new("Attachment")
	at.Parent = root
	local ap, ao = Instance.new("AlignPosition"), Instance.new("AlignOrientation")
	ap.Name, ap.Mode, ap.Attachment0, ap.MaxForce, ap.Responsiveness = "Follow", Enum.PositionAlignmentMode.OneAttachment, at, 1e8, 30
	ao.Name, ao.Mode, ao.Attachment0, ao.MaxTorque, ao.Responsiveness = "Face", Enum.OrientationAlignmentMode.OneAttachment, at, 1e8, 20
	ap.Parent, ao.Parent = root, root
	K.light(root, c2, 14, 1)
	return m
end
return C
