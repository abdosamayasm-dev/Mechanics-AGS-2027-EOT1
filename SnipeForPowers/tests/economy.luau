-- An average player's whole journey, played through the real remotes: how long does everything take, can anyone get stuck or rich too fast?
-- lune run tests/economy <place> <hours> <seconds between captures> <seed>
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E = S.E
local hours, gap, seed =
	tonumber(process.args[2] or "4") :: number, tonumber(process.args[3] or "16") :: number, tonumber(process.args[4] or "1") :: number
T.suite(`economy ({gap}s per catch, seed {seed})`)
S.boot(process.args[1])
S.serverBoot()
local Data, Power, Spawn, Capture, Quest =
	S.service("PlayerDataService"),
	S.service("PowerService"),
	S.service("SpawnService"),
	S.service("CaptureService"),
	S.service("QuestService")
local Dims, Powers, Weapons, Upgrades, Rarity =
	S.shared("Data/DimensionDatabase"),
	S.shared("Data/Powers"),
	S.shared("Data/WeaponDatabase"),
	S.shared("Data/UpgradeDatabase"),
	S.shared("Config/Rarity")
local Quests, Income = S.shared("Data/QuestDatabase"), S.service("SanctuaryService")
local rng = E.Random.new(seed)
local function server(fn) return E.run(E.server, fn) end
local h = S.join("Ana")
local d = Data.get(h.player)
h.call("SkipTutorial")
local t0 = E.now()
local function mins() return (E.now() - t0) / 60 end
local reached, rifles, log = { Nexus = 0, Meadows = 0 }, { SparkScout = 0 }, {}
local here, lastNew, longest = "Meadows", 0, 0
h.call("Travel", "Meadows")
local function unique()
	local n = 0
	for _ in d.atlas do
		n += 1
	end
	return n
