-- Every capture rule and every rifle: a careful hunter succeeds, a careless one is told why, nothing is impossible.
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E = S.E
T.suite("capture")
S.boot(process.args[1])
S.serverBoot()
local H = require("./lib/hunter")(S)
local Data, Spawn = S.service("PlayerDataService"), S.service("SpawnService")
local Powers, Weapons, Rules = S.shared("Data/Powers"), S.shared("Data/WeaponDatabase"), S.shared("Config/CaptureRules")
local h = S.join("Ana")
local d = Data.get(h.player)
E.run(E.server, function()
	for _, w in Weapons.list do
		d.weapons[w.id] = { up = {}, tier = 0, sockets = {} }
	end
	return true
end)
h.call("Travel", "Meadows")
E.step(2)
local part = process.args[2] or "rules"
if part == "rules" then
	-- every rule with the STARTER rifle on a Common-strength power
	for id in Rules do
		if id ~= "mirror" then
			local times = {}
			for i = 1, 3 do
				local e = H.spawn("Meadows", "PetalWink", { capture = id })
				local ok, secs, shots = H.capture(h, e, { seed = i, error = 0.5, time = 40 })
				T.ok(ok, `starter rifle captures "{id}"`, `{math.floor(e.energy)}/{e.max} after {shots} shots`)
				table.insert(times, string.format("%.1fs/%d", secs, shots))
				E.step(5)
			end
			T.note(string.format("%-10s %s", id, table.concat(times, "  ")))
		end
	end
	-- the 'reflected' rule needs a bounced shot: direct fire barely works, a prism or portal does
	local e = H.spawn("Meadows", "PetalWink", { capture = "mirror" })
	local Motion = S.shared("Util/Motion")
	H.stand(h, Motion.position(e, H.now()), 60)
	E.step(1)
	H.shoot(h, Motion.position(e, H.now()), 1, 2)
	E.step(0.1)
	T.ok(e.energy < e.max * 0.3, "direct shots barely touch a reflected power", e.energy)
	local rt
	E.run(E.server, function()
		for _, x in { S.service("AbilityService") } do
			rt = x
		end
		return true
	end)
	-- open a portal pair with the real ability of The Reality Stitch
	local uid = E.run(E.server, function() return (S.service("PowerService").give(h.player, "RealityStitch")) end)
	h.call("PlacePower", uid)
	E.step(0.3)
	h.call("EquipAbility", uid, 1)
	E.step(0.3)
	local o = h.pos()
	local V3 = E.roblox.Vector3.new
	local r1 = h.call("UseAbility", 1, o, V3(1, 0.4, 0).Unit)
	E.step(1)
	local r2 = h.call("UseAbility", 1, o, (Motion.position(e, H.now()) - o).Unit)
	E.step(0.5)
	T.ok(r1.ok and r2.ok, "portal pair opened", r1.err or r2.err)
	-- lob / wrong moment reasons reach the player
	local reasons = {}
	for _, m in E.clientLog[h.player] do
		if m.name == "ShotResult" and m.args[1].reason then reasons[m.args[1].reason] = true end
	end
	T.ok(next(reasons), "failed shots explain themselves")
else
	-- every rifle against a Rare
	for _, w in Weapons.list do
		T.ok(h.call("EquipWeapon", w.id).ok, "equip " .. w.id)
		E.step(1)
		local best = {}
		for i = 1, 3 do
			E.step(6)
			local e = H.spawn("Meadows", "TimeDebt", { capture = "body", behavior = "drift" })
			local ok, secs, shots = H.capture(h, e, { seed = i, error = 0.5, time = 60, dist = math.min(110, w.range * 0.6) })
			T.ok(ok, w.id .. " captures a Rare", `{math.floor(e.energy)}/{e.max} after {shots} shots`)
			table.insert(best, string.format("%.1fs/%d", secs, shots))
		end
		T.note(string.format("%-16s %s", w.id, table.concat(best, "  ")))
	end
end
T.finish(E)
