-- Every table the game reads: counts promised by the design, unique ids, valid references, reachable goals.
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
T.suite("data")
S.boot(process.args[1])
local sh = S.shared
local Powers, Rarity, Families, Capture, Variants =
	sh("Data/Powers"), sh("Config/Rarity"), sh("Config/Families"), sh("Config/CaptureRules"), sh("Config/Variants")
local Weapons, Upgrades, Fusion, Quests, Dims =
	sh("Data/WeaponDatabase"), sh("Data/UpgradeDatabase"), sh("Data/FusionDatabase"), sh("Data/QuestDatabase"), sh("Data/DimensionDatabase")
local Items, Secrets, Events, Enc, Npcs, Progress =
	sh("Data/ShopDatabase"),
	sh("Data/SecretDatabase"),
	sh("Data/EventDatabase"),
	sh("Data/EncounterDatabase"),
	sh("Data/NpcDatabase"),
	sh("Data/ProgressDatabase")
local Motion, Combat = sh("Util/Motion"), sh("Util/CombatRules")
local function size(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

-- promised counts
T.ok(#Powers.list >= 60, "60+ powers", #Powers.list)
T.ok(#Weapons.list >= 15, "15+ rifles", #Weapons.list)
T.ok(#Fusion.list >= 25, "25+ recipes", #Fusion.list)
T.ok(#Quests.list >= 45, "45+ authored quests", #Quests.list)
T.ok(#Events.list == 8, "8 events", #Events.list)
T.ok(#Enc.list == 4, "4 encounters", #Enc.list)
T.ok(#Dims.list >= 8, "8+ areas", #Dims.list)
T.note(
	`{#Powers.list} powers, {#Weapons.list} rifles, {#Fusion.list} recipes, {#Quests.list} quests, {#Quests.daily} daily + {#Quests.weekly} weekly, {#Items.items} items, {#Dims.list} areas, {#Events.list} events, {#Enc.list} encounters, {#Secrets.list} secrets, {#Progress.achievements} achievements`
)

-- powers
local names, abilities, forms = {}, {}, {}
local Marks, Models = sh("Assets/PowerMarks"), sh("Assets/PowerModels")
local OPS = S.service("AbilityService").OPS
for _, p in Powers.list do
	local l = "power " .. p.id .. ": "
	T.ok(not names[p.name], l .. "unique name", p.name)
	names[p.name] = true
	T.ok(not abilities[p.ability.name], l .. "unique ability name", p.ability.name)
	abilities[p.ability.name] = true
	T.ok(Rarity.byId[p.rarity], l .. "rarity", p.rarity)
	T.ok(Families.byId[p.family], l .. "family", p.family)
	T.ok(Motion.behaviors[p.behavior], l .. "behaviour", p.behavior)
	T.ok(Capture[p.capture], l .. "capture rule", p.capture)
	T.ok(#p.ability.ops > 0 and p.ability.cooldown >= 5, l .. "ability")
	for _, op in p.ability.ops do
		T.ok(OPS[op.op], l .. "ability op", op.op)
	end
	T.ok(p.socket.amount and p.socket.kind, l .. "socket")
	T.eq(#p.combat, 3, l .. "three arena moves")
	for i, m in p.combat do
		T.ok(Combat.arch[m.arch] and Combat.status[m.status], l .. "arena move", m.arch .. ":" .. m.status)
		T.ok(Combat.move(p.id, i), l .. "move")
	end
	local shape = p.form .. "+" .. table.concat(Marks.wear[p.id] or {}, "+")
	forms[shape] = (forms[shape] or 0) + 1
	T.ok(Models.build(p.id).nodes[1], l .. "model builds")
	for _, d in p.dims do
		T.ok(Dims.byId[d] and #Dims.byId[d].zones > 0, l .. "dimension", d)
	end
	local got = #p.dims > 0
	for _, r in Fusion.list do
		if r.result == p.id then got = true end
	end
	T.ok(got, l .. "can be obtained")
	if p.spawn.secret then T.ok(Secrets.byId[p.spawn.secret], l .. "secret", p.spawn.secret) end
	if p.spawn.event then T.ok(Events.byId[p.spawn.event], l .. "event", p.spawn.event) end
end
for k, n in forms do
	T.ok(n == 1, "no two powers share a silhouette", k)
end
for id, list in Marks.wear do
	T.ok(Powers.byId[id], "mark belongs to a power", id)
	for _, m in list do
		T.ok(Marks.marks[m], "mark exists", m)
	end
end
T.note(`{size(forms)} different silhouettes`)
-- movement stays inside its zone and never teleports outside of blink/burrow
for name, fn in Motion.behaviors do
	for seed = 1, 40 do
		for i = 0, 200 do
			local o = fn(i * 0.37, seed * 13.7, 50, 24)
			T.ok(o == o and math.abs(o.X) < 80 and math.abs(o.Z) < 80 and math.abs(o.Y) < 45, "movement stays in bounds", name)
		end
	end
end

-- rifles
for i, w in Weapons.list do
	local l = "rifle " .. w.id .. ": "
	T.ok(w.range > 60 and w.energy > 0 and w.interval > 0 and w.cap >= 1 and w.recharge > 0, l .. "stats")
	T.ok(w.need <= #Powers.list, l .. "discoveries possible")
	T.ok(i == 1 or w.price > 0 or w.shards > 0, l .. "has a price")
	for _, t in Upgrades.tracks do
		for lvl = 0, t.max - 1 do
			local c, s = Upgrades.trackCost(w, lvl)
			T.ok(c > 0 and s >= 0, l .. "track cost")
		end
	end
	for _, p in Upgrades.paths do
		T.eq(#p.tiers, 3, l .. "path tiers")
	end
end
-- no rifle is better than another in every single way
for _, a in Weapons.list do
	for _, b in Weapons.list do
		if a ~= b and a.price < b.price then
			local dps = function(w) return w.energy / w.interval * (w.mode == "burst" and 3 or 1) end
			T.ok(
				dps(b) > dps(a)
					or b.range > a.range
					or b.energy > a.energy
					or b.sockets > a.sockets
					or b.recharge * b.energy > a.recharge * a.energy
					or b.mode ~= a.mode,
				`{b.id} offers something over {a.id}`
			)
		end
	end
end

-- fusion
for _, r in Fusion.list do
	local a, b, o = Powers.byId[r.a], Powers.byId[r.b], Powers.byId[r.result]
	T.ok(a and b and o, "recipe references " .. r.id)
	T.ok(Fusion.find(r.a, r.b) == r and Fusion.find(r.b, r.a) == r, "recipe order does not matter " .. r.id)
	local ra, rb, ro = Rarity.byId[a.rarity], Rarity.byId[b.rarity], Rarity.byId[o.rarity]
	T.ok(ro.value * 0.25 < (ra.value + rb.value) * 0.25 + r.credits, "no recycling profit " .. r.id)
	T.ok(
		ro.shards < ra.shards + rb.shards + r.shards + r.credits / 150,
		"no shard profit " .. r.id,
		`{ro.shards} vs {ra.shards}+{rb.shards}+{r.shards}`
	)
end
-- everything needed for fusion can be reached starting from wild powers
local have = {}
for _, p in Powers.list do
	if #p.dims > 0 then have[p.id] = true end
end
for _ = 1, 6 do
	for _, r in Fusion.list do
		if have[r.a] and have[r.b] then have[r.result] = true end
	end
end
for _, p in Powers.list do
	T.ok(have[p.id], "reachable collection", p.id)
end

-- dimensions unlock with what is reachable before them
local before = {}
for _, d in Dims.list do
	if #d.zones > 0 then
		T.ok(size(before) >= d.discoveries, `{d.id} asks for {d.discoveries} discoveries`, size(before))
		for _, p in Powers.list do
			if table.find(p.dims, d.id) and not p.spawn.secret then before[p.id] = true end
		end
	end
end

-- quests: every objective listens to something the server really announces, with keys it really sends
local PAYLOAD = {
	capture = {
		"id",
		"family",
		"rarity",
		"rarityOrder",
		"dim",
		"behavior",
		"capture",
		"variant",
		"dist",
		"maxZoom",
		"crit",
		"shots",
		"weapon",
		"platform",
		"redirected",
	},
	discover = { "id" },
	place = { "id", "family" },
	equip = { "id" },
	ability = { "id", "family" },
	upgrade = { "track", "level" },
	buyWeapon = { "id" },
	fuse = { "id" },
	recipe = { "id" },
	recycle = { "n" },
	node = { "kind", "dim" },
	crit = { "part" },
	redirect = { "id" },
	illusion = { "id" },
	secret = { "id", "dim" },
	visit = { "dim" },
	talk = { "npc" },
	socket = { "id" },
	path = { "id", "tier" },
	expand = {},
	synergy = { "family" },
	clash = {},
	decor = {},
	auto = {},
	event = { "id" },
	encounter = { "id" },
	arenaMatch = { "place" },
	arenaKO = { "power", "bot" },
	mastery = { "id", "level" },
	research = { "id" },
	collect = { "n" },
}
local src = ""
for _, m in S.game:GetService("ServerScriptService"):GetDescendants() do
	if m:IsA("ModuleScript") then
		src ..= m.Source
	end
end
for t in PAYLOAD do
	T.ok(string.find(src, `signal%(%s*[%w%.]+,%s*"{t}"`), "server announces", t)
end
local KINDS = { captureKinds = "capture", arenaKinds = "arenaKO", visitKinds = "visit", encounterKinds = "encounter" }
local function objective(o, l)
	local type_ = KINDS[o.type] or o.type
	local keys = PAYLOAD[type_]
	if not T.ok(keys, l .. "objective type", o.type) then return end
	for k, v in o.filter do
		local plain = k == "key" and v or string.gsub(string.gsub(k, "^min_", ""), "^any_", "")
		T.ok(table.find(keys, plain :: any), l .. "filter", k)
		if plain == "dim" and k ~= "key" then T.ok(Dims.byId[v], l .. "dimension", v) end
		if plain == "npc" then T.ok(Npcs.byId[v], l .. "npc", v) end
		if k == "id" then T.ok(Powers.byId[v] or Secrets.byId[v] or Events.byId[v] or type_ == "encounter", l .. "target", v) end
	end
	T.ok(o.n >= 1, l .. "count")
end
local payload = 0
for _, q in Quests.list do
	local l = "quest " .. q.id .. ": "
	T.ok(Npcs.byId[q.giver], l .. "giver", q.giver)
	for _, r in q.requires do
		T.ok(Quests.byId[r] and Quests.byId[r].order < q.order, l .. "requires", r)
	end
	for _, o in q.objectives do
		objective(o, l)
	end
	T.ok(next(q.reward), l .. "reward")
	if q.reward.item then T.ok(Items.byId[q.reward.item], l .. "item", q.reward.item) end
	payload += 1
end
for id, t in Quests.templates do
	objective(t.objective, "template " .. id .. ": ")
end

-- shops
local shops = 0
for id, s in Items.shops do
	shops += 1
	T.ok(Npcs.byId[s.keeper], "shopkeeper of " .. id, s.keeper)
	for _, it in s.rotating and s.pool or s.items do
		T.ok(Items.byId[it], id .. " sells", it)
	end
	T.ok(s.rotating or #s.items > 0, id .. " has stock")
end
for _, it in Items.items do
	local sold = it.questOnly
	for _, s in Items.shops do
		if table.find(s.rotating and s.pool or s.items, it.id) then sold = true end
	end
	T.ok(sold, "item can be bought", it.id)
	for k, v in it.cost do
		T.ok(table.find({ "credits", "shards", "tokens", "eventTokens" }, k) and v >= 0 and v % 1 == 0, "item price " .. it.id)
	end
end
for t = 0, 200 do
	local stock = Items.marketStock(t * 14400)
	local seen = {}
	for _, id in stock do
		T.ok(Items.byId[id] and not seen[id], "market stock", id)
		seen[id] = true
	end
end

-- progress
for _, a in Progress.achievements do
	T.ok(a.goal > 0 and (not a.reward.item or Items.byId[a.reward.item]), "achievement " .. a.id)
	T.ok(a.stat == "unique" or string.find(src, `"{a.stat}"`), "achievement counts something real", a.stat)
end
for _, m in Progress.milestones do
	T.ok(m.at <= #Powers.list, "milestone reachable", m.at)
end

-- remotes: each has a handler once the server is up, and the client never calls one that does not exist
S.serverBoot()
local Net, V = sh("Util/NetworkDefinitions"), S.service("ValidationService")
for _, group in { Net.Request, Net.Send } do
	for name, def in group do
		T.ok(V.handlers[name], "handler", name)
		T.ok(def.rate > 0, "rate", name)
	end
end
local client = ""
for _, m in S.game:GetService("StarterPlayer"):GetDescendants() do
	if m:IsA("LuaSourceContainer") then
		client ..= "\n" .. m.Source
	end
end
local used = {}
for name in string.gmatch(client, 'Net%.call%(%s*"(%w+)"') do
	used[name] = true
end
for name in string.gmatch(client, 'Net%.send%(%s*"(%w+)"') do
	used[name] = true
end
for name in used do
	T.ok(Net.Request[name] or Net.Send[name], "client calls a remote that exists", name)
end
for _, group in { Net.Request, Net.Send } do
	for name in group do
		T.ok(string.find(client, `"{name}"`), "remote is used by the client", name)
	end
end
for _, name in Net.Push do
	T.ok(string.find(client, `"{name}"`), "client listens to", name)
	T.ok(string.find(src, `"{name}"`), "server sends", name)
end
T.finish(S.E)
