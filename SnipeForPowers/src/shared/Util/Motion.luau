--!strict
--[[
	Deterministic movement. A living power is never replicated frame by frame: the server sends its seed once and
	everyone (server hit validation included) evaluates the same function of server time.

	Entity = { uid, power, variant, origin, radius, height, t0, seed, speed, life, mods }
	Mod    = { mod, t0, t1, pow, point, r }
]]
local Motion = {}
local V3 = Vector3.new
local sin, cos, floor, abs = math.sin, math.cos, math.floor, math.abs
local TAU = math.pi * 2

local function hash(seed: number, i: number): number
	local x = sin(seed * 12.9898 + i * 78.233) * 43758.5453
	return x - floor(x)
end
Motion.hash = hash
local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function waypoint(seed: number, i: number, R: number, H: number): Vector3
	local a, r = hash(seed, i) * TAU, math.sqrt(hash(seed, i + 0.37)) * R
	return V3(cos(a) * r, (hash(seed, i + 0.71) - 0.3) * H, sin(a) * r)
end

-- Each behaviour: (localTime, seed, R, H) -> offset from the zone centre.
local B: { [string]: (number, number, number, number) -> Vector3 } = {}
function B.hover(t, s, R, H)
	local p = waypoint(s, 1, R, H)
	return p + V3(sin(t * 0.5) * 5, sin(t * 1.1) * 2.5, cos(t * 0.4) * 5)
end
function B.drift(t, s, R, H)
	local a = s % 7
	return V3(sin(t * 0.21 + a) * R * 0.8 + sin(t * 0.53) * 6, sin(t * 0.37 + a * 2) * H * 0.4, cos(t * 0.17 + a * 1.7) * R * 0.8)
end
function B.orbit(t, s, R, H)
	local r = R * (0.35 + hash(s, 3) * 0.5)
	local a = t * (0.32 + hash(s, 4) * 0.15) + s
	return V3(cos(a) * r, sin(a * 2) * H * 0.2, sin(a) * r)
end
function B.eight(t, s, R, H)
	local a = t * 0.42 + s
	return V3(sin(a) * R * 0.85, sin(a * 1.5) * H * 0.3, sin(a * 2) * R * 0.42)
end
function B.spiral(t, s, R, H)
	local a = t * 0.6 + s
	local k = 0.5 + 0.5 * sin(t * 0.19 + s)
	return V3(cos(a) * R * (0.15 + 0.75 * k), (k - 0.5) * H, sin(a) * R * (0.15 + 0.75 * k))
end
function B.rise(t, s, R, H)
	local cycle = (t * 0.13 + hash(s, 2)) % 1
	local p = waypoint(s, 1 + floor(t * 0.13 + hash(s, 2)), R, 0)
	return V3(p.X + sin(t * 0.8) * 3, (cycle - 0.45) * H * 1.3, p.Z + cos(t * 0.7) * 3)
end
function B.pendulum(t, s, R, H)
	local a = sin(t * 0.95) * 1.15
	local dir = hash(s, 1) * TAU
	local x = sin(a) * R * 0.75
	return V3(cos(dir) * x, H * 0.45 - cos(a) * H * 0.6, sin(dir) * x)
end
function B.swim(t, s, R, H)
	local a = t * 0.3 + s
	return V3(sin(a) * R * 0.9, sin(t * 0.8 + s) * H * 0.25 + sin(a * 0.7) * H * 0.2, cos(a * 1.31) * R * 0.75)
end
function B.comet(t, s, R, H)
	local a = t * 0.36 + s
	local e = a + 0.55 * sin(a)
	local rot = hash(s, 6) * TAU
	local x, z = cos(e) * R * 1.15, sin(e) * R * 0.45
	return V3(x * cos(rot) - z * sin(rot), sin(a * 2) * H * 0.35, x * sin(rot) + z * cos(rot))
end
function B.tide(t, s, R, H)
	local k = sin(t * 0.24 + s)
	return V3(cos(t * 0.12 + s) * R * 0.6, k * H * 0.6, sin(t * 0.12 + s) * R * 0.6)
end
local function legs(t: number, s: number, R: number, H: number, move: number, rest: number, arc: number): Vector3
	local n = floor(t / (move + rest))
	local f = smooth((t % (move + rest)) / move)
	local a, b = waypoint(s, n, R, H * 0.6), waypoint(s, n + 1, R, H * 0.6)
	return a:Lerp(b, f) + V3(0, sin(f * math.pi) * arc, 0)
end
function B.hop(t, s, R, H)
	local p = legs(t, s, R * 0.8, 0, 1.1, 0.9, 9)
	return V3(p.X, p.Y - H * 0.25, p.Z)
end
function B.dash(t, s, R, H) return legs(t, s, R, H, 0.9, 1.7, 0) + V3(0, sin(t * 3) * 0.8, 0) end
function B.zigzag(t, s, R, H) return legs(t, s, R * 0.85, H, 1.25, 0.15, 0) end
function B.stutter(t, s, R, H)
	local q = floor(t * 1.6) / 1.6
	local f = smooth((t - q) * 1.6 / 0.45)
	return B.orbit(q - 0.625, s, R, H):Lerp(B.orbit(q, s, R, H), f)
