--!nonstrict
--[[ Shots. The client says "I fired from here, that way, at this server time". Everything else is decided here:
	fire rate, cell energy, range, line of sight, which power was hit, how hard, and who captured it. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Rules = require(Shared.Config.CaptureRules)
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Variants = require(Shared.Config.Variants)
local Dimensions = require(Shared.Data.DimensionDatabase)
local Weapons = require(Shared.Data.WeaponDatabase)
local Motion = require(Shared.Util.Motion)
local ShotMath = require(Shared.Util.ShotMath)
local SanctuaryRules = require(Shared.Util.SanctuaryRules)

local C = {}
local ctx: any
local Data: any
local nodes: { [string]: { any } } = {}
C.nodes = nodes
C.bellUntil = {} :: { [string]: number }
C.phaseUntil = {} :: { [string]: number }
C.seals = {} :: { [number]: number }
local nodeReady: { [any]: number } = {}
local worldParams: any

local function entities(player: Player, dim: string): { any }
	local out = {}
	for _, e in ctx.SpawnService.byDim[dim] do
		if not e.owner or e.owner == player then table.insert(out, e) end
	end
	return out
end
C.entities = entities

function C.nearest(player: Player, dim: string, from: Vector3, t: number, maxDist: number, skip: any?): any?
	local best, bd = nil, maxDist
	for _, e in entities(player, dim) do
		if e ~= skip then
			local d = (Motion.position(e, t) - from).Magnitude
			if d < bd then
				best, bd = e, d
			end
		end
	end
	return best
end

local function wall(origin: Vector3, dir: Vector3, dist: number): number
	local hit = workspace:Raycast(origin, dir * dist, worldParams)
	return hit and hit.Distance or math.huge
end

-- Collects shot modifiers granted by abilities and spends one charge of each.
local function takeMods(rt: any): any
	local now, out = os.clock(), {}
	for i = #rt.shots, 1, -1 do
		local m = rt.shots[i]
		if m.t1 <= now or m.n <= 0 then
			table.remove(rt.shots, i)
		elseif m.mod ~= "bank" and m.mod ~= "double" and m.mod ~= "chain" then
			out[m.mod] = math.max(out[m.mod] or 0, m.pow + 1e-6)
			m.n -= 1
		end
	end
	return out
end
local function onHitMod(rt: any, mod: string): any?
	local now = os.clock()
	for _, m in rt.shots do
		if m.mod == mod and m.t1 > now and m.n > 0 then return m end
	end
	return nil
end

local function awardPower(player: Player, e: any, share: any, dist: number, info: any)
	local d, rt = Data.get(player), ctx.runtime[player]
	if not d or not rt then return end
	local p = Powers.byId[e.power]
	local rarity = Rarity.byId[p.rarity]
	local def = Dimensions.byId[e.dim]
	local value = rarity.value * (e.variant and Variants.byId[e.variant].value or 1)
	local bonus = 1 + math.clamp((dist - 60) / 400, 0, 0.5) + (info.crit and 0.15 or 0) + (share.n == 1 and 0.15 or 0)
	local stats = ctx.WeaponService.stats(player)
	bonus += stats.bounty
	if rt.bounty and rt.bounty.t1 > os.clock() then
		bonus += rt.bounty.pow
		rt.bounty = nil
	end
	local credits = math.floor(value * 0.55 * def.tier * bonus) + 4
	local uid, isNew = ctx.PowerService.give(player, e.power, e.variant, { dist = dist })
	-- Rare and better powers shed a few shards, more in deeper places, so slow hunters are never stuck without them
	local reward: any = { credits = credits, shards = rarity.order >= 3 and math.min(5, math.floor(def.tier)) or nil }
	if not uid then -- storage full: never lose the catch silently
		reward.shards = (reward.shards or 0) + rarity.shards
		reward.credits += math.floor(value * 0.25)
		ctx.ValidationService.notify(player, "Storage is full: the power was recycled for shards", "warn")
	end
	ctx.EconomyService.grant(player, reward)
	ctx.PowerService.addMastery(player, e.power, 8 + rarity.order * 2)
	for _, l in ctx.PowerService.loadout(d) do
		ctx.PowerService.addMastery(player, l.inst.id, 3)
	end
	Data.stat(player, "captures")
	Data.stat(player, "longest", nil, math.floor(dist))
	if e.variant then Data.stat(player, "variants") end
	if ctx.WeaponService.stats(player).passive.id == "refund" then ctx.WeaponService.refill(player, 0.5) end
	local id = rt.trial or d.weapon
	ctx.QuestService.signal(player, "capture", {
		id = e.power,
		family = p.family,
		rarity = p.rarity,
		rarityOrder = rarity.order,
		dim = e.dim,
		behavior = e.behavior,
		capture = e.capture,
		variant = e.variant ~= nil,
		dist = dist,
		maxZoom = rt.scoped and rt.zoom >= #Weapons.byId[id].zoom,
		crit = info.crit == true,
		shots = share.n,
		weapon = id,
		platform = ctx.DimensionService.onPlatform(player),
		redirected = info.redirected == true,
	})
	ctx.EventService.onCapture(player, e)
	ctx.ValidationService.push(player, "Captured", {
		uid = uid,
		power = e.power,
		variant = e.variant,
		credits = reward.credits,
		shards = reward.shards,
		dist = math.floor(dist),
		isNew = isNew,
		entity = e.uid,
		crit = info.crit,
		oneShot = share.n == 1,
	})
	if rarity.order >= 5 then
		ctx.ValidationService.pushAll("Celebrate", { kind = "rare", who = player.DisplayName, power = e.power, variant = e.variant })
	end
end

function C.hit(player: Player, e: any, info: any, energy: number)
	if not ctx.SpawnService.byDim[e.dim][e.uid] then return end
	local now = workspace:GetServerTimeNow()
	e.energy = math.min(e.max, e.energy + energy)
	e.lastHit = now
	local h = e.hits[player]
	if not h then
		h = { e = 0, n = 0 }
		e.hits[player] = h
	end
	h.e += energy
	h.t = now
	h.dist = info.dist
	if not info.echo then
		h.n += 1
	end
	if e.energy >= e.max - 0.5 then
		ctx.SpawnService.remove(e, "captured")
		for pl, share in e.hits do -- everyone who did a fair part of the work keeps a copy
			if pl == player or share.e >= e.max * 0.25 then
				awardPower(pl, e, share, pl == player and info.dist or share.dist or 0, info)
			end
		end
	else
		ctx.SpawnService.audience(e, "EntityHit", e.uid, e.energy, e.max, e.core)
	end
end

local function rotateToward(from: Vector3, target: Vector3): Vector3
	local v = target - from
	return v.Magnitude > 0.01 and v.Unit or Vector3.zAxis
end

function C.shootNode(player: Player, node: any, dim: string, t: number)
	local kind = node.kind
	local now = workspace:GetServerTimeNow()
	if kind == "secret" then
		ctx.DimensionService.secretNode(player, node.id, node.step)
		return
	end
	if kind == "lamp" or kind == "engine" then
		ctx.EventService.nodeShot(player, node)
		return
	end
	if kind == "target" then
		Data.stat(player, "rangeHits")
		ctx.ValidationService.push(player, "NodeFx", { kind = kind, pos = node.pos })
		return
	end
	if (nodeReady[node] or 0) > now then return end
	local rest = kind == "prism" and 0.4 or kind == "seal" and 90 or 9
	nodeReady[node] = now + rest
	ctx.QuestService.signal(player, "node", { kind = kind, dim = dim })
	ctx.ValidationService.pushDim(dim, "NodeFx", { kind = kind, pos = node.pos, cooldown = rest, part = node.part })
	if kind == "bell" then
		C.bellUntil[dim] = now + 6
	elseif kind == "phase" then
		C.phaseUntil[dim] = now + 10
	elseif kind == "seal" then
		C.seals[node.step] = now + 60
		local lit = 0
		for i = 1, 3 do
			if (C.seals[i] or 0) > now then
				lit += 1
			end
		end
		if lit == 3 then
			C.seals = {}
			local z = ctx.SpawnService.rng:NextInteger(1, 3)
			local p = ctx.SpawnService.roll("Vault", 1.5, nil, 6)
			if p then ctx.SpawnService.spawn("Vault", z, p, { variant = ctx.SpawnService.rollVariant("Vault") }) end
			ctx.ValidationService.pushDim(dim, "Notify", "The Vault hums. Something rare is awake.", "good")
		end
		ctx.DimensionService.secretNode(player, "VaultSeals", node.step)
	else
		local map: any =
			{ lure = { mod = "pull", pow = 0.7, dur = 8 }, lift = { mod = "lift", pow = 22, dur = 8 }, bubble = { mod = "open", dur = 8 } }
		local m = map[kind]
		if m then
			for _, e in entities(player, dim) do
				if (Motion.position(e, now) - node.pos).Magnitude < 75 then
					ctx.SpawnService.addMod(
						e,
						{ mod = m.mod, t0 = now, t1 = now + m.dur, pow = m.pow or 1, point = node.pos + Vector3.new(0, 6, 0) }
					)
				end
			end
		end
	end
end

function C.fire(player: Player, origin: Vector3, dir: Vector3, t: number, charge: number, steady: number): any?
	local d, rt = Data.get(player), ctx.runtime[player]
	local root = ctx.DimensionService.root(player)
	if not root or ctx.ArenaService.controls(player) then return nil end
	if dir.Magnitude < 0.5 then return nil end
	dir = dir.Unit
	if (origin - root.Position).Magnitude > GameConfig.MaxFireOriginDrift then return nil end
	local stats = ctx.WeaponService.stats(player)
	local clock = os.clock()
	local since = clock - rt.lastShot
	if since < stats.interval * 0.85 then return nil end
	if not ctx.WeaponService.spend(player, 1) then
		ctx.ValidationService.push(player, "ShotResult", { empty = true })
		return nil
	end
	rt.lastShot = clock
	local now = workspace:GetServerTimeNow()
	t = math.clamp(t, now - GameConfig.MaxLagCompensation, now + 0.05)
	charge = math.clamp(charge, 0, math.min(1, since / 0.9)) -- cannot claim more charge than time allows
	steady = rt.scoped and math.clamp(steady, 0, math.min(5, since, clock - (rt.scopedAt or clock))) or 0
	Data.stat(player, "shots")

	local dim = ctx.DimensionService.of(player)
	local mods = takeMods(rt)
	local full = charge >= 0.95 and stats.passive.id == "phase"
	local sc: any = {
		stats = stats,
		freq = rt.freq,
		steady = steady,
		charge = stats.mode == "charge" and charge or 1,
		tuned = mods.tune ~= nil,
		pierce = mods.pierce ~= nil or full,
		redirected = false,
		phaseHeld = (C.phaseUntil[dim] or 0) > now,
	}
	if stats.mode ~= "charge" then sc.charge = 0 end
	local reach = stats.range * 1.6
	local fxFrom, segments = origin, {}

	-- portals bend the shot first
	for _, other in ctx.DimensionService.players(dim) do
		local ort = ctx.runtime[other]
		for _, portal in ort and ort.portals or {} do
			if portal.t1 > clock and not sc.redirected and portal.a and portal.b then
				for _, pair in { { portal.a, portal.b }, { portal.b, portal.a } } do
					local a = pair[1]
					if portal.wander then a = C.wanderPos(portal, t) end
					local along, miss = ShotMath.approach(origin, dir, a)
					if along > 4 and along < reach and miss < 6 and wall(origin, dir, along) >= along - 2 then
						local exit = portal.wander and a or pair[2]
						local target = C.nearest(player, dim, exit, t, 130)
						table.insert(segments, { fxFrom, a })
						fxFrom, origin = exit, exit
						if target then dir = rotateToward(exit, Motion.position(target, t)) end
						sc.redirected = true
						break
					end
				end
			end
		end
	end

	local function collect(from: Vector3, way: Vector3): { any }
		local found = {}
		for _, node in nodes[dim] or {} do
			if not node.part or node.part.Parent then
				local along, miss = ShotMath.approach(from, way, node.pos)
				if along > 1 and along < reach and miss <= node.radius then table.insert(found, { dist = along, node = node }) end
			end
		end
		for _, e in entities(player, dim) do
			local recent = false
			for pl, h in e.hits do
				if pl ~= player and h.t and now - h.t < Rules.coop.window then recent = true end
			end
			sc.coopRecent = recent
			local r = ShotMath.evaluate(e, t, from, way, sc)
			if r then
				r.entity = e
				table.insert(found, r)
			end
		end
		local boss = ctx.EncounterService.trace(dim, from, way, t, reach)
		if boss then table.insert(found, boss) end
		table.sort(found, function(a, b) return a.dist < b.dist end)
		if not sc.pierce and #found > 0 then
			local w = wall(from, way, math.min(reach, found[#found].dist + 5))
			-- a node is wrapped in its own scenery, so its shell must not count as a wall in front of it
			for i = #found, 1, -1 do
				local f = found[i]
				if f.dist > w + (f.node and f.node.radius + 3 or 4) then table.remove(found, i) end
			end
		end
		return found
	end
	local found = collect(origin, dir)
	-- a prism redirects toward the nearest power
	if found[1] and found[1].node and found[1].node.kind == "prism" and not sc.redirected then
		local node = found[1].node
		C.shootNode(player, node, dim, t)
		local target = C.nearest(player, dim, node.pos, t, 140)
		if target then
			table.insert(segments, { fxFrom, node.pos })
			fxFrom, sc.redirected = node.pos, true
			local way = rotateToward(node.pos, Motion.position(target, t))
			found = collect(node.pos, way)
			for i = #found, 1, -1 do
				if found[i].node == node then table.remove(found, i) end
			end
			dir = way
		end
	end

	local result: any = { hit = false }
	local first = found[1]
	local list = stats.pierce and found or { first }
	local endPoint = fxFrom + dir * math.min(reach, first and first.dist or reach)
	for _, f in list do
		if f.node then
			if f.node.kind ~= "prism" then C.shootNode(player, f.node, dim, t) end
			result = { hit = true, node = f.node.kind, pos = f.node.pos }
		elseif f.boss then
			local r = f.boss(player, stats, sc)
			result = { hit = true, boss = true, crit = r.ok, reason = r.reason, energy = r.energy }
		else
			result = C.applyShot(player, f, stats, sc, mods, t, dim, now)
		end
	end
	table.insert(segments, { fxFrom, endPoint })
	if not first then -- a clean miss
		rt.streak = 0
		local bank = onHitMod(rt, "bank")
		if bank and (bank.stored or 0) < bank.n then
			for _, e in entities(player, dim) do -- only honest near misses count
				local along, miss = ShotMath.approach(origin, dir, Motion.position(e, t))
				if along > 0 and along < stats.range and miss < 25 then
					bank.stored = (bank.stored or 0) + 1
					result.banked = bank.stored
					break
				end
			end
		end
	end
	result.segments = segments
	ctx.ValidationService.push(player, "ShotResult", result)
	for _, other in ctx.DimensionService.players(dim) do
		if other ~= player then ctx.ValidationService.push(other, "ShotFx", player.UserId, segments, d.equipped.trail) end
	end
	return result
end

function C.wanderPos(portal: any, t: number): Vector3
	local s = t - portal.t0
	return portal.a + Vector3.new(math.sin(s * 0.5) * 16, math.sin(s * 0.8) * 5, math.cos(s * 0.37) * 16)
end

function C.applyShot(player: Player, r: any, stats: any, sc: any, mods: any, t: number, dim: string, now: number): any
	local e, rt = r.entity, ctx.runtime[player]
	local hidden = e.capture == "glimmer" and not (rt.scoped or stats.reveal or stats.sight or (rt.revealUntil or 0) > os.clock())
	if hidden then return { hit = false, reason = "Something is hiding here" } end
	if r.part == "decoy" then
		rt.streak = 0
		if e.event == "MirrorInvasion" then ctx.EventService.contribute(player, 0) end
		return { hit = true, decoy = r.decoy, uid = e.uid, reason = r.reason, energy = 0 }
	end
	local mult = r.mult * (1 + (mods.heavy or 0) + (mods.pierce or 0))
	if mult <= 0 then return { hit = true, uid = e.uid, energy = 0, reason = r.reason, dist = r.dist } end
	rt.streak += 1
	local p = stats.passive
	if p.id == "third" and rt.streak % 3 == 0 then
		mult *= 2
	end
	if (C.bellUntil[dim] or 0) > now then
		mult *= 1.5
	end
	local bank = onHitMod(rt, "bank")
	if bank and (bank.stored or 0) > 0 then
		mult *= 1 + bank.stored * bank.pow
		bank.n = 0
	end
	local pulses = stats.mode == "burst" and 3 or 1
	local energy = stats.energy * mult * pulses
	if r.crit then
		Data.stat(player, "crits")
		ctx.QuestService.signal(player, "crit", { part = r.part })
	end
	if sc.redirected then ctx.QuestService.signal(player, "redirect", { id = e.power }) end
	if e.capture == "illusion" then ctx.QuestService.signal(player, "illusion", { id = e.power }) end
	if r.part == "core" then e.core = 3 - (e.core or 1) end
	local at = Motion.position(e, t)

	-- on-hit control, one at a time so it can never be stacked into a permanent stop
	local slow = math.max(p.id == "slow" and p.amount or 0, p.id == "pull" and p.amount or 0, stats.slowhit, math.min(0.6, stats.chill))
	if slow > 0 and not Motion.has(e, "slow", now) then ctx.SpawnService.addMod(e, { mod = "slow", t0 = now, t1 = now + 3, pow = slow }) end
	if p.id == "pull" and sc.charge > 0.7 and not Motion.has(e, "pull", now) then
		local root = ctx.DimensionService.root(player)
		if root then
			ctx.SpawnService.addMod(
				e,
				{ mod = "pull", t0 = now, t1 = now + 3, pow = 0.4, point = root.Position + (at - root.Position) * 0.45 }
			)
		end
	end
	if stats.still then e.stillUntil = now + 4 end

	local info = { dist = r.dist, crit = r.crit, redirected = sc.redirected }
	local result = {
		hit = true,
		uid = e.uid,
		part = r.part,
		crit = r.crit,
		reason = r.reason,
		energy = math.floor(energy + 0.5),
		dist = math.floor(r.dist),
		redirected = sc.redirected,
		pos = at,
	}
	C.hit(player, e, info, energy)

	local twin = onHitMod(rt, "double")
	local twinPow = twin and twin.pow or 0
	if twin then
		twin.n -= 1
	end
	if stats.double > 0 and rt.streak % 3 == 0 then twinPow = math.max(twinPow, stats.double) end
	if twinPow > 0 then
		task.delay(0.45, function()
			if ctx.runtime[player] == rt then C.hit(player, e, { dist = r.dist, crit = false, echo = true }, energy * twinPow) end
		end)
	end
	local chain = onHitMod(rt, "chain")
	local chainPow = chain and chain.pow or 0
	if chain then
		chain.n -= 1
	end
	if stats.chain > 0 then chainPow = math.max(chainPow, stats.chain) end
	if stats.chain5 and rt.streak % 5 == 0 then chainPow = math.max(chainPow, 0.6) end
	local spread = p.id == "splash" and p.amount or 0
	if chainPow > 0 or spread > 0 then
		local jumps = 0
		for _, other in entities(player, dim) do
			if other ~= e and jumps < 3 then
				local dist = (Motion.position(other, t) - at).Magnitude
				local pow = math.max(dist < 45 and jumps < 2 and chainPow or 0, dist < 20 and spread or 0)
				if pow > 0 then
					jumps += 1
					C.hit(player, other, { dist = r.dist, crit = false, redirected = true, echo = true }, energy * pow)
				end
			end
		end
	end
	return result
end

-- Sound-sensitive powers bolt when somebody runs nearby.
function C.quietTick()
	local now = workspace:GetServerTimeNow()
	for dim, list in ctx.SpawnService.byDim do
		local players = ctx.DimensionService.players(dim)
		if #players > 0 then
			for _, e in list do
				if e.capture == "quiet" and not Motion.has(e, "calm", now) then
					local pos, loud = Motion.position(e, now), false
					for _, pl in players do
						local root = ctx.DimensionService.root(pl)
						if root then
							local calm = math.clamp(ctx.WeaponService.stats(pl).calm, 0, 1)
							local v = root.AssemblyLinearVelocity
							if
								Vector3.new(v.X, 0, v.Z).Magnitude > Rules.quiet.speed
								and (root.Position - pos).Magnitude < Rules.quiet.radius * (1 - calm)
							then
								loud = true
							end
						end
					end
					e.alert = loud and (e.alert or 0) + 1 or math.max(0, (e.alert or 0) - 1)
					if e.alert >= 4 then ctx.SpawnService.remove(e, "fled") end
				end
			end
		end
	end
end

function C.addNode(part: any)
	local dim = part:GetAttribute("Dim")
	nodes[dim] = nodes[dim] or {}
	table.insert(nodes[dim], {
		part = part,
		pos = part.CFrame.Position,
		radius = part:GetAttribute("HitRadius") or 4,
		kind = part:GetAttribute("NodeKind"),
		id = part:GetAttribute("SecretId"),
		step = part:GetAttribute("Step") or 1,
	})
end
function C.init(c: any)
	ctx, Data = c, c.PlayerDataService
	c.ValidationService.on("Fire", function(player, origin, dir, t, charge, steady)
		C.fire(player, origin, dir, t, charge, steady)
		return true
	end)
end
function C.start()
	worldParams = RaycastParams.new()
	worldParams.FilterType = Enum.RaycastFilterType.Include
	worldParams.FilterDescendantsInstances = { workspace:FindFirstChild("World") :: any }
	worldParams.IgnoreWater = true
	for _, part in CollectionService:GetTagged("ShootNode") do
		C.addNode(part)
	end
	task.spawn(function()
		while true do
			task.wait(0.4)
			local ok, err = pcall(C.quietTick)
			if not ok then warn("[SnipeForPowers] quiet: " .. tostring(err)) end
		end
	end)
end
C.sanctuaryRules = SanctuaryRules
return C
