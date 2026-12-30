--!strict
-- One formula for rifle stats, shared by the server (truth) and the client (display and prediction).
local Shared = script.Parent.Parent
local Weapons = require(Shared.Data.WeaponDatabase)
local Upgrades = require(Shared.Data.UpgradeDatabase)
local Powers = require(Shared.Data.Powers)
local Items = require(Shared.Data.ShopDatabase)

local WeaponStats = {}

function WeaponStats.sockets(weaponId: string, w: any?): number
	local lvl = w and w.up and w.up.socket or 0
	return Weapons.byId[weaponId].sockets + (lvl >= 3 and 1 or 0) + (lvl >= 5 and 1 or 0)
end

-- w = { up = {track=level}, path = id?, tier = n }, socketed = { powerId }, relics = { itemId }, buffs = { {stat, mul} }
function WeaponStats.compute(weaponId: string, w: any?, socketed: { any }?, relics: { string }?, buffs: { any }?): any
	local g = Weapons.byId[weaponId] or Weapons.list[1]
	local up = w and w.up or {}
	local s: any = {
		id = g.id,
		mode = g.mode,
		range = g.range,
		energy = g.energy,
		interval = g.interval,
		cap = g.cap,
		recharge = g.recharge,
		stab = g.stab,
		handling = g.handling,
		zoom = g.zoom[#g.zoom],
		zooms = g.zoom,
		radius = 1,
		crit = 1,
		speed = 1,
		bounty = 0,
		calm = 0,
		luck = 0,
		cooldown = 0,
		income = 0,
		passive = g.passive,
		perfect = 0,
		socketPow = 0,
		sight = false,
		tune = false,
		pierce = g.passive.id == "pierce",
		chain = 0,
		double = 0,
		redirect = 0,
		chill = 0,
		still = false,
		reveal = false,
		slowhit = 0,
		chain5 = false,
	}
	for id, lvl in up do
		local t = Upgrades.byId[id]
		if t and t.stat ~= "sockets" then
			if t.stat == "cap" then
				s.cap += lvl
			elseif t.stat == "stab" then
				s.stab += t.per * lvl
			elseif t.stat == "zoom" then
				s.zoom *= 1 + t.per * lvl
			else
				s[t.stat] *= 1 + t.per * lvl
			end
		end
	end
	if w and w.path and Upgrades.pathById[w.path] then
		for i = 1, w.tier or 0 do
			local tier = Upgrades.pathById[w.path].tiers[i]
			for _, pair in { { tier.stat, tier.add }, { tier.stat2, tier.add2 } } do
				local stat, add = pair[1], pair[2]
				if stat == "range" then
					s.range *= 1 + add
				elseif stat == "still" or stat == "chain5" then
					s[stat] = true
				elseif stat then
					s[stat] += add
				end
			end
		end
	end
	local families: { [string]: boolean }, nf = {}, 0
	for _, id in socketed or {} do
		local p = Powers.byId[id]
		if p then
			local k, a = p.socket.kind, p.socket.amount * (1 + s.socketPow)
			if k == "energy" or k == "range" or k == "recharge" then
				s[k] *= 1 + a
			elseif k == "stability" then
				s.stab += a
			elseif k == "handling" then
				s.handling += a
			elseif k == "capacity" then
				s.cap += math.floor(a + 0.5)
			elseif k == "zoom" then
				s.zoom *= 1.25
			elseif k == "tune" or k == "pierce" or k == "still" or k == "reveal" then
				s[k] = true
			elseif k == "adaptive" then
				s.energy *= 1 + a * 0.5
				s.range *= 1 + a * 0.4
				s.recharge *= 1 + a * 0.5
			else
				s[k] += a
			end
			if not families[p.family] then
				families[p.family] = true
				nf += 1
			end
		end
	end
	if g.passive.id == "resonate" then
		s.energy *= 1 + g.passive.amount * nf
	end
	if g.passive.id == "quiet" then
		s.calm += 1
	end
	if g.passive.id == "sight" then s.sight = true end
	for _, id in relics or {} do
		local r = Items.byId[id]
		if r and r.kind == "artifact" then
			local k, a = r.stat, r.amount
			if k == "energy" or k == "range" or k == "recharge" then
				s[k] *= 1 + a
			elseif k == "sight" then
				s.sight = true
			elseif s[k] ~= nil then
				s[k] += a
			end
		end
	end
	for _, b in buffs or {} do
		if b.stat == "stability" then
			s.stab += b.mul - 1
		elseif type(s[b.stat]) == "number" then
			s[b.stat] *= b.mul
		end
	end
	s.stab = math.clamp(s.stab, 0, 1)
	s.handling = math.clamp(s.handling, 0.2, 1)
	return s
end

function WeaponStats.falloff(range: number, dist: number): number
	if dist <= range then return 1 end
	return math.max(0, 1 - (dist - range) / (range * 0.6) * 0.6) * (dist > range * 1.6 and 0 or 1)
end
return WeaponStats
