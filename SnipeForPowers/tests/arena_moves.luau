-- Every arena move of every power, thrown at a real opponent (270 moves).
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E, V3 = S.E, S.E.roblox.Vector3.new
T.suite("arena_moves")
S.boot(process.args[1])
S.serverBoot()
local Data, Power, Arena = S.service("PlayerDataService"), S.service("PowerService"), S.service("ArenaService")
local Powers, Combat = S.shared("Data/Powers"), S.shared("Util/CombatRules")
local function server(fn) return E.run(E.server, fn) end
local a, b = S.join("Ana"), S.join("Bo")
local function equip(h, ids)
	for i, id in ids do
		local uid = server(function() return (Power.give(h.player, id)) end)
		T.ok(h.call("PlacePower", uid).ok, "place " .. id)
		T.ok(h.call("EquipAbility", uid, i).ok, "equip " .. id)
		E.step(0.4)
	end
end
equip(a, { "ColdSnap", "BubbleBuddy", "PetalWink" })
equip(b, { "StaticMote", "DewSprite" })
T.ok(a.call("ArenaJoin").ok, "join")
E.step(0.5)
T.ok(b.call("ArenaJoin").ok, "join too")
T.ok(not a.call("EquipAbility", next(Data.get(a.player).powers), 1).ok, "loadout is fixed during the match")
E.step(6)
T.eq(Arena.phase, "round", "round started")
local board = Arena.stateFor().board
T.eq(#board, Arena.MinFighters, "echo fighters fill the ring")
local function fighter(h)
	for _, f in Arena.fighters or {} do
		if f.player == h.player then return f end
	end
	return nil
end
local fa, fb = fighter(a), fighter(b)
T.ok(fa and fb, "fighters exist")
local center = S.shared("Data/DimensionDatabase").byId.Arena.center
local lane -- a stretch of the ring without pillars
for z = -60, 60, 6 do
	for x = -40, 20, 6 do
		local p = V3(center.X + x, a.pos().Y, center.Z + z)
		local free = true
		for dz = -3, 3, 3 do
			if E.raycast(p + V3(-3, 0, dz), V3(20, 0, 0), function(q) return q:IsDescendantOf(S.ws.World) end) then free = false end
		end
		if free then lane = lane or p end
	end
end
-- every move of every power, thrown at a fresh opponent
local statuses, kinds, silent = {}, {}, {}
for _, p in Powers.list do
	for i = 1, 3 do
		server(function()
			Arena.phaseEnds = S.ws:GetServerTimeNow() + 100
			for _, f in Arena.fighters do
				f.dead, f.status, f.shield, f.resolve, f.cds, f.protected, f.lastMove, f.think, f.steadfast =
					nil, {}, 0, Combat.MaxResolve, {}, nil, 0, math.huge, nil
			end
			fa.powers, fa.ult = { p.id }, Combat.UltNeed
			if p.combat[i].arch == "heal" then fa.resolve = 200 end
			table.clear(E.clientLog[b.player])
			return true
		end)
		a.move(lane)
		b.move(lane + V3(9, 0, 0))
		local n = #E.warnings
		local r0, s0, p0, ra = fb.resolve, fa.shield, a.pos(), fa.resolve
		local err = server(function() return Arena.perform(fa, 1, i, Arena.pos(fb), V3(1, 0, 0)) or "ok" end)
		T.eq(err, "ok", `{p.id} move {i}`)
		local seen, moved, body = false, false, false
		for _ = 1, p.combat[i].arch == "mark" and 11 or p.combat[i].arch == "field" and 8 or 6 do
			E.step(0.2)
			if next(fb.status) then
				seen = true
				for k in fb.status do
					statuses[k] = true
				end
			end
			if fa.shield > s0 or next(fa.status) then
				body = true
				for k in fa.status do
					statuses[k] = true
				end
			end
			if (a.pos() - p0).Magnitude > 2 or fa.resolve > ra then moved = true end
			for _, m in E.clientLog[b.player] do
				if m.name == "Impulse" then moved = true end
			end
		end
		T.eq(#E.warnings, n, `{p.id} move {i} runs clean`)
		kinds[p.combat[i].arch] = true
		if not (fb.resolve < r0 or seen or moved or body) then
			table.insert(silent, `{p.id}:{i} ({p.combat[i].arch}:{p.combat[i].status})`)
		end
	end
end
T.note("arches used: " .. (function()
	local n = 0
	for _ in kinds do
		n += 1
	end
	return n
end)() .. ", statuses seen: " .. (function()
	local l = {}
	for k in statuses do
		table.insert(l, k)
	end
	table.sort(l)
	return table.concat(l, " ")
end)())
local real = {}
for _, x in silent do
	if not string.find(x, "wall:") and not string.find(x, "trap:") then table.insert(real, x) end
end
T.ok(#real == 0, "every move does something to the opponent, the user or the ring", table.concat(real, ", "))
T.finish(E)
