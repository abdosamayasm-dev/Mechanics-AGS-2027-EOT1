--!nonstrict
-- Achievements, atlas milestones and Ascension.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Progress = require(Shared.Data.ProgressDatabase)
local A = {}
local ctx: any
local Data: any

function A.value(d: any, stat: string): number
	if stat == "unique" then return Data.unique(d) end
	return d.stats[stat] or 0
end
function A.ascendNeed(d: any): (number, number)
	local n = Progress.ascension
	return math.min(85, n.need.unique + d.ascension.level * 5), math.floor(n.need.credits * n.growth ^ d.ascension.level)
end
function A.init(c: any)
	ctx, Data = c, c.PlayerDataService
	local on = c.ValidationService.on
	on("ClaimAchievement", function(player, id)
		local d = Data.get(player)
		for _, a in Progress.achievements do
			if a.id == id then
				if d.ach[id] then return "Already claimed" end
				if A.value(d, a.stat) < a.goal then return "Not finished yet" end
				d.ach[id] = true
				Data.dirty(player, "ach")
				c.EconomyService.grant(player, a.reward)
				return { ok = true, reward = a.reward }
			end
		end
		return "Unknown achievement"
	end)
	on("ClaimMilestone", function(player, i)
		local d = Data.get(player)
		local m = Progress.milestones[math.floor(i)]
		if not m then return "Unknown milestone" end
		local key = tostring(math.floor(i))
		if d.milestones[key] then return "Already claimed" end
		if Data.unique(d) < m.at then return "Keep discovering" end
		d.milestones[key] = true
		Data.dirty(player, "milestones")
		c.EconomyService.grant(player, m.reward)
		return { ok = true, reward = m.reward }
	end)
	on("Ascend", function(player)
		local d = Data.get(player)
		if d.ascension.level >= Progress.ascension.max then return "You have reached the final Ascension" end
		local unique, credits = A.ascendNeed(d)
		if Data.unique(d) < unique then return `Discover {unique} different powers first` end
		if d.credits < credits then return "Not enough Credits" end
		c.SanctuaryService.settle(player)
		-- resets ONLY credits and rifle tracks; everything collected stays
		d.credits = 0
		d.sanctuary.stored = 0
		for _, w in d.weapons do
			w.up = { socket = w.up.socket }
		end -- socket track stays so no power is evicted
		d.ascension.level += 1
		d.ascension.points += Progress.ascension.pointsPer
		Data.dirty(player, "credits", "weapons", "ascension", "sanctuary")
		c.WeaponService.refresh(player)
		c.ValidationService.push(player, "Celebrate", { kind = "ascension", title = "Ascension " .. d.ascension.level })
		return { ok = true, level = d.ascension.level }
	end)
	on("BuyPerk", function(player, id)
		local d = Data.get(player)
		for _, p in Progress.ascension.perks do
			if p.id == id then
				local rank = d.ascension.perks[id] or 0
				if rank >= p.max then return "Already at maximum" end
				if d.ascension.points < p.cost then return "Not enough Ascension points" end
				d.ascension.points -= p.cost
				d.ascension.perks[id] = rank + 1
				Data.dirty(player, "ascension")
				c.SanctuaryService.settle(player)
				if id == "GrandGarden" then c.SanctuaryService.rebuild(player) end
				return true
			end
		end
		return "Unknown perk"
	end)
end
return A
