--!nonstrict
--[[ Every non-weapon thing a player can buy. Shape: { id, name, desc, cost = {credits=,shards=,tokens=,eventTokens=}, kind, ... }
	Shops only reference items by id, so the server can price-check everything from one table. ]]
local items: { any } = {}
local byId: { [string]: any } = {}
local function I(kind, id, name, cost, desc, extra: any)
	local it = extra or {}
	it.kind, it.id, it.name, it.cost, it.desc = kind, id, name, cost, desc
	assert(not byId[id], "duplicate item " .. id)
	table.insert(items, it)
	byId[id] = it
end
local function hex(s: string) return Color3.fromHex(s) end

------------------------------------------------ decorations (The Decorator)
I("decor", "LanternTree", "Lantern Tree", { credits = 180 }, "Grows small warm lights.", { model = "lanternTree" })
I("decor", "MoonBench", "Crescent Bench", { credits = 120 }, "Seats two and a thought.", { model = "bench" })
I("decor", "StarPond", "Star Pond", { credits = 420 }, "The sky, but at your feet.", { model = "pond" })
I("decor", "CrystalCluster", "Crystal Cluster", { credits = 260 }, "Hums at breakfast.", { model = "crystals" })
I("decor", "WindChime", "Wind Chime Arch", { credits = 650 }, "Rings when a power passes under it.", { model = "arch" })
I("decor", "GearClock", "Garden Clock", { credits = 1400 }, "Right twice a day, beautiful always.", { model = "clock" })
I("decor", "PaperGarden", "Paper Garden", { credits = 900 }, "Never needs watering. Must not be watered.", { model = "paper" })
I("decor", "FloatingStones", "Floating Stones", { credits = 1100 }, "They were like that when you got here.", { model = "stones" })
I("decor", "Telescope", "Brass Telescope", { credits = 2400 }, "Points at the nearest dimension.", { model = "telescope" })
I("decor", "WeaponRack", "Rifle Rack", { credits = 1600 }, "Displays the rifle you are carrying.", { model = "rack" })
I("decor", "TrophyPlinth", "Trophy Plinth", { credits = 3200 }, "Shows your rarest discovery in gold.", { model = "trophy" })
I("decor", "MiniMeadow", "Miniature Meadow", { credits = 5200 }, "A whole ecosystem, ankle height.", { model = "minimeadow" })
I("decor", "MiniOcean", "Miniature Ocean", { credits = 14000 }, "Contains one very small whale.", { model = "miniocean" })
I("decor", "EngineShard", "Engine Shard", { credits = 60000, shards = 60 }, "Still trying to spin.", { model = "engineshard" })
I("decor", "EventTotem", "Storm Totem", { eventTokens = 60 }, "Crackles before weather.", { model = "totem", shop = "event" })
I("decor", "DreamBed", "Dreamer's Hammock", { eventTokens = 45 }, "The Sleeper recommends it.", { model = "hammock", shop = "event" })

------------------------------------------------ sanctuary themes
I(
	"theme",
	"ThemeDawn",
	"Dawn",
	{ credits = 0 },
	"Soft gold and long shadows.",
	{ c1 = hex("9FD18B"), c2 = hex("FFE3B3"), rock = hex("8C7F9E"), light = hex("FFE9C9") }
)
I(
	"theme",
	"ThemeTwilight",
	"Twilight",
	{ credits = 2500 },
	"Violet lawn, cyan lamps.",
	{ c1 = hex("7E6BC4"), c2 = hex("8CF0D2"), rock = hex("3B3560"), light = hex("C7B8FF") }
)
I(
	"theme",
	"ThemeSnowfall",
	"Snowfall",
	{ credits = 6000 },
	"Quiet, white, kind.",
	{ c1 = hex("EAF6FF"), c2 = hex("9FE3FF"), rock = hex("7F93B0"), light = hex("DDF3FF") }
)
I(
	"theme",
	"ThemeBrass",
	"Brassworks",
	{ credits = 15000 },
	"Warm metal, steady ticking.",
	{ c1 = hex("C79A5B"), c2 = hex("FFE2A8"), rock = hex("6B4A33"), light = hex("FFD9A0") }
)
I(
	"theme",
	"ThemeDeep",
	"Deep Water",
	{ credits = 32000 },
	"The lawn sways.",
	{ c1 = hex("2FA8A0"), c2 = hex("9FF3FF"), rock = hex("1F4A6B"), light = hex("9FE8FF") }
)
I(
	"theme",
	"ThemeOrigin",
	"Origin",
	{ credits = 150000, shards = 120 },
	"White stone, gold seams.",
	{ c1 = hex("F4EFE2"), c2 = hex("FFD166"), rock = hex("2B2D52"), light = hex("FFF3C4") }
)

