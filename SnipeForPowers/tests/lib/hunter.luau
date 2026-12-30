--[[ A simulated hunter who plays through the real remotes, under the real rules: stands somewhere with a clear view,
	scopes in, waits for the right moment, aims with a human error, and fires no faster than the rifle allows. ]]
return function(S: any)
	local E, R = S.E, S.E.roblox
	local V3 = R.Vector3.new
	local Motion, Rules, Enc = S.shared("Util/Motion"), S.shared("Config/CaptureRules"), S.shared("Util/EncounterMotion")
	local Spawn, Capture, Weapon, Dim =
		S.service("SpawnService"), S.service("CaptureService"), S.service("WeaponService"), S.service("DimensionService")
	local H = {}
	local function server(fn: () -> any): any return E.run(E.server, fn) end
	H.server = server
	function H.now(): number return S.ws:GetServerTimeNow() end
	function H.stats(h: any): any
		return server(function() return Weapon.stats(h.player) end)
	end
	function H.entity(dim: string, uid: string): any return Spawn.byDim[dim][uid] end
	-- shoot at a world position
	function H.shoot(h: any, at: any, charge: number?, steady: number?)
		local o = h.pos() + V3(0, 1.5, 0)
		h.fire("Fire", o, (at - o).Unit, H.now(), charge or 0, steady or 0)
	end
	-- a free-air standing point with a clear line to `at`
	function H.stand(h: any, at: any, dist: number, from: number?, slack: number?)
		for k = 0, 23 do
			local a = (from or 0) + k * 0.7
			local lift = ({ 0.05, 0.25, 0.5, 0.9 })[k % 4 + 1]
			local p = at + V3(math.cos(a) * math.cos(lift), math.sin(lift), math.sin(a) * math.cos(lift)) * dist
			local eye = p + V3(0, 1.5, 0)
			local wall = E.raycast(eye, at - eye, function(x) return x:IsDescendantOf(S.ws.World) end)
			if not wall or wall.Distance > (at - eye).Magnitude - (slack or 0) then
				h.move(p, at)
				return true
			end
		end
		h.move(at + V3(0, dist, 0), at)
		return false
	end
	-- returns captured, seconds, shots
	function H.capture(h: any, e: any, o: any?): (boolean, number, number)
		local q = o or {}
		local rng = E.Random.new(q.seed or 7)
		local err = q.error or 0.35 -- studs of aiming error at 100 studs
		local t0, shots, lastShot = H.now(), 0, -9
		local rule = Rules[e.capture] or Rules.body
		H.stand(h, Motion.position(e, H.now()), q.dist or 70, rng:NextNumber(0, 6))
		if h.trust == nil then
			h.fire("SetScope", true, 1)
			h.trust = true
		end
		if e.capture == "frequency" then h.call("SetFrequency", e.freq) end
		local function alive() return H.entity(e.dim, e.uid) == e end
		while alive() and H.now() - t0 < (q.time or 60) do
			local st = H.stats(h)
			local t = H.now()
			local since = t - lastShot
			local ready = since > st.interval + 0.02 and server(function() return Weapon.cell(h.player) end) >= 1.02
			if e.capture == "charge" or st.mode == "charge" then ready = ready and since > 1.05 end
			if ready then
				local at = Motion.position(e, t)
				local open = true
				if e.capture == "weakpoint" then
					at = Motion.weakPoint(e, t, 1)
				elseif e.capture == "coop" then
					at = Motion.weakPoint(e, t, e.core)
				elseif e.capture == "shield" or e.capture == "rhythm" then
					open = Motion.window(e, rule, t)
				elseif e.capture == "phase" then
					open = Motion.window(e, rule, t) or Motion.window(e, rule, t)
				end
				local d = (at - h.pos()).Magnitude
				if d > st.range * 0.95 or d < 12 or shots % 6 == 5 then H.stand(h, at, q.dist or 70, rng:NextNumber(0, 6)) end
				if open then
					local miss = err * d / 100
					H.shoot(
						h,
						at + V3(rng:NextNumber(-miss, miss), rng:NextNumber(-miss, miss), rng:NextNumber(-miss, miss)),
						1,
						math.min(since, 5)
					)
					shots += 1
					lastShot = t
				end
			end
			E.step(0.05)
		end
		return not alive() and e.energy >= e.max - 0.5, H.now() - t0, shots
	end
	function H.spawn(dim: string, power: string, o: any?): any
		return server(function() return Spawn.spawn(dim, 1, S.shared("Data/Powers").byId[power], o) end)
	end
	-- fight a great entity until it is calm; returns seconds
	function H.calm(h: any, dim: string, o: any?): number?
		local q = o or {}
		local E_ = S.service("EncounterService")
		local t0, last = H.now(), -9
		while E_.active[dim] and H.now() - t0 < 320 do
			local b = E_.active[dim]
			local st, t = H.stats(h), H.now()
			local ready = t - last > math.max(st.interval, st.mode == "charge" and 1 or 0) + 0.02
				and server(function() return Weapon.cell(h.player) end) >= 1.02
			if ready then
				for i = 1, Enc.nodeCount(b.def, b.phase) do
					if Enc.open(b.def, i, b.phase, t, b.seq) then
						local at = Enc.position(b.def, b.center, i, b.phase, t)
						if (at - h.pos()).Magnitude > 200 or (at - h.pos()).Magnitude < 40 then H.stand(h, at, 110) end
						if (q.skill or 1) >= 1 or math.random() < q.skill then
							H.shoot(h, at, 1, 0)
						else
							H.shoot(h, at + V3(0, 40, 0), 1, 0)
						end
						last = t
						break
					end
				end
			end
			for _, other in q.tick or {} do
				other()
			end
			E.step(0.05)
		end
		return not E_.active[dim] and H.now() - t0 or nil
	end
	return H
end
