-- Whole arena rounds with a real client: echo fighters, scoring, results, rewards, resets, leaving, empty ring.
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E, V3 = S.E, S.E.roblox.Vector3.new
T.suite("arena_match")
S.boot(process.args[1])
S.serverBoot()
local Data, Power, Arena, Combat =
	S.service("PlayerDataService"), S.service("PowerService"), S.service("ArenaService"), S.shared("Util/CombatRules")
local function server(fn) return E.run(E.server, fn) end
local h = S.join("Ana", { client = true })
local d = Data.get(h.player)
T.ok(not h.call("ArenaJoin").ok, "refused without equipped powers")
E.step(2)
for i, id in { "ColdSnap", "StaticMote", "PetalWink" } do
	local uid = server(function() return (Power.give(h.player, id)) end)
	h.call("PlacePower", uid)
	E.step(0.2)
	T.ok(h.call("EquipAbility", uid, i).ok, "equip " .. id)
	E.step(0.2)
end
server(function()
	for _, q in { "B1", "B2", "B3", "B4", "B5" } do
		d.quests.done[q] = true
	end
	return true
end)
T.ok(h.call("ArenaJoin").ok, "join")
E.step(1)
T.ok(h.C.State.inArena(), "client switched to arena mode")
T.ok(h.player.Character:FindFirstChild("CaptureRifle") == nil, "no rifles in the ring")
E.step(6)
T.eq(Arena.phase, "round", "round running")
local me = Arena.byPlayer[h.player]
local credits, hits, dodge = d.credits, 0, 0
local center = Arena.center
local botDamage = 0
-- plays like a casual human: every 0.6s uses something, aims with error, walks around
local t0, rounds = S.ws:GetServerTimeNow(), Arena.round
local downs, kos = 0, 0
while Arena.round == rounds and Arena.phase == "round" and S.ws:GetServerTimeNow() - t0 < 200 do
	local best, bd = nil, math.huge
	for _, f in Arena.fighters do
		if f ~= me and not f.dead then
			local q = (Arena.pos(f) - h.pos()).Magnitude
			if q < bd then
				best, bd = f, q
			end
		end
	end
	if best and not me.dead then
		local p = Arena.pos(best) + V3(math.random(-6, 6), 0, math.random(-6, 6))
		local index = me.ult >= Combat.UltNeed and 3 or math.random() < 0.3 and 2 or 1
		h.fire("ArenaMove", math.random(1, 3), index, p, (p - h.pos()).Unit)
		local to = Arena.pos(best) - h.pos()
		local want = bd > 40 and to.Unit * 12 or V3(-to.Z, 0, to.X).Unit * 9
		h.move(
			V3(
				math.clamp(h.pos().X + want.X, center.X - 80, center.X + 80),
				h.pos().Y,
				math.clamp(h.pos().Z + want.Z, center.Z - 60, center.Z + 60)
			),
			Arena.pos(best)
		)
	end
	kos, downs = me.kos, me.downs
	E.step(0.6)
end
T.ok(Arena.phase == "intermission", "round ends by the clock")
T.note(`a casual player against three echo fighters: {kos} won, {downs} lost`)
T.ok(kos >= 2, "a beginner wins some exchanges", kos)
T.ok(downs >= 1, "and the echoes fight back", downs)
E.step(1)
T.ok(d.credits > credits, "round pays", d.credits - credits)
T.eq(d.stats.arenaMatches, 1, "match counted")
T.ok(h.call("ClaimQuest", "R1").ok, "arena quest completes")
E.step(16)
T.eq(Arena.phase, "round", "next round starts by itself")
T.eq(me.score, 0, "scores reset")
-- a character reset inside the ring
S.character(h.player, E.roblox.CFrame.new(0, 320, 100))
E.step(2)
T.ok((h.pos() - center).Magnitude < Arena.Radius + 20, "a respawn returns to the ring", (h.pos() - center).Magnitude)
-- thrown out of the ring
h.move(center + V3(400, 0, 0))
E.step(1)
T.ok((h.pos() - center).Magnitude < Arena.Radius + 20, "leaving the ring brings you back")
-- second human replaces an echo fighter
local b = S.join("Bo")
local ub = server(function() return (Power.give(b.player, "DewSprite")) end)
b.call("PlacePower", ub)
b.call("EquipAbility", ub, 1)
b.call("ArenaJoin")
E.step(1)
local bots = 0
for _, f in Arena.fighters do
	if not f.player then
		bots += 1
	end
end
T.eq(bots, 2, "echo fighters make room")
-- quitting the game mid-match and leaving properly
b.leave()
E.step(1)
T.eq(#Arena.fighters, 4, "a quitter is replaced")
E.step(2)
T.ok(h.call("ArenaLeave").ok, "leave")
E.step(1)
T.ok(not h.C.State.inArena(), "client back to normal")
T.eq(#Arena.fighters, 0, "empty ring")
T.eq(Arena.phase, "idle", "ring sleeps when empty")
T.ok(h.player.Character:FindFirstChild("CaptureRifle") ~= nil, "rifle returns")
T.ok(h.call("Travel", "Meadows").ok, "travel after the arena")
T.finish(E)