------------------------------------------------ cosmetics (The Cosmetic Boutique) - all free-to-earn
local function skin(id, name, cost, a, b, desc, extra)
	local e = extra or {}
	e.c1 = hex(a)
	e.c2 = hex(b)
	I("skin", id, name, cost, desc, e)
end
skin("SkinCoral", "Coral Reef", { credits = 400 }, "FF8E72", "FFE3B3", "Sun-warmed.")
skin("SkinMint", "Mint Condition", { credits = 400 }, "B7F5C8", "2B5C4A", "Never been dropped.")
skin("SkinMidnight", "Midnight Ink", { credits = 1500 }, "171B33", "7C9BFF", "Deep blue with a cyan seam.")
skin("SkinPorcelain", "Porcelain", { credits = 3000 }, "FFFFFF", "2E7FBF", "Handle with style.")
skin("SkinOrchid", "Orchid", { credits = 6000 }, "C39BFF", "FF9EDB", "In season.")
skin("SkinBrass", "Old Brass", { credits = 12000 }, "B9804A", "FFE2A8", "Bolt's personal favourite.")
skin("SkinNebula", "Nebula", { credits = 30000 }, "2A1F5C", "FF7FA8", "A small piece of outside.")
skin("SkinAurora", "Aurora", { credits = 70000 }, "1F3B46", "9BE870", "Moves if you stare.")
skin("SkinStorm", "Stormglass", { eventTokens = 40 }, "3A4468", "FF6B4A", "Forged during a Dimension Storm.", { shop = "event" })
skin("SkinEclipse", "Eclipse", { eventTokens = 80 }, "0E0E18", "FFB93B", "Only made in the dark.", { shop = "event" })
local function trail(id, name, cost, a, b, desc, extra)
	local e = extra or {}
	e.c1 = hex(a)
	e.c2 = hex(b)
	I("trail", id, name, cost, desc, e)
end
trail("TrailSoft", "Soft Light", { credits = 300 }, "FFFFFF", "4FD8E8", "A clean cyan line.")
trail("TrailEmber", "Ember", { credits = 900 }, "FFB45C", "FF5C5C", "Warm and quick.")
trail("TrailRibbon", "Ribbon", { credits = 2500 }, "FF9EC4", "C39BFF", "Curls at the end.")
trail("TrailVerdant", "Verdant", { credits = 5000 }, "9BE870", "FFFFFF", "Smells of rain.")
trail("TrailStarline", "Starline", { credits = 16000 }, "FFF3C4", "7C9BFF", "Leaves small stars.")
trail("TrailVoid", "Void Thread", { credits = 48000 }, "2B2D52", "FF6B4A", "Darker than the space around it.")
trail("TrailRain", "Reverse Rain", { eventTokens = 35 }, "7FB8FF", "E3F4FF", "Falls up.", { shop = "event" })
I("emote", "EmoteWave", "Wave", { credits = 0 }, "Hello, dimension.", { anim = "wave" })
I("emote", "EmotePoint", "Point", { credits = 200 }, "Over there!", { anim = "point" })
I("emote", "EmoteCheer", "Cheer", { credits = 500 }, "For Rares and above.", { anim = "cheer" })
I("emote", "EmoteDance", "Orbit Shuffle", { credits = 2000 }, "Taught by a small robot.", { anim = "dance" })
I("emote", "EmoteLaugh", "Laugh", { credits = 800 }, "At the illusion you hit.", { anim = "laugh" })
I("emote", "EmoteBow", "Bow", { credits = 3000 }, "After a clean capture.", { anim = "dance2" })
local function burst(id, name, cost, a, desc) I("burst", id, name, cost, desc, { c1 = hex(a) }) end
burst("BurstClassic", "Classic Ring", { credits = 0 }, "4FD8E8", "One clean ring.")
burst("BurstPetals", "Petal Burst", { credits = 1800 }, "FF9EC4", "Captures bloom.")
burst("BurstGears", "Gearfall", { credits = 7500 }, "E0A45E", "Captures tick.")
burst("BurstStars", "Starfall", { credits = 26000 }, "FFF3C4", "Captures make a wish.")

