--!nonstrict
-- The four great entities, drawn around the same node positions the server uses for hits.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local K = require(Shared.Assets.Kit)
local Motion = require(Shared.Util.EncounterMotion)
local ShotMath = require(Shared.Util.ShotMath)
local Encounters = require(Shared.Data.EncounterDatabase)
local B = {}
local C: any
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local pi, sin, cos = math.pi, math.sin, math.cos
local defs: { [string]: any } = {}
for _, d in Encounters.list do
	defs[d.id] = d
end
B.state = nil :: any
local model: any, nodes: { any }, extra: { any }, energy = nil, {}, {}, 0
local GOLD, INK = Color3.fromHex("FFD166"), Color3.fromHex("20264E")
local function soft(p: any): any
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	return p
end
local function piece(make: () -> any, at: (number) -> CFrame) table.insert(extra, { p = soft(make()), at = at }) end
local BODY: { [string]: (any, any, Vector3) -> () } = {}
function BODY.ClockEater(m, d, c)
	for r = 0, 1 do
		for i = 0, 23 do
			piece(
				function() return K.part(m, V3(9.4 - r * 3.4, 3.4, 2.6), CF(), r == 0 and Color3.fromHex("8A5A3B") or d.color, K.Metal) end,
				function(t)
					local a = i / 24 * pi * 2 + t * (r == 0 and 0.12 or -0.2)
					local R = r == 0 and 42 or 25
					return CF(c + V3(cos(a) * R, sin(a) * R, -2)) * ANG(0, 0, a + pi / 2)
				end
			)
		end
	end
	for h = 0, 1 do
		piece(
			function() return K.part(m, V3(2, h == 0 and 20 or 30, 1), CF(), h == 0 and INK or Color3.fromHex("FF7A5C")) end,
			function(t) return CF(c) * ANG(0, 0, -t * (h == 0 and 0.15 or 0.9)) * CF(0, h == 0 and 9 or 14, -1 - h) end
		)
	end
	for s = -1, 1, 2 do
		piece(
			function() return K.ellipsoid(m, V3(7, 9, 3), CF(), GOLD, K.Neon) end,
			function(t) return CF(c + V3(s * 9, 7 + sin(t * 0.8) * 0.6, 1.5)) end
		)
		piece(
			function() return K.ellipsoid(m, V3(2.4, 6, 3.4), CF(), INK) end,
			function(t) return CF(c + V3(s * 9 + sin(t * 0.5) * 1.4, 7, 2.2)) end
		)
	end
	for i = 0, 6 do
		piece(function() return K.wedge(m, V3(1.4, 5, 4), CF(), Color3.fromHex("FFF3D8")) end, function(t)
			local a = pi + (i + 0.5) / 7 * pi
			return CF(c + V3(cos(a) * 15, sin(a) * 13 - 2 + sin(t * 3) * 1, 1)) * ANG(0, 0, a - pi / 2)
		end)
	end
end
function BODY.MirrorKing(m, d, c)
	for i = 0, 8 do
		piece(
			function()
				return K.part(
					m,
					V3(3, 26 + (i % 3) * 8, 1),
					CF(),
					i % 2 == 0 and d.color or Color3.fromHex("FFC9DD"),
					K.Glass,
					{ Transparency = 0.3, Reflectance = 0.25 }
				)
			end,
			function(t)
				local a = i / 9 * pi * 2 + t * 0.08
				return CF(c + V3(cos(a) * 72, sin(t * 0.4 + i) * 5, sin(a) * 34 - 20)) * ANG(0, -a, 0.12 * sin(i))
			end
		)
	end
