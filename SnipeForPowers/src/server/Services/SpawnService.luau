--!nonstrict
-- The living population. Entities are data; clients draw them from the same deterministic motion the server judges with.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Variants = require(Shared.Config.Variants)
local Dimensions = require(Shared.Data.DimensionDatabase)
local Items = require(Shared.Data.ShopDatabase)
local Motion = require(Shared.Util.Motion)

local S = {}
local ctx: any
local Data: any
local byDim: { [string]: { [string]: any } } = {}
S.byDim = byDim
S.traces = {} :: { [string]: { any } } -- recent rare passages, for Memory Glass
local seq = 0
local rng = Random.new()
S.rng = rng
local pools: { [string]: { [string]: { any } } } = {} -- dim -> rarity -> powers

for _, dim in Dimensions.list do
	byDim[dim.id] = {}
	pools[dim.id] = {}
	S.traces[dim.id] = {}
end
for _, p in Powers.list do
	if not p.spawn.secret then
		for _, dim in p.dims do
			pools[dim][p.rarity] = pools[dim][p.rarity] or {}
			table.insert(pools[dim][p.rarity], p)
		end
	end
end
-- Nothing small is native to the Vault, so it calls ordinary powers from everywhere else.
for _, p in Powers.list do
	local order = Rarity.byId[p.rarity].order
	if order >= 2 and order <= 4 and p.wild and not p.spawn.secret and not table.find(p.dims, "Vault") then
		pools.Vault[p.rarity] = pools.Vault[p.rarity] or {}
		table.insert(pools.Vault[p.rarity], p)
	end
end
S.pools = pools

function S.luck(dim: string): number
	local best = 0
	for _, pl in ctx.DimensionService.players(dim) do
		local d = Data.get(pl)
		if d then
			local l = (d.owned.ResLuck or 0) * Items.byId.ResLuck.per
			for _, id in d.equipped.artifacts do
				local r = Items.byId[id]
				if r and r.stat == "luck" then
					l += r.amount
				end
			end
			best = math.max(best, l)
		end
	end
	return 1 + best
