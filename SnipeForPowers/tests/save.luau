-- Saving, session locks, outages, migrations and offline income.
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E = S.E
T.suite("save")
S.boot(process.args[1])
local Config = S.shared("Config/GameConfig")
S.serverBoot()
local Data, Power = S.service("PlayerDataService"), S.service("PowerService")
local function server(fn) return E.run(E.server, fn) end
T.ok(E.ds.data[Config.DevDataStoreName] ~= nil and E.ds.data[Config.DataStoreName] == nil, "Studio uses the separate development store")
local store = E.ds.data[Config.DevDataStoreName]

local h = S.join("Ana", { id = 501 })
local d = Data.get(h.player)
local uid = server(function()
	d.credits, d.shards = 1234, 56
	return (Power.give(h.player, "GlacierHeart", "Golden"))
end)
h.call("PlacePower", uid)
T.ok(store.u_501 and store.u_501.lock, "profile is locked while playing")
h.leave()
E.step(2)
T.ok(store.u_501.data ~= nil, "saved on leave")
T.eq(store.u_501.lock, nil, "lock released")
T.eq(store.u_501.data.credits, 1234, "credits saved")
T.eq(store.u_501.data.powers[uid].v, "Golden", "variation saved")
T.eq(store.u_501.data.powers[uid].st, "sanctuary", "pad saved")

-- rejoin after two hours: everything is there, plus offline income
E.epoch += 7200
h = S.join("Ana", { id = 501 })
d = Data.get(h.player)
T.ok(d.powers[uid] and d.powers[uid].st == "sanctuary", "power is back on its pad")
T.eq(d.shards, 56, "shards back")
T.ok(d.credits > 1234, "offline income arrived", d.credits)
T.note(`two hours away with one golden Rare: +{d.credits - 1234} credits`)
local cap = d.credits

-- outage while saving: retried, nothing lost, nothing overwritten
server(function()
	d.credits = 9000
	return true
end)
E.ds.fail = true
server(function()
	E.task.spawn(function() Data.save(h.player) end)
	return true
end)
E.step(20)
T.eq(store.u_501.data.credits, 1234, "store untouched during the outage")
E.ds.fail = false
table.clear(E.warnings) -- the save warning above is expected
server(function()
	E.task.spawn(function() Data.save(h.player) end)
	return true
end)
E.step(2)
T.eq(store.u_501.data.credits, 9000, "next save lands")
h.leave()
E.step(2)

-- outage while loading: guest session, and the real save is NEVER replaced
E.ds.fail = true
h = S.join("Ana", { id = 501 })
E.step(25)
d = Data.get(h.player)
T.ok(d ~= nil and Data.profiles[h.player].guest == true, "failed load becomes a guest session")
E.ds.fail = false
server(function()
	d.credits = 5
	return true
end)
E.step(Config.AutosaveSeconds + 20)
T.eq(store.u_501.data.credits, 9000, "guest progress never overwrites the save")
local told = false
for _, m in E.clientLog[h.player] do
	if m.name == "Notify" and string.find(m.args[1], "could not be reached") then told = true end
end
T.ok(told, "the guest is told")
h.leave()
E.step(2)
T.eq(store.u_501.data.credits, 9000, "not on leaving either")

-- locked by another server
store.u_501.lock = { id = "another-server", t = E.epoch + math.floor(E.now()) }
local before = store.u_501.data
h = S.join("Ana", { id = 501 })
E.step(40)
T.ok(h.player.Kicked, "refused while another server owns the save")
T.eq(Data.get(h.player), nil, "no profile was created")
T.eq(store.u_501.data.credits, 9000, "save intact")
T.eq(store.u_501.lock.id, "another-server", "lock intact")
h.leave()
E.step(1)
-- a crashed server's lock expires
store.u_501.lock.t -= Config.SessionLockSeconds + 60
h = S.join("Ana", { id = 501 })
E.step(3)
T.ok(Data.get(h.player) and Data.get(h.player).credits >= 9000, "an abandoned lock expires")
-- another server steals the lock mid-session: this one stops saving
store.u_501.lock = { id = "thief", t = E.epoch + math.floor(E.now()) }
server(function()
	Data.get(h.player).credits = 1
	return true
end)
server(function()
	E.task.spawn(function() Data.save(h.player) end)
	return true
end)
E.step(2)
T.ok(Data.profiles[h.player].guest == true, "lost the lock: becomes a guest")
T.eq(store.u_501.data.credits, 9000, "newer owner's data is safe")
h.leave()
E.step(1)

-- leaving while still loading
E.ds.latency = 3
local q = S.join("Quick", { id = 777 })
q.leave()
E.step(10)
E.ds.latency = nil
T.ok(store.u_777 == nil or store.u_777.lock == nil, "leaving during the load frees the lock")

-- old, damaged and future data
local function check(name, raw, test)
	local good, res = pcall(function()
		return server(function() return Data.sanitize(Data.migrate(raw)) end)
	end)
	T.ok(good, name .. " loads", res)
	if good then test(res) end
end
check("empty save", {}, function(r)
	T.eq(r.v, Config.SchemaVersion, "migrated")
	T.ok(r.weapons.SparkScout, "starter rifle")
end)
check("damaged numbers", { v = 1, credits = -50, shards = 0 / 0, tokens = "x" }, function(r)
	T.eq(r.credits, 0, "negative repaired")
	T.eq(r.shards, 0, "nan repaired")
	T.eq(r.tokens, 0, "text repaired")
end)
check("conflicting states", {
	v = 1,
	powers = {
		a = { id = "PetalWink", st = "sanctuary", sl = 1 },
		b = { id = "PetalWink", st = "sanctuary", sl = 1 },
		c = { id = "DewSprite", st = "weapon", w = "SparkScout", sl = 1 },
		z = { id = "FromTheFuture", st = "storage" },
	},
}, function(r)
	local on = 0
	for _, k in { "a", "b" } do
		if r.powers[k].st == "sanctuary" then
			on += 1
		end
	end
	T.eq(on, 1, "one power per pad")
	T.eq(r.powers.c.st, "storage", "phantom socket cleared")
	T.ok(r.powers.z == nil and r.unknown.z ~= nil, "unknown power is kept aside, not deleted")
end)
check(
	"unknown rifle",
	{ v = 1, weapon = "Gone", weapons = { Gone = { up = {} } } },
	function(r) T.eq(r.weapon, "SparkScout", "falls back to the starter rifle") end
)
check("used-up starter items", { v = 1, dims = { Nexus = true }, owned = {} }, function(r) T.ok(type(r.dims) == "table", "dims") end)

-- server shutdown saves everyone
local list = {}
for i = 1, 6 do
	list[i] = S.join("P" .. i, { id = 900 + i })
	server(function()
		Data.get(list[i].player).credits = i * 100
		return true
	end)
end
E.epoch += 1
for _, f in E.closers do
	E.run(E.server, function()
		E.task.spawn(type(f) == "table" and f.fn or f)
		return true
	end)
end
E.step(10)
for i = 1, 6 do
	T.ok(store["u_" .. 900 + i] and store["u_" .. 900 + i].data and store["u_" .. 900 + i].data.credits >= i * 100, "saved at shutdown", i)
	T.ok(store["u_" .. 900 + i].lock == nil, "unlocked at shutdown", i)
end
table.clear(E.warnings)
T.finish(E)