end
function B.blink(t, s, R, H) return waypoint(s, floor(t / 2.8), R, H) + V3(0, sin(t * 2) * 1.2, 0) end
function B.burrow(t, s, R, H)
	local n = floor(t / 7)
	local f = (t % 7) / 7
	local p = waypoint(s, n, R * 0.8, 0)
	local up = smooth(f / 0.15) * smooth((1 - f) / 0.15)
	return V3(p.X, -H * 0.5 - 7 + up * 14, p.Z)
end
Motion.behaviors = B

local TIME = { slow = true, stop = true, rewind = true }

function Motion.localTime(e: any, t: number): number
	local mods = e.mods
	local lt = t - e.t0
	if #mods == 0 then return lt * e.speed end
	local cuts = { e.t0, t }
	local any_ = false
	for _, m in mods do
		if TIME[m.mod] and m.t0 < t then
			any_ = true
			table.insert(cuts, math.max(m.t0, e.t0))
			if m.t1 < t then table.insert(cuts, m.t1) end
		end
	end
	if not any_ then return lt * e.speed end
	table.sort(cuts)
	local total = 0
	for i = 1, #cuts - 1 do
		local a, b = cuts[i], cuts[i + 1]
		if b > a then
			local mid, rate = (a + b) / 2, 1
			for _, m in mods do
				if TIME[m.mod] and m.t0 <= mid and mid < m.t1 then
					if m.mod == "slow" then
						rate *= 1 - m.pow
					elseif m.mod == "stop" then
						rate = 0
					elseif rate ~= 0 then
						rate = -1.4
					end
				end
			end
			total += (b - a) * rate
		end
	end
	return total * e.speed
end

function Motion.has(e: any, mod: string, t: number): any?
	for _, m in e.mods do
		if m.mod == mod and m.t0 <= t and t < m.t1 then return m end
	end
	return nil
end

local function envelope(m: any, t: number): number return smooth((t - m.t0) / 0.7) * smooth((m.t1 - t) / 0.7) end

-- decoy: nil or 0 = the real one, 1..n = an illusion
function Motion.position(e: any, t: number, decoy: number?): Vector3
	local lt = Motion.localTime(e, t)
	local seed = e.seed + (decoy or 0) * 17.31
	local pos = e.origin + (B[e.behavior] or B.hover)(lt, seed, e.radius, e.height)
	for i, m in e.mods do
		if m.t0 <= t and t < m.t1 then
			local w = envelope(m, t)
			local k = m.mod
			if k == "lift" then
				pos += V3(0, m.pow * w, 0)
			elseif k == "pull" then
				local j = V3(sin(seed) * 6, cos(seed * 2) * 3 + 4, cos(seed) * 6)
				pos = pos:Lerp(m.point + j, math.min(0.9, m.pow * 0.9) * w)
			elseif k == "orbit" or k == "anchor" then
				local a = t * (k == "orbit" and 0.9 or 0.6) + seed + i
				pos = pos:Lerp(m.point + V3(cos(a) * m.pow, 5 + sin(a * 2) * 2, sin(a) * m.pow), w)
			end
		end
	end
	return pos
end

function Motion.radius(e: any): number return e.size end

function Motion.weakPoint(e: any, t: number, which: number?): Vector3
	local p = Motion.position(e, t)
	local a = t * 1.3 + e.seed + (which == 2 and math.pi or 0)
	local r = e.size * 0.95
	return p + V3(cos(a) * r, sin(a * 0.7) * r * 0.5, sin(a) * r)
end

-- true when a cyclic window (shield, rhythm, phase) is open
function Motion.window(e: any, rule: any, t: number): (boolean, number)
	if Motion.has(e, "open", t) then return true, 1 end
	local f = (t + e.seed) % rule.period
	return f < rule.open, f / rule.period
end

function Motion.build(
	uid: string,
	power: any,
	rarity: any,
	variant: string?,
	origin: Vector3,
	radius: number,
	height: number,
	t0: number,
	seed: number,
	life: number,
	opts: any?
): any
	opts = opts or {}
	return {
		uid = uid,
		power = power.id,
		variant = variant,
		origin = origin,
		radius = radius,
		height = height,
		t0 = t0,
		seed = seed,
		behavior = (opts :: any).behavior or power.behavior,
		capture = (opts :: any).capture or power.capture,
		speed = 0.85 + rarity.order * 0.045 + (variant == "Ancient" and -0.3 or 0),
		life = life,
		size = 2.7 * rarity.scale * (variant == "Ancient" and 1.25 or 1),
		mods = {},
		freq = 1 + floor(hash(seed, 9) * 3),
		dim = (opts :: any).dim,
		zone = (opts :: any).zone,
	}
end
return Motion
