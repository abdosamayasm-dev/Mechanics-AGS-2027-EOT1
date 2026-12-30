-- Twelve hunters doing random things at the same time for several minutes; the rules of the world must hold after every second.
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E, V3 = S.E, S.E.roblox.Vector3.new
local seed = tonumber(process.args[2] or "1") :: number
T.suite("multi seed " .. seed)
S.boot(process.args[1])
S.serverBoot()
local H = require("./lib/hunter")(S)
local Data, Power, Spawn, Arena =
	S.service("PlayerDataService"), S.service("PowerService"), S.service("SpawnService"), S.service("ArenaService")
local Dims, Powers, Weapons, Motion =
	S.shared("Data/DimensionDatabase"), S.shared("Data/Powers"), S.shared("Data/WeaponDatabase"), S.shared("Util/Motion")
local rng = E.Random.new(seed)
local function server(fn) return E.run(E.server, fn) end
local crew = {}
local function join(i)
	local h = S.join("Hunter" .. i, { id = 3000 + i, client = i == 1 and seed == 1 or nil })
	local d = Data.get(h.player)
	server(function()
		for _, x in Dims.list do
			d.dims[x.id] = true
		end
		d.tutorial = 3
		d.credits += 50000
		d.shards += 300
		for _ = 1, 8 do
			Power.give(h.player, Powers.list[rng:NextInteger(1, 70)].id)
		end
		return true
	end)
	crew[i] = h
end
for i = 1, 12 do
	join(i)
