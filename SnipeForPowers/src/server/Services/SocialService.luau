--!nonstrict
-- Emotes and profiles.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Items = require(ReplicatedStorage.Shared.Data.ShopDatabase)
local S = {}
function S.init(ctx: any)
	local Data = ctx.PlayerDataService
	ctx.ValidationService.on("Emote", function(player, id)
		local d, item = Data.get(player), Items.byId[id]
		if not item or item.kind ~= "emote" or not d.owned[id] then return "You don't own that emote" end
		if ctx.ArenaService.inMatch(player) then return "Not in the ring" end
		ctx.ValidationService.pushDim(ctx.DimensionService.of(player), "Emoted", player.UserId, item.anim)
		return true
	end)
	ctx.ValidationService.on("GetProfile", function(_, userId)
		local target = Players:GetPlayerByUserId(math.floor(userId))
		local d = target and Data.get(target)
		if not d then return "That hunter is not here" end
		return {
			ok = true,
			name = target.DisplayName,
			unique = Data.unique(d),
			stats = table.clone(d.stats),
			ascension = d.ascension.level,
			weapon = d.weapon,
			visit = d.sanctuary.visit,
			level = d.sanctuary.level,
		}
	end)
end
return S