------------------------------------------------ artifacts (The Artifact Shop) - equip two
local function relic(id, name, cost, stat, amount, desc, extra)
	local e = extra or {}
	e.stat = stat
	e.amount = amount
	I("artifact", id, name, cost, desc, e)
end
relic("RelicFeather", "Still Feather", { shards = 12 }, "stab", 0.12, "+12% stability.")
relic("RelicLoupe", "Cracked Loupe", { shards = 25 }, "crit", 0.15, "+15% weak point energy.")
relic("RelicCoil", "Warm Coil", { shards = 25 }, "recharge", 0.12, "+12% recharge.")
relic("RelicSandal", "Wind Sandal", { shards = 35 }, "speed", 0.12, "+12% walking speed.")
relic("RelicCoin", "Two-Faced Coin", { shards = 60 }, "bounty", 0.12, "+12% capture bounty.")
relic("RelicBell", "Clapperless Bell", { shards = 70 }, "calm", 0.5, "Sound-sensitive powers barely notice you.")
relic("RelicMap", "Unfinished Map", { tokens = 6 }, "luck", 0.15, "+15% chance of rare spawns near you.")
relic("RelicLens", "Horizon Lens", { tokens = 10 }, "range", 0.15, "+15% range.")
relic("RelicHeart", "Clock Heart", { tokens = 16 }, "cooldown", 0.12, "Abilities return 12% sooner.")
relic("RelicSeed", "Patient Seed", { tokens = 20 }, "income", 0.15, "+15% sanctuary income.")
relic("RelicCrown", "Paper Crown", { tokens = 34 }, "energy", 0.12, "+12% capture energy.")
relic("RelicMirror", "Honest Mirror", { tokens = 0 }, "sight", 1, "Decoys look like decoys. Found, never sold.", { questOnly = true })

------------------------------------------------ consumables + market goods
I("consumable", "LureMoon", "Moon Lure", { credits = 900 }, "Calls one Rare or better to your current zone.", { min = 3 })
I("consumable", "LureDeep", "Deep Lure", { credits = 9000, shards = 10 }, "Calls one Epic or better to your current zone.", { min = 4 })
I("consumable", "LureStar", "Star Lure", { tokens = 8 }, "Calls one Legendary or better to your current zone.", { min = 5 })
I("consumable", "FusionInsight", "Fusion Insight", { credits = 2500 }, "Reveals both ingredients of one unknown recipe.", {})
I("bundle", "ShardPouch", "Shard Pouch", { credits = 1200 }, "8 Resonance Shards.", { give = { shards = 8 } })
I("bundle", "ShardCrate", "Shard Crate", { credits = 9000 }, "50 Resonance Shards.", { give = { shards = 50 } })
I("bundle", "TokenStamp", "Stamped Token", { credits = 15000, shards = 15 }, "1 Dimension Token.", { give = { tokens = 1 } })