end
T.eq(#S.E.players, 12, "twelve hunters")
local homes = {}
for _, h in crew do
	local s = Data.get(h.player) and S.service("SanctuaryService").slotOf and S.service("SanctuaryService").slotOf(h.player) or nil
	if s then
		T.ok(not homes[s], "own island each")
		homes[s] = true
	end
end
local function unit() return V3(rng:NextNumber(-1, 1), rng:NextNumber(-0.4, 0.6), rng:NextNumber(-1, 1) + 0.01).Unit end
local function anyPower(d)
	local l = {}
	for uid in d.powers do
		table.insert(l, uid)
	end
	table.sort(l)
	return l[rng:NextInteger(1, math.max(1, #l))] or "none"
end
local wild = { "Meadows", "Forest", "Coast", "Canyon", "Ocean", "City", "Vault" }
local done = {}
local acts = {
	function(h) return "Travel", h.call("Travel", wild[rng:NextInteger(1, 7)]) end,
	function(h) return "Home", h.call("Home") end,
	function(h, d) return "PlacePower", h.call("PlacePower", anyPower(d)) end,
	function(h, d) return "EquipAbility", h.call("EquipAbility", anyPower(d), rng:NextInteger(1, 3)) end,
	function(h, d) return "SocketPower", h.call("SocketPower", d.weapon, 1, anyPower(d)) end,
	function(h, d) return "StorePower", h.call("StorePower", anyPower(d)) end,
	function(h, d) return "Fuse", h.call("Fuse", anyPower(d), anyPower(d), true) end,
	function(h, d) return "Recycle", h.call("Recycle", { anyPower(d), anyPower(d) }) end,
	function(h, d) return "UseAbility", h.call("UseAbility", rng:NextInteger(1, 3), h.pos(), unit()) end,
	function(h, d) -- place, equip, then use: what a hunter really does
		local uid, slot = anyPower(d), rng:NextInteger(1, 3)
		h.call("PlacePower", uid)
		h.call("EquipAbility", uid, slot)
		return "UseAbility", h.call("UseAbility", slot, h.pos(), unit())
	end,
	function(h, d) return "ArenaJoin", h.call("ArenaJoin") end,
	function(h) return "ArenaLeave", h.call("ArenaLeave") end,
	function(h) return "Collect", h.call("Collect") end,
	function(h) return "Visit", h.call("Visit", crew[rng:NextInteger(1, 12)].player.UserId) end,
	function(h) return "BuyWeapon", h.call("BuyWeapon", Weapons.list[rng:NextInteger(1, 8)].id) end,
	function(h) return "EquipWeapon", h.call("EquipWeapon", Weapons.list[rng:NextInteger(1, 8)].id) end,
	function(h, d) return "UpgradeWeapon", h.call("UpgradeWeapon", d.weapon, "core") end,
	function(h) return "ExpandSanctuary", h.call("ExpandSanctuary") end,
	function(h, d) return "PlaceDecor", h.call("PlaceDecor", "LanternTree", rng:NextInteger(1, 8)) end,
	function(h) return "Purchase", h.call("Purchase", "Decorator", "LanternTree") end,
}
local function check(h)
	local d = Data.get(h.player)
	if not d then return "no profile" end
	if d.credits < 0 or d.shards < 0 or d.tokens < 0 or d.credits ~= d.credits or d.credits % 1 ~= 0 then return "money " .. d.credits end
	local pads, slots, n = {}, {}, 0
	for uid, i in d.powers do
		n += 1
		if i.st == "sanctuary" then
			if pads[i.sl] then return "two powers on pad " .. i.sl end
			pads[i.sl] = true
		elseif i.st == "ability" then
			if slots[i.sl] then return "two powers in slot " .. i.sl end
			slots[i.sl] = true
		elseif i.st == "weapon" then
			if not d.weapons[i.w] or d.weapons[i.w].sockets[i.sl] ~= uid and d.weapons[i.w].sockets[tostring(i.sl)] ~= uid then
				return "socket mismatch"
			end
		elseif i.st ~= "storage" then
			return "state " .. tostring(i.st)
		end
	end
	for id, w in d.weapons do
		for _, uid in w.sockets do
			if not d.powers[uid] or d.powers[uid].st ~= "weapon" or d.powers[uid].w ~= id then return "ghost socket" end
		end
	end
	if n > 252 then return "inventory " .. n end
	if not d.weapons[d.weapon] then return "rifle" end
	return nil
end
local bad, leaves = 0, 0
local seconds = seed == 1 and 80 or 240 -- run 1 also draws a full client, which is slower
for second = 1, seconds do
	for i = 1, 12 do
		local h = crew[i]
		local d = Data.get(h.player)
		for _ = 1, rng:NextInteger(1, 2) do
			local name, r = acts[rng:NextInteger(1, #acts)](h, d)
			if r.ok then done[name] = (done[name] or 0) + 1 end
		end
		-- shoot whatever is close
		local dim = nil
		for _, w in wild do
			if (h.pos() - Dims.byId[w].center).Magnitude < 600 then dim = w end
		end
		if dim then
			local e
			for _, x in Spawn.byDim[dim] do
				e = x
				break
			end
			if e then
				if second % 4 == i % 4 then H.stand(h, Motion.position(e, H.now()), 60) end
				H.shoot(h, Motion.position(e, H.now()), 1, 5)
			end
		end
		if Arena.byPlayer[h.player] then
			h.fire(
				"ArenaMove",
				rng:NextInteger(1, 3),
				rng:NextInteger(1, 3),
				Arena.center + V3(rng:NextNumber(-50, 50), 2, rng:NextNumber(-50, 50)),
				unit()
			)
		end
	end
	E.step(1)
	if second % 40 == 0 then -- someone leaves without warning and comes back
		local i = rng:NextInteger(2, 12)
		local before = Data.get(crew[i].player)
		local credits, n = before.credits, 0
		for _ in before.powers do
			n += 1
		end
		crew[i].leave()
		E.step(1)
		leaves += 1
		local h = S.join("Hunter" .. i, { id = 3000 + i })
		crew[i] = h
		local d = Data.get(h.player)
		local m = 0
		for _ in d.powers do
			m += 1
		end
		T.ok(m == n and d.credits >= credits, "a returning hunter has everything", `{m}/{n} {d.credits}/{credits}`)
	end
	for i = 1, 12 do
		local why = check(crew[i])
		if why then
			bad += 1
			T.ok(false, "invariant", `{why} second {second}`)
		end
	end
	if bad > 3 then break end
end
T.eq(bad, 0, "every rule held every second")
local total = 0
for _, l in Spawn.byDim do
	local n = 0
	for _ in l do
		n += 1
	end
	total += n
	T.ok(n <= 3 * (S.shared("Config/GameConfig").EntitiesPerZone + 6), "wild powers stay limited", n)
end
for _, n in { "Travel", "PlacePower", "EquipAbility", "SocketPower", "Recycle", "UseAbility", "Collect", "Visit", "BuyWeapon", "ArenaJoin" } do
	T.ok((done[n] or 0) > 0, "really happened: " .. n)
end
local caught = 0
for i = 1, 12 do
	caught += Data.get(crew[i].player).stats.captures or 0
end
T.note(`captures {caught}, arena joins {done.ArenaJoin}, fusions {done.Fuse or 0}, leave and return {leaves}, wild powers alive {total}`)
T.finish(E)
