--!nonstrict
-- The Fusion Lab. Deterministic recipes only; the server owns the outcome and nothing protected can be consumed.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Fusion = require(Shared.Data.FusionDatabase)
local Powers = require(Shared.Data.Powers)
local F = {}
local ctx: any
local Data: any
local rng = Random.new()

local function check(player: Player, a: string, b: string): (string?, any, any, any)
	local d = Data.get(player)
	local ia, ib = d.powers[a], d.powers[b]
	if not ia or not ib then return "You don't own those powers", nil, nil, nil end
	if a == b then return "Choose two different powers", nil, nil, nil end
	for _, i in { ia, ib } do
		local why = ctx.PowerService.protected(i)
		if why then return why, nil, nil, nil end
	end
	return nil, ia, ib, Fusion.find(ia.id, ib.id)
end
function F.init(c: any)
	ctx, Data = c, c.PlayerDataService
	c.ValidationService.on("FusePreview", function(player, a, b)
		local err, ia, ib, recipe = check(player, a, b)
		if err then return err end
		if not recipe then return { ok = true, match = false } end
		local known = Data.get(player).recipes[recipe.id] ~= nil
		return {
			ok = true,
			match = true,
			known = known,
			credits = recipe.credits,
			shards = recipe.shards,
			hint = recipe.hint,
			result = known and recipe.result or nil,
			rarity = Powers.byId[recipe.result].rarity,
			variantChance = (ia.v or ib.v) and 0.35 or 0,
		}
	end)
	c.ValidationService.on("Fuse", function(player, a, b, confirm)
		if confirm ~= true then return "Please confirm the fusion" end
		local d = Data.get(player)
		local err, ia, ib, recipe = check(player, a, b)
		if err then return err end
		if not recipe then return "These two only stare at each other. Nothing was used." end
		if not c.EconomyService.charge(player, { credits = recipe.credits, shards = recipe.shards }) then return "Not enough resources" end
		-- a variation carries over 35% of the time; otherwise the result is plain
		local variant = nil
		local source = ia.v or ib.v
		if source and rng:NextNumber() < 0.35 then variant = source end
		local keep = rng:NextNumber() < 0.1 * (d.ascension.perks.WildFusion or 0) and (rng:NextNumber() < 0.5 and a or b) or nil
		if keep ~= a then c.PowerService.remove(player, a) end
		if keep ~= b then c.PowerService.remove(player, b) end
		local uid, isNew = c.PowerService.give(player, recipe.result, variant)
		assert(uid, "fusion always frees more space than it needs")
		local fresh = d.recipes[recipe.id] == nil
		d.recipes[recipe.id] = (d.recipes[recipe.id] or 0) + 1
		Data.dirty(player, "recipes")
		Data.stat(player, "fusions")
		if fresh then
			Data.stat(player, "recipes")
			c.QuestService.signal(player, "recipe", { id = recipe.id })
		end
		c.QuestService.signal(player, "fuse", { id = recipe.result })
		return { ok = true, uid = uid, power = recipe.result, variant = variant, isNew = isNew, fresh = fresh, kept = keep }
	end)
end
return F
