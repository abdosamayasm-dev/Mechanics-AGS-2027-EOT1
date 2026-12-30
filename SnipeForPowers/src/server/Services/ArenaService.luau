--!nonstrict
--[[ The Resonance Arena: opt-in power duels. No rifles. Fighters use the three moves of each power they equipped from
	their Sanctuary. Nobody is hurt; "resolve" runs out, they fade, and they return a moment later.
	Echo fighters fill the ring when few hunters are present, so the arena always works on an empty server. ]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Combat = require(Shared.Util.CombatRules)
local Powers = require(Shared.Data.Powers)
local Items = require(Shared.Data.ShopDatabase)
local Dimensions = require(Shared.Data.DimensionDatabase)
local GameConfig = require(Shared.Config.GameConfig)
local SanctuaryRules = require(Shared.Util.SanctuaryRules)
local CharacterModels = require(Shared.Assets.CharacterModels)

local A = {}
local ctx: any
local Data: any
local rng = Random.new()
local fighters: { any } = {}
local byPlayer: { [Player]: any } = {}
A.fighters, A.byPlayer = fighters, byPlayer
A.phase = "idle"
A.phaseEnds = 0
A.round = 0
A.MinFighters = 4
A.Radius = 96
local CENTER = Dimensions.byId.Arena.center
local FLOOR = CENTER.Y + 2
A.center = CENTER
local BOT_NAMES = { "Echo Pip", "Echo Vane", "Echo Sorrel", "Echo Juno", "Echo Brindle", "Echo Quill" }

function A.inMatch(player: Player): boolean return byPlayer[player] ~= nil end
function A.controls(player: Player): boolean return byPlayer[player] ~= nil end

local function clock(): number return os.clock() end
local function push(name: string, ...: any) ctx.ValidationService.pushDim("Arena", name, ...) end

function A.pos(f: any): Vector3
	if f.player then
		local r = ctx.DimensionService.root(f.player)
		return r and r.Position or CENTER
	end
	return f.at
end
local function has(f: any, status: string): boolean return (f.status[status] or 0) > clock() end
A.has = has
function A.alive(f: any): boolean return f.dead == nil end

local function publish(f: any)
	if f.gone then return end
	local function set(k: string, v: any)
		if f.player then
			f.player:SetAttribute(k, v)
		elseif f.model then
			f.model:SetAttribute(k, v)
		end
	end
	set("Resolve", math.max(0, math.floor(f.resolve)))
	set("Shield", math.floor(f.shield))
	set("Ult", math.floor(f.ult))
	set("Down", f.dead ~= nil)
	local list = {}
	for s, t in f.status do
		if t > clock() then table.insert(list, s) end
	end
	table.sort(list)
	set("Status", table.concat(list, ","))
end
local function movement(f: any)
	if not f.player or not f.player.Character then return end
	local hum = f.player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local speed = 24
	if f.dead or has(f, "freeze") or has(f, "root") or has(f, "lift") then
		speed = 0
	else
		if has(f, "slow") then
			speed *= 0.55
		end
		if has(f, "haste") then
			speed *= 1.35
		end
	end
	hum.WalkSpeed = speed
	hum.JumpPower = speed == 0 and 0 or 50
	hum.JumpHeight = speed == 0 and 0 or 7.2
end
local function impulse(f: any, v: Vector3)
	if f.player then
		ctx.ValidationService.push(f.player, "Impulse", v)
	else
		f.at += Vector3.new(v.X, 0, v.Z) * 0.16
	end
end

local function spawnPoint(f: any): CFrame
	local best, far = nil, -1
	for i = 1, 10 do
		local a = i / 10 * math.pi * 2
		local p = Vector3.new(CENTER.X + math.cos(a) * 74, FLOOR + 4, CENTER.Z + math.sin(a) * 74)
		local near = math.huge
		for _, o in fighters do
			if o ~= f and A.alive(o) then near = math.min(near, (A.pos(o) - p).Magnitude) end
		end
		near += rng:NextNumber() * 8
		if near > far then
			best, far = p, near
		end
	end
	return CFrame.lookAt(best :: any, Vector3.new(CENTER.X, FLOOR + 4, CENTER.Z))
end
local function revive(f: any)
	f.dead = nil
	f.resolve, f.shield, f.status = Combat.MaxResolve, 0, {}
	f.protected = clock() + 2.5
	local cf = spawnPoint(f)
	if f.player then
		if f.player.Character then f.player.Character:PivotTo(cf) end
	else
		f.at = cf.Position
	end
	movement(f)
	publish(f)
end

local function applyStatus(from: any, to: any, move: any, origin: Vector3)
	local id, s = move.statusId, move.status
	if id == "none" then return end
	if s.force then
		local v = A.pos(to) - origin
		v = Vector3.new(v.X, 0, v.Z)
		impulse(to, (v.Magnitude > 0.5 and v.Unit or Vector3.xAxis) * s.force + Vector3.new(0, 28, 0))
		return
	end
	if s.steal then return end
	if s.hard then
		if (to.steadfast or 0) > clock() then return end -- no chained lockdowns
		to.steadfast = clock() + move.statusDur + 3
	end
	to.status[id] = clock() + move.statusDur
	if id == "burn" then to.burnBy = from end
	movement(to)
	task.delay(move.statusDur + 0.05, function()
		if table.find(fighters, to) then
			movement(to)
			publish(to)
		end
	end)
end

function A.damage(from: any, to: any, amount: number, move: any?, origin: Vector3?)
	if from.gone or to.gone or from == to or not A.alive(to) or A.phase ~= "round" or (to.protected or 0) > clock() then return end
	if has(from, "weaken") then
		amount *= 0.7
	end
	if to.player then
		local d = Data.get(to.player)
		if d then
			amount *= 1 - (d.owned.ResArena or 0) * Items.byId.ResArena.per
		end
	end
	if not to.player and not from.player then
		amount *= 0.5
	end
	if to.shield > 0 and (to.shieldEnds or 0) > clock() then
		local soak = math.min(to.shield, amount)
		to.shield -= soak
		amount -= soak
	end
	to.resolve -= amount
	from.dealt += amount
	from.ult = math.min(Combat.UltNeed, from.ult + amount)
	to.ult = math.min(Combat.UltNeed, to.ult + amount * 0.5)
	to.hitBy = from
	if move then
		if move.status.steal then from.resolve = math.min(Combat.MaxResolve, from.resolve + amount * move.status.steal) end
		applyStatus(from, to, move, origin or A.pos(from))
	end
	push("ArenaFx", { kind = "hit", id = to.id, by = from.id, amount = math.floor(amount), pos = A.pos(to) })
	if to.resolve <= 0 then A.fade(from, to) end
	publish(to)
	publish(from)
end
function A.fade(from: any, to: any)
	to.dead = clock() + 3
	to.downs += 1
	to.ult *= 0.5
	from.kos += 1
	from.victims[to.id] = (from.victims[to.id] or 0) + 1
	from.score += if from.victims[to.id] > 3 then 0.25 elseif to.player then 1 else 0.5 -- repeated targets are worth little
	push("ArenaFx", { kind = "fade", id = to.id, by = from.id, pos = A.pos(to), who = to.name, byName = from.name, power = from.lastPower })
	movement(to)
	if from.player then
		Data.stat(from.player, "arenaKOs")
		ctx.QuestService.signal(from.player, "arenaKO", { power = from.lastPower, bot = to.player == nil })
	end
end

local function others(f: any): { any }
	local out = {}
	for _, o in fighters do
		if o ~= f and A.alive(o) then table.insert(out, o) end
	end
	return out
end
local function inRadius(f: any, p: Vector3, r: number): { any }
	local out = {}
	for _, o in others(f) do
		local v = A.pos(o) - p
		if Vector3.new(v.X, 0, v.Z).Magnitude <= r + 2 and math.abs(v.Y) < 22 then table.insert(out, o) end
	end
	return out
end
local params: any
local function blocked(from: Vector3, to: Vector3): Vector3?
	local hit = workspace:Raycast(from, to - from, params)
	return hit and hit.Position or nil
end
local function clampFloor(p: Vector3): Vector3
	local v = Vector3.new(p.X - CENTER.X, 0, p.Z - CENTER.Z)
	if v.Magnitude > A.Radius - 5 then v = v.Unit * (A.Radius - 5) end
	return Vector3.new(CENTER.X + v.X, FLOOR + 3, CENTER.Z + v.Z)
end

local ARCH: { [string]: (any, any, Vector3, Vector3, Vector3) -> () } = {}
A.ARCH = ARCH
local function projectile(f: any, m: any, from: Vector3, dir: Vector3)
	task.spawn(function()
		local p, travelled, step = from, 0, m.arch.speed * 0.05
		while travelled < m.arch.range do
			task.wait(0.05)
			local np = p + dir * step
			if blocked(p, np) then break end
			for _, o in others(f) do
				local along, miss = (A.pos(o) - p):Dot(dir), 0
				along = math.clamp(along, 0, step)
				miss = (A.pos(o) - (p + dir * along)).Magnitude
				if miss <= m.arch.radius then
					A.damage(f, o, m.damage, m, p)
					return
				end
			end
			p = np
			travelled += step
		end
	end)
end
ARCH.bolt = function(f, m, from, dir) projectile(f, m, from, dir) end
ARCH.volley = function(f, m, from, dir)
	for i = -1, 1 do
		task.delay((i + 1) * 0.09, projectile, f, m, from, (CFrame.Angles(0, i * 0.07, 0) * dir))
	end
end
ARCH.beam = function(f, m, from, dir)
	local stop = blocked(from, from + dir * m.arch.range)
	local reach = stop and (stop - from).Magnitude or m.arch.range
	for _, o in others(f) do
		local v = A.pos(o) - from
		local along = v:Dot(dir)
		if along > 0 and along < reach and (v - dir * along).Magnitude < m.arch.radius + 1.5 then A.damage(f, o, m.damage, m, from) end
	end
end
ARCH.cone = function(f, m, from, dir)
	for _, o in inRadius(f, from, m.arch.range) do
		local v = A.pos(o) - from
		if v.Magnitude < 5 or v.Unit:Dot(dir) > m.arch.angle then A.damage(f, o, m.damage, m, from) end
	end
end
ARCH.nova = function(f, m, from)
	for _, o in inRadius(f, from, m.radius) do
		A.damage(f, o, m.damage, m, from)
	end
end
ARCH.blast = function(f, m, _, _, point)
	task.delay(m.arch.delay, function()
		for _, o in inRadius(f, point, m.radius) do
			A.damage(f, o, m.damage, m, point)
		end
	end)
end
ARCH.field = function(f, m, _, _, point)
	task.spawn(function()
		for _ = 1, m.arch.ticks do
			task.wait(m.arch.tick)
			for _, o in inRadius(f, point, m.radius) do
				A.damage(f, o, m.damage, m, point)
			end
		end
	end)
end
ARCH.trap = function(f, m, from)
	task.spawn(function()
		local at, stop = from, clock() + m.arch.life
		task.wait(0.8)
		while clock() < stop do
			task.wait(0.15)
			local hit = inRadius(f, at, m.radius)
			if #hit > 0 then
				for _, o in hit do
					A.damage(f, o, m.damage, m, at)
				end
				push("ArenaFx", { kind = "nova", pos = at, radius = m.radius, power = f.lastPower, by = f.id })
				return
			end
		end
	end)
end
ARCH.mark = function(f, m, _, _, point)
	local hit = inRadius(f, point, m.radius + 4)[1]
	if not hit then return end
	push("ArenaFx", { kind = "marked", id = hit.id, dur = m.arch.delay, power = f.lastPower })
	task.delay(m.arch.delay, function()
		if A.alive(hit) then A.damage(f, hit, m.damage, m) end
	end)
end
ARCH.pull = function(f, m, _, _, point)
	for _, o in inRadius(f, point, m.radius) do
		if (o.protected or 0) <= clock() then
			local v = point - A.pos(o)
			impulse(o, Vector3.new(v.X, 0, v.Z) * 2.4 + Vector3.new(0, 18, 0))
		end
		A.damage(f, o, m.damage, m, point)
	end
end
local function moveTo(f: any, p: Vector3)
	if f.player then
		local c, r = f.player.Character, ctx.DimensionService.root(f.player)
		if c and r then c:PivotTo(CFrame.new(p) * r.CFrame.Rotation) end
	else
		f.at = p
	end
end
ARCH.dash = function(f, m, from, dir)
	local target = from + Vector3.new(dir.X, 0, dir.Z).Unit * m.arch.range
	target = clampFloor(blocked(from, target) or target)
	for _, o in others(f) do
		local v, line = A.pos(o) - from, target - from
		local along = math.clamp(v:Dot(line.Unit), 0, line.Magnitude)
		if (v - line.Unit * along).Magnitude < m.arch.radius then A.damage(f, o, m.damage, m, from) end
	end
	moveTo(f, target)
end
ARCH.leap = function(f, m, from, dir, point)
	local flat = Vector3.new(point.X - from.X, 0, point.Z - from.Z)
	if flat.Magnitude > m.arch.range then flat = flat.Unit * m.arch.range end
	local target = clampFloor(from + flat)
	moveTo(f, target)
	for _, o in inRadius(f, target, m.radius) do
		A.damage(f, o, m.damage, m, target)
	end
end
ARCH.blink = function(f, m, from, dir)
	local flat = Vector3.new(dir.X, 0, dir.Z)
	if flat.Magnitude < 0.05 then return end
	local target = from + flat.Unit * m.arch.range
	local stop = blocked(from, target)
	moveTo(f, clampFloor(stop and stop - flat.Unit * 3 or target))
	f.status.slow = nil
	if m.statusId == "haste" then f.status.haste = clock() + m.statusDur end
	movement(f)
end
ARCH.shield = function(f, m)
	f.shield = math.max(f.shield, m.amount)
	f.shieldEnds = clock() + m.arch.dur
	if m.statusId == "haste" then
		f.status.haste = clock() + m.statusDur
		movement(f)
	end
end
ARCH.heal = function(f, m)
	f.resolve = math.min(Combat.MaxResolve, f.resolve + m.amount)
	if m.statusId == "haste" then
		f.status.haste = clock() + m.statusDur
		movement(f)
	end
end
ARCH.wall = function(f, m, from, dir)
	local flat = Vector3.new(dir.X, 0, dir.Z).Unit
	local at = from + flat * 12
	local w = Instance.new("Part")
	w.Name, w.Anchored, w.Size = "ArenaWall", true, Vector3.new(26, 16, 2.5)
	w.CFrame = CFrame.lookAt(Vector3.new(at.X, FLOOR + 6, at.Z), Vector3.new(at.X, FLOOR + 6, at.Z) + flat)
	w.Material, w.Color, w.Transparency = Enum.Material.Glass, Powers.byId[f.lastPower].c1, 0.25
	w.Parent = workspace.World
	task.delay(m.arch.dur, function() w:Destroy() end)
end
ARCH.summon = function(f, m)
	task.spawn(function()
		for _ = 1, m.arch.ticks do
			task.wait(m.arch.tick)
			if not A.alive(f) then return end
			local best, bd = nil, m.arch.radius
			for _, o in others(f) do
				local d = (A.pos(o) - A.pos(f)).Magnitude
				if d < bd then
					best, bd = o, d
				end
			end
			if best then
				push("ArenaFx", { kind = "zap", from = A.pos(f), pos = A.pos(best), power = f.lastPower })
				A.damage(f, best, m.damage, m)
			end
		end
	end)
end

function A.perform(f: any, slot: number, index: number, point: Vector3, dir: Vector3): string?
	if A.phase ~= "round" then return "The round has not started" end
	if not A.alive(f) then return "Fading back in" end
	if has(f, "freeze") or has(f, "lift") then return "You can't act" end
	if has(f, "silence") and index > 1 then return "Silenced" end
	local powerId = f.powers[slot]
	if not powerId or not Powers.byId[powerId].combat[index] then return "No such move" end
	local m = Combat.move(powerId, index, f.mastery and f.mastery[powerId])
	local key = slot .. ":" .. index
	if (f.cds[key] or 0) > clock() then return "Recharging" end
	if clock() - (f.lastMove or 0) < 0.25 then return "Recharging" end
	if m.ult and f.ult < Combat.UltNeed then return "Ultimate not charged" end
	local from = A.pos(f)
	if dir.Magnitude < 0.1 then return "Aim first" end
	if Vector3.new(dir.X, 0, dir.Z).Magnitude < 0.05 then dir = Vector3.new(0, 0, -1) end -- straight up or down has no heading
	dir = dir.Unit
	local flat = point - from
	local reach = math.max(m.arch.range or 0, 1)
	if flat.Magnitude > reach then point = from + flat.Unit * reach end
	point = Vector3.new(point.X, FLOOR + 3, point.Z)
	f.lastMove = clock()
	f.cds[key] = clock() + m.cooldown
	if m.ult then f.ult = 0 end
	f.lastPower = powerId
	f.used[powerId] = true
	f.protected = nil
	push("ArenaFx", {
		kind = m.archId,
		status = m.statusId,
		power = powerId,
		id = f.id,
		from = from,
		dir = dir,
		pos = m.archId == "nova" and from or point,
		radius = m.radius,
		range = m.arch.range,
		name = m.ult and m.name or nil,
		speed = m.arch.speed,
		by = f.id,
	})
	ARCH[m.archId](f, m, from, dir, point)
	publish(f)
	return nil
end

local function makeFighter(id: string, name: string, powers: { string }): any
	return {
		id = id,
		name = name,
		powers = powers,
		resolve = Combat.MaxResolve,
		shield = 0,
		ult = 0,
		status = {},
		cds = {},
		kos = 0,
		downs = 0,
		score = 0,
		dealt = 0,
		victims = {},
		used = {},
		lastPower = powers[1],
		joined = clock(),
		at = CENTER,
	}
end
local function board(): { any }
	local out = {}
	for _, f in fighters do
		table.insert(out, { id = f.id, name = f.name, score = f.score, kos = f.kos, downs = f.downs, bot = f.player == nil })
	end
	table.sort(out, function(a, b) return a.score > b.score end)
	return out
end
function A.stateFor(): any return { phase = A.phase, ends = A.phaseEnds, board = board(), round = A.round } end
function A.sync(player: Player) ctx.ValidationService.push(player, "ArenaState", A.stateFor()) end
local function cast() push("ArenaState", A.stateFor()) end

local function addBot()
	local n = 0
	for _, f in fighters do
		if not f.player then
			n += 1
		end
	end
	local pool = {}
	for _, p in Powers.list do
		if p.wild and #p.dims > 0 and p.rarity ~= "Origin" and p.rarity ~= "Secret" then table.insert(pool, p.id) end
	end
	local picks = {}
	for _ = 1, 3 do
		table.insert(picks, table.remove(pool, rng:NextInteger(1, #pool)) :: string)
	end
	local f = makeFighter("bot" .. rng:NextInteger(1, 1e8), BOT_NAMES[n % #BOT_NAMES + 1], picks)
	f.think = clock() + rng:NextNumber(0.5, 1.5)
	f.model = CharacterModels.echoFighter(Powers.byId[picks[1]].c1, Powers.byId[picks[1]].c2)
	f.model.Name = f.name
	f.model:SetAttribute("FighterId", f.id)
	f.model.Parent = workspace.World.Arena
	table.insert(fighters, f)
	revive(f)
end
local function drop(f: any)
	local i = table.find(fighters, f)
	if i then table.remove(fighters, i) end
	f.gone = true -- shots still in the air no longer count
	if f.model then f.model:Destroy() end
end
function A.humans(): number
	local n = 0
	for _ in byPlayer do
		n += 1
	end
	return n
end
local function balance()
	local humans = A.humans()
	local want = humans == 0 and 0 or math.max(0, A.MinFighters - humans)
	local bots = {}
	for _, f in fighters do
		if not f.player then table.insert(bots, f) end
	end
	while #bots > want do
		drop(table.remove(bots))
	end
	for _ = #bots + 1, want do
		addBot()
	end
end

function A.join(player: Player): any
	if byPlayer[player] then return "You are already in the ring" end
	local d = Data.get(player)
	local powers, mastery = {}, {}
	for slot, l in ctx.PowerService.loadout(d) do
		powers[slot] = l.inst.id
		mastery[l.inst.id] = SanctuaryRules.masteryLevel(d.mastery[l.inst.id] or 0)
	end
	if next(powers) == nil then return "Equip at least one power from your Sanctuary first" end
	local res = ctx.DimensionService.teleport(player, ctx.DimensionService.landing("Arena"), "Arena")
	if type(res) == "string" then return res end
	local f = makeFighter(tostring(player.UserId), player.DisplayName, powers)
	f.player, f.mastery = player, mastery
	byPlayer[player] = f
	table.insert(fighters, f)
	local rifle = player.Character and player.Character:FindFirstChild("CaptureRifle")
	if rifle then rifle:Destroy() end
	player:SetAttribute("InArena", true)
	if A.phase == "idle" then
		A.phase, A.phaseEnds = "intermission", workspace:GetServerTimeNow() + 5
	end
	balance()
	revive(f)
	cast()
	return { ok = true }
end
function A.leave(player: Player)
	local f = byPlayer[player]
	if not f then return end
	byPlayer[player] = nil
	drop(f)
	player:SetAttribute("InArena", false)
	for _, k in { "Resolve", "Shield", "Ult", "Down", "Status" } do
		player:SetAttribute(k, nil)
	end
	balance()
	if A.humans() == 0 then A.phase = "idle" end
	if player.Parent and Data.get(player) then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.JumpPower, hum.JumpHeight = 50, 7.2
		end
		ctx.WeaponService.applySpeed(player)
		ctx.WeaponService.equipModel(player)
	end
	cast()
end
function A.playerRemoving(player: Player) A.leave(player) end
function A.playerAdded(player: Player)
	player:SetAttribute("InArena", false)
	player.CharacterAdded:Connect(function() -- a character reset inside the ring simply re-enters it
		local f = byPlayer[player]
		if f then task.delay(0.6, function()
			if byPlayer[player] == f then revive(f) end
		end) end
	end)
end

function A.results()
	local ranking = board()
	for place, row in ranking do
		for player, f in byPlayer do
			if f.id == row.id then
				local d = Data.get(player)
				local took = clock() - f.joined >= 30 and f.dealt >= 50
				if d and took then
					local scale = 0.35 + Data.unique(d) / 40
					local credits = (120 + math.min(f.score, 20) * 45 + math.max(0, 4 - place) * 60) * scale
					ctx.EconomyService.grant(
						player,
						{ credits = credits, shards = math.min(6, 1 + math.floor(f.score / 2)) },
						place == 1 and "Round won!" or `Round finished: #{place}`
					)
					for id in f.used do
						ctx.PowerService.addMastery(player, id, 14 + math.min(20, f.score * 2))
					end
					Data.stat(player, "arenaMatches")
					if place == 1 then Data.stat(player, "arenaWins") end
					ctx.QuestService.signal(player, "arenaMatch", { place = place })
				end
			end
		end
	end
end
function A.startRound()
	A.phase, A.phaseEnds = "round", workspace:GetServerTimeNow() + Combat.RoundSeconds
	A.round += 1
	for _, f in fighters do
		f.kos, f.downs, f.score, f.dealt, f.ult, f.victims, f.used, f.cds = 0, 0, 0, 0, 0, {}, {}, {}
		f.joined = clock()
		revive(f)
	end
	cast()
end
function A.think(f: any, dt: number)
	if not A.alive(f) or has(f, "freeze") or has(f, "root") or has(f, "lift") then return end
	local best, bd = nil, math.huge
	for _, o in others(f) do
		local d = (A.pos(o) - f.at).Magnitude * (o.player and 0.8 or 1.2)
		if d < bd then
			best, bd = o, d
		end
	end
	if not best then return end
	local to = A.pos(best) - f.at
	to = Vector3.new(to.X, 0, to.Z)
	local dist = math.max(to.Magnitude, 0.1)
	local dir = to / dist
	local side = Vector3.new(-dir.Z, 0, dir.X) * math.sin(clock() * 0.9 + #f.id)
	local want = (dist > 46 and dir or dist < 20 and -dir or Vector3.zero) + side * 0.8
	local speed = 17 * (has(f, "slow") and 0.5 or 1) * (has(f, "reverse") and -1 or 1)
	if want.Magnitude > 0.05 then f.at = clampFloor(f.at + want.Unit * speed * dt) end
	f.face = dir
	if A.phase == "round" and clock() >= f.think then
		f.think = clock() + rng:NextNumber(1.1, 2.4)
		local slot = rng:NextInteger(1, 3)
		local index = f.ult >= Combat.UltNeed and 3 or rng:NextNumber() < 0.35 and 2 or 1
		-- deliberately imperfect aim so that beginners win their first fights
		local err = Vector3.new(rng:NextNumber(-7, 7), 0, rng:NextNumber(-7, 7))
		local target = A.pos(best) + err
		A.perform(f, slot, index, target, (target - f.at).Unit)
	end
end
function A.tick(dt: number)
	local now = workspace:GetServerTimeNow()
	if A.phase == "idle" then return end
	if A.phase == "intermission" and now >= A.phaseEnds then
		balance()
		A.startRound()
	elseif A.phase == "round" and now >= A.phaseEnds then
		A.results()
		A.phase, A.phaseEnds = "intermission", now + Combat.Intermission
		cast()
	end
	for _, f in table.clone(fighters) do
		if f.dead and clock() >= f.dead then revive(f) end
		if A.alive(f) then
			if has(f, "burn") and f.burnBy and A.phase == "round" then
				f.burnTick = (f.burnTick or 0) + dt
				if f.burnTick >= 0.5 then
					f.burnTick = 0
					A.damage(f.burnBy, f, Combat.status.burn.dps * 0.5)
				end
			end
			if f.shield > 0 and (f.shieldEnds or 0) <= clock() then
				f.shield = 0
				publish(f)
			end
			if f.player then
				local r = ctx.DimensionService.root(f.player)
				if r then -- keep the fight in the ring
					local v = Vector3.new(r.Position.X - CENTER.X, 0, r.Position.Z - CENTER.Z)
					if v.Magnitude > A.Radius + 14 or r.Position.Y < CENTER.Y - 25 then f.player.Character:PivotTo(spawnPoint(f)) end
				end
			end
		end
		if not f.player then
			A.think(f, dt)
			if f.model and f.model.PrimaryPart then
				local at = f.at + Vector3.new(0, has(f, "lift") and 5 or 0, 0)
				local ap = f.model.PrimaryPart:FindFirstChild("Follow")
				if ap then ap.Position = f.dead and at - Vector3.new(0, 60, 0) or at end
				local ao = f.model.PrimaryPart:FindFirstChild("Face")
				if ao and f.face then ao.CFrame = CFrame.lookAt(Vector3.zero, f.face) end
			end
		end
	end
end
function A.init(c: any)
	ctx, Data = c, c.PlayerDataService
	local on = c.ValidationService.on
	on("ArenaJoin", function(player)
		if not GameConfig.Flags.Arena then return "The arena is resting" end
		return A.join(player)
	end)
	on("ArenaLeave", function(player)
		if not byPlayer[player] then return "You are not in the ring" end
		A.leave(player)
		return ctx.DimensionService.teleport(player, ctx.DimensionService.landing("Arena"), "Arena")
	end)
	on("ArenaMove", function(player, slot, index, point, dir)
		local f = byPlayer[player]
		if not f then return "You are not in the ring" end
		local err = A.perform(f, math.floor(slot), math.floor(index), point, dir)
		ctx.ValidationService.push(player, "ArenaFx", {
			kind = "self",
			slot = math.floor(slot),
			index = math.floor(index),
			err = err,
			cd = err == nil and Combat.move(f.powers[math.floor(slot)], math.floor(index)).cooldown or nil,
		})
		return true
	end)
end
function A.start()
	params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.World }
	task.spawn(function()
		local last = clock()
		while true do
			task.wait(0.1)
			local now = clock()
			local ok, err = pcall(A.tick, now - last)
			if not ok then warn("[SnipeForPowers] arena tick: " .. tostring(err)) end
			last = now
		end
	end)
end
return A