end
function BODY.SleepingLeviathan(m, d, c)
	for i = 0, 27 do
		local w = 17 * sin(math.min(1, (i + 3) / 12) * pi / 2) * (1 - i / 34)
		local function at(t: number): Vector3 return Motion.position(d, c, 1 + i * 0.24, 1, t) end
		piece(
			function()
				return K.ellipsoid(
					m,
					V3(w, w * 0.86, 15),
					CF(),
					i % 4 == 0 and Color3.fromHex("8CF0E0") or i % 2 == 0 and Color3.fromHex("2B6FA8") or Color3.fromHex("3E8FC8")
				)
			end,
			function(t)
				local p = at(t)
				return CFrame.lookAt(p, at(t + 0.12) + V3(0.001, 0, 0))
			end
		)
		if i % 5 == 2 then
			for s = -1, 1, 2 do
				piece(
					function() return K.wedge(m, V3(1.2, 9, 14), CF(), Color3.fromHex("8CF0E0"), K.Glass, { Transparency = 0.25 }) end,
					function(t)
						local p = at(t)
						return CFrame.lookAt(p, at(t + 0.12) + V3(0.001, 0, 0))
							* CF(s * w * 0.6, 0, 2)
							* ANG(0, 0, s * (-1.3 + sin(t * 1.4 + i) * 0.35))
					end
				)
			end
		end
	end
	for s = -1, 1, 2 do
		piece(function() return K.ball(m, 3, CF(), GOLD, K.Neon) end, function(t)
			local p = Motion.position(d, c, 0.7, 1, t)
			return CFrame.lookAt(p, Motion.position(d, c, 0.7, 1, t + 0.12)) * CF(s * 5, 3, -5)
		end)
	end
end
function BODY.UnfinishedGod(m, d, c)
	for i = 0, 2 do
		for j = 0, 11 do
			piece(
				function()
					return K.part(
						m,
						V3(12 + i * 3, 2, 2.4),
						CF(),
						(i + j) % 3 == 0 and Color3.fromHex("C39BFF") or d.color,
						(i + j) % 3 == 0 and K.Neon or K.Smooth
					)
				end,
				function(t)
					local a = j / 12 * pi * 2 + t * (0.1 + i * 0.06) * (i % 2 == 0 and 1 or -1)
					return CF(c)
						* ANG(i * 0.9 + sin(t * 0.2) * 0.2, 0, i * 0.7)
						* CF(cos(a) * (24 + i * 9), 0, sin(a) * (24 + i * 9))
						* ANG(0, -a + pi / 2, 0)
				end
			)
		end
	end
	for s = -1, 1, 2 do
		piece(
			function() return K.ellipsoid(m, V3(9, 13, 4), CF(), INK) end,
			function(t) return CF(c + V3(s * 7, 3, 12)) * ANG(0, 0, s * 0.12) end
		)
		piece(
			function() return K.ball(m, 3, CF(), d.color, K.Neon) end,
			function(t) return CF(c + V3(s * 7 + sin(t * 0.6) * 1.2, 4, 14.4)) end
		)
	end
	piece(function() return K.ball(m, 26, CF(), Color3.fromHex("FFF9EC")) end, function() return CF(c) end)
	for i = 0, 9 do
		piece(
			function()
				return K.part(m, V3(5, 5, 5), CF(), i % 2 == 0 and Color3.fromHex("FFF9EC") or d.color, K.Glass, { Transparency = 0.35 })
			end,
			function(t)
				return CF(c + V3(sin(i * 2.2) * 46, cos(i * 3.1) * 26 + sin(t + i) * 3, cos(i * 1.7) * 26)) * ANG(t * 0.3 + i, t * 0.2, 0)
			end
		)
	end
end
local function clear()
	if model then model:Destroy() end
	model, nodes, extra = nil, {}, {}
