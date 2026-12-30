--!strict
--[[ Resonance Arena. Every power owns three moves (strike / special / ultimate) described as arch + status.
	Numbers come from here so that a Common and an Origin differ in STYLE far more than in strength:
	rarity adds at most 12%, mastery at most 5%. ]]
local Shared = script.Parent.Parent
local Powers = require(Shared.Data.Powers)
local Rarity = require(Shared.Config.Rarity)

local C = {}
C.MaxResolve = 500
C.RoundSeconds = 180
C.Intermission = 15
C.UltNeed = 220 -- energy to charge an ultimate, earned by dealing/receiving

-- dmg per hit; range; radius; speed for projectiles; count
C.arch = {
	bolt = { dmg = 46, range = 130, speed = 150, radius = 4, text = "Fires a fast projectile" },
	volley = { dmg = 22, range = 110, speed = 140, radius = 3.6, count = 3, text = "Fires three quick projectiles" },
	beam = { dmg = 58, range = 120, radius = 3.5, text = "Pierces everything in a line" },
	cone = { dmg = 52, range = 42, angle = 0.6, text = "Sweeps the area in front" },
	nova = { dmg = 54, range = 0, radius = 26, text = "Bursts outward around you" },
	blast = { dmg = 80, range = 95, radius = 18, delay = 0.7, text = "Strikes an area after a short warning" },
	field = { dmg = 14, range = 70, radius = 20, ticks = 6, tick = 0.6, text = "Creates a lasting zone" },
	trap = { dmg = 50, range = 12, radius = 9, life = 14, text = "Leaves a hidden trap" },
	mark = { dmg = 74, range = 90, radius = 8, delay = 1.4, text = "Marks a rival, then echoes" },
	pull = { dmg = 34, range = 80, radius = 24, text = "Drags rivals to one point" },
	dash = { dmg = 44, range = 34, radius = 7, text = "Rushes through rivals" },
	leap = { dmg = 48, range = 40, radius = 14, text = "Leaps and slams down" },
	blink = { dmg = 0, range = 46, text = "Teleports forward" },
	shield = { dmg = 0, amount = 130, dur = 6, text = "Absorbs incoming energy" },
	heal = { dmg = 0, amount = 95, text = "Restores your resolve" },
	wall = { dmg = 0, dur = 7, range = 26, text = "Raises a wall that blocks shots" },
	summon = { dmg = 15, range = 70, ticks = 7, tick = 0.8, radius = 40, text = "Calls orbiting helpers" },
}
-- duration in seconds
C.status = {
	none = { dur = 0, text = "" },
	freeze = { dur = 1.6, text = "freezes", hard = true },
	slow = { dur = 3, text = "slows" },
	root = { dur = 1.8, text = "roots", hard = true },
	lift = { dur = 1.3, text = "lifts", hard = true },
	burn = { dur = 4, dps = 9, text = "burns" },
	silence = { dur = 2.4, text = "silences" },
	blind = { dur = 2.4, text = "dims the sight of" },
	reverse = { dur = 2.2, text = "reverses the controls of" },
	weaken = { dur = 5, text = "weakens" },
	push = { dur = 0, force = 85, text = "pushes" },
	pull = { dur = 0, force = -70, text = "pulls" },
	drain = { dur = 0, steal = 0.5, text = "drains" },
	haste = { dur = 4, self = true, text = "speeds you up" },
}
local SLOT = { { cd = 1.1, mul = 1 }, { cd = 8, mul = 1.25 }, { cd = 14, mul = 2.1, ult = true } }

function C.move(powerId: string, slot: number, masteryLevel: number?): any
	local p = Powers.byId[powerId]
	local m = p.combat[slot]
	local a, s = C.arch[m.arch], C.status[m.status]
	local tune = SLOT[slot]
	local rarity = 1 + (Rarity.byId[p.rarity].order - 1) * 0.0133
	local mast = (masteryLevel or 0) >= 7 and 1.05 or 1
	local mul = tune.mul * rarity * mast
	local strike = slot == 1
	return {
		name = m.name,
		archId = m.arch,
		statusId = m.status,
		arch = a,
		status = s,
		slot = slot,
		ult = tune.ult == true,
		damage = a.dmg * mul,
		amount = (a.amount or 0) * mul,
		cooldown = tune.cd * (strike and a.dmg == 0 and 6 or 1),
		statusDur = s.dur * (strike and 0.55 or slot == 3 and 1.35 or 1),
		radius = (a.radius or 0) * (slot == 3 and 1.3 or 1),
		text = a.text .. (m.status ~= "none" and (" and " .. s.text .. (s.self and "" or " rivals")) or "") .. ".",
	}
end
return C
