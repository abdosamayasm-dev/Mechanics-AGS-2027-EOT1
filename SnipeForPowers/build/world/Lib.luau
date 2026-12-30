-- Shared world-building helpers. Loaded with K, CF, V3, ANG, C (hex colour), Dims in scope. Coordinates are local to a dimension.
local L = {}
local sin, cos, pi, rad = math.sin, math.cos, math.pi, math.rad
L.WHITE, L.INK, L.GOLD, L.CYAN = C("F6F3FF"), C("2B2D52"), C("FFD166"), C("4FD8E8")
local Z = ANG(rad(90), 0, 0)
L.Z = Z
local function noise(x: number, z: number, s: number): number -- smooth value noise, 0..1
	local function h(i, j)
		local n = sin(i * 127.1 + j * 311.7 + s * 74.7) * 43758.5453
		return n - math.floor(n)
	end
	local i, j = math.floor(x), math.floor(z)
	local u, v = x - i, z - j
	u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
	return (h(i, j) * (1 - u) + h(i + 1, j) * u) * (1 - v) + (h(i, j + 1) * (1 - u) + h(i + 1, j + 1) * u) * v
end
L.noise = noise
function L.smooth(a: number, b: number, x: number): number
	x = math.clamp((x - a) / (b - a), 0, 1)
	return x * x * (3 - 2 * x)
end
function L.segDist(px, pz, a, b): number
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local t = math.clamp(((px - a[1]) * dx + (pz - a[2]) * dz) / math.max(dx * dx + dz * dz, 1e-6), 0, 1)
	return math.sqrt((px - a[1] - dx * t) ^ 2 + (pz - a[2] - dz * t) ^ 2)
end

--[[ spec: R, seed, amp, hills = { {x, z, height, radius, flatTop} }, paths = { { {x,z}, ... } }, pathWidth,
	colors = { low, mid, high }, path, rock, rough, mat, dig = { {x,z,depth,radius} } ]]
