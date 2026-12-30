--!strict
-- Income, synergies and costs for the personal sanctuary. Pure functions, unit-tested.
local Shared = script.Parent.Parent
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Variants = require(Shared.Config.Variants)
local Progress = require(Shared.Data.ProgressDatabase)
local GameConfig = require(Shared.Config.GameConfig)

local S = {}
S.PRODUCTION = 0.011 -- credits per second per point of value

function S.masteryLevel(xp: number): number
	local lvl = 0
	while lvl < Progress.mastery.max and xp >= Progress.mastery.need(lvl) do
		xp -= Progress.mastery.need(lvl)
		lvl += 1
	end
	return lvl
end
function S.value(inst: any): number
	local p = Powers.byId[inst.id]
	local v = Rarity.byId[p.rarity].value
	if inst.v then
		v *= Variants.byId[inst.v].value
	end
	return v
end
function S.rate(inst: any, masteryXp: number?): number
	local p = Powers.byId[inst.id]
	local r = Rarity.byId[p.rarity].value * S.PRODUCTION
	if inst.v then
		r *= Variants.byId[inst.v].production
	end
	return r * (1 + 0.04 * S.masteryLevel(masteryXp or 0))
end
-- returns total credits/second, list of active synergies, clash flag
function S.income(insts: { any }, mastery: { [string]: number }, bonus: number): (number, { any }, boolean)
	local count: { [string]: number } = {}
	local base = 0
	local rare = {}
	for _, i in insts do
		local p = Powers.byId[i.id]
		count[p.family] = (count[p.family] or 0) + 1
		base += S.rate(i, mastery[i.id])
		rare[p.rarity] = true
	end
	local synergies, mult = {}, 1
	for family, n in count do
		if n >= 2 then
			local tier = n >= 6 and 3 or n >= 4 and 2 or 1
			local add = ({ 0.08, 0.16, 0.28 })[tier] * (family == "Chrono" and 1.5 or 1)
			mult += add
			table.insert(synergies, { family = family, count = n, tier = tier, add = add })
		end
	end
	local distinct = 0
	for _ in count do
		distinct += 1
	end
	if distinct >= 6 then
		mult += 0.1
		table.insert(synergies, { family = "Harmony", count = distinct, tier = 1, add = 0.1 })
	end
	local clash = (count.Frost or 0) > 0 and (count.Radiant or 0) > 0
	table.sort(synergies, function(a, b) return a.family < b.family end)
	return base * mult * (1 + bonus), synergies, clash
end
function S.pads(level: number, perkRank: number?): number
	return GameConfig.PadsStart + GameConfig.PadsPerLevel * (level - 1) + 2 * (perkRank or 0)
end
function S.recycle(inst: any): (number, number) -- shards, credits
	return Rarity.byId[Powers.byId[inst.id].rarity].shards, math.floor(S.value(inst) * 0.25)
end
S.decorSlots = function(level: number): number return 2 + level * 2 end
S.expandCost = {
	{ credits = 250 },
	{ credits = 1600, shards = 6 },
	{ credits = 7500, shards = 15 },
	{ credits = 26000, shards = 35 },
	{ credits = 80000, shards = 70 },
	{ credits = 220000, shards = 130 },
	{ credits = 600000, shards = 260 },
}
S.autoCost = { credits = 3000, shards = 8 }
return S