end
local function build(st: any)
	clear()
	local d = defs[st.id]
	model = K.model("Encounter")
	BODY[st.id](model, d, st.center)
	for i = 1, Motion.nodeCount(d, st.phase) do
		local n: any =
			{ core = soft(K.ball(model, 7, CF(), GOLD, K.Neon)), shell = soft(K.ball(model, 13, CF(), d.color, Enum.Material.ForceField)) }
		if st.id == "MirrorKing" then
			n.pane = soft(K.part(model, V3(13, 24, 1), CF(), Color3.fromHex("D5F4FF"), K.Glass, { Transparency = 0.35, Reflectance = 0.3 }))
			n.crown = {}
			for k = -1, 1 do
				table.insert(n.crown, soft(K.wedge(model, V3(1, 5, 4), CF(), GOLD, K.Metal)))
			end
			n.beam = soft(K.cyl(model, 60, 3, CF(), Color3.fromHex("FFF6D8"), K.Neon, { Transparency = 0.4 }))
		end
		nodes[i] = n
	end
	model.Parent = workspace
end
-- nearest open or closed point along a ray, used to line up third-person shots
function B.along(origin: Vector3, dir: Vector3): number?
	local st = B.state
	if not st then return nil end
	local d, t, best = defs[st.id], workspace:GetServerTimeNow(), nil
	for i = 1, Motion.nodeCount(d, st.phase) do
		local a, m = ShotMath.approach(origin, dir, Motion.position(d, st.center, i, st.phase, t))
		if a > 0 and m < Motion.nodeRadius and (not best or a < best) then best = a end
	end
	return best
end
function B.info(): any
	local st = B.state
	if not st then return nil end
	local d = defs[st.id]
	return {
		def = d,
		phase = d.phases[st.phase],
		energy = st.energy,
		max = st.max,
		left = math.max(0, st.endsAt - workspace:GetServerTimeNow()),
		resist = st.resist,
	}
end
local function step()
	local st = B.state
	if not st or not model then return end
	local d, t = defs[st.id], workspace:GetServerTimeNow()
	for _, x in extra do
		x.p.CFrame = x.at(t)
	end
	for i, n in nodes do
		local p = Motion.position(d, st.center, i, st.phase, t)
		local open = Motion.open(d, i, st.phase, t, st.seq or 1)
		local k = open and 1 + 0.12 * sin(t * 8) or 0.6
		n.core.Size, n.core.CFrame = V3(7, 7, 7) * k, CF(p)
		n.shell.CFrame = CF(p)
		if n.open ~= open then
			n.open = open
			n.core.Color = open and GOLD or INK
			n.core.Material = open and K.Neon or K.Smooth
			n.shell.Transparency = open and 1 or 0
		end
		if n.pane then
			n.pane.CFrame = CF(p + V3(0, 0, -3))
			for j, w in n.crown do
				w.CFrame = CF(p + V3((j - 2) * 3.4, 14.5, -3)) * ANG(0, pi / 2, 0)
			end
			n.beam.CFrame = CF(p + V3(0, 44, -3)) * ANG(0, 0, pi / 2)
			n.beam.Transparency = (st.phase == 3 or open) and 0.4 or 1
		end
	end
end
B.step = step
function B.init(c: any)
	C = c
	c.Net.on("Encounter", function(st)
		local before = B.state
		if st.active then
			B.state = st
			if not before or before.id ~= st.id or before.phase ~= st.phase then
				build(st)
				if before then
					c.Toast.show(defs[st.id].phases[st.phase].tip, "event")
					c.Audio.play("bell")
				end
			end
		else
			B.state = nil
			if before and model then
				local at = before.center
				for i = 1, 5 do
					c.Fx.burst(at + V3(sin(i) * 22, cos(i * 2) * 16, 0), defs[before.id].color, 12, 40, 1.6, 1.4)
				end
				c.Fx.ring(at, defs[before.id].color, 5, 90, 1.4)
				if st.success then
					c.Audio.play("victory")
					c.Toast.show(defs[before.id].name .. " is calm again", "good")
				else
					c.Toast.show(defs[before.id].name .. " drifted back to sleep", "info")
				end
			end
			clear()
		end
		c.Hud.event()
		if c.App.openId == "Events" then c.App.refresh() end
	end)
	RunService.RenderStepped:Connect(step)
end
return B
