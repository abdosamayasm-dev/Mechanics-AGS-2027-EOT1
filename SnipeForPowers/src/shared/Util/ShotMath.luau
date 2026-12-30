--!strict
--[[ Decides what a shot does to one entity at one moment. The server's answer is the only one that counts; the client
	runs the same code purely to draw instant feedback. ]]
local Shared = script.Parent.Parent
local Motion = require(script.Parent.Motion)
local Rules = require(Shared.Config.CaptureRules)
local WeaponStats = require(script.Parent.WeaponStats)

local ShotMath = {}

-- distance along the ray to the closest approach, and the miss distance
function ShotMath.approach(origin: Vector3, dir: Vector3, p: Vector3): (number, number)
	local v = p - origin
	local along = v:Dot(dir)
	return along, (v - dir * along).Magnitude
end

--[[ ctx = { stats, freq, steady (s), charge 0..1, redirected, pierce, scoped, tuned, coopRecent } 
	returns nil when nothing is touched, else { dist, part, mult, reason, crit, decoy } ]]
function ShotMath.evaluate(e: any, t: number, origin: Vector3, dir: Vector3, ctx: any): any?
	local stats = ctx.stats
	local flat = Motion.has(e, "flat", t)
	local radius = e.size * stats.radius * (stats.mode == "seeker" and 1.7 or 1) * (flat and 1 + flat.pow or 1)
	local rule = Rules[e.capture] or Rules.body
	local maxDist = stats.range * 1.6
	local best: any = nil

	local ghost = Motion.has(e, "ghost", t)
	if ghost then
		local a, m = ShotMath.approach(origin, dir, ghost.point)
		if a > 0 and a < maxDist and m <= radius * 1.2 then best = { dist = a, part = "ghost", mult = ghost.pow } end
	end
	local pos = Motion.position(e, t)
	local along, miss = ShotMath.approach(origin, dir, pos)
	if e.capture == "illusion" then
		for k = 1, Rules.illusion.decoys do
			local a, m = ShotMath.approach(origin, dir, Motion.position(e, t, k))
			if a > 0 and a < maxDist and m <= radius and (not best or a < best.dist) then
				best = { dist = a, part = "decoy", mult = 0, decoy = k, reason = "Just a reflection" }
			end
		end
	end
	if along > 0 and along < maxDist and miss <= radius and (not best or best.part == "decoy" and along < best.dist + 4) then
		best = { dist = along, part = "body", mult = 1 }
		local function core(which: number): boolean
			local a, m = ShotMath.approach(origin, dir, Motion.weakPoint(e, t, which))
			return a > 0 and m <= e.size * 0.5
		end
		local c = e.capture
		local exposed = flat ~= nil
		if c == "weakpoint" then
			if exposed or core(1) then
				best.mult = rule.crit * stats.crit
				best.part = "weak"
				best.crit = true
			else
				best.mult = rule.body
			end
		elseif c == "shield" and not ctx.pierce then
			if not Motion.window(e, rule, t) then
				best.mult = 0
				best.reason = "Shell closed"
			end
		elseif c == "phase" and not ctx.pierce then
			if not ctx.phaseHeld and not Motion.window(e, rule, t) then
				best.mult = 0
				best.reason = "Out of phase"
			end
		elseif c == "rhythm" then
			if Motion.window(e, rule, t) then
				best.mult = rule.crit * (stats.passive.id == "rhythm" and 1 + stats.passive.amount or 1)
				best.crit = true
			else
				best.mult = rule.closed
				best.reason = "Off beat"
			end
		elseif c == "frequency" and not (ctx.tuned or stats.tune or ctx.pierce) then
			if ctx.freq ~= e.freq then
				best.mult = rule.mismatch
				best.reason = "Wrong frequency"
			end
		elseif c == "charge" then
			if (ctx.charge or 0) < 0.8 and (ctx.steady or 0) < 1 then
				best.mult = rule.weak
				best.reason = "Hold steady"
			end
		elseif c == "mirror" and not (ctx.redirected or ctx.pierce) then
			best.mult = rule.direct
			best.reason = "Only by reflection"
		elseif c == "coop" and not ctx.coopRecent then
			local want = e.core or 1
			if core(want) then
				best.part = "core"
				best.mult = 1.4
				best.crit = true
			else
				best.mult = rule.solo * 0.5
				best.reason = "Hit the lit core"
			end
		elseif c == "body" or c == "quiet" or c == "glimmer" or c == "illusion" then
			if miss <= e.size * 0.35 then
				best.mult = 1.25 * (1 + (stats.crit - 1) * 0.5)
				best.crit = true
			end
		end
		if c == "coop" and ctx.coopRecent then best.mult = 2 end
	end
	if best and best.mult > 0 then
		local fall = WeaponStats.falloff(stats.range, best.dist)
		best.mult *= fall
		local p = stats.passive
		if p.id == "far" then
			best.mult *= 1 + p.amount * math.clamp(best.dist / stats.range, 0, 1)
		end
		if p.id == "blink" and e.behavior == "blink" then
			best.mult *= 1 + p.amount
		end
		if ctx.redirected then
			best.mult *= 1.25 + (p.id == "prism" and p.amount or 0) + stats.redirect * 0.5
		end
		if stats.perfect > 0 and (ctx.steady or 0) >= 1 then
			best.mult *= 1 + stats.perfect
		end
		if stats.mode == "charge" then
			best.mult *= 0.35 + 0.65 * math.clamp(ctx.charge or 0, 0, 1)
		end
	end
	return best
end
return ShotMath
