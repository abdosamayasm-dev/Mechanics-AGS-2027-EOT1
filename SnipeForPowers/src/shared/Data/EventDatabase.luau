--!nonstrict
-- World events. `spawn` biases the entity pool while active; `goal` is a shared server objective.
local function E(id, name, icon, hex, dims, text, goal, spawn, extra)
	return {
		id = id,
		name = name,
		icon = icon,
		color = Color3.fromHex(hex),
		dims = dims,
		text = text,
		goal = goal,
		spawn = spawn,
		extra = extra or {},
	}
end
local list = {
	E(
		"DimensionStorm",
		"Dimension Storm",
		"⌬",
		"7C9BFF",
		{ "Meadows", "Forest", "Coast", "Canyon" },
		"Openings everywhere. Rift powers are pouring out.",
		{ kind = "capture", per = 5 },
		{ families = { "Rift", "Fold" }, luck = 1.6, count = 5 }
	),
	E(
		"GravityFailure",
		"Gravity Failure",
		"⇅",
		"A98BFF",
		{ "Meadows", "Forest", "Canyon" },
		"Down is optional for a while. Jump high, aim higher.",
		{ kind = "capture", per = 5 },
		{ families = { "Gravity" }, luck = 1.4, count = 4 },
		{ gravity = 45, lift = true }
	),
	E(
		"GreatEclipse",
		"The Great Eclipse",
		"◐",
		"FFB93B",
		{ "Meadows", "Canyon", "Ocean" },
		"Light-lovers panic. Shadows get brave.",
		{ kind = "capture", per = 5 },
		{ families = { "Radiant", "Echo" }, luck = 1.7, count = 5 },
		{ clock = 0 }
	),
	E(
		"MirrorInvasion",
		"Mirror Invasion",
		"◈",
		"9FE8FF",
		{ "Meadows", "Coast", "City" },
		"Half of what you see is a reflection. Hit the real ones.",
		{ kind = "real", per = 5 },
		{ families = { "Mirror" }, luck = 1.5, count = 4, capture = "illusion" }
	),
	E(
		"DreamRain",
		"Dream Rain",
		"☁",
		"F6B6FF",
		{ "Meadows", "Forest", "Ocean" },
		"Fragments are falling. Walk through them before they fade.",
		{ kind = "fragment", per = 12 },
		{ families = { "Dream", "Bloom" }, luck = 1.5, count = 3 },
		{ fragments = true }
	),
	E(
		"TimeFracture",
		"Time Fracture",
		"⏳",
		"FFC98A",
		{ "Meadows", "Canyon", "City" },
		"Seconds arrive in the wrong order. Chrono powers are loose.",
		{ kind = "capture", per = 5 },
		{ families = { "Chrono", "Clockwork" }, luck = 1.6, count = 5, behavior = "stutter" }
	),
	E(
		"WanderingIsland",
		"The Wandering Island",
		"⛰",
		"9BE870",
		{ "Nexus" },
		"An island has drifted beside the Nexus. Light its three lamps.",
		{ kind = "lamp", per = 3, fixed = true },
		{ families = {}, luck = 1, count = 0 },
		{ island = true }
	),
	E(
		"OriginAwakening",
		"Origin Awakening",
		"◎",
		"FFF3C4",
		{ "Nexus" },
		"The Engine is waking. Send it energy, everyone together.",
		{ kind = "engine", per = 40 },
		{ families = {}, luck = 1, count = 0 },
		{ engine = true }
	),
}
local byId: { [string]: any } = {}
for _, e in list do
	byId[e.id] = e
end
return { list = list, byId = byId }
