--!nonstrict
--[[ Draws living powers. Positions come from the shared Motion function of server time, so nothing is streamed per frame.
	Far powers update less often and lose their small overlays. ]]
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Motion = require(Shared.Util.Motion)
local ShotMath = require(Shared.Util.ShotMath)
local Rules = require(Shared.Config.CaptureRules)
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local PowerModels = require(Shared.Assets.PowerModels)
local K = require(Shared.Assets.Kit)
local R = {}
local C: any
local T: any
local ents: { [string]: any } = {}
R.ents = ents
R.revealUntil = 0
local folder: any
local V3, CF = Vector3.new, CFrame.new
local GOLD = Color3.fromHex("FFD166")
local frame = 0
local function now(): number return workspace:GetServerTimeNow() end
R.now = now
local function ghost(parent: any, make: () -> any): any
	local p = make()
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	return p
end
local function overlays(x: any)
	local e, m, s = x.e, x.view.model, x.e.size
	local cap = e.capture
	local o: any = {}
	local function ball(d, c, mat, tr)
		return ghost(m, function() return K.ball(m, d, CF(), c, mat, { Transparency = tr or 0 }) end)
	end
	local function disc(d, h, c, mat, tr)
		return ghost(m, function() return K.cyl(m, h, d, CF(), c, mat, { Transparency = tr or 0 }) end)
	end
	if cap == "weakpoint" then
		o.weak = { ball(s * 0.55, GOLD, K.Neon), ball(s * 0.9, GOLD, K.Glass, 0.6) }
	elseif cap == "coop" then
		o.cores = { ball(s * 0.7, T.cyan, K.Neon), ball(s * 0.7, T.cyan, K.Neon) }
	elseif cap == "shield" then
		o.shell = ball(s * 2.7, T.cyan, Enum.Material.ForceField)
	elseif cap == "rhythm" then
		o.pulse = disc(s * 3, 0.15, GOLD, K.Neon, 0.5)
	elseif cap == "frequency" then
		o.halo = disc(s * 3.1, 0.16, T.freq[e.freq], K.Neon, 0.45)
		o.pips = {}
		for i = 1, e.freq do
			o.pips[i] = ball(s * 0.3, T.freq[e.freq], K.Neon)
		end
	elseif cap == "mirror" then
		o.panes = {}
		for i = 1, 3 do
			o.panes[i] = ghost(
				m,
				function()
					return K.part(
						m,
						V3(s * 1.1, s * 1.7, 0.12),
						CF(),
						Color3.fromHex("D5F4FF"),
						K.Glass,
						{ Transparency = 0.45, Reflectance = 0.3 }
					)
				end
			)
		end
	elseif cap == "charge" then
		o.blocks = {}
		for i = 1, 4 do
			o.blocks[i] = ghost(m, function() return K.part(m, V3(s * 0.4, s * 0.4, s * 0.4), CF(), Color3.fromHex("3A3F66"), K.Metal) end)
		end
	elseif cap == "quiet" then
		o.waves = { disc(s, 0.1, T.soft, K.Neon, 0.7), disc(s, 0.1, T.soft, K.Neon, 0.7) }
	elseif cap == "illusion" then
		o.light = ghost(m, function() return K.cyl(m, 16, s * 0.35, CF(), Color3.fromHex("FFF6D8"), K.Neon, { Transparency = 0.45 }) end)
		o.decoys = {}
		for i = 1, Rules.illusion.decoys do
			local v = PowerModels.build(e.power, e.variant, { scale = e.size, aura = false, light = false })
			v.model.Parent = folder
			o.decoys[i] = v
		end
	end
	x.o = o
end
local function bar(x: any): any
	if x.bar then return x.bar end
	local g = Instance.new("BillboardGui")
	g.Size, g.StudsOffsetWorldSpace, g.AlwaysOnTop, g.LightInfluence, g.MaxDistance =
		UDim2.fromOffset(96, 12), V3(0, x.e.size * 1.9, 0), true, 0, 420
	local back = C.U.box(g, { color = T.ink, corner = 6, alpha = 0.2 })
	x.fill = C.U.box(back, { size = UDim2.fromScale(0, 1), color = T.cyan, corner = 6 })
	g.Adornee, g.Parent = x.view.model.PrimaryPart, x.view.model
	x.bar = g
	return g
end
local function build(e: any)
	if ents[e.uid] then R.drop(e.uid) end
	local view = PowerModels.build(e.power, e.variant, { scale = e.size })
	local x: any = { e = e, view = view, shown = false, phase = math.random(0, 7), born = os.clock() }
	ents[e.uid] = x
	overlays(x)
end
function R.drop(uid: string)
	local x = ents[uid]
	if not x then return end
	ents[uid] = nil
	x.view.model:Destroy()
	if x.o.decoys then
		for _, d in x.o.decoys do
			d.model:Destroy()
		end
	end