end
local function housekeeping()
	h.call("Collect")
	for _, q in Quests.list do
		if not d.quests.done[q.id] and Quest.unlocked(d, q) and Quest.complete(q.objectives, d.quests.p[q.id]) then
			h.call("ClaimQuest", q.id)
			E.step(0.2)
		end
	end
	for i = 1, 8 do
		if not d.milestones[tostring(i)] then h.call("ClaimMilestone", i) end
	end
	-- best earners on the pads
	local list = {}
	for uid, i in d.powers do
		table.insert(list, { uid = uid, i = i, v = Rarity.byId[Powers.byId[i.id].rarity].value * (i.v and 1.5 or 1) })
	end
	table.sort(list, function(a, b) return a.v > b.v or a.v == b.v and a.uid < b.uid end)
	local pads = S.shared("Config/GameConfig").PadsStart + 2 * (d.sanctuary.level - 1)
	local free = pads
	for k, x in list do
		if k <= pads then
			if x.i.st ~= "sanctuary" then
				-- free the weakest pad first when full
				local used, worst = 0, nil
				for _, y in list do
					if y.i.st == "sanctuary" then
						used += 1
						worst = y
					end
				end
				if used >= pads and worst then h.call("StorePower", worst.uid) end
				h.call("PlacePower", x.uid)
				E.step(0.15)
			end
		end
	end
	-- spare duplicates become shards
	local seen, spare = {}, {}
	for k, x in list do
		if x.i.st == "storage" then
			local n = (seen[x.i.id] or 0) + 1
			seen[x.i.id] = n
			if n > 1 and k > pads then table.insert(spare, x.uid) end
		end
	end
	for i = 1, #spare, 20 do
		h.call("Recycle", table.move(spare, i, math.min(#spare, i + 19), 1, {}))
		E.step(0.4)
	end
	E.step(0.4)
	-- a new place, a new rifle, then the island, then small upgrades
	for _, x in Dims.list do
		if not d.dims[x.id] then
			if h.call("UnlockDimension", x.id).ok then
				reached[x.id] = mins()
				lastNew = mins()
				here = x.id
			end
			break
		end
	end
	local saving
	for _, x in Dims.list do
		if not d.dims[x.id] and unique() >= x.discoveries then
			saving = x.cost
			break
		end
	end
	for i, w in Weapons.list do
		if not d.weapons[w.id] and w.need <= unique() then
			if w.price > (saving or math.huge) * 0.6 then break end
			if h.call("BuyWeapon", w.id).ok then
				rifles[w.id] = mins()
				lastNew = mins()
				h.call("EquipWeapon", w.id)
			end
			break
		end
	end
	if d.credits > (saving or 0) * 0.4 then
		h.call("ExpandSanctuary")
		h.call("UpgradeWeapon", d.weapon, ({ "core", "recharge", "stability" })[rng:NextInteger(1, 3)])
	end
	-- mix what is spare: fusion opens powers that never appear in the wild
	for _, r in S.shared("Data/FusionDatabase").list do
		if d.atlas[r.result] == nil and d.atlas[r.a] and d.atlas[r.b] and d.credits > r.credits * 2 and d.shards >= r.shards then
			local a, b
			for uid, i in d.powers do
				if i.id == r.a and i.st == "storage" and not a then
					a = uid
				elseif i.id == r.b and i.st == "storage" and uid ~= a then
					b = uid
				end
			end
			if a and b then
				h.call("Fuse", a, b, true)
				E.step(0.5)
			end
		end
	end
	-- hunt where the most is still unknown (rarer powers count less)
	local best, score = here, -1
	for _, x in Dims.list do
		if d.dims[x.id] and x.tier and #x.zones > 0 then
			local s = 0
			for _, p in Powers.list do
				if p.dims and p.dims[1] == x.id and d.atlas[p.id] == nil and not (p.spawn and p.spawn.secret) then
					s += math.min(1, Rarity.byId[p.rarity].weight / 60)
				end
			end
			s += x.order * 0.12
			if s > score then
				best, score = x.id, s
			end
		end
	end
	here = best
	E.step(1)
end
local nextLog, frozen = 0, 0
local hourCredits = 0
while mins() < hours * 60 do
	for _ = 1, 4 do
		if here ~= d.last then h.call("Travel", here) end
		E.step(gap + rng:NextNumber(-3, 3))
		-- whatever is alive here; rarer ones escape more often
		local list = {}
		for _, e in Spawn.byDim[here] do
			if not e.event then table.insert(list, e) end
		end
		table.sort(list, function(a, b) return a.uid < b.uid end)
		local e = list[rng:NextInteger(1, math.max(1, #list))]
		local st = server(function() return S.service("WeaponService").stats(h.player) end)
		if e then
			local dps = st.energy / st.interval * 0.6
			local need = e.max / math.max(dps, 1)
			if need < 14 or rng:NextNumber() < 14 / need then
				server(function()
					Capture.hit(h.player, e, { dist = 60, node = false }, 1e6)
					return true
				end)
			end
		end
	end
	housekeeping()
	if not (rifles.OriginResonator and reached.Vault) then longest = math.max(longest, mins() - lastNew) end
	if mins() >= nextLog then
		table.insert(
			log,
			string.format(
				"%4dm %-8s found %2d  credits %7d  shards %4d  island %d  +%.1f/s  rifle %s",
				mins(),
				here,
				unique(),
				d.credits,
				d.shards,
				d.sanctuary.level,
				server(function() return (Income.compute(d)) end),
				d.weapon
			)
		)
		nextLog += hours * 60 / 12
	end
end
for _, l in log do
	T.note(l)
end
local r = {}
for _, x in Dims.list do
	if reached[x.id] then table.insert(r, string.format("%s %dm", x.id, reached[x.id])) end
end
T.note("dimensions: " .. table.concat(r, ", "))
r = {}
for _, x in Weapons.list do
	if rifles[x.id] then table.insert(r, string.format("%s %dm", x.id, rifles[x.id])) end
end
T.note("rifles: " .. table.concat(r, ", "))
T.note(string.format("longest wait for a new rifle or place: %d minutes", longest))
T.ok((rifles.BreezeHunter or 99) <= 6, "first new rifle within minutes", rifles.BreezeHunter)
T.ok((reached.Forest or 99) <= 12, "second dimension comes early", reached.Forest)
if hours >= 5 then
	T.ok((reached.Vault or 999) >= 60, "the Vault takes more than an hour", reached.Vault)
	T.ok(longest <= (gap > 20 and 110 or 90), "no endless wait for a new rifle or place (90 minutes; 110 for a very slow hunter)", longest)
end
T.finish(E)
