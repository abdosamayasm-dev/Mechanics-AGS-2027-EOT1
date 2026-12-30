--!nonstrict
-- Active hunting abilities. Every power's ability is a list of small operations; this file knows how to perform each one.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)
local Dimensions = require(Shared.Data.DimensionDatabase)
local Secrets = require(Shared.Data.SecretDatabase)
local Motion = require(Shared.Util.Motion)
local ShotMath = require(Shared.Util.ShotMath)
local Rules = require(Shared.Util.SanctuaryRules)

local A = {}
local ctx: any
local Data: any

local function ground(origin: Vector3, dir: Vector3, dist: number): any
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.World }
	return workspace:Raycast(origin, dir * dist, params)
end
-- What is the hunter pointing at?
function A.aim(player: Player, origin: Vector3, dir: Vector3): (any?, Vector3)
	local now = workspace:GetServerTimeNow()
	local dim = ctx.DimensionService.of(player)
	local best, score = nil, 0.22 -- radians
	for _, e in ctx.CaptureService.entities(player, dim) do
		local along, miss = ShotMath.approach(origin, dir, Motion.position(e, now))
		if along > 0 and along < 420 then
			local a = math.atan2(math.max(0, miss - e.size), along)
			if a < score then
				best, score = e, a
			end
		end
	end
	if best then return best, Motion.position(best, now) end
	local hit = ground(origin, dir, 260)
	return nil, hit and hit.Position or origin + dir * 90
end

local OPS: { [string]: (any) -> string? } = {}
A.OPS = OPS
function OPS.mod(x): string?
	local op, now = x.op, workspace:GetServerTimeNow() + (x.op.delay or 0)
	local dur = op.dur * x.scale
	local function apply(e: any)
		ctx.SpawnService.addMod(
			e,
			{ mod = op.mod, t0 = now, t1 = now + dur, pow = op.pow or 1, point = op.mod == "ghost" and Motion.position(e, now) or x.point }
		)
		if op.mod == "extend" then
			e.expires += dur
			ctx.SpawnService.audience(e, "EntityMod", e.uid, e.mods, e.t0, e.expires)
		end
	end
	if op.on == "target" then
		if not x.target then return "Aim at a power first" end
		apply(x.target)
	else
		for _, e in ctx.CaptureService.entities(x.player, x.dim) do
			if
				(Motion.position(e, now) - x.point).Magnitude < op.r * (0.8 + 0.2 * x.scale)
				and (not op.family or Powers.byId[e.power].family == op.family)
			then
				apply(e)
			end
		end
	end
	return nil
end
function OPS.buff(x): string?
	ctx.WeaponService.buff(x.player, x.op.stat, 1 + (x.op.mul - 1) * x.scale, x.op.dur)
	return nil
end
function OPS.debt(x): string?
	ctx.WeaponService.buff(x.player, x.op.stat, x.op.mul, x.op.dur, x.op.after)
	return nil
end
function OPS.refill(x): string?
	ctx.WeaponService.refill(x.player, x.op.pow)
	return nil
end
function OPS.shots(x): string?
	for i = #x.rt.shots, 1, -1 do
		if x.rt.shots[i].mod == x.op.mod then table.remove(x.rt.shots, i) end
	end -- refresh, never stack
	table.insert(x.rt.shots, { mod = x.op.mod, n = x.op.n, pow = x.op.pow * x.scale, t1 = os.clock() + x.op.dur })
	return nil
end
function OPS.bounty(x): string?
	x.rt.bounty = { pow = x.op.pow, t1 = os.clock() + x.op.dur }
	return nil
end
function OPS.reveal(x): string?
	if x.op.what == "hidden" then x.rt.revealUntil = os.clock() + x.op.dur end
	x.fx.traces = x.op.what == "traces" and ctx.SpawnService.traces[x.dim] or x.fx.traces
	return nil