function L.island(parent: any, sp: any): any
	local R, seed = sp.R, sp.seed
	local function height(x: number, z: number): number
		if sp.height then return sp.height(x, z) end
		local y = 3.2 + (noise(x / 46, z / 46, seed) - 0.4) * sp.amp + (noise(x / 21, z / 21, seed + 5) - 0.5) * sp.amp * 0.35
		-- the arrival terrace is always flat at y = 4.6
		local flat = 1 - math.max(L.smooth(50, 72, math.abs(x)), L.smooth(0, 26, 66 - z))
		for _, h in sp.hills or {} do
			local d = math.sqrt((x - h[1]) ^ 2 + (z - h[2]) ^ 2)
			local k = 1 - L.smooth(h[5] or h[4] * 0.35, h[4], d)
			y = y * (1 - k) + (math.max(y, 0) * 0.15 + h[3]) * k
		end
		y = y * (1 - flat) + 4.6 * flat
		return y
	end
	local rings = sp.rings
		or { { 0.1, 8 }, { 0.22, 14 }, { 0.34, 21 }, { 0.46, 28 }, { 0.58, 34 }, { 0.7, 40 }, { 0.81, 44 }, { 0.91, 46 }, { 1, 46 } }
	local function edge(a: number): number
		return R * (1 + (noise(cos(a) * 2.2 + 9, sin(a) * 2.2 + 9, seed + 2) - 0.5) * (sp.ragged or 0.16))
	end
	local verts, tris = {}, {}
	local prev: any = { V3(0, height(0, 0), 0) }
	for ri, r in rings do
		local cur = {}
		for i = 0, r[2] - 1 do
			local a = i / r[2] * pi * 2 + ri * 0.13
			local d = edge(a) * r[1] * (1 + (ri < #rings and (noise(i * 3.1, ri * 5.7, seed) - 0.5) * 0.07 or 0))
			local x, z = cos(a) * d, sin(a) * d
			table.insert(cur, V3(x, height(x, z) - (ri == #rings and 1.6 or 0), z))
		end
		table.insert(verts, cur)
		if #prev == 1 then
			for i = 1, #cur do
				table.insert(tris, { prev[1], cur[i], cur[i % #cur + 1] })
			end
		else -- zip two rings with different vertex counts
			local i, j, n, m = 0, 0, #prev, #cur
			local offP, offC = (ri - 1) * 0.13, ri * 0.13
			while i < n or j < m do
				local ap, ac = (i + 0.5) / n * pi * 2 + offP, (j + 0.5) / m * pi * 2 + offC
				local p, c = prev[i % n + 1], cur[j % m + 1]
				if j >= m or i < n and ap < ac then
					table.insert(tris, { p, c, prev[(i + 1) % n + 1] })
					i += 1
				else
					table.insert(tris, { p, c, cur[(j + 1) % m + 1] })
					j += 1
				end
			end
		end
		prev = cur
	end
	local g = K.model("Ground", parent)
	for ti, t in tris do
		local mid = (t[1] + t[2] + t[3]) / 3
		local normal = (t[2] - t[1]):Cross(t[3] - t[1])
		if normal.Magnitude > 0.01 then
			local up = math.abs(normal.Unit.Y)
			local onPath = false
			for _, path in sp.paths or {} do
				for i = 1, #path - 1 do
					if L.segDist(mid.X, mid.Z, path[i], path[i + 1]) < (sp.pathWidth or 8) then onPath = true end
				end
			end
			local k = math.clamp((mid.Y - 2) / (sp.top or 34), 0, 1)
			local col = k < 0.5 and sp.colors[1]:Lerp(sp.colors[2], k * 2) or sp.colors[2]:Lerp(sp.colors[3], k * 2 - 1)
			local n = noise(mid.X / 9, mid.Z / 9, seed + 8)
			col = K.shade(col, (n - 0.5) * 0.22)
			local mat = sp.mat or K.Smooth
			if onPath then col = col:Lerp(sp.path, 0.18) end
			if up < (sp.cliff or 0.72) then
				col, mat = K.shade(sp.rock, (n - 0.5) * 0.25), K.Slate
			end
			K.tri(g, t[1], t[2], t[3], 4, col, mat, { Name = "Ground" })
		end
	end
	-- rim and tapering heart
	local rim = prev
	local levels = sp.under or { { 0.95, -14, 23 }, { 0.72, -42, 23 }, { 0.38, -78, 23 } }
	local function lower(top: any, lv: any, depthScale: number): any
		local cur, step = {}, #top / lv[3]
		for i = 0, lv[3] - 1 do
			local a = i / lv[3] * pi * 2 + #rings * 0.13
			local d = edge(a) * lv[1] * (0.93 + noise(i * 1.7, lv[1] * 9, seed + 3) * 0.14)
			table.insert(cur, V3(cos(a) * d, lv[2] - noise(i * 2.3, lv[1] * 5, seed + 4) * 12, sin(a) * d))
		end
		for i = 0, lv[3] - 1 do
			local c1, c2 = cur[i + 1], cur[(i + 1) % lv[3] + 1]
			local from = math.floor(i * step)
			for k = 0, math.floor(step) - 1 do
				local t1, t2 = top[(from + k) % #top + 1], top[(from + k + 1) % #top + 1]
				K.tri(g, t1, t2, k == 0 and c1 or c2, 3, K.shade(sp.rock, (noise(i, lv[1] * 7, seed) - 0.6) * 0.4 - depthScale), K.Slate)
			end
			local t2 = top[(from + (step >= 2 and 1 or 0)) % #top + 1]
			if step < 2 then t2 = top[(from + 1) % #top + 1] end
			K.tri(g, t2, c1, c2, 3, K.shade(sp.rock, (noise(i + 9, lv[1] * 3, seed) - 0.6) * 0.4 - depthScale), K.Slate)
		end
		return cur
	end
	for i, lv in levels do
		rim = lower(rim, lv, i * 0.07)
	end
	local tip = V3(0, levels[#levels][2] - 48, 0)
	for i = 1, #rim do
		K.tri(g, rim[i], rim[i % #rim + 1], tip, 3, K.shade(sp.rock, -0.3), K.Slate)
	end
	-- exact surface lookup on the finished mesh
	local function ground(x: number, z: number): number
		for _, t in tris do
			local a, b, c = t[1], t[2], t[3]
			local d = (b.Z - c.Z) * (a.X - c.X) + (c.X - b.X) * (a.Z - c.Z)
			if math.abs(d) > 1e-6 then
				local u, v =
					((b.Z - c.Z) * (x - c.X) + (c.X - b.X) * (z - c.Z)) / d, ((c.Z - a.Z) * (x - c.X) + (a.X - c.X) * (z - c.Z)) / d
				if u >= -1e-3 and v >= -1e-3 and u + v <= 1.001 then return a.Y * u + b.Y * v + c.Y * (1 - u - v) end
			end
		end
		return 0
	end
	-- a laid path of uneven slabs follows the ground
	for pi_, path in sp.paths or {} do
		for i = 1, #path - 1 do
			local a, b = path[i], path[i + 1]
			local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
			local n = math.ceil(len / 6.2)
			for k = 0, n - 1 do
				local x1, z1 = a[1] + (b[1] - a[1]) * k / n, a[2] + (b[2] - a[2]) * k / n
				local x2, z2 = a[1] + (b[1] - a[1]) * (k + 1) / n, a[2] + (b[2] - a[2]) * (k + 1) / n
				local p, q = V3(x1, ground(x1, z1) + 0.12, z1), V3(x2, ground(x2, z2) + 0.12, z2)
				local v = noise(k * 1.7, i * 3.1 + pi_ * 7, seed)
				K.part(
					g,
					V3((sp.pathWidth or 8) * (0.85 + v * 0.35), 0.5, (q - p).Magnitude * 0.9),
					CFrame.lookAt((p + q) / 2, q) * ANG(0, (v - 0.5) * 0.16, 0),
					K.shade(sp.path, (v - 0.5) * 0.2),
					sp.pathMat or K.Smooth,
					{ CastShadow = false, Name = "Path" }
				)
			end
		end
	end
	return {
		ground = ground,
		edge = edge,
		at = function(x: number, z: number, lift: number?): any return CF(x, ground(x, z) + (lift or 0), z) end,
	}
end

-- deterministic scatter that keeps paths, the terrace and given spots clear
function L.scatter(land: any, sp: any, n: number, seed: number, avoid: { any }, fn: (number, number, number, number) -> ())
	local placed, tries = {}, 0
	while #placed < n and tries < n * 14 do
		tries += 1
		local a, r = noise(tries * 1.37, seed, 1) * pi * 4, math.sqrt(noise(tries * 2.11, seed, 2)) * 0.95
		local x, z = cos(a) * r * land.edge(a % (pi * 2)), sin(a) * r * land.edge(a % (pi * 2))
		local ok = not (math.abs(x) < 34 and z > 92)
		for _, path in sp.paths or {} do
			for i = 1, #path - 1 do
				if L.segDist(x, z, path[i], path[i + 1]) < (sp.pathWidth or 8) + 5 then ok = false end
			end
		end
		for _, v in avoid do
			if (x - v[1]) ^ 2 + (z - v[2]) ^ 2 < v[3] ^ 2 then ok = false end
		end
		for _, v in placed do
			if (x - v[1]) ^ 2 + (z - v[2]) ^ 2 < 90 then ok = false end
		end
		if ok then
			table.insert(placed, { x, z })
			fn(x, land.ground(x, z), z, #placed)
		end
	end
end

------------------------------------------------------------------ gameplay objects
function L.node(part: any, dim: string, kind: string, radius: number, extra: any?): any
	K.tag(part, "ShootNode", { Dim = dim, NodeKind = kind, HitRadius = radius })
	if extra then
		for k, v in extra do
			part:SetAttribute(k, v)
		end
	end
	return part
end
function L.secret(parent: any, id: string, pos: Vector3, radius: number, step: number?): any
	return K.tag(
		K.part(parent, V3(2, 2, 2), CF(pos), L.GOLD, nil, { Transparency = 1, CanCollide = false, CanQuery = false, Name = "Secret" }),
		"Secret",
		{ SecretId = id, Radius = radius, Step = step or 1 }
	)
end
function L.prompt(part: any, action: string, object: string, attrs: any, dist: number?): any
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText, p.HoldDuration, p.MaxActivationDistance, p.RequiresLineOfSight = action, object, 0, dist or 14, false
	for k, v in attrs do
		p:SetAttribute(k, v)
	end
	p.Parent = part
	return p
end
function L.platform(parent: any, size: Vector3, cf: CFrame, color: Color3, travel: Vector3, period: number, mat: any?): any
	local p = K.part(parent, size, cf, color, mat)
	p.Name = "MovingPlatform"
	return K.tag(p, "MovingPlatform", { Travel = travel, Period = period })
end
-- billboard-free sign text on a part face
function L.sign(part: any, text: string, face: any, color: Color3?, size: number?): any
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 24, 0, 260
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextColor3, t.TextScaled = UDim2.fromScale(1, 1), 1, text, color or L.WHITE, true
	t.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = size or 90
	c.Parent = t
	t.Parent = g
	g.Parent = part
	return g
end
function L.stairs(parent: any, a: Vector3, b: Vector3, width: number, color: Color3, mat: any?) -- walkable steps from a up to b
	local n = math.max(2, math.ceil(math.abs(b.Y - a.Y) / 1.4))
	local flat = V3(b.X - a.X, 0, b.Z - a.Z)
	local dir, run = flat.Unit, flat.Magnitude / n
	for i = 1, n do
		local top = a.Y + (b.Y - a.Y) * i / n
		local at = a + dir * run * (i - 0.5)
		K.part(
			parent,
			V3(width, 1.6, run + 0.6),
			CFrame.lookAt(V3(at.X, top - 0.8, at.Z), V3(at.X + dir.X, top - 0.8, at.Z + dir.Z)),
			i % 2 == 0 and color or K.shade(color, -0.08),
			mat
		)
	end
end
-- a sniping deck with rails on three sides; stairs arrive from `from` (ground point)
function L.perch(parent: any, land: any, x: number, z: number, y: number, r: number, from: any, c1: Color3, c2: Color3, mat: any?)
	local g = land.ground(x, z)
	K.prism(parent, 8, r, 1.4, CF(x, y - 0.7, z), c1, mat)
	K.ring(parent, r * 0.93, 8, 0.6, 0.5, CF(x, y + 0.2, z), c2, K.Neon, { CanCollide = false })
	for i = 0, 3 do
		local a = i * pi / 2 + pi / 4
		K.beam(
			parent,
			V3(x + cos(a) * r * 0.7, y - 1, z + sin(a) * r * 0.7),
			V3(x + cos(a) * r * 0.95, math.min(g, land.ground(x + cos(a) * r, z + sin(a) * r)) - 3, z + sin(a) * r * 0.95),
			1.3,
			K.shade(c1, -0.35),
			mat
		)
	end
	local d = V3(x - from[1], 0, z - from[2]).Unit
	local foot = V3(from[1], land.ground(from[1], from[2]) - 0.6, from[2])
	L.stairs(parent, foot, V3(x, y, z) - d * (r * 0.9), 7, c1, mat)
end
-- the way home: a ring gate beside every arrival terrace
function L.returnGate(parent: any, land: any, c1: Color3, c2: Color3)
	local y = land and land.ground(0, 152) or 4.6
	local cf = CF(0, y + 7, 152)
	K.ring(parent, 7.5, 12, 1.6, 1.8, cf * Z, c1)
	K.ring(parent, 6.7, 12, 0.4, 1, cf * Z, c2, K.Neon)
	local pane = K.cyl(parent, 0.3, 12.6, cf * Z, c2, K.Neon, { Transparency = 0.6, CanCollide = false })
	K.tag(pane, "Pulse", { Low = 0.45, High = 0.75, Speed = 1.4 })
	K.light(pane, c2, 26, 1)
	L.prompt(
		K.part(parent, V3(10, 8, 6), CF(0, y + 4, 150), c1, nil, { Transparency = 1, CanCollide = false, Name = "ReturnGate" }),
		"Travel",
		"Return to the Nexus",
		{ Gate = "Nexus" },
		13
	)
	K.prism(parent, 8, 9, 0.8, CF(0, y + 0.1, 150), K.shade(c1, 0.1))
	-- arrival disc
	K.ring(parent, 11, 16, 0.8, 0.3, CF(0, (land and land.ground(0, 138) or 4.6) + 0.1, 138), c2, K.Neon, { CanCollide = false })
end
function L.altar(parent: any, land: any, x: number, z: number, id: string, name: string, c1: Color3, c2: Color3)
	local y = land.ground(x, z)
	K.prism(parent, 8, 8, 1.6, CF(x, y + 0.2, z), c1)
	K.prism(parent, 8, 5.4, 1.2, CF(x, y + 1.4, z), K.shade(c1, 0.2))
	K.cyl(parent, 3, 2.2, CF(x, y + 3.4, z), c1)
	local orb = K.gem(parent, 2.4, 2.6, 1.6, CF(x, y + 7.6, z), c2, K.Neon)
	for _, p in orb do
		K.tag(p, "Bob", { Speed = 1.4, Amp = 0.5 })
	end
	K.light(orb[1], c2, 30, 1.4)
	L.prompt(
		K.part(parent, V3(8, 6, 8), CF(x, y + 4, z), c1, nil, { Transparency = 1, CanCollide = false, Name = "Altar" }),
		"Awaken",
		name,
		{ Encounter = id },
		15
	)
end
function L.rock(parent: any, cf: CFrame, s: number, color: Color3, mat: any?)
	K.part(parent, V3(s, s * 0.75, s * 0.9), cf * ANG(0.2, 0.4, 0.15), color, mat or K.Slate)
	K.part(
		parent,
		V3(s * 0.6, s * 0.5, s * 0.65),
		cf * CF(s * 0.5, -s * 0.12, s * 0.2) * ANG(0.1, 1, 0.3),
		K.shade(color, -0.12),
		mat or K.Slate
	)
end
function L.lamp(parent: any, cf: CFrame, h: number, c1: Color3, c2: Color3, lit: boolean?)
	K.part(parent, V3(1.6, 0.8, 1.6), cf * CF(0, 0.4, 0), c1)
	K.part(parent, V3(0.5, h, 0.5), cf * CF(0, h / 2, 0), c1)
	K.part(parent, V3(1.9, 0.4, 1.9), cf * CF(0, h + 2, 0), c1)
	local b = K.part(parent, V3(1.2, 1.6, 1.2), cf * CF(0, h + 1, 0), c2, K.Neon)
	if lit then K.light(b, c2, 20, 0.8) end
end
return L