end
local function fade(x: any, a: number)
	if x.alpha == a then return end
	x.alpha = a
	for _, n in x.view.nodes do
		n.part.LocalTransparencyModifier = a
	end
end
function R.hidden(x: any): boolean
	if x.e.capture ~= "glimmer" then return false end
	local st = C.State.stats()
	return not (C.Hunt.scoped or st.reveal or st.sight or R.revealUntil > os.clock())
end
-- a list of live powers near a ray: used for aim assist, the info card and shot prediction
function R.focus(origin: Vector3, dir: Vector3, maxAngle: number): (any?, number, number)
	local t, best, score, dist = now(), nil, maxAngle, 0
	for _, x in ents do
		if not x.leave and not R.hidden(x) then
			local along, miss = ShotMath.approach(origin, dir, x.pos or Motion.position(x.e, t))
			if along > 3 and along < 520 then
				local a = math.atan2(math.max(0, miss - x.e.size), along)
				if a < score then
					best, score, dist = x, a, along
				end
			end
		end
	end
	return best, dist, score
end
function R.positionOf(uid: string): Vector3?
	local x = ents[uid]
	return x and x.pos
end

local parts: { any }, cfs: { CFrame } = {}, {}
local function put(p: any, cf: CFrame)
	table.insert(parts, p)
	table.insert(cfs, cf)
