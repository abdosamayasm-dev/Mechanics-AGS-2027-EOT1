--!nonstrict
-- Personal islands: pads, decorations, themes, income, visits. Income is computed from elapsed time, never ticked.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Items = require(Shared.Data.ShopDatabase)
local Dimensions = require(Shared.Data.DimensionDatabase)
local Rules = require(Shared.Util.SanctuaryRules)
local DecorModels = require(Shared.Assets.DecorModels)
local SanctuaryModel = require(Shared.Assets.SanctuaryModel)

local S = {}
local ctx: any
local Data: any
local plots: { [number]: any } = {}
local plotOf: { [Player]: number } = {}
local plotModels: { [Player]: any } = {}

function S.plotOf(player: Player): number? return plotOf[player] end
function S.modelOf(player: Player): any? return plotModels[player] end

function S.compute(d: any): (number, { any }, boolean)
	local placed = {}
	for _, i in d.powers do
		if i.st == "sanctuary" then table.insert(placed, i) end
	end
	local bonus = (d.owned.ResYield or 0) * Items.byId.ResYield.per
	for _, id in d.equipped.artifacts do
		local r = Items.byId[id]
		if r and r.stat == "income" then
			bonus += r.amount
		end
	end
	return Rules.income(placed, d.mastery, bonus)
end
-- Bank everything earned up to now at the CURRENT rate. Call before any change to pads.
function S.settle(player: Player)
	local d = Data.get(player)
	if not d then return end
	local s, now = d.sanctuary, os.time()
	if s.t == 0 or s.t > now then
		s.t = now
		return
	end
	local rate = (S.compute(d))
	local dt = now - s.t
	s.t = now
	if dt <= 0 or rate <= 0 then return end
	if s.auto then
		ctx.EconomyService.grant(player, { credits = rate * dt })
	else
		-- the cap never eats what is already banked, even after a strong power leaves its pad
		s.stored = math.max(s.stored, math.min(s.stored + rate * dt, rate * GameConfig.CollectorSeconds))
	end
	Data.dirty(player, "sanctuary")
end
function S.offline(player: Player, d: any)
	local s, now = d.sanctuary, os.time()
	local away = (d.last > 0 and now > d.last) and now - d.last or 0
	s.t = now
	if not GameConfig.Flags.OfflineIncome or away < 120 then return end
	local rate = (S.compute(d))
	local pct = GameConfig.OfflineRate + (d.owned.ResOffline or 0) * Items.byId.ResOffline.per
	local earned = math.floor(rate * math.min(away, GameConfig.OfflineSecondsCap) * pct)
	if earned > 0 then
		ctx.EconomyService.grant(player, { credits = earned })
		task.delay(
			5,
			function() ctx.ValidationService.notify(player, `Your Sanctuary earned {earned} Credits while you were away`, "good") end
		)
	end
end

function S.refresh(player: Player)
	local d, model = Data.get(player), plotModels[player]
	if not d or not model then return end
	local rate, synergies, clash = S.compute(d)
	model:SetAttribute("Rate", rate)
	local pads = model:FindFirstChild("Pads")
	local open = Rules.pads(d.sanctuary.level, d.ascension.perks.GrandGarden)
	local placed = {}
	for uid, i in d.powers do
		if i.st == "sanctuary" then placed[i.sl] = { uid = uid, inst = i } end
	end
	for _, pad in pads:GetChildren() do
		local n = pad:GetAttribute("Pad")
		local on = placed[n]
		pad:SetAttribute("PowerId", on and on.inst.id or nil)
		pad:SetAttribute("Variant", on and on.inst.v or nil)
		pad:SetAttribute("Uid", on and on.uid or nil)
		pad:SetAttribute("Mastery", on and Rules.masteryLevel(d.mastery[on.inst.id] or 0) or nil)
		pad:SetAttribute("Open", n <= open)
	end
	local fams = {}
	for _, s in synergies do
		table.insert(fams, s.family .. ":" .. s.tier)
		if s.family ~= "Harmony" then ctx.QuestService.signal(player, "synergy", { family = s.family }) end
	end
	model:SetAttribute("Synergy", table.concat(fams, ","))
	model:SetAttribute("Clash", clash)
	if clash then ctx.QuestService.signal(player, "clash", {}) end
end

function S.rebuild(player: Player)
	local slot, d = plotOf[player], Data.get(player)
	if not slot or not d then return end
	local old = plotModels[player]
	local theme = Items.byId[d.sanctuary.theme] or Items.byId.ThemeDawn
	local model = SanctuaryModel.build(
		d.sanctuary.level,
		theme,
		Rules.pads(d.sanctuary.level, d.ascension.perks.GrandGarden),
		Rules.decorSlots(d.sanctuary.level)
	)
	local center = Dimensions.sanctuaryCenter(slot)
	model:PivotTo(CFrame.lookAt(center, Vector3.new(0, center.Y, 0)))
	model.Name = "Plot" .. slot
	model:SetAttribute("OwnerId", player.UserId)
	model:SetAttribute("OwnerName", player.DisplayName)
	model:SetAttribute("Theme", theme.id)
	model:SetAttribute("Level", d.sanctuary.level)
	plotModels[player] = model
	S.decorate(player)
	model.Parent = workspace.World.Sanctuaries
	if old then old:Destroy() end
	S.refresh(player)
