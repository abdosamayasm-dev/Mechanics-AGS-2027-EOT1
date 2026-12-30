--!nonstrict
-- The first minute. One friendly power belongs to the new hunter alone, so nobody can take their first capture.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Powers = require(Shared.Data.Powers)
local Dimensions = require(Shared.Data.DimensionDatabase)
local T = {}
local ctx: any
local Data: any
-- steps: 0 capture, 1 place, 2 collect/upgrade, 3 done, 99 skipped
function T.friend(player: Player)
	local d = Data.get(player)
	if not d or d.tutorial ~= 0 or not player.Parent then return end
	for _, e in ctx.SpawnService.byDim.Nexus do
		if e.owner == player then return end
	end
	local nexus = Dimensions.byId.Nexus
	local e = ctx.SpawnService.spawn("Nexus", 1, Powers.byId.PetalWink, {
		owner = player,
		easy = true,
		origin = nexus.center + nexus.landing + Vector3.new(0, 14, -52),
		radius = 9,
		height = 5,
		behavior = "hover",
		capture = "body",
	})
	e.expires = math.huge
	e.speed = 0.6
end
function T.advance(player: Player, step: number)
	local d = Data.get(player)
	if not d or d.tutorial >= step then return end
	d.tutorial = step
	Data.dirty(player, "tutorial")
end
function T.playerAdded(player: Player, d: any)
	if d.tutorial == 0 then T.friend(player) end
end
function T.init(c: any)
	ctx, Data = c, c.PlayerDataService
	c.ValidationService.on("SkipTutorial", function(player)
		T.advance(player, 99)
		for _, e in ctx.SpawnService.byDim.Nexus do
			if e.owner == player then ctx.SpawnService.remove(e, "gone") end
		end
		return true
	end)
	local base = c.QuestService.signal
	c.QuestService.signal = function(player, type_, payload)
		base(player, type_, payload)
		local d = Data.get(player)
		if not d or d.tutorial >= 3 then return end
		if d.tutorial == 0 and type_ == "capture" then
			T.advance(player, 1)
		elseif d.tutorial <= 1 and type_ == "place" then
			T.advance(player, 2)
		elseif d.tutorial <= 2 and type_ == "upgrade" then
			T.advance(player, 3)
		end
	end
end
return T
