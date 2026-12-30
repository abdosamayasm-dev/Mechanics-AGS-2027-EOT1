--!nonstrict
-- All storefronts except rifles. Prices, stock and ownership come from ShopDatabase on the server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Items = require(Shared.Data.ShopDatabase)
local Fusion = require(Shared.Data.FusionDatabase)
local S = {}
local ctx: any
local Data: any

function S.price(d: any, item: any): any
	if item.kind == "research" then
		local tier = d.owned[item.id] or 0
		return { shards = math.floor(item.base * (1 + tier * 1.2)) }
	end
	return item.cost
end
function S.buy(player: Player, shopId: string, itemId: string): any
	local d, shop, item = Data.get(player), Items.shops[shopId], Items.byId[itemId]
	if not shop or not item then return "Unknown item" end
	local stock = shop.rotating and Items.marketStock(os.time()) or shop.items
	if not table.find(stock, itemId) then return "Not in stock" end
	local owned = d.owned[itemId] or 0
	if item.kind == "research" then
		if owned >= item.max then return "Fully researched" end
	elseif item.kind == "decor" then
		if owned >= 5 then return "You have enough of those" end
	elseif item.kind == "consumable" then
		if owned >= 20 then return "You can carry 20 at most" end
	elseif item.kind ~= "bundle" and owned > 0 then return "Already owned" end
	if not ctx.EconomyService.charge(player, S.price(d, item)) then return "Not enough resources" end
	if item.kind == "bundle" then
		ctx.EconomyService.grant(player, item.give)
	else
		if item.kind == "research" then ctx.SanctuaryService.settle(player) end
		d.owned[itemId] = owned + 1
		Data.dirty(player, "owned")
		if item.kind == "research" then ctx.SanctuaryService.refresh(player) ctx.QuestService.signal(player, "research", { id = itemId }) end
	end
	return { ok = true, owned = d.owned[itemId] }
end
function S.init(c: any)
	ctx, Data = c, c.PlayerDataService
	local on = c.ValidationService.on
	on("Purchase", S.buy)
	on("EquipItem", function(player, id)
		local d, item = Data.get(player), Items.byId[id]
		if not item or not d.owned[id] then return "You don't own that" end
		if item.kind == "artifact" then
			local list = d.equipped.artifacts
			local at = table.find(list, id)
			c.SanctuaryService.settle(player)
			if at then table.remove(list, at) else
				if #list >= 2 + (d.ascension.perks.TwinRelic or 0) then return "Take one off first" end
				table.insert(list, id)
			end
			c.SanctuaryService.refresh(player)
			c.WeaponService.refresh(player)
		elseif item.kind == "theme" then
			d.sanctuary.theme = id
			Data.dirty(player, "sanctuary")
			c.SanctuaryService.rebuild(player)
		elseif item.kind == "skin" or item.kind == "trail" or item.kind == "burst" then
			d.equipped[item.kind] = if d.equipped[item.kind] == id and item.kind ~= "burst" then nil else id
			if item.kind == "skin" then c.WeaponService.equipModel(player) end
		else return "That can't be equipped" end
		Data.dirty(player, "equipped")
		return true
	end)
	on("UseConsumable", function(player, id)
		local d, item = Data.get(player), Items.byId[id]
		if not item or item.kind ~= "consumable" or (d.owned[id] or 0) < 1 then return "You don't have that" end
		local out: any = { ok = true }
		if item.min then
			local dim, zone = c.SpawnService.nearestZone(player)
			if dim == "Nexus" or dim == "Arena" then return "Use lures in a hunting dimension" end
			local power = c.SpawnService.roll(dim, c.SpawnService.luck(dim), nil, item.min)
			if not power then return "Nothing that rare lives here. Try a further dimension." end
			c.SpawnService.spawn(dim, zone, power, { variant = c.SpawnService.rollVariant(dim) })
			out.power = power.id
			c.ValidationService.pushDim(dim, "Notify", `{player.DisplayName}'s lure called {power.name}!`, "good")
		else
			local unknown = {}
			for _, r in Fusion.list do if not d.recipes[r.id] and not d.hints[r.id] then table.insert(unknown, r) end end
			if #unknown == 0 then return "You already know every recipe" end
			local r = unknown[c.SpawnService.rng:NextInteger(1, #unknown)]
			d.hints[r.id] = true
			out.recipe = r.id
			Data.dirty(player, "hints")
		end
		d.owned[id] -= 1
		if d.owned[id] <= 0 then d.owned[id] = nil end
		Data.dirty(player, "owned")
		return out
	end)
end
return S
