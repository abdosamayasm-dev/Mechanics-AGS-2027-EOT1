--!nonstrict
-- The four great entities: phase logic, cooperative energy, fair rewards. Nobody is ever defeated; the entity is calmed.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Encounters = require(Shared.Data.EncounterDatabase)
local Dimensions = require(Shared.Data.DimensionDatabase)
local Motion = require(Shared.Util.EncounterMotion)
local ShotMath = require(Shared.Util.ShotMath)
local E = {}
local ctx: any
local Data: any
local active: { [string]: any } = {} -- by dimension
local readyAt: { [string]: number } = {}
E.active = active
local defs: { [string]: any } = {}
for _, d in Encounters.list do
	defs[d.id] = d
end

local function state(b: any): any
	return {
		id = b.def.id,
		phase = b.phase,
		energy = b.energy,
		max = b.max,
		endsAt = b.endsAt,
		seq = b.seq,
		center = b.center,
		resist = b.resist,
		active = true,
	}
end
function E.entered(player: Player, dim: string)
	local b = active[dim]
	ctx.ValidationService.push(player, "Encounter", b and state(b) or { active = false, dim = dim })
end
local function cast(b: any) ctx.ValidationService.pushDim(b.def.dim, "Encounter", state(b)) end

function E.begin(player: Player, id: string): any
	local def = defs[id]
	if not def then return "Unknown entity" end
	if ctx.DimensionService.of(player) ~= def.dim then return "You must be in its dimension" end
	if active[def.dim] then return "It is already awake" end
	local now = workspace:GetServerTimeNow()
	if (readyAt[id] or 0) > now then return `It is resting. Try again in {math.ceil((readyAt[id] - now) / 60)} min` end
	local n = #ctx.DimensionService.players(def.dim)
	active[def.dim] = {
		def = def,
		phase = 1,
		energy = 0,
		max = def.energy + def.perPlayer * (n - 1),
		endsAt = now + def.time,
		seq = 1,
		by = {},
		center = Dimensions.byId[def.dim].center + def.offset,
		resist = "",
	}
	cast(active[def.dim])
	ctx.ValidationService.pushAll("Notify", `{def.name} is stirring in {Dimensions.byId[def.dim].name}. Any hunter can help.`, "event")
	return true
end
function E.trace(dim: string, origin: Vector3, dir: Vector3, t: number, reach: number): any?
	local b = active[dim]
	if not b then return nil end
	local best: any = nil
	for i = 1, Motion.nodeCount(b.def, b.phase) do
		local along, miss = ShotMath.approach(origin, dir, Motion.position(b.def, b.center, i, b.phase, t))
		if along > 0 and along < math.max(reach, 260) and miss <= Motion.nodeRadius and (not best or along < best.dist) then
			best = { dist = along, i = i }
		end
	end
	if not best then return nil end
	return { dist = best.dist, boss = function(player, stats, sc) return E.hit(player, b, best.i, t, stats, sc) end }
end
function E.hit(player: Player, b: any, i: number, t: number, stats: any, sc: any): any
	if active[b.def.dim] ~= b then return { ok = false, energy = 0 } end
	if not Motion.open(b.def, i, b.phase, t, b.seq) then return { ok = false, energy = 0, reason = "That point is closed" } end
	-- compressed curve: a starter rifle gives ~22, the best about ~90
	local energy = 9 + stats.energy ^ 0.62 * 2 * (stats.mode == "burst" and 1.9 or 1)
	if stats.mode == "charge" then
		energy *= 0.4 + 0.6 * sc.charge
	end
	local rule = b.def.phases[b.phase].rule
	if rule == "adapt" then
		local fam = ctx.runtime[player].lastFamily or "none"
		if fam == b.resist then
			energy *= 0.35
		else
			energy *= 1.35
		end
		b.fam = b.fam or {}
		b.fam[fam] = (b.fam[fam] or 0) + 1
		if b.fam[fam] >= 6 and fam ~= b.resist then
			b.resist = fam
			b.fam = {}
		end
	elseif rule == "sequence" then
		b.seq = b.seq % b.def.phases[b.phase].nodes + 1
		energy *= 1.5
	elseif rule ~= "all" then
		energy *= 1.4
	end
	b.energy = math.min(b.max, b.energy + energy)
	local c = b.by[player] or { e = 0, n = 0 }
	c.e += energy
	c.n += 1
	b.by[player] = c
	local phase = math.min(#b.def.phases, 1 + math.floor(b.energy / b.max * #b.def.phases))
	if phase ~= b.phase then
		b.phase = phase
		b.seq = 1
	end
	if b.energy >= b.max then
		E.finish(b, true)
	else
		cast(b)
	end
	return { ok = true, energy = math.floor(energy) }
end
function E.finish(b: any, success: boolean)
	active[b.def.dim] = nil
	readyAt[b.def.id] = workspace:GetServerTimeNow() + (success and 420 or 90)
	for player, c in b.by do
		if Data.get(player) and (c.n >= 8 or c.e >= b.max * 0.05) then
			local r = b.def.reward
			if success then
				local share = c.e >= b.max * 0.25 and 1.25 or 1
				ctx.EconomyService.grant(
					player,
					{ credits = r.credits * share, shards = r.shards * share, tokens = r.tokens },
					b.def.name .. " is calm"
				)
				Data.stat(player, "encounters")
				ctx.QuestService.signal(player, "encounter", { id = b.def.id })
			else
				ctx.EconomyService.grant(
					player,
					{ credits = r.credits * 0.2 * (b.energy / b.max), shards = 2 },
					b.def.name .. " drifted back to sleep"
				)
			end
		end
	end
	ctx.ValidationService.pushDim(b.def.dim, "Encounter", { active = false, dim = b.def.dim, id = b.def.id, success = success })
end
function E.playerRemoving(player: Player)
	for _, b in active do
		b.by[player] = nil
	end
end
function E.init(c: any)
	ctx, Data = c, c.PlayerDataService
	c.ValidationService.on("StartEncounter", E.begin)
end
function E.start()
	task.spawn(function()
		while true do
			task.wait(1)
			for _, b in active do
				if workspace:GetServerTimeNow() >= b.endsAt then E.finish(b, false) end
			end
		end
	end)
end
E.defs = defs
return E
