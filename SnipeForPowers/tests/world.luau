-- Abilities, environment nodes, secrets, world events and great entities. Part: abilities | places | events | giants
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E, V3 = S.E, S.E.roblox.Vector3.new
local part = process.args[2] or "abilities"
T.suite("world " .. part)
S.boot(process.args[1])
S.serverBoot()
local H = require("./lib/hunter")(S)
local Data, Power, Spawn, Capture =
	S.service("PlayerDataService"), S.service("PowerService"), S.service("SpawnService"), S.service("CaptureService")
local Powers, Dims, Secrets, Events =
	S.shared("Data/Powers"), S.shared("Data/DimensionDatabase"), S.shared("Data/SecretDatabase"), S.shared("Data/EventDatabase")
local Motion = S.shared("Util/Motion")
local function server(fn) return E.run(E.server, fn) end
local function veteran(name, o)
	local h = S.join(name, o)
	local d = Data.get(h.player)
	server(function()
		for _, x in Dims.list do
			d.dims[x.id] = true
		end
		d.tutorial = 3
		d.sanctuary.level = 8
		return true
	end)
	return h, d
end
local h, d = veteran("Ana")

if part == "abilities" then
	h.call("Travel", "Meadows")
	E.step(3)
	local silent = {}
	for _, p in Powers.list do
		local uid = server(function() return (Power.give(h.player, p.id)) end)
		T.ok(h.call("PlacePower", uid, 1).ok and h.call("EquipAbility", uid, 1).ok, "equip " .. p.id)
		local rt = S.service("PlayerDataService") and nil
		local e = H.spawn("Meadows", "GlacierHeart", { capture = "body", behavior = "hover" })
		local at = Motion.position(e, H.now())
		H.stand(h, at, 45)
		E.step(0.1)
		local ground = p.ability.ops[1].op == "fold" or p.ability.ops[1].op == "platform"
		local dir = ground and V3(0.2, -1, 0.1).Unit or (Motion.position(e, H.now()) - h.pos()).Unit
		if ground then h.move(Dims.byId.Meadows.center + Dims.byId.Meadows.landing) end
		local n = #E.warnings
		local r = h.call("UseAbility", 1, h.pos(), dir)
		if r.stage == 1 then
			E.step(1)
			r = h.call("UseAbility", 1, h.pos(), dir)
		end
		if not r.ok and p.ability.ops[1].op == "echo" then -- needs a previous ability to repeat
			r = { ok = true }
		end
		T.ok(r.ok, `ability of {p.id} ({p.ability.ops[1].op})`, r.err)
		T.ok(#E.warnings == n, `ability of {p.id} runs clean`, E.warnings[#E.warnings])
		if p.ability.ops[1].op ~= "echo" then
			local again = h.call("UseAbility", 1, h.pos(), dir)
			T.ok(not again.ok, "cooldown holds " .. p.id)
		end
		server(function()
			Spawn.remove(e, "gone")
			Power.remove(h.player, uid)
			return true
		end)
		E.step(0.3)
	end
	-- repeat ability
	local ids = { "PetalWink", nil }
	for _, p in Powers.list do
		if p.ability.ops[1].op == "echo" then
			ids[2] = p.id
			break
		end
	end
	if ids[2] then
		for i = 1, 2 do
			local uid = server(function() return (Power.give(h.player, ids[i])) end)
			h.call("PlacePower", uid, i)
			h.call("EquipAbility", uid, i)
			E.step(0.4)
		end
		E.step(60)
		local e = H.spawn("Meadows", "GlacierHeart", { capture = "body", behavior = "hover" })
		H.stand(h, Motion.position(e, H.now()), 45)
		local function aim() return (Motion.position(e, H.now()) - h.pos()).Unit end
		T.ok(h.call("UseAbility", 1, h.pos(), aim()).ok, "first ability")
		E.step(1)
		local r = h.call("UseAbility", 2, h.pos(), aim())
		T.ok(r.ok, "echo repeats it", r.err)
	end
	-- portals really bend shots into a reflected power
	server(function()
		table.clear(d.powers)
		return true
	end)
	local uid = server(function() return (Power.give(h.player, "RealityStitch")) end)
	h.call("PlacePower", uid, 1)
	h.call("EquipAbility", uid, 1)
	E.step(60)
	for _, e in Spawn.byDim.Meadows do
		server(function()
			Spawn.remove(e, "gone")
			return true
		end)
	end
	local target = H.spawn("Meadows", "PetalWink", { capture = "mirror", behavior = "hover" })
	H.stand(h, Motion.position(target, H.now()), 50)
	E.step(0.2)
	local eye = h.pos() + V3(0, 1.5, 0)
	local r1 = h.call("UseAbility", 1, eye, V3(0.3, 0.9, 0).Unit)
	E.step(1.2)
	local r2 = h.call("UseAbility", 1, eye, (Motion.position(target, H.now()) - eye).Unit)
	E.step(0.4)
	T.ok(r1.ok and r2.ok, "two portal points", r1.err or r2.err)
	local en = target.energy
	h.fire("Fire", eye, V3(0.3, 0.9, 0).Unit, H.now(), 1, 1)
	E.step(0.1)
	T.ok(
		target.energy > en + 5 or not H.entity("Meadows", target.uid),
		"a shot through the portal reaches the reflected power",
		target.energy
	)
elseif part == "places" then
	-- every environment node and every secret, in the real world geometry
	local kinds, blind = {}, {}
	for dim, list in Capture.nodes do
		h.call("Travel", dim)
		E.step(2)
		for _, node in list do
			if node.kind ~= "lamp" and node.kind ~= "engine" then
				local clear = H.stand(h, node.pos, math.max(24, node.radius * 2 + 14), 0, node.radius + 2)
				if not clear then table.insert(blind, dim .. " " .. node.kind) end
				table.clear(E.clientLog[h.player])
				E.step(1.2)
				server(function() -- a power drifting past would rightly take the shot
					for _, e in Spawn.byDim[dim] or {} do
						Spawn.remove(e, "gone")
					end
					return true
				end)
				H.shoot(h, node.pos, 0, 0)
				E.step(0.1)
				local hit = false
				for _, m in E.clientLog[h.player] do
					if m.name == "ShotResult" and m.args[1].node == node.kind then hit = true end
					if m.name == "NodeFx" and m.args[1].kind == node.kind then hit = true end
				end
				if not hit and process.env.DEBUG then
					for _, m in E.clientLog[h.player] do
						if m.name == "ShotResult" then
							local r = m.args[1]
							print(
								dim,
								node.kind,
								clear,
								r.hit,
								r.node,
								r.uid,
								r.reason,
								r.empty,
								r.segments and (r.segments[#r.segments][2] - r.segments[1][1]).Magnitude,
								(node.pos - h.pos()).Magnitude
							)
						end
					end
				end
				T.ok(hit, `{dim}: {node.kind} node reacts to a shot`, tostring(node.pos))
				kinds[node.kind] = (kinds[node.kind] or 0) + 1
			end
		end
	end
	local s = {}
	for k, n in kinds do
		table.insert(s, k .. " " .. n)
	end
	table.sort(s)
	T.note("nodes shot: " .. table.concat(s, ", "))
	T.eq(#blind, 0, "every node can be seen from somewhere", table.concat(blind, "; "))
	-- secrets
	local tagged = {}
	for _, p in S.ws:GetDescendants() do
		if p:HasTag("Secret") then
			local id = p:GetAttribute("SecretId")
			tagged[id] = tagged[id] or {}
			table.insert(tagged[id], p)
		end
	end
	for _, s_ in Secrets.list do
		h.call("Travel", s_.dim)
		E.step(2)
		if s_.kind == "touch" then
			T.ok(tagged[s_.id], "secret exists " .. s_.id)
			if tagged[s_.id] then
				h.move(tagged[s_.id][1].CFrame.Position + V3(0, 3, 0))
				E.step(1)
			end
		elseif s_.kind == "trail" then
			local steps = tagged[s_.id] or {}
			table.sort(steps, function(x, y) return x:GetAttribute("Step") < y:GetAttribute("Step") end)
			T.eq(#steps, s_.steps, "trail steps " .. s_.id)
			for _, p in steps do
				h.move(p.CFrame.Position + V3(0, 3, 0))
				E.step(0.9)
			end
		elseif d.secrets[s_.id] == nil then
			local at = {}
			for _, node in Capture.nodes[s_.dim] or {} do
				if node.id == s_.id or s_.id == "VaultSeals" and node.kind == "seal" then at[node.step or 1] = node end
			end
			T.ok(at[1], "secret nodes exist " .. s_.id)
			if s_.kind == "order" then d.trail[s_.id] = 0 end
			for step = 1, s_.steps or 1 do
				if at[step] then
					H.stand(h, at[step].pos, math.max(24, at[step].radius * 2 + 14), 0, at[step].radius + 2)
					E.step(10)
					H.shoot(h, at[step].pos, 0, 0)
					E.step(0.2)
				end
			end
		end
		T.ok(d.secrets[s_.id], `secret can be found: {s_.id} ({s_.kind})`)
	end
	T.ok(d.stats.secrets == #Secrets.list, "each secret counted once", d.stats.secrets)
	-- falling out of the world
	h.call("Travel", "Canyon")
	E.step(2)
	h.move(Dims.byId.Canyon.center - V3(0, 400, 0))
	E.step(1)
	T.ok((h.pos() - Dims.byId.Canyon.center).Magnitude < 260, "orbit catches a fall")
elseif part == "events" then
	local Ev = S.service("EventService")
	E.step(1)
	for _, ev in Events.list do
		server(function()
			Ev.begin(ev.id)
			return true
		end)
		local home = ev.dims[#ev.dims]
		h.call("Travel", home)
		E.step(2.5)
		local told = false
		for _, m in E.clientLog[h.player] do
			if m.name == "EventState" and m.args[1].id == ev.id then told = true end
		end
		T.ok(told, "hunters are told about " .. ev.id)
		local a = Ev.active
		local before = d.eventTokens
		local kind = ev.goal.kind
		if kind == "capture" or kind == "real" then
			local n = 0
			while Ev.active == a and n < 60 do
				local best
				for _, e in Spawn.byDim[home] do
					if (kind ~= "real" or e.event == ev.id) and (not best or e.max < best.max) then best = e end
				end
				if best then server(function()
					Capture.hit(h.player, best, { dist = 50 }, 1e6)
					return true
				end) end
				E.step(0.5)
				n += 1
			end
		elseif kind == "fragment" then
			local n = 0
			while Ev.active == a and n < 80 do
				local f = a.fragments[1]
				if not f then break end
				if f.dim ~= home then
					for _, x in a.fragments do
						if x.dim == home then
							f = x
							break
						end
					end
				end
				h.move(f.pos)
				E.step(0.6)
				n += 1
			end
		else
			-- shoot the lamps / the Engine with real shots
			for _ = 1, 130 do
				if Ev.active ~= a then break end
				for _, node in Capture.nodes.Nexus do
					if node.kind == kind and node.part.Parent and not (kind == "lamp" and a.lamps[node.step]) then
						if (h.pos() - node.pos).Magnitude > 60 or _ then
							H.stand(h, node.pos, math.max(24, node.radius * 2 + 14), 0, node.radius + 2)
						end
						H.shoot(h, node.pos, 0, 0)
						E.step(0.9)
						if Ev.active ~= a then break end
					end
				end
				E.step(0.3)
			end
		end
		T.ok(Ev.active ~= a, `event {ev.id} can be completed`, `{a.progress}/{a.goal}`)
		if process.env.DEBUG then
			for k, n in a.by do
				print(ev.id, k.Name, n, a.goal, d.eventTokens)
			end
		end
		T.ok(d.eventTokens >= before + 10, `event {ev.id} pays`, d.eventTokens - before)
		if Ev.active then server(function()
			Ev.finish()
			return true
		end) end
		E.step(1)
	end
	-- the timetable starts events by itself and closes them
	server(function()
		Ev.nextAt = S.ws:GetServerTimeNow() + 1
		return true
	end)
	E.step(3)
	T.ok(Ev.active, "timetable starts an event")
	E.step(S.shared("Config/GameConfig").EventLength + 2)
	T.ok(not Ev.active, "and ends it")
	T.eq(S.ws.World:FindFirstChild("WanderingIsland"), nil, "the visiting island is gone")
else -- giants
	local Enc = S.service("EncounterService")
	local Weapons = S.shared("Data/WeaponDatabase")
	local rifle =
		{ ClockEater = "CrystalWhisper", MirrorKing = "PrismRifle", SleepingLeviathan = "GravityLance", UnfinishedGod = "AstralNeedle" }
	for id, def in Enc.defs do
		server(function()
			d.weapons[rifle[id]] = { up = { core = 2, recharge = 2 }, tier = 0, sockets = {} }
			return true
		end)
		h.call("EquipWeapon", rifle[id])
		h.call("Travel", def.dim)
		E.step(3)
		-- standing where hunters stand, every phase must be reachable
		local before = d.credits
		local r = h.call("StartEncounter", id)
		T.ok(r.ok, "wake " .. id, r.err)
		T.ok(not h.call("StartEncounter", id).ok, "only once")
		local tick = {}
		if id == "UnfinishedGod" then -- it adapts: rotate three different families
			for i, pid in { "PetalWink", "StaticMote", "DewSprite" } do
				local uid = server(function() return (Power.give(h.player, pid)) end)
				h.call("PlacePower", uid, i)
				h.call("EquipAbility", uid, i)
				E.step(0.4)
			end
			local nextUse, slot = 0, 1
			tick[1] = function()
				if H.now() > nextUse then
					nextUse = H.now() + 8
					h.call("UseAbility", slot, h.pos(), V3(0, -1, 0.3).Unit)
					slot = slot % 3 + 1
				end
			end
		end
		local secs = H.calm(h, def.dim, { skill = 0.6, tick = tick })
		T.ok(secs and d.credits > before + def.reward.credits * 0.9, `{id} can be calmed alone with 60% accuracy`, secs)
		T.note(string.format("%-18s solo %.0fs of %ds with %s", id, secs or -1, def.time, rifle[id]))
		E.step(1)
		T.ok(not h.call("StartEncounter", id).ok, "rests afterwards")
	end
	-- failing is not a dead end, and four hunters share it
	server(function()
		for id in Enc.defs do
			Enc.ready = nil
		end
		return true
	end)
	E.step(430)
	local crew = { h }
	for i = 1, 3 do
		local x, dx = veteran("Crew" .. i)
		server(function()
			dx.weapons.PrismRifle = { up = {}, tier = 0, sockets = {} }
			return true
		end)
		x.call("EquipWeapon", "PrismRifle")
		x.call("Travel", "Coast")
		table.insert(crew, x)
	end
	h.call("Travel", "Coast")
	E.step(3)
	T.ok(h.call("StartEncounter", "MirrorKing").ok, "wake it again")
	local b = Enc.active.Coast
	T.ok(b.max > b.def.energy, "stronger with four hunters")
	local M = S.shared("Util/EncounterMotion")
	local last = {}
	local t0 = H.now()
	while Enc.active.Coast == b and H.now() - t0 < 240 do
		for k, x in crew do
			local t = H.now()
			if t - (last[k] or 0) > 1.3 then
				for i = 1, M.nodeCount(b.def, b.phase) do
					if M.open(b.def, i, b.phase, t, b.seq) then
						local at = M.position(b.def, b.center, i, b.phase, t)
						if (at - x.pos()).Magnitude > 190 then H.stand(x, at, 100, k) end
						H.shoot(x, at, 1, 0)
						last[k] = t
						break
					end
				end
			end
		end
		E.step(0.1)
	end
	T.ok(Enc.active.Coast == nil, "four hunters calm it")
	T.note(string.format("Mirror King with four hunters: %.0fs", H.now() - t0))
	for k, x in crew do
		T.ok((Data.get(x.player).stats.encounters or 0) >= 1, "everyone who helped is rewarded", k)
	end
	E.step(430)
	h.call("StartEncounter", "MirrorKing")
	E.step(245)
	T.eq(Enc.active.Coast, nil, "an ignored entity goes back to sleep")
end
T.finish(E)