end
function OPS.portal(x): string?
	local rt = x.rt
	if x.op.kind == "wander" then
		table.insert(rt.portals, { a = x.point, b = x.point, wander = true, t0 = workspace:GetServerTimeNow(), t1 = os.clock() + x.op.dur })
	else
		if not rt.stitch then
			rt.stitch = { point = x.point, t1 = os.clock() + 15 }
			x.fx.stage = 1
			return "first"
		end
		table.insert(rt.portals, { a = rt.stitch.point, b = x.point, t0 = workspace:GetServerTimeNow(), t1 = os.clock() + x.op.dur })
		x.fx.a = rt.stitch.point
		rt.stitch = nil
	end
	while #rt.portals > 3 do
		table.remove(rt.portals, 1)
	end
	return nil
end
function OPS.platform(x): string?
	local root = ctx.DimensionService.root(x.player)
	if not root or (x.point - root.Position).Magnitude > 170 then return "Too far away to build" end
	if x.rt.platform and x.rt.platform.Parent then x.rt.platform:Destroy() end
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Anchored = "CloudPlatform", Enum.PartType.Cylinder, true
	p.Size = Vector3.new(1.6, x.op.size, x.op.size)
	p.CFrame = CFrame.new(x.point + Vector3.new(0, 4, 0)) * CFrame.Angles(0, 0, math.rad(90))
	p.Color, p.Material, p.Transparency = Color3.fromRGB(240, 246, 255), Enum.Material.SmoothPlastic, 0.15
	CollectionService:AddTag(p, "CloudPlatform")
	p.Parent = workspace.World
	x.rt.platform = p
	Debris:AddItem(p, x.op.dur)
	return nil
end
function OPS.lure(x): string?
	if x.dim == "Nexus" or x.dim == "Arena" then return "Nothing answers here" end
	local dim, zone = ctx.SpawnService.nearestZone(x.player)
	local picks = {}
	for _, p in Powers.list do
		if p.wild and p.family == x.op.family and not p.spawn.secret and Rarity.byId[p.rarity].order <= 5 and p.id ~= x.power.id then
			table.insert(picks, p)
		end
	end
	-- weighted by the published rarity table
	local total = 0
	for _, p in picks do
		total += Rarity.byId[p.rarity].weight
	end
	local roll = ctx.SpawnService.rng:NextNumber() * total
	for _, p in picks do
		roll -= Rarity.byId[p.rarity].weight
		if roll <= 0 then
			ctx.SpawnService.spawn(dim, zone, p, { variant = ctx.SpawnService.rollVariant(dim) })
			break
		end
	end
	return nil
end
function OPS.fold(x): string?
	local hit = ground(x.origin, x.dir, x.op.range)
	if not hit or hit.Normal.Y < 0.6 or not hit.Instance.CanCollide then return "Aim at solid ground" end
	local def = Dimensions.byId[x.dim]
	if (hit.Position - def.center).Magnitude > 420 then return "Too far" end
	local root = ctx.DimensionService.root(x.player)
	if not root then return "Not now" end
	x.player.Character:PivotTo(CFrame.new(hit.Position + Vector3.new(0, 4, 0)) * root.CFrame.Rotation)
	return nil
end
function OPS.compass(x): string?
	local now, d = workspace:GetServerTimeNow(), Data.get(x.player)
	local best, order = nil, 2
	for _, e in ctx.CaptureService.entities(x.player, x.dim) do
		local o = Rarity.byId[Powers.byId[e.power].rarity].order + (e.variant and 1.5 or 0)
		if o > order then
			best, order = { uid = e.uid, point = Motion.position(e, now), label = "Something unusual" }, o
		end
	end
	if not best then
		for _, s in Secrets.list do
			if s.dim == x.dim and not d.secrets[s.id] then
				for _, part in CollectionService:GetTagged("Secret") do
					if part:GetAttribute("SecretId") == s.id then
						best = { point = part.CFrame.Position, label = "An old secret" }
						break
					end
				end
				break
			end
		end
	end
	x.fx.compass = best or { label = "Nothing strange right now" }
	return nil
end
function OPS.echo(x): string?
	local last = x.rt.lastAbility
	if not last or last == x.power.id then return "No ability to repeat yet" end
	for _, op in Powers.byId[last].ability.ops do
		if op.op ~= "echo" and op.op ~= "portal" and op.op ~= "adaptive" then
			OPS[op.op]({
				player = x.player,
				rt = x.rt,
				d = x.d,
				op = op,
				target = x.target,
				point = x.point,
				origin = x.origin,
				dir = x.dir,
				dim = x.dim,
				scale = x.scale * x.op.pow,
				fx = x.fx,
				power = x.power,
			})
		end
	end
	x.fx.echoOf = last
	return nil