end
local FLAT = CFrame.Angles(0, 0, math.rad(90))
local function drawOverlay(x: any, pos: Vector3, t: number, near: boolean)
	local e, o, s = x.e, x.o, x.e.size
	if o.weak then
		local w = Motion.weakPoint(e, t)
		put(o.weak[1], CF(w))
		put(o.weak[2], CF(w))
	elseif o.cores then
		for i = 1, 2 do
			put(o.cores[i], CF(Motion.weakPoint(e, t, i)))
			local lit = (e.core or 1) == i
			if o.lit ~= e.core then
				o.cores[i].Color, o.cores[i].Material = lit and GOLD or T.muted, lit and K.Neon or K.Glass
			end
		end
		o.lit = e.core
	elseif o.shell then
		local open = Motion.window(e, Rules.shield, t) or Motion.has(e, "flat", t) ~= nil
		put(o.shell, CF(pos))
		if o.open ~= open then
			o.open = open
			o.shell.Transparency = open and 1 or 0
		end
	elseif o.pulse then
		local open, f = Motion.window(e, Rules.rhythm, t)
		if o.open ~= open then
			o.open = open
			o.pulse.Color, o.pulse.Transparency = open and GOLD or T.muted, open and 0.15 or 0.7
		end
		put(o.pulse, CF(pos) * CFrame.Angles(0.5 * math.sin(f * 6.28), 0, 0) * FLAT)
	elseif o.halo then
		put(o.halo, CF(pos) * CFrame.Angles(0.35, t * 0.6, 0) * FLAT)
		for i, p in o.pips do
			put(p, CF(pos + V3((i - (#o.pips + 1) / 2) * s * 0.45, s * 1.75, 0)))
		end
	elseif o.panes then
		for i, p in o.panes do
			local a = t * 0.8 + i * 2.094
			put(p, CF(pos) * CFrame.Angles(0, a, 0) * CF(0, 0, s * 1.5))
		end
	elseif o.blocks then
		for i, p in o.blocks do
			local a = t * 0.5 + i * 1.571
			put(
				p,
				CF(pos + V3(math.cos(a) * s * 1.35, math.sin(i * 2 + t * 0.4) * s * 0.4, math.sin(a) * s * 1.35)) * CFrame.Angles(a, a, 0)
			)
		end
	elseif o.waves and near then
		for i, p in o.waves do
			local f = (t * 0.5 + i * 0.5) % 1
			p.Size = V3(0.1, s * (1.6 + f * 4), s * (1.6 + f * 4))
			p.Transparency = 0.6 + f * 0.4
			put(p, CF(pos - V3(0, s * 0.6, 0)) * FLAT)
		end
	elseif o.decoys then
		put(o.light, CF(pos - V3(0, 8 + s, 0)) * FLAT)
	end
end
function R.step(dt: number)
	local cam = workspace.CurrentCamera
	if not cam then return end
	frame += 1
	local eye, t = cam.CFrame.Position, now()
	table.clear(parts)
	table.clear(cfs)
	local q = C.State.data and C.State.setting("Quality", 2) or 2
	local reach = q >= 3 and 620 or q >= 2 and 480 or 330
	for uid, x in ents do
		local e = x.e
		local pos = Motion.position(e, t)
		if x.leave then
			local f = (os.clock() - x.leave.t0) / x.leave.dur
			if f >= 1 then
				R.drop(uid)
				continue
			end
			if x.leave.kind == "captured" then
				local to = x.leave.target and x.leave.target() or x.leave.from
				pos = x.leave.from:Lerp(to, f * f) + V3(math.sin(f * 14) * 4 * (1 - f), math.cos(f * 14) * 4 * (1 - f), 0)
			else
				pos = x.leave.from + V3(0, f * f * 30, 0)
			end
			fade(x, math.clamp(f * 1.1, 0, 1))
		elseif Motion.has(e, "flat", t) and e.mods then
			x.flat = true
		end
		x.pos = pos
		local d = (pos - eye).Magnitude
		local show = d < reach and not R.hidden(x)
		if show ~= x.shown then
			x.shown = show
			x.view.model.Parent = show and folder or nil
			if x.o.decoys then
				for _, v in x.o.decoys do
					v.model.Parent = show and folder or nil
				end
			end
		end
		if show then
			local every = d < 130 and 1 or d < 280 and 2 or 4
			if q < 2 then
				every *= 2
			end
			if (frame + x.phase) % every == 0 or x.leave then
				local yaw = math.atan2(eye.X - pos.X, eye.Z - pos.Z) + math.pi
				local root = CF(pos) * CFrame.Angles(0, yaw + math.sin(t * 0.7 + e.seed) * 0.35, 0)
				local born = math.min(1, (os.clock() - x.born) / 0.5)
				if born < 1 then
					root *= CFrame.Angles(0, (1 - born) * 5, 0)
				end
				PowerModels.pose(x.view, root, t - e.t0, parts, cfs)
				drawOverlay(x, pos, t, d < 160)
				if x.o.decoys then
					for i, v in x.o.decoys do
						local p = Motion.position(e, t, i)
						PowerModels.pose(
							v,
							CF(p) * CFrame.Angles(0, math.atan2(eye.X - p.X, eye.Z - p.Z) + math.pi, 0),
							t - e.t0,
							parts,
							cfs
						)
					end
				end
			end
			if e.capture == "phase" and not x.leave then
				local solid = Motion.window(e, Rules.phase, t) or (C.World.phaseUntil or 0) > t
				fade(x, solid and 0 or 0.8)
			end
			if e.energy > 0 then
				bar(x).Enabled = true
				local want = math.clamp(e.energy / e.max, 0, 1)
				x.drawn = (x.drawn or 0) + (want - (x.drawn or 0)) * math.min(1, dt * 12)
				x.fill.Size = UDim2.fromScale(x.drawn, 1)
			elseif x.bar then
				x.bar.Enabled = false
			end
		end
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged) end
end
function R.init(c: any)
	C, T = c, c.U.T
	folder = Instance.new("Folder")
	folder.Name = "ClientPowers"
	folder.Parent = workspace
	R.folder = folder
	c.Net.on("EntitySpawn", function(list, reset)
		if reset then
			for uid in table.clone(ents) do
				R.drop(uid)
			end
		end
		for _, e in list do
			build(e)
		end
	end)
	c.Net.on("EntityMod", function(uid, mods, t0, expires)
		local x = ents[uid]
		if x then
			x.e.mods, x.e.t0, x.e.expires = mods, t0, expires
		end
	end)
	c.Net.on("EntityHit", function(uid, energy, max, core)
		local x = ents[uid]
		if x then
			x.e.energy, x.e.max = energy, max
			if core then x.e.core = core end
		end
	end)
	c.Net.on("EntityRemove", function(uid, why)
		local x = ents[uid]
		if not x or x.leave then return end
		if not x.shown or not x.pos then
			R.drop(uid)
			return
		end
		x.leave = { kind = why, t0 = os.clock(), dur = why == "captured" and 0.75 or 0.9, from = x.pos }
		if x.bar then x.bar.Enabled = false end
		local p = Powers.byId[x.e.power]
		if why == "captured" then
			c.Fx.burst(x.pos, p.c1, 16, 26, 0.9, 0.8)
			c.Fx.ring(x.pos, Rarity.byId[p.rarity].color, 1, 10 + Rarity.byId[p.rarity].order * 1.5, 0.6)
		end
	end)
	c.Net.on("Captured", function(e)
		local x = ents[e.entity]
		local me = c.Hunt.muzzle
		if x and x.leave then
			x.leave.target = me
			local p = Powers.byId[e.power]
			local burst = c.Cosmetics and c.Cosmetics.burst() or p.c2
			for i = 1, 6 do
				c.Fx.home(x.leave.from, me, i % 2 == 0 and burst or p.c1, 0.8, 0.5 + i * 0.07)
			end
		end
		local passive = c.State.stats().passive
		if passive.id == "refund" then c.State.addCell(c.State.stats().cap * passive.amount) end
		c.Toast.capture(e)
		c.Hud.pulse("credits")
	end)
	RunService:BindToRenderStep("SFP_Powers", Enum.RenderPriority.Camera.Value + 5, R.step)
end
return R
