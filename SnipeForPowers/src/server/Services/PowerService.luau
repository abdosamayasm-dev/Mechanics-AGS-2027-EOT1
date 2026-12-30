--!nonstrict
--[[ Ownership of captured power instances. An instance is in exactly ONE state:
	storage | sanctuary (pad) | ability (slot) | weapon (rifle + socket).
	Flow: snipe -> storage -> place in the Sanctuary once ("settled") -> equip as ability / socket / arena. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Shared = ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Items = require(Shared.Data.ShopDatabase)
local WeaponStats = require(Shared.Util.WeaponStats)
local Rules = require(Shared.Util.SanctuaryRules)

local P = {}
local ctx: any
local Data: any

function P.count(d: any): number
	local n = 0
	for _ in d.powers do n += 1 end
	return n
end
function P.capacity(d: any): number
	return GameConfig.InventoryCap + (d.owned.ResStorage or 0) * Items.byId.ResStorage.per
end
function P.abilitySlots(d: any): number
	return GameConfig.AbilitySlots + (d.ascension.perks.FourthSlot or 0)
end

function P.give(player: Player, powerId: string, variant: string?, meta: any?): string?
	local d = Data.get(player)
	if not d or not Powers.byId[powerId] then return nil end
	if P.count(d) >= P.capacity(d) then return nil end
	d.seq += 1
	local uid = string.format("%x-%s", d.seq, string.sub(HttpService:GenerateGUID(false), 1, 8))
	assert(d.powers[uid] == nil, "uid collision")
	d.powers[uid] = { id = powerId, v = variant, st = "storage", t = os.time(), d = meta and meta.dist and math.floor(meta.dist) or nil }
	local a = d.atlas[powerId]
	local isNew = a == nil
	if not a then a = { n = 0, vs = {}, t = os.time(), best = 0 } d.atlas[powerId] = a end
	a.n += 1
	if variant then a.vs[variant] = (a.vs[variant] or 0) + 1 end
	if meta and meta.dist then a.best = math.max(a.best, math.floor(meta.dist)) end
	Data.dirty(player, "atlas")
	Data.dirtyPower(player, uid)
	if isNew then ctx.QuestService.signal(player, "discover", { id = powerId }) end
	return uid, isNew
end

-- Detaches an instance from whatever holds it. Always succeeds, never destroys.
function P.detach(player: Player, uid: string)
	local d = Data.get(player)
	local inst = d and d.powers[uid]
	if not inst or inst.st == "storage" then return end
	if inst.st == "sanctuary" then ctx.SanctuaryService.settle(player) end
	if inst.st == "weapon" then
		local w = d.weapons[inst.w]
		if w then w.sockets[tostring(inst.sl)] = nil end
		Data.dirty(player, "weapons")
	end
	local was = inst.st
	inst.st, inst.sl, inst.w = "storage", nil, nil
	Data.dirtyPower(player, uid)
	if was == "sanctuary" then ctx.SanctuaryService.refresh(player) elseif was == "weapon" then ctx.WeaponService.refresh(player) end
end
function P.remove(player: Player, uid: string): boolean
	local d = Data.get(player)
	if not d or not d.powers[uid] then return false end
	P.detach(player, uid)
	d.powers[uid] = nil
	Data.dirtyPower(player, uid)
	return true
end
function P.protected(inst: any): string?
	if inst.lock then return "That power is locked" end
	if inst.fav then return "That power is a favourite" end
	if inst.st ~= "storage" then return "That power is in use (" .. inst.st .. ")" end
	return nil
end
function P.addMastery(player: Player, powerId: string, xp: number)
	local d = Data.get(player)
	if not d then return end
	local before = Rules.masteryLevel(d.mastery[powerId] or 0)
	d.mastery[powerId] = (d.mastery[powerId] or 0) + xp * (1 + (d.owned.ResMastery or 0) * Items.byId.ResMastery.per)
	local after = Rules.masteryLevel(d.mastery[powerId])
	Data.dirty(player, "mastery")
	if after > before then
		ctx.ValidationService.notify(player, `{Powers.byId[powerId].name} reached mastery {after}`, "good")
		ctx.QuestService.signal(player, "mastery", { id = powerId, level = after })
	end
end
-- { [slot] = { uid, inst } }
function P.loadout(d: any): { [number]: any }
	local out = {}
	for uid, inst in d.powers do if inst.st == "ability" then out[inst.sl] = { uid = uid, inst = inst } end end
	return out
end

function P.init(c: any)
	ctx, Data = c, c.PlayerDataService
	local on = c.ValidationService.on

	on("PlacePower", function(player, uid, pad)
		local d = Data.get(player)
		local inst = d.powers[uid]
		if not inst then return "You don't own that power" end
		local pads = Rules.pads(d.sanctuary.level, d.ascension.perks.GrandGarden)
		local taken = {}
		for id, i in d.powers do if i.st == "sanctuary" then taken[i.sl] = id end end
		if pad == nil then
			for i = 1, pads do if not taken[i] then pad = i break end end
			if pad == nil then return "Every pad is full. Expand your Sanctuary or store a power first." end
		end
		pad = math.floor(pad)
		if pad < 1 or pad > pads then return "That pad is not built yet" end
		if taken[pad] == uid then return true end
		if taken[pad] then P.detach(player, taken[pad]) end
		P.detach(player, uid)
		ctx.SanctuaryService.settle(player)
		inst.st, inst.sl, inst.sb = "sanctuary", pad, true
		Data.dirtyPower(player, uid)
		ctx.SanctuaryService.refresh(player)
		local p = Powers.byId[inst.id]
		ctx.QuestService.signal(player, "place", { id = inst.id, family = p.family })
		return { ok = true, pad = pad }
	end)
	on("StorePower", function(player, uid)
		if not Data.get(player).powers[uid] then return "You don't own that power" end
		P.detach(player, uid)
		return true
	end)
	on("EquipAbility", function(player, uid, slot)
		local d = Data.get(player)
		local inst = d.powers[uid]
		if not inst then return "You don't own that power" end
		if not inst.sb then return "Let it settle first: place it in your Sanctuary once" end
		if ctx.ArenaService.inMatch(player) then return "Finish the arena round first" end
		local max, load = P.abilitySlots(d), P.loadout(d)
		if slot == nil then
			for i = 1, max do if not load[i] then slot = i break end end
			slot = slot or 1
		end
		slot = math.floor(slot)
		if slot < 1 or slot > max then return "No such ability slot" end
		for s, l in load do
			if s ~= slot and l.uid ~= uid and l.inst.id == inst.id then return "You already have that kind equipped" end
		end
		if load[slot] and load[slot].uid ~= uid then P.detach(player, load[slot].uid) end
		P.detach(player, uid)
		inst.st, inst.sl = "ability", slot
		Data.dirtyPower(player, uid)
		ctx.QuestService.signal(player, "equip", { id = inst.id })
		return { ok = true, slot = slot }
	end)
	on("SetFlag", function(player, uid, flag, value)
		local inst = Data.get(player).powers[uid]
		if not inst then return "You don't own that power" end
		if flag ~= "fav" and flag ~= "lock" then return "Unknown flag" end
		inst[flag] = value or nil
		Data.dirtyPower(player, uid)
		return true
	end)
	on("Recycle", function(player, uids)
		local d = Data.get(player)
		local seen, shards, credits, n = {}, 0, 0, 0
		for _, uid in uids do -- validate everything before touching anything
			local inst = d.powers[uid]
			if not inst or seen[uid] then return "Invalid selection" end
			local why = P.protected(inst)
			if why then return why end
			seen[uid] = true
		end
		for uid in seen do
			local inst = d.powers[uid]
			shards += Rarity.byId[Powers.byId[inst.id].rarity].shards
			credits += math.floor(Rules.value(inst) * 0.25)
			P.remove(player, uid)
			n += 1
		end
		if n == 0 then return "Select at least one power" end
		ctx.EconomyService.grant(player, { shards = shards, credits = credits })
		ctx.QuestService.signal(player, "recycle", { n = n })
		return { ok = true, shards = shards, credits = credits }
	end)
end
P.sockets = WeaponStats.sockets
return P