end
function S.decorate(player: Player)
	local d, model = Data.get(player), plotModels[player]
	local folder = model:FindFirstChild("Decor")
	folder:ClearAllChildren()
	for _, spot in model.DecorSpots:GetChildren() do
		local id = d.sanctuary.decor[tostring(spot:GetAttribute("Slot"))]
		local item = id and Items.byId[id]
		if item then
			local best = nil
			if item.model == "trophy" then
				local Powers, Rarity = require(Shared.Data.Powers), require(Shared.Config.Rarity)
				for pid in d.atlas do
					local p = Powers.byId[pid]
					if p and (not best or Rarity.byId[p.rarity].order > Rarity.byId[best.rarity].order) then best = p end
				end
			end
			local m = DecorModels.build(item.model, { weapon = d.weapon, skin = d.equipped.skin, power = best and best.id })
			m:PivotTo(spot.CFrame * CFrame.new(0, 0.3, 0))
			m.Parent = folder
		end
	end
end
function S.teleportPoint(player: Player): CFrame?
	local slot = plotOf[player]
	if not slot then return nil end
	local c = Dimensions.sanctuaryCenter(slot)
	return CFrame.lookAt(c, Vector3.new(0, c.Y, 0)) * CFrame.new(0, 5, -34) * CFrame.Angles(0, math.pi, 0)
end

function S.playerAdded(player: Player, d: any)
	for i = 1, 12 do
		if not plots[i] then
			plots[i] = player
			plotOf[player] = i
			break
		end
	end
	S.offline(player, d)
	S.rebuild(player)
end
function S.playerRemoving(player: Player)
	S.settle(player)
	local slot = plotOf[player]
	if slot then plots[slot] = nil end
	plotOf[player] = nil
	if plotModels[player] then
		plotModels[player]:Destroy()
		plotModels[player] = nil
	end
end
function S.canVisit(visitor: Player, owner: Player): boolean
	if visitor == owner then return true end
	local d = Data.get(owner)
	local policy = d and d.sanctuary.visit or "closed"
	if policy == "everyone" then return true end
	if policy == "friends" then
		local ok, friends = pcall(function() return visitor:IsFriendsWithAsync(owner.UserId) end)
		return ok and friends
	end
	return false
end

function S.init(c: any)
	ctx, Data = c, c.PlayerDataService
	local on = c.ValidationService.on
	on("Collect", function(player)
		local d = Data.get(player)
		S.settle(player)
		local n = math.floor(d.sanctuary.stored)
		if n < 1 then return "Nothing to collect yet" end
		d.sanctuary.stored = 0
		ctx.EconomyService.grant(player, { credits = n })
		Data.dirty(player, "sanctuary")
		ctx.QuestService.signal(player, "collect", { n = n })
		return { ok = true, amount = n }
	end)
	on("BuyAuto", function(player)
		local d = Data.get(player)
		if d.sanctuary.auto then return "Already unlocked" end
		if not ctx.EconomyService.charge(player, Rules.autoCost) then return "Not enough resources" end
		S.settle(player)
		ctx.EconomyService.grant(player, { credits = d.sanctuary.stored })
		d.sanctuary.stored = 0
		d.sanctuary.auto = true
		Data.dirty(player, "sanctuary")
		ctx.QuestService.signal(player, "auto", {})
		return true
	end)
	on("ExpandSanctuary", function(player)
		local d = Data.get(player)
		local cost = Rules.expandCost[d.sanctuary.level]
		if d.sanctuary.level >= GameConfig.SanctuaryMaxLevel or not cost then return "Your island is as large as it gets" end
		if not ctx.EconomyService.charge(player, cost) then return "Not enough resources" end
		S.settle(player)
		d.sanctuary.level += 1
		Data.dirty(player, "sanctuary")
		S.rebuild(player)
		ctx.QuestService.signal(player, "expand", {})
		return { ok = true, level = d.sanctuary.level }
	end)
	on("PlaceDecor", function(player, id, slot)
		local d = Data.get(player)
		slot = math.floor(slot)
		if slot < 1 or slot > Rules.decorSlots(d.sanctuary.level) then return "That spot is not built yet" end
		if id ~= nil then
			local item = Items.byId[id]
			if not item or item.kind ~= "decor" or not d.owned[id] then return "You don't own that decoration" end
			local used = 0
			for s, other in d.sanctuary.decor do
				if other == id and s ~= tostring(slot) then
					used += 1
				end
			end
			if used >= d.owned[id] then return "All of yours are already placed" end
		end
		d.sanctuary.decor[tostring(slot)] = id
		Data.dirty(player, "sanctuary")
		S.decorate(player)
		if id then
			local n = 0
			for _ in d.sanctuary.decor do
				n += 1
			end
			Data.stat(player, "decorPlaced", nil, n)
			ctx.QuestService.signal(player, "decor", {})
		end
		return true
	end)
	on("SetVisitPolicy", function(player, policy)
		if policy ~= "everyone" and policy ~= "friends" and policy ~= "closed" then return "Unknown option" end
		Data.get(player).sanctuary.visit = policy
		Data.dirty(player, "sanctuary")
		return true
	end)
	on("Visit", function(player, userId)
		local owner = Players:GetPlayerByUserId(math.floor(userId))
		if not owner or not Data.get(owner) then return "That hunter is not here" end
		if not S.canVisit(player, owner) then return "Their Sanctuary is not open to you" end
		return ctx.DimensionService.teleport(player, S.teleportPoint(owner), "Nexus")
	end)
end
function S.start()
	task.spawn(function()
		while true do
			task.wait(10)
			for player in plotOf do
				S.settle(player)
			end
		end
	end)
end
S.storage = ServerStorage
return S
