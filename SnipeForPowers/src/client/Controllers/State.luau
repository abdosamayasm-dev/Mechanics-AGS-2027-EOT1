--!nonstrict
-- A read-only mirror of the player's profile. The server pushes changed fields; nothing here can grant anything.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Shared = ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Powers = require(Shared.Data.Powers)
local Items = require(Shared.Data.ShopDatabase)
local Quests = require(Shared.Data.QuestDatabase)
local Progress = require(Shared.Data.ProgressDatabase)
local WeaponStats = require(Shared.Util.WeaponStats)
local Rules = require(Shared.Util.SanctuaryRules)
local Signal = require(Shared.Util.Signal)

local S = {}
S.data = nil :: any
S.changed = Signal.new() -- fires (set of changed keys)
S.dimension = Signal.new()
S.trial = nil :: string?
S.me = Players.LocalPlayer
local buffs: { any } = {}
local cell, cellT = 0, 0

function S.dim(): string return S.me:GetAttribute("Dimension") or "Nexus" end
function S.inArena(): boolean return S.me:GetAttribute("InArena") == true end
function S.setting(key: string, default: any): any
	local v = S.data and S.data.settings[key]
	if v == nil then return default end
	return v
end
function S.unique(): number
	local n = 0
	for _ in S.data.atlas do
		n += 1
	end
	return n
end
function S.count(): number
	local n = 0
	for _ in S.data.powers do
		n += 1
	end
	return n
end
function S.capacity(): number return GameConfig.InventoryCap + (S.data.owned.ResStorage or 0) * Items.byId.ResStorage.per end
function S.abilitySlots(): number return GameConfig.AbilitySlots + (S.data.ascension.perks.FourthSlot or 0) end
function S.loadout(): { [number]: any }
	local out = {}
	for uid, i in S.data.powers do
		if i.st == "ability" then out[i.sl] = { uid = uid, inst = i, power = Powers.byId[i.id] } end
	end
	return out
end
function S.placed(): { [number]: any }
	local out = {}
	for uid, i in S.data.powers do
		if i.st == "sanctuary" then out[i.sl] = { uid = uid, inst = i, power = Powers.byId[i.id] } end
	end
	return out
end
function S.pads(): number return Rules.pads(S.data.sanctuary.level, S.data.ascension.perks.GrandGarden) end
function S.mastery(id: string): (number, number, number)
	local xp = S.data.mastery[id] or 0
	local lvl = 0
	while lvl < Progress.mastery.max and xp >= Progress.mastery.need(lvl) do
		xp -= Progress.mastery.need(lvl)
		lvl += 1
	end
	return lvl, xp, lvl >= Progress.mastery.max and 1 or Progress.mastery.need(lvl)
end
function S.income(): (number, { any }, boolean)
	local list, d = {}, S.data
	for _, p in S.placed() do
		table.insert(list, p.inst)
	end
	local bonus = (d.owned.ResYield or 0) * Items.byId.ResYield.per
	for _, id in d.equipped.artifacts do
		local r = Items.byId[id]
		if r and r.stat == "income" then
			bonus += r.amount
		end
	end
	return Rules.income(list, d.mastery, bonus)
end
function S.stored(): number -- what the collector holds right now, estimated between server settlements
	local s, rate = S.data.sanctuary, (S.income())
	if s.auto then return 0 end
	return math.min(s.stored + rate * math.max(0, os.time() - s.t), rate * GameConfig.CollectorSeconds)
end
function S.canAfford(cost: any): boolean
	for _, k in { "credits", "shards", "tokens", "eventTokens" } do
		if (cost[k] or 0) > S.data[k] then return false end
	end
	return true