------------------------------------------------ research (Research Center) - permanent, tiered
local function research(id, name, stat, per, max, base, icon, desc)
	I("research", id, name, { shards = base }, desc, { stat = stat, per = per, max = max, base = base, icon = icon })
end
research("ResYield", "Resonant Yield", "income", 0.08, 6, 8, "↑", "+8% sanctuary income per tier.")
research("ResStorage", "Deeper Shelves", "storage", 25, 6, 6, "▤", "+25 power storage per tier.")
research("ResMastery", "Field Notes", "mastery", 0.15, 5, 8, "✎", "+15% mastery gained per tier.")
research("ResLuck", "Pattern Reading", "luck", 0.05, 5, 14, "◇", "+5% rare spawn chance near you per tier.")
research("ResOffline", "Night Shift", "offline", 0.1, 4, 12, "☾", "+10% offline income rate per tier.")
research("ResVariant", "Odd Shapes", "variant", 0.1, 5, 16, "✧", "+10% special variation chance per tier.")
research("ResArena", "Duel Theory", "arena", 0.02, 5, 10, "⚔", "+2% arena resilience per tier.")

------------------------------------------------ storefronts
local function byKind(kind: string, shop: string?): { string }
	local out = {}
	for _, it in items do
		if it.kind == kind and it.shop == shop and not it.questOnly then table.insert(out, it.id) end
	end
	return out
end
local function join(...: { string }): { string }
	local out = {}
	for _, l in { ... } do
		for _, id in l do
			table.insert(out, id)
		end
	end
	return out
end
local shops = {
	Decorator = {
		name = "The Decorator",
		keeper = "Fern",
		icon = "❀",
		tagline = "Make it yours.",
		items = join(byKind("theme"), byKind("decor")),
	},
	Boutique = {
		name = "The Cosmetic Boutique",
		keeper = "Velvet",
		icon = "✂",
		tagline = "No power. Only style.",
		items = join(byKind("skin"), byKind("trail"), byKind("burst"), byKind("emote")),
	},
	Artifacts = {
		name = "The Artifact Shop",
		keeper = "The Archivist",
		icon = "☥",
		tagline = "Equip two. Regret nothing.",
		items = byKind("artifact"),
	},
	Market = {
		name = "The Traveler's Market",
		keeper = "Sable",
		icon = "⛺",
		tagline = "New stock every four hours.",
		items = {},
		rotating = true,
		pool = {
			"LureMoon",
			"LureDeep",
			"LureStar",
			"FusionInsight",
			"ShardPouch",
			"ShardCrate",
			"TokenStamp",
			"StarPond",
			"Telescope",
			"TrailRibbon",
			"SkinOrchid",
			"FloatingStones",
		},
		slots = 6,
		period = 4 * 3600,
	},
	Research = {
		name = "The Research Center",
		keeper = "Professor Luma",
		icon = "✎",
		tagline = "Ask better questions.",
		items = byKind("research"),
	},
	EventMerchant = {
		name = "The Event Merchant",
		keeper = "Tumble",
		icon = "☄",
		tagline = "Weather souvenirs.",
		items = join(byKind("decor", "event"), byKind("skin", "event"), byKind("trail", "event")),
	},
}
local function price(item: any, owned: number): any -- research gets dearer with every tier
	if item.kind == "research" then return { shards = math.floor(item.base * (1 + owned * 1.2)) } end
	return item.cost
end
return {
	items = items,
	byId = byId,
	shops = shops,
	price = price,
	marketStock = function(now: number): ({ string }, number)
		local m = shops.Market
		local slot = math.floor(now / m.period)
		local rng = Random.new(slot * 7919 + 13)
		local pool = table.clone(m.pool)
		local out = {}
		for _ = 1, m.slots do
			table.insert(out, table.remove(pool, rng:NextInteger(1, #pool)) :: string)
		end
		return out, (slot + 1) * m.period
	end,
}
