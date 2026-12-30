--!strict
-- Where every shootable point of a great entity is, and whether it is open. Shared so client and server agree.
local M = {}
local sin, cos, floor = math.sin, math.cos, math.floor
function M.nodeCount(def: any, phase: number): number return def.phases[phase].nodes end
function M.beat(def: any, phase: number): number return 2.4 / (def.phases[phase].speed or 1) end
function M.position(def: any, center: Vector3, i: number, phase: number, t: number): Vector3
	local n, s = def.phases[phase].nodes, def.scale
	if def.id == "ClockEater" then
		local a = i / n * math.pi * 2 + t * 0.12
		return center + Vector3.new(cos(a) * 34, sin(a) * 34, sin(t * 0.7 + i) * 4)
	elseif def.id == "MirrorKing" then
		local slot = i + floor(t / (4.5 / (def.phases[phase].speed or 1)))
		local a = (slot % n) / n * math.pi * 1.1 - math.pi * 0.55
		return center + Vector3.new(sin(a) * 58, sin(t * 0.8 + i * 1.7) * 6, cos(a) * 14)
	elseif def.id == "SleepingLeviathan" then
		local u = t * 0.16 - i * 0.26
		return center + Vector3.new(sin(u) * 92, sin(u * 2.3) * 14, cos(u) * 34)
	end
	local a = i / n * math.pi * 2 + t * (0.2 + 0.08 * (i % 3))
	local r = 26 + 14 * sin(t * 0.3 + i * 2.1)
	return center + Vector3.new(cos(a) * r * s, sin(a * 2 + i) * 18, sin(a) * r * 0.5)
end
-- which nodes accept energy right now; `seq` is the server's sequence pointer
function M.open(def: any, i: number, phase: number, t: number, seq: number): boolean
	local ph = def.phases[phase]
	local rule, n = ph.rule, ph.nodes
	if rule == "all" or rule == "adapt" then return true end
	if rule == "sequence" then return i == seq end
	if rule == "real" then return i == floor((sin(floor(t / 9) * 91.7) * 0.5 + 0.5) * n) % n + 1 end
	local k = floor(t / M.beat(def, phase)) % n + 1
	return i == k or phase >= 2 and i == (k + floor(n / 2) - 1) % n + 1
end
M.nodeRadius = 7
return M
