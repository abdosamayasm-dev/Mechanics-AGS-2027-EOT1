--!nonstrict
--[[ Fifteen capture rifles. No rifle is simply "the previous one but bigger": each trades something.
	range    studs at full energy (falls to 40% at 1.6x range)
	energy   capture energy per hit     interval seconds between shots
	cap      shots per cell             recharge shots restored per second
	stab     0..1 scope steadiness      zoom     zoom steps (x)
	sockets  base power sockets         handling 0..1 scope-in speed
	mode     bolt | burst | charge | seeker | beam | lob
	passive  { id, amount, text } ]]
local list: { any } = {}
local byId: { [string]: any } = {}
local function G(id, name, price, shards, need, mode, range, energy, interval, cap, recharge, stab, zoom, sockets, handling, passive, c1, c2, desc)
	local w = { id = id, name = name, price = price, shards = shards, need = need, mode = mode, range = range, energy = energy,
		interval = interval, cap = cap, recharge = recharge, stab = stab, zoom = zoom, sockets = sockets, handling = handling,
		passive = { id = passive[1], amount = passive[2], text = passive[3] },
		c1 = Color3.fromHex(c1), c2 = Color3.fromHex(c2), desc = desc, order = #list + 1 }
	table.insert(list, w); byId[id] = w
end
--  id              name               price sh need mode     rng  en  int  cap rech stab zoom          sk hand
G("SparkScout", "Spark Scout", 0, 0, 0, "bolt", 170, 22, 0.70, 6, 1.1, 0.55, { 2, 4 }, 1, 0.75,
	{ "refund", 0.5, "Capturing a power refunds half a cell." }, "E9EEF7", "4FD8E8", "Mido's old rifle. Friendly, forgiving, faintly warm.")
G("BreezeHunter", "Breeze Hunter", 350, 0, 2, "bolt", 150, 24, 0.50, 8, 1.4, 0.50, { 2, 3 }, 1, 0.95,
	{ "mobile", 0.25, "Move 25% faster with the scope up." }, "D8F5E4", "7FE0A8", "Light enough to hunt while walking.")
G("PrismRifle", "Prism Rifle", 1200, 0, 5, "bolt", 210, 38, 0.95, 5, 0.9, 0.62, { 2, 4, 6 }, 1, 0.6,
	{ "prism", 0.5, "Redirected shots deal 50% more energy." }, "F4E9FF", "C39BFF", "Everything it hits, it hits in seven colours.")
G("PulseRanger", "Pulse Ranger", 2600, 5, 8, "burst", 160, 15, 0.62, 10, 1.3, 0.42, { 2, 3 }, 2, 0.85,
	{ "rhythm", 0.35, "Three-pulse bursts. +35% on rhythm windows." }, "3A4468", "FF9E5E", "Speaks in threes.")
G("CrystalWhisper", "Crystal Whisper", 4800, 10, 11, "bolt", 260, 62, 1.35, 4, 0.7, 0.78, { 3, 6, 9 }, 2, 0.45,
	{ "quiet", 1, "Shots never startle sound-sensitive powers." }, "CFF4FF", "8ECBFF", "You will not hear it either.")
G("GravityLance", "Gravity Lance", 8500, 18, 14, "charge", 230, 95, 1.6, 4, 0.7, 0.6, { 2, 5 }, 2, 0.4,
	{ "pull", 0.35, "Charged hits drag the target toward you and slow it 35%." }, "3B2A73", "A98BFF", "Hold. Lean. Release.")
G("EchoBreaker", "Echo Breaker", 13000, 26, 17, "bolt", 220, 52, 0.95, 6, 1.0, 0.6, { 2, 4, 6 }, 2, 0.6,
	{ "third", 1, "Every third hit in a row lands twice." }, "1F3B46", "8CF0D2", "Says it again, louder.")
G("AstralNeedle", "Astral Needle", 21000, 40, 20, "bolt", 380, 105, 1.9, 3, 0.55, 0.9, { 4, 8, 12 }, 2, 0.3,
	{ "far", 0.5, "Up to +50% energy at long distance." }, "FFFFFF", "9FB6FF", "For the ones that think they are safe over there.")
G("RiftCatcher", "Rift Catcher", 34000, 40, 23, "seeker", 190, 46, 0.8, 7, 1.1, 0.5, { 2, 4 }, 3, 0.8,
	{ "blink", 0.4, "Bolts bend toward targets. +40% against blinking powers." }, "2B2D52", "7C9BFF", "Aims a little for you. Do not let it get smug.")
G("HorizonSplitter", "Horizon Splitter", 60000, 55, 27, "beam", 300, 58, 1.0, 6, 0.9, 0.66, { 3, 6, 9 }, 2, 0.5,
	{ "pierce", 1, "The beam passes through every power in line." }, "FFE2C4", "FF7A5C", "Two halves of the sky, one trigger.")
G("PhantomLens", "Phantom Lens", 110000, 75, 31, "bolt", 270, 84, 1.15, 5, 0.9, 0.74, { 3, 6, 9 }, 3, 0.6,
	{ "sight", 1, "Hidden powers and decoys are obvious through the scope." }, "20263F", "F6B6FF", "It was always there. Now you are too.")
G("ChronoPiercer", "Chrono Piercer", 200000, 100, 35, "bolt", 260, 80, 0.85, 7, 1.2, 0.7, { 2, 5, 8 }, 3, 0.7,
	{ "slow", 0.35, "Hits slow the target's time by 35% for 3s." }, "5A3A1E", "FFC98A", "The shot lands slightly before you decide to take it.")
G("NovaHarvester", "Nova Harvester", 360000, 135, 39, "lob", 210, 118, 1.5, 5, 0.8, 0.5, { 2, 4 }, 3, 0.55,
	{ "splash", 0.6, "Bursts on impact: nearby powers take 60%." }, "FFF1C9", "FFB93B", "Bring a bigger sanctuary.")
G("DimensionWeaver", "Dimension Weaver", 650000, 190, 44, "charge", 320, 210, 1.8, 4, 0.8, 0.72, { 3, 6, 10 }, 4, 0.5,
	{ "phase", 1, "Ignores walls, phases and frequencies when fully charged." }, "171B33", "3BE8FF", "Knits a small hole and reaches through.")
G("OriginResonator", "Origin Resonator", 1200000, 300, 52, "bolt", 340, 150, 1.0, 7, 1.1, 0.85, { 3, 6, 10, 14 }, 5, 0.65,
	{ "resonate", 0.12, "+12% energy for each different family socketed." }, "FFF9EC", "FFD166", "A piece of the Engine that would rather travel.")
return { list = list, byId = byId }