end
-- Published odds: pick rarity by weight (luck lifts Rare and above), then a power evenly inside that rarity.
function S.roll(dim: string, luck: number, event: any?, minOrder: number?, family: string?): any?
	local pool = pools[dim]
	local total, entries = 0, {}
	for rarity, powers in pool do
		local r = Rarity.byId[rarity]
		if r.order >= (minOrder or 1) then
			local list = powers
			if family then
				list = {}
				for _, p in powers do
					if p.family == family then table.insert(list, p) end
				end
			end
			if #list > 0 then
				local w = r.weight * (r.order >= 3 and luck * (event and event.luck or 1) or 1)
				total += w
				table.insert(entries, { w = w, list = list })
			end
		end
	end
	if total == 0 then return nil end
	if event and #event.families > 0 and rng:NextNumber() < 0.55 and not family then
		local picks = {}
		for _, p in Powers.list do
			if p.wild and not p.spawn.secret and table.find(event.families, p.family) and Rarity.byId[p.rarity].order <= 6 then
				table.insert(picks, p)
			end
		end
		local sum = 0
		for _, p in picks do
			sum += Rarity.byId[p.rarity].weight * (Rarity.byId[p.rarity].order >= 3 and luck * event.luck or 1)
		end
		local x = rng:NextNumber() * sum
		for _, p in picks do
			x -= Rarity.byId[p.rarity].weight * (Rarity.byId[p.rarity].order >= 3 and luck * event.luck or 1)
			if x <= 0 then return p end
		end
	end
	local x = rng:NextNumber() * total
	for _, e in entries do
		x -= e.w
		if x <= 0 then return e.list[rng:NextInteger(1, #e.list)] end
	end
	return entries[#entries].list[1]
end
function S.rollVariant(dim: string): string?
	local bonus = 1
	for _, pl in ctx.DimensionService.players(dim) do
		local d = Data.get(pl)
		if d then
			bonus =
				math.max(bonus, 1 + (d.owned.ResVariant or 0) * Items.byId.ResVariant.per + (d.ascension.perks.SecondSunrise or 0) * 0.25)
		end
	end
	for i = #Variants.list, 1, -1 do -- rarest first
		if rng:NextNumber() < Variants.list[i].chance * bonus then return Variants.list[i].id end
	end
	return nil
end

local function pack(e: any): any
	return {
		uid = e.uid,
		power = e.power,
		variant = e.variant,
		origin = e.origin,
		radius = e.radius,
		height = e.height,
		t0 = e.t0,
		seed = e.seed,
		behavior = e.behavior,
		capture = e.capture,
		speed = e.speed,
		size = e.size,
		freq = e.freq,
		dim = e.dim,
		zone = e.zone,
		mods = e.mods,
		max = e.max,
		energy = e.energy,
		core = e.core,
		expires = e.expires,
		owner = e.owner,
	}
end
S.pack = pack
local function audience(e: any, name: string, ...: any)
	if e.owner then
		if e.owner.Parent then ctx.ValidationService.push(e.owner, name, ...) end
	else
		ctx.ValidationService.pushDim(e.dim, name, ...)
	end
end
S.audience = audience

function S.spawn(dim: string, zoneIndex: number, power: any, opts: any?): any
	opts = opts or {}
	local o: any = opts
	local def = Dimensions.byId[dim]
	local zone = def.zones[zoneIndex]
	local origin = o.origin or (def.center + zone.offset)
	seq += 1
	local rarity = Rarity.byId[power.rarity]
	local now = workspace:GetServerTimeNow()
	local life = rng:NextNumber(GameConfig.EntityLifetime[1], GameConfig.EntityLifetime[2]) + rarity.order * 12
	for _, pl in ctx.DimensionService.players(dim) do
		local d = Data.get(pl)
		if d and (d.ascension.perks.GentleHands or 0) > 0 then
			life *= 1 + 0.15 * d.ascension.perks.GentleHands
			break
		end
	end
	local e = Motion.build(
		"e" .. seq,
		power,
		rarity,
		o.variant,
		origin,
		o.radius or zone.radius,
		o.height or zone.height,
		now - rng:NextNumber(0, 4),
		rng:NextNumber(0, 1000),
		life,
		{ behavior = o.behavior, capture = o.capture, dim = dim, zone = zoneIndex }
	)
	e.max = rarity.stability * (o.easy and 0.5 or 1)
	e.energy = 0
	e.core = 1
	e.expires = now + life
	e.hits = {}
	e.owner = o.owner
	e.lastHit = 0
	e.event = o.event
	byDim[dim][e.uid] = e
	if rarity.order >= 4 and not e.owner then
		local list = S.traces[dim]
		table.insert(list, {
			power = power.id,
			origin = origin,
			seed = e.seed,
			behavior = e.behavior,
			radius = e.radius,
			height = e.height,
			t = now,
			speed = e.speed,
		})
		if #list > 6 then table.remove(list, 1) end
	end
	audience(e, "EntitySpawn", { pack(e) })
	return e
end
function S.remove(e: any, why: string)
	if not byDim[e.dim][e.uid] then return end
	byDim[e.dim][e.uid] = nil
	audience(e, "EntityRemove", e.uid, why)
end
function S.addMod(e: any, mod: any)
	local now = workspace:GetServerTimeNow()
	for i = #e.mods, 1, -1 do
		local m = e.mods[i]
		-- finished time-mods still shape the past; keep only a short tail and bake older ones away by re-basing
		if m.t1 < now - 1 and not (m.mod == "slow" or m.mod == "stop" or m.mod == "rewind") then table.remove(e.mods, i) end
	end
	if #e.mods >= 8 then
		local lt = Motion.localTime(e, now) / e.speed
		e.t0 = now - lt
		local keep = {}
		for _, m in e.mods do
			if m.t1 > now and m.mod ~= "slow" and m.mod ~= "stop" and m.mod ~= "rewind" then table.insert(keep, m) end
		end
		e.mods = keep
		while #e.mods >= 7 do
			table.remove(e.mods, 1)
		end
	end
	table.insert(e.mods, mod)
	audience(e, "EntityMod", e.uid, e.mods, e.t0, e.expires)
end
function S.nearestZone(player: Player): (string, number)
	local dim = ctx.DimensionService.of(player)
	local def, root = Dimensions.byId[dim], ctx.DimensionService.root(player)
	local best, bd = 1, math.huge
	for i, z in def.zones do
		local m = root and ((def.center + z.offset) - root.Position).Magnitude or 0
		if m < bd then
			best, bd = i, m
		end
	end
	return dim, best
end
function S.entered(player: Player, dim: string)
	local out = {}
	for _, e in byDim[dim] do
		if not e.owner or e.owner == player then table.insert(out, pack(e)) end
	end
	ctx.ValidationService.push(player, "EntitySpawn", out, true)
end
function S.playerRemoving(player: Player)
	for _, list in byDim do
		for _, e in list do
			if e.owner == player then S.remove(e, "gone") end
		end
	end
end

function S.populate(def: any)
	local players = ctx.DimensionService.players(def.id)
	local list = byDim[def.id]
	local now = workspace:GetServerTimeNow()
	for _, e in list do
		if now >= e.expires then S.remove(e, "escaped") end
		if e.energy > 0 and now - e.lastHit > GameConfig.RegenDelay and not Motion.has(e, "still", now) and now >= (e.stillUntil or 0) then
			e.energy = math.max(0, e.energy - e.max * GameConfig.RegenPerSecond)
			audience(e, "EntityHit", e.uid, e.energy, e.max)
		end
	end
	if #players == 0 or #def.zones == 0 then return end
	local event = ctx.EventService.spawnFor(def.id)
	local want = math.min(GameConfig.EntitiesPerZone, 5 + math.floor(#players * 0.7)) + (event and event.count or 0)
	local luck = S.luck(def.id)
	for z = 1, #def.zones do
		local n = 0
		for _, e in list do
			if e.zone == z and not e.owner then
				n += 1
			end
		end
		for _ = 1, math.min(2, want - n) do
			local power
			for _, pl in players do -- puzzle-gated secrets: 1.5% per spawn once somebody present has solved the puzzle
				local d = Data.get(pl)
				for _, p in Powers.list do
					if p.spawn.secret and d and d.secrets[p.spawn.secret] and p.dims[1] == def.id and rng:NextNumber() < 0.015 then
						power = p
					end
				end
			end
			power = power or S.roll(def.id, luck, event)
			if power then
				local isEvent = event ~= nil and rng:NextNumber() < 0.6
				S.spawn(def.id, z, power, {
					variant = S.rollVariant(def.id),
					event = isEvent and event.id or nil,
					capture = isEvent and event.capture or nil,
					behavior = isEvent and event.behavior or nil,
				})
			end
		end
	end
end
function S.init(c: any)
	ctx, Data = c, c.PlayerDataService
end
function S.start()
	task.spawn(function()
		while true do
			task.wait(1)
			for _, def in Dimensions.list do
				local ok, err = pcall(S.populate, def)
				if not ok then warn("[SnipeForPowers] populate: " .. tostring(err)) end
			end
		end
	end)
end
return S
