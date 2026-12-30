--!nonstrict
-- The only code allowed to change a balance.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Items = require(ReplicatedStorage.Shared.Data.ShopDatabase)
local E = {}
local ctx: any
local CUR = { "credits", "shards", "tokens", "eventTokens" }

function E.canAfford(d: any, cost: any): boolean
	for _, k in CUR do
		if (cost[k] or 0) > d[k] then return false end
	end
	return true
end
-- Atomic: never yields between the check and the deduction.
function E.charge(player: Player, cost: any): boolean
	local d = ctx.PlayerDataService.get(player)
	if not d or not E.canAfford(d, cost) then return false end
	for _, k in CUR do
		local n = cost[k] or 0
		assert(n >= 0 and n == n, "bad cost")
		if n > 0 then
			d[k] -= n
			d.stats["spent_" .. k] = (d.stats["spent_" .. k] or 0) + n
			ctx.PlayerDataService.dirty(player, k)
		end
	end
	return true
end
function E.grant(player: Player, reward: any, reason: string?)
	local d = ctx.PlayerDataService.get(player)
	if not d or not reward then return end
	for _, k in CUR do
		local n = math.floor((reward[k] or 0) + 0.5)
		if n > 0 then
			d[k] = math.min(1e15, d[k] + n)
			d.stats["earned_" .. k] = (d.stats["earned_" .. k] or 0) + n
			ctx.PlayerDataService.dirty(player, k)
		end
	end
	if reward.item and Items.byId[reward.item] and not d.owned[reward.item] then
		d.owned[reward.item] = 1
		ctx.PlayerDataService.dirty(player, "owned")
	end
	if reason then ctx.ValidationService.push(player, "Celebrate", { kind = "reward", title = reason, reward = reward }) end
end
function E.init(c: any) ctx = c end
return E
