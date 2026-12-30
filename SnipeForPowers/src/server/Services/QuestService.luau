--!nonstrict
-- Authored quests plus daily/weekly templates. Every system reports events here; nothing else can complete a quest.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Quests = require(Shared.Data.QuestDatabase)
local Npcs = require(Shared.Data.NpcDatabase)
local Secrets = require(Shared.Data.SecretDatabase)
local Q = {}
local ctx: any
local Data: any

function Q.unlocked(d: any, q: any): boolean
	if d.quests.done[q.id] then return false end
	for _, r in q.requires do
		if not d.quests.done[r] then return false end
	end
	return true
end
-- Progress counts as soon as the previous quests are finished, even before their rewards are picked up.
function Q.open(d: any, q: any): boolean
	if d.quests.done[q.id] then return false end
	for _, r in q.requires do
		if not d.quests.done[r] and not Q.complete(Quests.byId[r].objectives, d.quests.p[r]) then return false end
	end
	return true
end
function Q.matches(filter: any, payload: any): boolean
	for k, want in filter do
		if string.sub(k, 1, 4) == "min_" then
			if (payload[string.sub(k, 5)] or 0) < want then return false end
		elseif string.sub(k, 1, 4) == "any_" then
			if not table.find(want, payload[string.sub(k, 5)]) then return false end
		elseif k ~= "key" and payload[k] ~= want then
			return false
		end
	end
	return true
end
local KIND: { [string]: { string } } = {
	captureKinds = { "capture", "" },
	arenaKinds = { "arenaKO", "" },
	visitKinds = { "visit", "dim" },
	encounterKinds = { "encounter", "id" },
}

-- progress = { [i] = n, k = { [i] = { [key] = true } } }; returns changed
local function advance(objs: { any }, progress: any, type_: string, payload: any): boolean
	local changed = false
	for i, o in objs do
		local key = tostring(i)
		local n = progress[key] or 0
		if n < o.n then
			local kind = KIND[o.type]
			if kind and kind[1] == type_ then
				local value = payload[kind[2] ~= "" and kind[2] or o.filter.key]
				if value ~= nil then
					progress.k = progress.k or {}
					progress.k[key] = progress.k[key] or {}
					if not progress.k[key][tostring(value)] then
						progress.k[key][tostring(value)] = true
						progress[key] = n + 1
						changed = true
					end
				end
			elseif o.type == type_ and Q.matches(o.filter, payload) then
				progress[key] = math.min(o.n, n + (payload.n or 1))
				changed = true
			end
		end
	end
	return changed
end
Q.advance = advance
function Q.complete(objs: { any }, progress: any?): boolean
	if not progress then return false end
	for i, o in objs do
		if (progress[tostring(i)] or 0) < o.n then return false end
	end
	return true
end

-- Things that can only happen once also count when they happened BEFORE the quest was available.
local PAST: { [string]: (any, any) -> number } = {
	secret = function(d, f)
		local n = 0
		for id in d.secrets do
			if (f.id == nil or f.id == id) and (f.dim == nil or Secrets.byId[id] and Secrets.byId[id].dim == f.dim) then
				n += 1
			end
		end
		return n
	end,
	auto = function(d) return d.sanctuary.auto and 1 or 0 end,
	expand = function(d) return d.sanctuary.level - 1 end,
	recipe = function(d)
		local n = 0
		for _ in d.recipes do
			n += 1
		end
		return n
	end,
	buyWeapon = function(d)
		local n = -1
		for _ in d.weapons do
			n += 1
		end
		return n
	end,
	upgrade = function(d, f)
		if not f.min_level then return 0 end
		for _, w in d.weapons do
			for _, l in w.up do
				if l >= f.min_level then return 1 end
			end
		end
		return 0
	end,
	path = function(d)
		for _, w in d.weapons do
			if w.path then return 1 end
		end
		return 0
	end,
}
function Q.catchUp(player: Player)
	local d = Data.get(player)
	if not d then return end
	for _, q in Quests.list do
		if Q.open(d, q) then
			for i, o in q.objectives do
				local past = PAST[o.type] and math.min(o.n, PAST[o.type](d, o.filter)) or 0
				local p = d.quests.p[q.id]
				if past > (p and p[tostring(i)] or 0) then
					p = p or {}
					p[tostring(i)] = past
					d.quests.p[q.id] = p
					Data.dirty(player, "quests")
				end
			end
		end
	end
end