end
function S.weaponId(): string return S.trial or S.data.weapon end
function S.stats(id: string?, w: any?): any
	local d = S.data
	local wid = id or S.weaponId()
	local rifle = w or d.weapons[wid] or { up = {}, tier = 0, sockets = {} }
	local socketed, active = {}, {}
	for _, uid in rifle.sockets do
		local i = d.powers[uid]
		if i then table.insert(socketed, i.id) end
	end
	if not id then
		local now = os.clock()
		for i = #buffs, 1, -1 do
			if buffs[i].t1 < now then
				table.remove(buffs, i)
			elseif buffs[i].t0 <= now then
				table.insert(active, buffs[i])
			end
		end
	end
	return WeaponStats.compute(wid, rifle, socketed, d.equipped.artifacts, active)
end
function S.buff(stat: string, mul: number, dur: number, after: number?)
	S.cell()
	local t = os.clock() + (after or 0)
	table.insert(buffs, { stat = stat, mul = mul, t0 = t, t1 = t + dur })
end
function S.cell(): (number, number)
	local st = S.stats()
	local now = os.clock()
	cell = math.min(st.cap, cell + (now - cellT) * st.recharge)
	cellT = now
	return cell, st.cap
end
function S.addCell(n: number)
	local c, cap = S.cell()
	cell = math.clamp(c + n, 0, cap)
end
function S.setCell(n: number)
	cell, cellT = n, os.clock()
end

function S.questOpen(q: any): boolean
	if S.data.quests.done[q.id] then return false end
	for _, r in q.requires do
		if not S.data.quests.done[r] then return false end
	end
	return true
end
function S.questReady(q: any): boolean
	local p = S.data.quests.p[q.id]
	if not p then return false end
	for i, o in q.objectives do
		if (p[tostring(i)] or 0) < o.n then return false end
	end
	return true
end
function S.periodicReady(entry: any): boolean
	local t = Quests.templates[entry.id]
	return t ~= nil and not entry.claimed and (entry.p["1"] or 0) >= t.objective.n
end
function S.achValue(stat: string): number return stat == "unique" and S.unique() or S.data.stats[stat] or 0 end
-- how many rewards are waiting: { quests, periodic, achievements, atlas }
function S.waiting(): (number, number, number, number)
	local d, q, p, a, m = S.data, 0, 0, 0, 0
	for _, x in Quests.list do
		if S.questOpen(x) and S.questReady(x) then
			q += 1
		end
	end
	for _, f in { "daily", "weekly" } do
		for _, e in d[f].list do
			if S.periodicReady(e) then
				p += 1
			end
		end
	end
	for _, x in Progress.achievements do
		if not d.ach[x.id] and S.achValue(x.stat) >= x.goal then
			a += 1
		end
	end
	for i, x in Progress.milestones do
		if not d.milestones[tostring(i)] and S.unique() >= x.at then
			m += 1
		end
	end
	return q, p, a, m
end

function S.load(C: any): any
	local res
	for attempt = 1, 40 do
		res = C.Net.call("Ready")
		if res.ok then break end
		task.wait(math.min(3, 0.4 * attempt))
	end
	if not res.ok then return res end
	S.data, S.guest, S.version, S.plot = res.data, res.guest, res.version, res.plot
	S.setCell(S.stats().cap)
	return res
end
function S.init(c: any)
	c.Net.on("State", function(fields)
		if not S.data then return end
		local keys = {}
		for k, v in fields do
			if k == "trial" then
				S.trial = v or nil
				S.setCell(S.stats().cap)
			else
				S.data[k] = v
			end
			keys[k] = true
		end
		S.changed:Fire(keys)
	end)
	c.Net.on("PowerDelta", function(delta)
		if not S.data then return end
		for uid, inst in delta do
			S.data.powers[uid] = inst or nil
		end
		S.changed:Fire({ powers = true })
	end)
	local last = S.dim()
	S.me:GetAttributeChangedSignal("Dimension"):Connect(function()
		local now = S.dim()
		if now ~= last then
			last = now
			S.dimension:Fire(now)
		end
	end)
	S.me:GetAttributeChangedSignal("InArena"):Connect(function() S.changed:Fire({ arena = true }) end)
end
return S
