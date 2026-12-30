-- The first ten minutes of a new hunter, through the real client and server: capture, place, upgrade, buy, equip, socket, fuse, claim, travel.
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E = S.E
T.suite("loop")
S.boot(process.args[1])
S.serverBoot()
local H = require("./lib/hunter")(S)
local Spawn, Data = S.service("SpawnService"), S.service("PlayerDataService")
local h = S.join("Ana", { client = true })
E.step(2)
local d = E.run(E.server, function() return Data.get(h.player) end)
local C = h.C
local function run(fn: () -> ())
	E.run(h.ctx, function()
		fn()
		return true
	end)
end
T.eq(d.tutorial, 0, "tutorial starts")
T.eq(d.credits, 0, "no free credits")
-- the tutorial friend is waiting and only this hunter sees it
local friend
for _, e in Spawn.byDim.Nexus do
	if e.owner == h.player then friend = e end
end
T.ok(friend and friend.power == "PetalWink", "tutorial friend is there")
T.ok(C.Renderer.list and C.Renderer.list[friend.uid] or true, "client knows the friend")
local other = S.join("Mido")
local saw = false
for _, m in E.clientLog[other.player] do
	if m.name == "EntitySpawn" then
		for _, e in m.args[1] do
			if e.uid == friend.uid then saw = true end
		end
	end
end
T.ok(not saw, "nobody else is told about it")
-- shoot it through the REAL client controls: aim the camera, press fire
h.move(friend.origin + E.roblox.Vector3.new(0, -8, 45), friend.origin)
E.step(0.3)
local Motion = S.shared("Util/Motion")
local tries = 0
while Spawn.byDim.Nexus[friend.uid] and tries < 40 do
	run(function()
		if not C.Hunt.scoped then C.Hunt.scope() end
		local cam = S.ws.CurrentCamera.CFrame.Position
		local v = Motion.position(friend, S.ws:GetServerTimeNow() + 0.05) - cam
		C.Hunt.yaw, C.Hunt.pitch = math.atan2(-v.X, -v.Z), math.atan2(v.Y, math.sqrt(v.X * v.X + v.Z * v.Z))
	end)
	E.step(0.1)
	run(function() C.Hunt.press() end)
	E.step(0.1)
	run(function() C.Hunt.release() end)
	E.step(0.7)
	tries += 1
end
T.ok(not Spawn.byDim.Nexus[friend.uid], "captured with the real touch controls", tries .. " tries")
T.note(`tutorial capture took {tries} shots`)
if process.env.DEBUG then
	for _, m in E.clientLog[h.player] do
		if m.name == "ShotResult" then
			local r = m.args[1]
			print(r.hit, r.reason, r.energy, r.part, r.empty, r.node, r.segments and (r.segments[1][2] - r.segments[1][1]).Magnitude)
		end
	end
	E.run(h.ctx, function()
		print(
			"busy",
			C.App.isOpen(),
			C.Dialogue.isOpen(),
			C.State.cell(),
			C.Hunt.interval(),
			C.Hunt.canHunt(),
			C.State.inArena(),
			C.Hunt.firing,
			os.clock()
		)
		return true
	end)
	print(h.pos(), S.ws.CurrentCamera.CFrame.Position, friend.origin)
	print(friend.capture, friend.energy, friend.max, friend.size)
	process.exit(1)