function Q.signal(player: Player, type_: string, payload: any)
	local d = Data.get(player)
	if not d then return end
	local touched, finished = false, false
	for _, q in Quests.list do
		if Q.open(d, q) then
			local p = d.quests.p[q.id]
			local was = Q.complete(q.objectives, p)
			if not was then
				p = p or {}
				if advance(q.objectives, p, type_, payload) then
					d.quests.p[q.id] = p
					touched = true
					if Q.complete(q.objectives, p) then
						finished = true
						ctx.ValidationService.push(player, "Celebrate", { kind = "quest", title = q.name, id = q.id })
					end
				end
			end
		end
	end
	if touched then Data.dirty(player, "quests") end
	if finished then Q.catchUp(player) end
	for _, field in { "daily", "weekly" } do
		local any_ = false
		for _, entry in d[field].list do
			local t = Quests.templates[entry.id]
			if t and not entry.claimed and advance({ t.objective }, entry.p, type_, payload) then
				any_ = true
				if Q.complete({ t.objective }, entry.p) then
					ctx.ValidationService.push(player, "Celebrate", { kind = "quest", title = t.name, id = entry.id })
				end
			end
		end
		if any_ then Data.dirty(player, field) end
	end
end

function Q.dailyScale(d: any): number
	local u = Data.unique(d)
	return 140 + u * 28 + u * u * 5
end
function Q.rollPeriodic(player: Player)
	local d = Data.get(player)
	if not d then return end
	local day, week = math.floor(os.time() / 86400), math.floor((os.time() / 86400 + 4) / 7)
	local function pick(pool: { any }, count: number, seed: number): { any }
		local rng, copy, out = Random.new(seed), table.clone(pool), {}
		for _ = 1, count do
			local t: any = table.remove(copy, rng:NextInteger(1, #copy))
			table.insert(out, { id = t.id, p = {}, claimed = false })
		end
		return out
	end
	if d.daily.day ~= day then
		d.daily = { day = day, list = pick(Quests.daily, 3, day * 31 + player.UserId % 100000) }
		Data.dirty(player, "daily")
	end
	if d.weekly.week ~= week then
		d.weekly = { week = week, list = pick(Quests.weekly, 2, week * 77 + player.UserId % 100000) }
		Data.dirty(player, "weekly")
	end
end
function Q.playerAdded(player: Player)
	Q.rollPeriodic(player)
	Q.catchUp(player)
end

function Q.nextTrack(d: any)
	for _, cat in
		{ "Beginner", "Story", "Exploration", "Discovery", "Precision", "Sanctuary", "Fusion", "Weapons", "Cooperative", "Arena", "Secret" }
	do
		for _, q in Quests.list do
			if q.category == cat and Q.unlocked(d, q) then
				d.quests.track = q.id
				return
			end
		end
	end
	d.quests.track = nil
end

function Q.init(c: any)
	ctx, Data = c, c.PlayerDataService
	local on = c.ValidationService.on
	on("ClaimQuest", function(player, id)
		local d = Data.get(player)
		local q = Quests.byId[id]
		if q then
			if d.quests.done[id] then return "Already claimed" end
			if not Q.unlocked(d, q) or not Q.complete(q.objectives, d.quests.p[id]) then return "Not finished yet" end
			d.quests.done[id] = true -- mark before paying: a reward can never be paid twice
			d.quests.p[id] = nil
			if d.quests.track == id then Q.nextTrack(d) end
			Q.catchUp(player)
			Data.dirty(player, "quests")
			c.EconomyService.grant(player, q.reward)
			Data.stat(player, "quests")
			return { ok = true, reward = q.reward }
		end
		for _, field in { "daily", "weekly" } do
			for _, entry in d[field].list do
				if entry.id == id then
					local t = Quests.templates[id]
					if entry.claimed then return "Already claimed" end
					if not Q.complete({ t.objective }, entry.p) then return "Not finished yet" end
					entry.claimed = true
					Data.dirty(player, field)
					local reward = table.clone(t.extra)
					reward.credits = math.floor(Q.dailyScale(d) * t.credits)
					c.EconomyService.grant(player, reward)
					return { ok = true, reward = reward }
				end
			end
		end
		return "Unknown quest"
	end)
	on("TrackQuest", function(player, id)
		local d, q = Data.get(player), Quests.byId[id]
		if not q or not Q.unlocked(d, q) then return "That quest is not available" end
		d.quests.track = id
		Data.dirty(player, "quests")
		return true
	end)
	on("Talk", function(player, npc)
		if not Npcs.byId[npc] then return "Nobody by that name" end
		Q.signal(player, "talk", { npc = npc })
		return true
	end)
end
function Q.start()
	task.spawn(function()
		while true do
			task.wait(60)
			for player in Data.profiles do
				Q.rollPeriodic(player)
			end
		end
	end)
end
return Q
