--!nonstrict
-- Workshop tracks (0..5 each) + three exclusive paths (0..3). Switching path refunds 100% of shards and costs credits only.
local function T(id, name, stat, per, icon, desc) return { id = id, name = name, stat = stat, per = per, icon = icon, desc = desc, max = 5 } end
local tracks = {
	T("scope", "Scope", "zoom", 0.12, "◎", "Sharper zoom and a wider clear lens."),
	T("core", "Energy Core", "energy", 0.10, "✦", "More capture energy per hit."),
	T("stability", "Stabilizer", "stab", 0.08, "≡", "Less sway, less recoil."),
	T("range", "Barrel Coil", "range", 0.08, "→", "Full energy at longer distance."),
	T("recharge", "Recharge", "recharge", 0.12, "↻", "The cell refills faster."),
	T("cell", "Cell Capacity", "cap", 1, "▮", "One more shot per level."),
	T("socket", "Power Socket", "sockets", 0.4, "⬡", "Opens a socket at levels 3 and 5."),
}
local paths = {
	{
		id = "precision",
		name = "Precision",
		icon = "◎",
		color = Color3.fromHex("7FD9FF"),
		desc = "Accuracy, weak points and distance.",
		tiers = {
			{ text = "+20% weak point energy", stat = "crit", add = 0.2 },
			{ text = "+15% range, +10% stability", stat = "range", add = 0.15, stat2 = "stab", add2 = 0.1 },
			{ text = "Perfect shots (steady 1s) deal +35%", stat = "perfect", add = 0.35 },
		},
	},
	{
		id = "resonance",
		name = "Resonance",
		icon = "≋",
		color = Color3.fromHex("C39BFF"),
		desc = "Socketed powers do more, stranger things.",
		tiers = {
			{ text = "+25% socket strength", stat = "socketPow", add = 0.25 },
			{ text = "Ability cooldowns 12% shorter", stat = "cooldown", add = 0.12 },
			{ text = "Every 5th shot chains to a second power", stat = "chain5", add = 1 },
		},
	},
	{
		id = "containment",
		name = "Containment",
		icon = "⬡",
		color = Color3.fromHex("FFC65C"),
		desc = "Hold difficult powers in place.",
		tiers = {
			{ text = "+20% hit radius", stat = "radius", add = 0.2 },
			{ text = "Hits stop recovery for 4s", stat = "still", add = 1 },
			{ text = "Hits slow targets by 25%", stat = "slowhit", add = 0.25 },
		},
	},
}
local function trackCost(weapon: any, level: number): (number, number)
	local base = 60 + (weapon.price :: number) * 0.09
	return math.floor(base * (1 + level * 0.9) / 5) * 5, level >= 2 and math.floor((level - 1) * (2 + weapon.order * 0.6)) or 0
end
local function pathCost(weapon: any, tier: number): (number, number)
	return math.floor((300 + weapon.price * 0.22) * tier / 10) * 10, tier * (4 + weapon.order * 2)
end
local byId: { [string]: any } = {}
for _, t in tracks do
	byId[t.id] = t
end
local pathById: { [string]: any } = {}
for _, p in paths do
	pathById[p.id] = p
end
return { tracks = tracks, byId = byId, paths = paths, pathById = pathById, trackCost = trackCost, pathCost = pathCost }
