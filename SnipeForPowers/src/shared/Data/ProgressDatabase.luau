--!nonstrict
-- Achievements, collection milestones, ascension and mastery.
local function A(id, name, stat, goal, reward, desc) return { id = id, name = name, stat = stat, goal = goal, reward = reward, desc = desc } end
local achievements = {
	A("First", "First Contact", "captures", 1, { credits = 50 }, "Capture your first power."),
	A("Hunter50", "Steady Hands", "captures", 50, { credits = 500, shards = 5 }, "Capture 50 powers."),
	A("Hunter250", "Field Hunter", "captures", 250, { credits = 4000, shards = 20 }, "Capture 250 powers."),
	A("Hunter1000", "Power Hunter", "captures", 1000, { credits = 30000, shards = 80 }, "Capture 1,000 powers."),
	A("Atlas10", "Curious", "unique", 10, { credits = 400, shards = 5 }, "Discover 10 different powers."),
	A("Atlas25", "Naturalist", "unique", 25, { credits = 3000, shards = 15 }, "Discover 25 different powers."),
	A("Atlas45", "Cartographer", "unique", 45, { credits = 20000, shards = 50 }, "Discover 45 different powers."),
	A("Atlas65", "Archivist's Heir", "unique", 65, { credits = 90000, shards = 150 }, "Discover 65 different powers."),
	A(
		"AtlasAll",
		"The Whole Atlas",
		"unique",
		#require(script.Parent.Powers).list,
		{ credits = 500000, shards = 600, item = "TrailStarline" },
		"Discover every power."
	),
	A("Long200", "Over There", "longest", 200, { credits = 600 }, "Capture from 200 studs."),
	A("Long320", "Way Over There", "longest", 320, { credits = 6000, shards = 10 }, "Capture from 320 studs."),
	A("Crit100", "Pinpoint", "crits", 100, { credits = 1500, shards = 8 }, "Land 100 weak point hits."),
	A("Fuse1", "What If", "fusions", 1, { credits = 200 }, "Complete a fusion."),
	A("Fuse25", "Mad Science", "fusions", 25, { credits = 8000, shards = 30 }, "Complete 25 fusions."),
	A("Recipes10", "Recipe Book", "recipes", 10, { credits = 9000, shards = 40 }, "Discover 10 recipes."),
	A("RecipesAll", "Nothing Left to Mix", "recipes", 28, { credits = 250000, shards = 400 }, "Discover every recipe."),
	A("Event10", "Weatherproof", "events", 10, { eventTokens = 20 }, "Contribute to 10 world events."),
	A("Boss4", "Together", "encounters", 4, { credits = 10000, tokens = 5 }, "Help calm 4 great entities."),
	A("Variant5", "Oddities", "variants", 5, { credits = 3000, shards = 20 }, "Capture 5 special variations."),
	A("Secrets5", "Nosy", "secrets", 5, { credits = 2500, tokens = 2 }, "Find 5 secrets."),
	A("Secrets14", "Nothing Is Hidden", "secrets", 14, { credits = 40000, tokens = 12 }, "Find 14 secrets."),
	A("Arena1", "Good Sport", "arenaMatches", 1, { credits = 300 }, "Finish an arena round."),
	A("Arena50", "Duelist", "arenaKOs", 50, { credits = 8000, shards = 30 }, "Win 50 arena exchanges."),
	A("Decor10", "Home", "decorPlaced", 10, { credits = 2000 }, "Place 10 decorations."),
}
local milestones = { -- power atlas rewards by number of unique discoveries
	{ at = 5, reward = { credits = 150 } },
	{ at = 12, reward = { credits = 700, shards = 6 } },
	{ at = 20, reward = { credits = 2200, shards = 12, tokens = 1 } },
	{ at = 30, reward = { credits = 8000, shards = 25, tokens = 2 } },
	{ at = 42, reward = { credits = 26000, shards = 50, tokens = 4 } },
	{ at = 55, reward = { credits = 70000, shards = 90, tokens = 8 } },
	{ at = 70, reward = { credits = 160000, shards = 160, tokens = 14 } },
	{ at = 85, reward = { credits = 350000, shards = 300, tokens = 25 } },
}
-- Ascension resets ONLY credits and rifle tracks. Powers, atlas, cosmetics, decor, dimensions and weapons stay.
local ascension = {
	need = { unique = 45, credits = 400000 },
	growth = 1.8,
	max = 10,
	pointsPer = 2,
	perks = {
		{ id = "FourthSlot", name = "Fourth Voice", cost = 3, max = 1, desc = "Equip a fourth ability power." },
		{ id = "TwinRelic", name = "Third Relic", cost = 2, max = 1, desc = "Equip a third artifact." },
		{
			id = "WildFusion",
			name = "Kept Ingredients",
			cost = 2,
			max = 2,
			desc = "Each fusion has a 10% chance per rank to return one ingredient.",
		},
		{ id = "DeepSight", name = "Deep Sight", cost = 1, max = 3, desc = "Hidden powers shimmer within 60 studs per rank, unscoped." },
		{ id = "SecondSunrise", name = "Second Sunrise", cost = 2, max = 2, desc = "Special variations are 25% more common per rank." },
		{ id = "GentleHands", name = "Gentle Hands", cost = 1, max = 3, desc = "Powers stay 15% longer per rank." },
		{ id = "GrandGarden", name = "Grand Garden", cost = 2, max = 2, desc = "+2 sanctuary pads per rank." },
	},
}
-- Mastery: levels 0..10 per power SPECIES. Each level: +4% production and ability effect; milestones unlock perks.
local mastery = {
	max = 10,
	need = function(level: number): number return 40 + level * level * 30 end,
	perks = { [3] = "Ability cooldown -10%", [5] = "Atlas lore entry", [7] = "Arena moves +5%", [10] = "Gilded nameplate and +1 aura" },
}
return { achievements = achievements, milestones = milestones, ascension = ascension, mastery = mastery }