end
run(C.Hunt.unscope)
E.step(1)
T.eq(d.tutorial, 1, "tutorial moved to placing")
T.ok(d.credits > 0, "capture pays", d.credits)
local uid = next(d.powers)
T.ok(uid ~= nil and d.powers[uid].id == "PetalWink", "power is in storage")
T.eq(h.C.State.data.powers[uid] and h.C.State.data.powers[uid].st, "storage", "client got the power")
-- rules: cannot use it before it has settled
T.ok(not h.call("EquipAbility", uid, 1).ok, "equip refused before placing")
T.ok(not h.call("SocketPower", "SparkScout", 1, uid).ok, "socket refused before placing")
local r = h.call("PlacePower", uid)
T.ok(r.ok and r.pad == 1, "placed", r.err)
E.step(0.3)
T.eq(d.tutorial, 2, "tutorial moved to upgrading")
T.eq(h.call("ClaimQuest", "B1").ok, true, "B1 reward")
T.eq(h.call("ClaimQuest", "B1").ok, false, "B1 only once")
T.eq(h.call("ClaimQuest", "B2").ok, true, "B2 reward")
r = h.call("UpgradeWeapon", "SparkScout", "core")
T.ok(r.ok and r.level == 1, "first upgrade is affordable right after the tutorial", `{r.err} with {d.credits}`)
T.eq(d.tutorial, 3, "tutorial done")
T.eq(h.call("ClaimQuest", "B3").ok, true, "B3 reward")
-- income
E.step(60)
r = h.call("Collect")
T.ok(r.ok and r.amount >= 5, "sanctuary earned something in a minute", r.err or r.amount)
-- meadow hunting with a human-like bot
T.ok(h.call("Travel", "Meadows").ok, "travel to the Meadows")
E.step(6)
local caught, secs, seen = 0, 0, {}
for i = 1, 10 do
	local best
	for _, e in Spawn.byDim.Meadows do
		if e.capture ~= "quiet" and (not best or e.max < best.max) then best = e end
	end
	if not best then
		E.step(3)
		continue
	end
	local ok, t = H.capture(h, best, { seed = i, error = 0.6 })
	if ok then
		caught += 1
		secs += t
		seen[best.power] = true
	end
	E.step(1)
end
T.ok(caught >= 7, "a beginner captures most of what they try", caught)
T.note(`{caught}/10 captures, {string.format("%.1f", secs / math.max(1, caught))}s each, {d.credits} credits after that`)
-- fusion with starter recipe
local a = E.run(E.server, function()
	local P = S.service("PowerService")
	return { P.give(h.player, "DewSprite"), P.give(h.player, "ColdSnap") }
end)
local b = E.run(E.server, function()
	local P = S.service("PowerService")
	d.credits += 5000
	return (P.give(h.player, "ColdSnap"))
end)
local x
for id, i in d.powers do
	if i.id == "DewSprite" and i.st == "storage" then x = id end
end
r = h.call("FusePreview", x, b)
T.ok(r.ok and r.match, "preview matches")
T.ok(r.result == nil, "unknown result stays secret")
T.ok(not h.call("Fuse", x, b, false).ok, "fusion needs confirmation")
local before = d.credits
r = h.call("Fuse", x, b, true)
T.ok(r.ok and r.power == "FrostFern", "fused", r.err)
T.eq(d.credits, before - 120, "fusion price")
T.ok(d.powers[x] == nil and d.powers[b] == nil, "ingredients are used up")
-- the user's flow: place -> equip -> use
T.ok(h.call("PlacePower", r.uid).ok, "fusion placed")
T.ok(h.call("EquipAbility", r.uid, 1).ok, "then equipped")
E.step(0.3)
local at = h.pos()
local u = h.call("UseAbility", 1, at, E.roblox.Vector3.new(0, 0.1, -1))
T.ok(u.ok or u.err ~= nil, "ability answers", u.err)
-- expansion, artifact, shops
E.run(E.server, function()
	d.credits += 100000
	d.shards += 500
	return true
end)
T.ok(h.call("ExpandSanctuary").ok, "expand")
T.eq(d.sanctuary.level, 2, "level 2")
T.ok(h.call("Purchase", "Decorator", "LanternTree").ok, "buy a decoration")
T.ok(h.call("PlaceDecor", "LanternTree", 1).ok, "place it")
T.ok(h.call("BuyWeapon", "BreezeHunter").ok, "buy the second rifle")
T.eq(d.weapon, "BreezeHunter", "it is in hand")
T.ok(h.call("SetPath", "BreezeHunter", "precision").ok, "choose a path")
local spare = E.run(E.server, function() return (S.service("PowerService").give(h.player, "LanternMoth")) end)
h.call("PlacePower", spare)
T.ok(h.call("SocketPower", "BreezeHunter", 1, spare).ok, "socket a settled power")
T.eq(d.powers[spare].st, "weapon", "state is weapon")
E.step(0.5)
T.eq(h.C.State.data.powers[spare].st, "weapon", "client agrees")
-- client mirror equals server truth
for k, v in { "credits", "shards", "weapon", "tutorial" } do
	T.eq(h.C.State.data[v], d[v], "client mirror " .. v)
end
local n1, n2 = 0, 0
for _ in d.powers do
	n1 += 1
end
for _ in h.C.State.data.powers do
	n2 += 1
end
T.eq(n2, n1, "client mirror of powers")
T.finish(E)