end
function OPS.adaptive(x): string?
	local s = x.d.stats
	local crit, shots, longest = s.crits or 0, math.max(1, s.shots or 1), s.longest or 0
	local pick: { any }
	if crit / shots > 0.3 then
		pick = { { op = "buff", stat = "crit", mul = 1.6, dur = 10 }, { op = "reveal", what = "weak", r = 240, dur = 10 } }
		x.fx.style = "Precise"
	elseif longest > 220 then
		pick = { { op = "buff", stat = "range", mul = 1.5, dur = 10 }, { op = "buff", stat = "energy", mul = 1.25, dur = 10 } }
		x.fx.style = "Patient"
	elseif (s.encounters or 0) + (s.events or 0) > 10 then
		pick = {
			{ op = "mod", on = "area", mod = "slow", r = 90, pow = 0.5, dur = 9 },
			{ op = "mod", on = "area", mod = "open", r = 90, dur = 6 },
		}
		x.fx.style = "Generous"
	else
		pick = {
			{ op = "buff", stat = "recharge", mul = 1.7, dur = 9 },
			{ op = "mod", on = "area", mod = "slow", r = 45, pow = 0.4, dur = 7 },
		}
		x.fx.style = "Restless"
	end
	for _, op in pick do
		x.op = op
		OPS[op.op](x)
	end
	return nil
end

function A.cooldown(player: Player, powerId: string): number
	local d = Data.get(player)
	local base = Powers.byId[powerId].ability.cooldown
	local cut = ctx.WeaponService.stats(player).cooldown + (Rules.masteryLevel(d.mastery[powerId] or 0) >= 3 and 0.1 or 0)
	return base * (1 - math.min(0.4, cut))
end

function A.use(player: Player, slot: number, origin: Vector3, dir: Vector3): any
	local d, rt = Data.get(player), ctx.runtime[player]
	if ctx.ArenaService.controls(player) then return "Use arena moves in the ring" end
	local entry = ctx.PowerService.loadout(d)[math.floor(slot)]
	if not entry then return "No power in that slot" end
	local root = ctx.DimensionService.root(player)
	if not root or (origin - root.Position).Magnitude > 20 or dir.Magnitude < 0.5 then return "Not now" end
	dir = dir.Unit
	local power = Powers.byId[entry.inst.id]
	local now = os.clock()
	if (rt.cooldowns[power.id] or 0) > now then return { ok = false, err = "Recharging", left = rt.cooldowns[power.id] - now } end
	if rt.stitch and rt.stitch.t1 < now then rt.stitch = nil end
	local target, point = A.aim(player, origin, dir)
	local x: any = {
		player = player,
		rt = rt,
		d = d,
		power = power,
		target = target,
		point = point,
		origin = origin,
		dir = dir,
		dim = ctx.DimensionService.of(player),
		scale = 1 + 0.04 * Rules.masteryLevel(d.mastery[power.id] or 0),
		fx = { power = power.id, point = point, target = target and target.uid, by = player.UserId },
	}
	for i, op in power.ability.ops do
		x.op = op
		local err = OPS[op.op](x)
		if err == "first" then
			ctx.ValidationService.pushDim(x.dim, "AbilityFx", x.fx)
			return { ok = true, stage = 1, cooldown = 0.8 }
		elseif err and i == 1 then
			return err
		end -- nothing spent when the first step cannot happen
	end
	local cd = A.cooldown(player, power.id)
	rt.cooldowns[power.id] = now + cd
	if power.ability.ops[1].op ~= "echo" then rt.lastAbility = power.id end
	rt.lastFamily = power.family
	Data.stat(player, "abilities")
	ctx.PowerService.addMastery(player, power.id, 4)
	ctx.QuestService.signal(player, "ability", { id = power.id, family = power.family })
	ctx.ValidationService.pushDim(x.dim, "AbilityFx", x.fx)
	return { ok = true, cooldown = cd, style = x.fx.style }
end
function A.init(c: any)
	ctx, Data = c, c.PlayerDataService
	c.ValidationService.on("UseAbility", A.use)
end
return A
