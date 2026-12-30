--!nonstrict
--[[
	Every collectible power. One row = one power; nothing about a power lives anywhere else.

	W(id, name, family, rarity, dims, form, c1, c2, behavior, capture, desc, ability, socket, combat, extra)
	  dims     letters: M Meadows, F Forest, C Coast, K Canyon, O Ocean, Y City, V Vault
	  form     silhouette builder in Assets/PowerModels
	  behavior movement function in Util/Motion
	  capture  what a hunter must do (see CaptureRules)
	  ability  { name, cooldown, text, ops... } executed by AbilityService
	  socket   { kind, amount } applied by WeaponStats when the power sits in a rifle
	  combat   "Strike|arch:status;Special|arch:status;Ultimate|arch:status" for the Resonance Arena
	  extra    spawn conditions: event, needs, etc.
]]
local DIMS = { M = "Meadows", F = "Forest", C = "Coast", K = "Canyon", O = "Ocean", Y = "City", V = "Vault" }
local list: { any } = {}
local byId: { [string]: any } = {}

local function combat(s: string)
	local out = {}
	for move in string.gmatch(s, "[^;]+") do
		local name, arch, status = string.match(move, "^%s*(.-)|(%a+):(%a+)%s*$")
		assert(name, "bad combat string: " .. s)
		table.insert(out, { name = name, arch = arch, status = status })
	end
	assert(#out == 3, "each power needs three arena moves: " .. s)
	return out
end

local function W(id, name, family, rarity, dims, form, c1, c2, behavior, capture, desc, ability, socket, moves, extra: any)
	local d = {}
	for c in string.gmatch(dims, "%u") do
		table.insert(d, DIMS[c])
	end
	local p = {
		id = id,
		name = name,
		family = family,
		rarity = rarity,
		dims = d,
		form = form,
		c1 = Color3.fromHex(c1),
		c2 = Color3.fromHex(c2),
		behavior = behavior,
		capture = capture,
		desc = desc,
		ability = { name = ability[1], cooldown = ability[2], text = ability[3], ops = { table.unpack(ability, 4) } },
		socket = { kind = socket[1], amount = socket[2] },
		combat = combat(moves),
		spawn = extra or {},
		wild = #d > 0,
		index = #list + 1,
	}
	assert(not byId[id], "duplicate power " .. id)
	table.insert(list, p)
	byId[id] = p
end

---------------------------------------------------------------- COMMON
W(
	"PetalWink",
	"Petal Wink",
	"Bloom",
	"Common",
	"M",
	"flower",
	"FF9EC4",
	"FFE58A",
	"hover",
	"body",
	"A blossom that blinks when you look at it for too long.",
	{
		"Pollen Pause",
		18,
		"Pollen settles on one power and slows it for 5s.",
		{ op = "mod", on = "target", mod = "slow", pow = 0.45, dur = 5 },
	},
	{ "stability", 0.10 },
	"Petal Dart|bolt:slow;Pollen Cloud|field:slow;Full Bloom|nova:root"
)
W(
	"Pebblehum",
	"Pebblehum",
	"Gravity",
	"Common",
	"MF",
	"pebbles",
	"9FB4C9",
	"A98BFF",
	"hop",
	"body",
	"Three stones that decided they were one animal.",
	{ "Heavy Hum", 18, "Your next 3 shots land 30% heavier.", { op = "shots", mod = "heavy", n = 3, pow = 0.3, dur = 15 } },
	{ "energy", 0.06 },
	"Stone Toss|bolt:none;Ground Hum|nova:slow;Rockfall|blast:root"
)
W("LanternMoth", "Lantern Moth", "Radiant", "Common", "M", "moth", "FFD777", "FFF6D8", "drift", "body", "It carries its own evening.", {
	"Porch Light",
	20,
	"Light-sensitive powers drift toward your aim point for 6s.",
	{ op = "mod", on = "area", mod = "pull", r = 45, pow = 0.6, dur = 6, family = "Radiant" },
}, { "zoom", 1 }, "Moth Spark|bolt:none;Blinding Dust|cone:blind;Lamp Burst|nova:blind")
W("PaperWren", "Paper Wren", "Fold", "Common", "M", "origami", "FFF4E3", "FF8E72", "zigzag", "body", "Folded from a letter nobody sent.", {
	"Paper Weight",
	18,
	"Flattens one power, making it 40% easier to hit for 5s.",
	{ op = "mod", on = "target", mod = "flat", pow = 0.4, dur = 5 },
}, { "handling", 0.12 }, "Paper Cut|volley:none;Crease|dash:none;Thousand Wrens|volley:silence")
W(
	"DewSprite",
	"Dew Sprite",
	"Tide",
	"Common",
	"MF",
	"droplet",
	"8FE3FF",
	"DFFBFF",
	"hop",
	"body",
	"The morning, slightly alive.",
	{ "Fresh Start", 25, "Refills 40% of your rifle's energy.", { op = "refill", pow = 0.4 } },
	{ "capacity", 1 },
	"Splash|bolt:none;Dew Shield|shield:none;Morning Wave|cone:push"
)
W(
	"TickTot",
	"Tick-Tot",
	"Clockwork",
	"Common",
	"MK",
	"gear",
	"D9A05B",
	"FFE2A8",
	"stutter",
	"rhythm",
	"Keeps perfect time and tells no one.",
	{ "Wind Up", 20, "Rifle recharges 40% faster for 6s.", { op = "buff", stat = "recharge", mul = 1.4, dur = 6 } },
	{ "recharge", 0.06 },
	"Cog Flick|bolt:none;Overwind|heal:haste;Alarm|nova:silence"
)
W(
	"RootWhisper",
	"Root Whisper",
	"Bloom",
	"Common",
	"F",
	"sprout",
	"7DBE6A",
	"C9F29B",
	"rise",
	"body",
	"Grows upward because nobody told it otherwise.",
	{ "Quiet Roots", 20, "Calms powers near your aim point for 8s.", { op = "mod", on = "area", mod = "calm", r = 35, dur = 8 } },
	{ "calm", 0.2 },
	"Thorn|bolt:slow;Snare|trap:root;Uproot|blast:lift"
)
W(
	"GlassGnat",
	"Glass Gnat",
	"Mirror",
	"Common",
	"C",
	"shard",
	"D5F6FF",
	"8FC9FF",
	"zigzag",
	"body",
	"You see it best in something else.",
	{ "Glint", 18, "Reveals weak points in view for 8s.", { op = "reveal", what = "weak", r = 160, dur = 8 } },
	{ "crit", 0.12 },
	"Sliver|volley:none;Glint|cone:blind;Shatter|nova:burn"
)
W(
	"BubbleBuddy",
	"Bubble Buddy",
	"Tide",
	"Common",
	"O",
	"jelly",
	"7FE8F2",
	"FFC7F0",
	"swim",
	"shield",
	"Its shell opens whenever it wants to say something.",
	{ "Pop", 18, "Opens one power's shield for 4s.", { op = "mod", on = "target", mod = "open", dur = 4 } },
	{ "energy", 0.08 },
	"Bubble|bolt:lift;Foam Wall|wall:none;Big Pop|blast:push"
)
W(
	"StaticMote",
	"Static Mote",
	"Echo",
	"Common",
	"Y",
	"wisp",
	"8CF0D2",
	"FFFFFF",
	"stutter",
	"body",
	"The hiss between stations, wandering.",
	{ "Tune In", 16, "Matches your rifle to the target's frequency.", { op = "shots", mod = "tune", n = 4, pow = 0, dur = 20 } },
	{ "tune", 1 },
	"Static|bolt:none;White Noise|field:silence;Feedback|nova:silence"
)
W(
	"ColdSnap",
	"Cold Snap",
	"Frost",
	"Common",
	"MF",
	"snowheart",
	"D9F7FF",
	"8ECBFF",
	"hover",
	"body",
	"A single frozen second, still deciding what to be.",
	{ "Flash Freeze", 22, "Freezes one power solid for 2.5s.", { op = "mod", on = "target", mod = "stop", dur = 2.5 } },
	{ "chill", 0.12 },
	"Ice Chip|bolt:slow;Freeze Ring|nova:freeze;Winter's Grip|blast:freeze"
)
W(
	"CogCricket",
	"Cog Cricket",
	"Clockwork",
	"Common",
	"K",
	"gear",
	"B9804A",
	"8CF0D2",
	"hop",
	"rhythm",
	"Its song is exactly 120 beats per minute.",
	{ "Metronome", 18, "Rhythm windows stay open 60% longer for 10s.", { op = "mod", on = "area", mod = "open", r = 60, dur = 3 } },
	{ "recharge", 0.07 },
	"Spring Shot|bolt:push;Cricket Leap|leap:none;Clockburst|blast:silence"
)

---------------------------------------------------------------- UNCOMMON
W(
	"SilenceGarden",
	"Silence Garden",
	"Bloom",
	"Uncommon",
	"MF",
	"flower",
	"B7F5C8",
	"F2FFE9",
	"hover",
	"quiet",
	"Where it grows, even footsteps apologise.",
	{
		"Hush",
		26,
		"A quiet bubble: sound-sensitive powers calm down and stop fleeing for 9s.",
		{ op = "mod", on = "area", mod = "calm", r = 55, dur = 9 },
		{ op = "mod", on = "area", mod = "slow", r = 55, dur = 9, pow = 0.25 },
	},
	{ "calm", 0.4 },
	"Hush Petal|bolt:silence;Quiet Circle|field:silence;Perfect Silence|nova:silence"
)
W(
	"ReverseRain",
	"Reverse Rain",
	"Tide",
	"Uncommon",
	"FO",
	"droplet",
	"7FB8FF",
	"E3F4FF",
	"rise",
	"body",
	"It fell from the ground this morning.",
	{
		"Upfall",
		24,
		"Lifts everything near your aim point into the open for 7s.",
		{ op = "mod", on = "area", mod = "lift", r = 40, pow = 26, dur = 7 },
	},
	{ "range", 0.08 },
	"Rising Drop|bolt:lift;Upfall|field:lift;Sky Flood|blast:lift"
)
W(
	"SecondShadow",
	"Second Shadow",
	"Echo",
	"Uncommon",
	"FY",
	"shade",
	"4A4F7E",
	"8CF0D2",
	"drift",
	"body",
	"It arrives a moment after itself.",
	{
		"Afterpulse",
		24,
		"Your next 3 hits repeat at 50% strength half a second later.",
		{ op = "shots", mod = "double", n = 3, pow = 0.5, dur = 18 },
	},
	{ "double", 0.18 },
	"Shadow Jab|bolt:none;Late Arrival|mark:none;Twice Over|volley:weaken"
)
W(
	"LuckCompass",
	"Luck Compass",
	"Radiant",
	"Uncommon",
	"MK",
	"compass",
	"FFD166",
	"FF6B6B",
	"orbit",
	"body",
	"Points at whatever is currently strange.",
	{ "Odd North", 30, "Points to the most unusual thing nearby. It promises nothing.", { op = "compass", dur = 12 } },
	{ "bounty", 0.05 },
	"Needle|bolt:none;Fortune Step|blink:haste;Wild North|summon:none"
)
W(
	"OrbitMaker",
	"Orbit Maker",
	"Gravity",
	"Uncommon",
	"FO",
	"galaxy",
	"A98BFF",
	"FFD1FF",
	"orbit",
	"body",
	"Two moons looking for a planet.",
	{
		"Small System",
		26,
		"Nearby powers orbit your aim point, then hang still.",
		{ op = "mod", on = "area", mod = "orbit", r = 45, pow = 14, dur = 6 },
		{ op = "mod", on = "area", mod = "stop", r = 45, dur = 2, delay = 6 },
	},
	{ "radius", 0.10 },
	"Moonlet|bolt:none;Ring Guard|shield:none;Collapse|pull:slow"
)
W(
	"MemoryGlass",
	"Memory Glass",
	"Mirror",
	"Uncommon",
	"CF",
	"mirror",
	"BFEFFF",
	"FFE9B8",
	"drift",
	"weakpoint",
	"It remembers who walked past.",
	{
		"Afterimage",
		28,
		"Shows glowing traces of rare powers that crossed this area recently.",
		{ op = "reveal", what = "traces", r = 260, dur = 12 },
	},
	{ "crit", 0.16 },
	"Recall|bolt:none;Old Reflection|blink:none;Total Recall|heal:haste"
)
W(
	"PocketHorizon",
	"Pocket Horizon",
	"Rift",
	"Uncommon",
	"KY",
	"portal",
	"7C9BFF",
	"FFB27A",
	"dash",
	"body",
	"Someone folded the distance and kept it.",
	{ "Near Enough", 26, "+45% effective range for 10s.", { op = "buff", stat = "range", mul = 1.45, dur = 10 } },
	{ "range", 0.12 },
	"Closer|bolt:pull;Skip|blink:none;No Distance|pull:root"
)
W(
	"PaperUniverse",
	"Paper Universe",
	"Fold",
	"Uncommon",
	"MY",
	"origami",
	"FFF1DE",
	"7C9BFF",
	"spiral",
	"body",
	"A cosmos you could lose in a book.",
	{
		"Flatten",
		26,
		"Every power near your aim point becomes a wide paper silhouette for 7s.",
		{ op = "mod", on = "area", mod = "flat", r = 45, pow = 0.8, dur = 7 },
	},
	{ "radius", 0.14 },
	"Page Slice|beam:none;Paper Screen|wall:none;Flatland|field:weaken"
)
W(
	"FrostFern",
	"Frost Fern",
	"Frost",
	"Uncommon",
	"FC",
	"sprout",
	"CFF4FF",
	"7FE0C9",
	"hover",
	"weakpoint",
	"Grows only on windows, and only when watched.",
	{
		"Creeping Frost",
		25,
		"A frost patch slows everything inside by 55% for 7s.",
		{ op = "mod", on = "area", mod = "slow", r = 38, pow = 0.55, dur = 7 },
	},
	{ "chill", 0.18 },
	"Frond|bolt:slow;Frost Patch|field:slow;Deep Winter|nova:freeze"
)
W(
	"GearHeron",
	"Gear Heron",
	"Clockwork",
	"Uncommon",
	"K",
	"heron",
	"E0A45E",
	"FFF1DE",
	"pendulum",
	"rhythm",
	"Stands on one leg because the other is a pendulum.",
	{ "Steady Pose", 24, "+50% stability and no scope sway for 10s.", { op = "buff", stat = "stability", mul = 1.5, dur = 10 } },
	{ "stability", 0.18 },
	"Beak Strike|beam:none;Pendulum|dash:push;Hour Strike|blast:silence"
)
W("TideLark", "Tide Lark", "Tide", "Uncommon", "O", "ribbon", "5FD6E8", "FFF6D8", "swim", "body", "Sings bubbles; the bubbles sing back.", {
	"Undertow",
	24,
	"Pulls nearby powers toward your aim point for 6s.",
	{ op = "mod", on = "area", mod = "pull", r = 45, pow = 0.75, dur = 6 },
}, { "capacity", 1 }, "Song Bubble|bolt:lift;Undertow|pull:none;Spring Tide|cone:push")

---------------------------------------------------------------- RARE
W(
	"TimeDebt",
	"Time Debt",
	"Chrono",
	"Rare",
	"KM",
	"hourglass",
	"FFC98A",
	"7A5CFF",
	"stutter",
	"rhythm",
	"Lends seconds. Always collects.",
	{
		"Borrow",
		34,
		"6s of double recharge and +50% speed, then 4s of slowdown.",
		{ op = "buff", stat = "recharge", mul = 2, dur = 6 },
		{ op = "buff", stat = "speed", mul = 1.5, dur = 6 },
		{ op = "debt", stat = "recharge", mul = 0.6, dur = 4, after = 6 },
		{ op = "debt", stat = "speed", mul = 0.6, dur = 4, after = 6 },
	},
	{ "recharge", 0.12 },
	"Second Hand|bolt:slow;Borrowed Time|heal:haste;Foreclosure|field:slow"
)
W(
	"GravityInk",
	"Gravity Ink",
	"Gravity",
	"Rare",
	"FO",
	"liquid",
	"3B2A73",
	"C39BFF",
	"drift",
	"body",
	"Drips upward if you hold the bottle wrong.",
	{
		"Ink Trail",
		28,
		"Paints a gravity well that drags living powers in for 8s.",
		{ op = "mod", on = "area", mod = "pull", r = 60, pow = 1, dur = 8 },
	},
	{ "energy", 0.12 },
	"Ink Blot|bolt:blind;Heavy Ink|field:pull;Black Well|pull:silence"
)
W(
	"ForgottenSeconds",
	"Forgotten Seconds",
	"Chrono",
	"Rare",
	"KC",
	"hourglass",
	"D9C7FF",
	"FFE3B3",
	"blink",
	"body",
	"It keeps misplacing the last few moments.",
	{ "Take It Back", 26, "Sends one power back along its own path for 4s.", { op = "mod", on = "target", mod = "rewind", dur = 4 } },
	{ "stability", 0.2 },
	"Lost Moment|bolt:none;Undo|heal:none;Never Happened|blast:reverse"
)
W(
	"ProbabilityBloom",
	"Probability Bloom",
	"Bloom",
	"Rare",
	"MY",
	"flower",
	"FF9EDB",
	"9FF3FF",
	"eight",
	"body",
	"Every petal is a different tomorrow.",
	{
		"Likely Futures",
		28,
		"Draws three possible paths and marks the likeliest for 8s.",
		{ op = "reveal", what = "path", r = 220, dur = 8 },
	},
	{ "radius", 0.16 },
	"Maybe|volley:none;Best Odds|shield:haste;All Outcomes|volley:slow"
)
W(
	"LivingShadow",
	"Living Shadow",
	"Echo",
	"Rare",
	"FY",
	"shade",
	"2B2D52",
	"FF9EC4",
	"dash",
	"body",
	"Mostly friendly. Entirely underfoot.",
	{
		"Good Boy",
		32,
		"A shadow companion holds onto one power, slowing it and stopping recovery for 9s.",
		{ op = "mod", on = "target", mod = "slow", pow = 0.5, dur = 9 },
		{ op = "mod", on = "target", mod = "still", dur = 9 },
	},
	{ "still", 1 },
	"Shadow Paw|bolt:none;Fetch|pull:none;The Pack|summon:slow"
)
W(
	"CloudWeaver",
	"Cloud Weaver",
	"Dream",
	"Rare",
	"MO",
	"cloud",
	"FFFFFF",
	"BFD9FF",
	"drift",
	"body",
	"Knits weather out of nothing in particular.",
	{ "Lookout", 30, "Weaves a cloud platform under your aim point for 25s.", { op = "platform", dur = 25, size = 16 } },
	{ "range", 0.14 },
	"Puff|bolt:push;Cloud Step|leap:none;Overcast|field:blind"
)
W(
	"SecretFrequency",
	"Secret Frequency",
	"Echo",
	"Rare",
	"YC",
	"wisp",
	"FF8AD8",
	"8CF0D2",
	"eight",
	"frequency",
	"Broadcasts on a channel you haven't found yet.",
	{
		"Sweep",
		28,
		"Reveals hidden powers and tunes your next 5 shots.",
		{ op = "reveal", what = "hidden", r = 220, dur = 10 },
		{ op = "shots", mod = "tune", n = 5, pow = 0, dur = 20 },
	},
	{ "tune", 1 },
	"Ping|bolt:none;Jammer|field:silence;Dead Air|nova:silence"
)
W(
	"MirrorHunger",
	"Mirror Hunger",
	"Mirror",
	"Rare",
	"C",
	"mirror",
	"9FE8FF",
	"FF7FA8",
	"zigzag",
	"weakpoint",
	"Eats what you didn't mean to give it.",
	{
		"Feed on Failure",
		36,
		"For 20s, near misses are banked. Your next hit releases them (5 at most).",
		{ op = "shots", mod = "bank", n = 5, pow = 0.28, dur = 20 },
	},
	{ "crit", 0.22 },
	"Bite|bolt:drain;Swallow|shield:none;Feeding Glass|beam:drain"
)
W(
	"ClockworkKoi",
	"Clockwork Koi",
	"Clockwork",
	"Rare",
	"KO",
	"fish",
	"FF9E5E",
	"FFE2A8",
	"swim",
	"rhythm",
	"Its scales click over at midnight.",
	{ "Gear Shift", 28, "+35% capture energy for 8s.", { op = "buff", stat = "energy", mul = 1.35, dur = 8 } },
	{ "energy", 0.14 },
	"Scale Shot|volley:none;Whirlpool|field:pull;Golden Hour|beam:burn"
)
W(
	"GlacierHeart",
	"Glacier Heart",
	"Frost",
	"Rare",
	"CO",
	"snowheart",
	"9FE3FF",
	"FFFFFF",
	"hover",
	"charge",
	"Beats once a year. You can feel it from here.",
	{ "Deep Freeze", 30, "Freezes every power near your aim point for 3.5s.", { op = "mod", on = "area", mod = "stop", r = 34, dur = 3.5 } },
	{ "chill", 0.26 },
	"Ice Lance|beam:freeze;Ice Wall|wall:none;Absolute Zero|blast:freeze"
)
W("LostKite", "Lost Kite", "Fold", "Rare", "MF", "kite", "FF8E72", "FFF1DE", "comet", "body", "Still looking for the hand that let go.", {
	"Tail Wind",
	26,
	"+60% movement speed for 8s and your shots reach further.",
	{ op = "buff", stat = "speed", mul = 1.6, dur = 8 },
	{ op = "buff", stat = "range", mul = 1.2, dur = 8 },
}, { "handling", 0.22 }, "String Snap|bolt:slow;Tail Wind|dash:haste;Updraft|blast:lift")
W(
	"MossGolem",
	"Moss Idol",
	"Bloom",
	"Rare",
	"F",
	"mask",
	"8FBF7A",
	"E8D9A8",
	"burrow",
	"body",
	"The forest wears it on formal occasions.",
	{
		"Old Growth",
		30,
		"Lifts buried powers out of the ground and holds them for 4s.",
		{ op = "mod", on = "area", mod = "lift", r = 50, pow = 20, dur = 6 },
		{ op = "mod", on = "area", mod = "slow", r = 50, pow = 0.6, dur = 6 },
	},
	{ "still", 1 },
	"Moss Fist|cone:push;Bark Skin|shield:none;Overgrowth|field:root"
)

---------------------------------------------------------------- EPIC
W(
	"RealityStitch",
	"Reality Stitch",
	"Rift",
	"Epic",
	"YC",
	"stitch",
	"7C9BFF",
	"FF7FA8",
	"blink",
	"body",
	"A single thread holding two places together.",
	{
		"Two Points",
		34,
		"Marks two points. For 14s your shots can enter one and leave the other.",
		{ op = "portal", kind = "pair", dur = 14 },
	},
	{ "redirect", 0.4 },
	"Needle|beam:none;Pull Thread|pull:root;Sew Shut|field:root"
)
W(
	"EchoThief",
	"Echo Thief",
	"Echo",
	"Epic",
	"YF",
	"mask",
	"8CF0D2",
	"2B2D52",
	"dash",
	"illusion",
	"Wears your last idea a little too well.",
	{ "Stolen Echo", 30, "Repeats your last ability at 65% strength.", { op = "echo", pow = 0.65 } },
	{ "double", 0.28 },
	"Copycat|bolt:none;Pickpocket|dash:drain;Stolen Finale|nova:weaken"
)
W(
	"FrozenEcho",
	"Frozen Echo",
	"Frost",
	"Epic",
	"CK",
	"snowheart",
	"CFF4FF",
	"8CF0D2",
	"comet",
	"weakpoint",
	"A sound that stopped halfway.",
	{
		"Held Note",
		32,
		"Leaves a frozen copy of the target for 6s. Hitting the copy counts.",
		{ op = "mod", on = "target", mod = "ghost", dur = 6, pow = 0.7 },
	},
	{ "chill", 0.32 },
	"Frozen Note|bolt:freeze;Icy Double|summon:slow;Final Chord|nova:freeze"
)
W(
	"PhantomAnchor",
	"Phantom Anchor",
	"Gravity",
	"Epic",
	"OF",
	"anchor",
	"A98BFF",
	"5FD6E8",
	"orbit",
	"body",
	"Holds down ships that never existed.",
	{
		"Drop Anchor",
		30,
		"Pins one power to a point; it can only circle for 8s.",
		{ op = "mod", on = "target", mod = "anchor", pow = 9, dur = 8 },
	},
	{ "still", 1 },
	"Chain Hook|bolt:pull;Moor|trap:root;Abyssal Drop|blast:slow"
)
W(
	"ColorEater",
	"Color Eater",
	"Mirror",
	"Epic",
	"CY",
	"mask",
	"EDEDED",
	"FF5C8A",
	"drift",
	"glimmer",
	"The world is grey because it is hungry.",
	{
		"Drain the Palette",
		30,
		"Colour leaves the world for 9s. Everything hidden doesn't.",
		{ op = "reveal", what = "hidden", r = 260, dur = 9 },
		{ op = "reveal", what = "weak", r = 260, dur = 9 },
	},
	{ "reveal", 1 },
	"Bleach|bolt:blind;Greyscale|field:blind;Hungry Canvas|beam:drain"
)
W(
	"LastLight",
	"Last Light",
	"Radiant",
	"Epic",
	"KO",
	"lantern",
	"FFB45C",
	"FFF1C9",
	"drift",
	"body",
	"Stays on for whoever is still out there.",
	{
		"One More Chance",
		34,
		"Powers about to escape stay 12s longer and stop recovering.",
		{ op = "mod", on = "area", mod = "extend", r = 120, dur = 12 },
		{ op = "mod", on = "area", mod = "still", r = 120, dur = 12 },
	},
	{ "energy", 0.18 },
	"Ember|bolt:burn;Keep Going|heal:haste;Last Stand|nova:burn"
)
W(
	"GravityBlossom",
	"Gravity Blossom",
	"Bloom",
	"Epic",
	"FO",
	"flower",
	"C39BFF",
	"9BE870",
	"spiral",
	"shield",
	"Opens downward, toward everything.",
	{
		"Unfurl",
		32,
		"A growing field bends all movement around your aim point for 9s.",
		{ op = "mod", on = "area", mod = "orbit", r = 60, pow = 20, dur = 9 },
		{ op = "mod", on = "area", mod = "open", r = 60, dur = 5 },
	},
	{ "radius", 0.24 },
	"Seed Orbit|bolt:pull;Petal Guard|shield:none;Gravity Garden|field:lift"
)
W("WanderingDoor", "Wandering Door", "Rift", "Epic", "YK", "portal", "FF9E5E", "7C9BFF", "comet", "body", "Knocks before you do.", {
	"Ajar",
	32,
	"A drifting door bends shots that enter it toward the nearest power for 14s.",
	{ op = "portal", kind = "wander", dur = 14 },
}, { "redirect", 0.55 }, "Doorstop|bolt:push;Slip Through|blink:none;Slam|cone:silence")
W(
	"NebulaRay",
	"Nebula Ray",
	"Tide",
	"Epic",
	"O",
	"ray",
	"5B7CFF",
	"FF9EDB",
	"swim",
	"weakpoint",
	"Glides through the dark between two waves.",
	{
		"Slipstream",
		28,
		"Your next 4 shots pass through scenery and hit 15% harder.",
		{ op = "shots", mod = "pierce", n = 4, pow = 0.15, dur = 16 },
	},
	{ "pierce", 1 },
	"Sting|beam:slow;Glide|dash:none;Star Current|cone:lift"
)

---------------------------------------------------------------- LEGENDARY
W(
	"DimensionNeedle",
	"Dimension Needle",
	"Rift",
	"Legendary",
	"YV",
	"needle",
	"9FB6FF",
	"FFFFFF",
	"dash",
	"charge",
	"Thin enough to pass between two ideas.",
	{
		"Thread the World",
		34,
		"Your next 3 charged shots ignore walls, shields and phases.",
		{ op = "shots", mod = "pierce", n = 3, pow = 0.45, dur = 20 },
		{ op = "mod", on = "target", mod = "open", dur = 6 },
	},
	{ "pierce", 1 },
	"Pinprick|beam:none;Pass Through|dash:none;Thread the World|beam:silence"
)
W(
	"InfiniteFold",
	"Infinite Fold",
	"Fold",
	"Legendary",
	"YV",
	"impossible",
	"FFF1DE",
	"B98CFF",
	"blink",
	"body",
	"The corridor is shorter on the inside.",
	{ "Shortcut", 20, "Folds the distance: step to the ground you are aiming at (160 studs).", { op = "fold", range = 160 } },
	{ "range", 0.24 },
	"Fold Edge|bolt:none;Shortcut|blink:haste;Endless Corridor|field:reverse"
)
W(
	"HollowSun",
	"Hollow Sun",
	"Radiant",
	"Legendary",
	"KV",
	"sun",
	"FFB93B",
	"3A1F5C",
	"hover",
	"weakpoint",
	"Warm on the outside. Ask about the inside.",
	{
		"False Dawn",
		36,
		"A miniature sun pulls light-lovers in and invites one to appear.",
		{ op = "mod", on = "area", mod = "pull", r = 80, pow = 0.9, dur = 9, family = "Radiant" },
		{ op = "lure", family = "Radiant" },
	},
	{ "energy", 0.24 },
	"Solar Flick|bolt:burn;Corona|nova:burn;Sunfall|blast:burn"
)
W(
	"DreamLeak",
	"Dream Leak",
	"Dream",
	"Legendary",
	"OM",
	"cloud",
	"F6B6FF",
	"9FF3FF",
	"drift",
	"glimmer",
	"Someone, somewhere, is about to wake up.",
	{
		"Seep",
		45,
		"Invites one dream-touched power into this place.",
		{ op = "lure", family = "Dream" },
		{ op = "reveal", what = "hidden", r = 200, dur = 8 },
	},
	{ "bounty", 0.12 },
	"Drowse|bolt:slow;Sleepwalk|field:reverse;Waking Dream|nova:lift",
	{ nightBias = true }
)
W(
	"FracturedVoice",
	"Fractured Voice",
	"Echo",
	"Legendary",
	"YV",
	"shardchoir",
	"8CF0D2",
	"E9E4FF",
	"stutter",
	"frequency",
	"Says everything at once, in the wrong order.",
	{
		"Call and Answer",
		32,
		"Three echoes sweep outward, revealing the hidden and chaining your next 2 hits.",
		{ op = "reveal", what = "hidden", r = 300, dur = 10 },
		{ op = "shots", mod = "chain", n = 2, pow = 0.6, dur = 15 },
	},
	{ "chain", 0.3 },
	"Shard Note|volley:none;Broken Chorus|cone:silence;Every Word|nova:silence"
)
W(
	"AuroraStag",
	"Aurora Stag",
	"Frost",
	"Legendary",
	"FC",
	"stag",
	"9FF3FF",
	"9BE870",
	"comet",
	"quiet",
	"Winter follows it at a respectful distance.",
	{
		"Northern Hush",
		34,
		"Freezes a wide area for 3s and calms everything in it.",
		{ op = "mod", on = "area", mod = "stop", r = 55, dur = 3 },
		{ op = "mod", on = "area", mod = "calm", r = 90, dur = 12 },
	},
	{ "chill", 0.4 },
	"Antler Frost|cone:freeze;Winter Charge|dash:freeze;Northern Lights|field:freeze"
)
W(
	"MidnightCarousel",
	"Midnight Carousel",
	"Clockwork",
	"Legendary",
	"KV",
	"carousel",
	"FF7FA8",
	"FFD777",
	"orbit",
	"rhythm",
	"The music stops when you stop looking.",
	{
		"Go Around",
		34,
		"Powers nearby circle in time; +40% energy while they do.",
		{ op = "mod", on = "area", mod = "orbit", r = 60, pow = 18, dur = 8 },
		{ op = "buff", stat = "energy", mul = 1.4, dur = 8 },
	},
	{ "recharge", 0.24 },
	"Brass Ring|bolt:push;Merry-Go|dash:none;Last Waltz|field:pull"
)

---------------------------------------------------------------- MYTHICAL
W(
	"TheUnwritten",
	"The Unwritten",
	"Fold",
	"Mythical",
	"MFCKOYV",
	"book",
	"FFF9EC",
	"B98CFF",
	"drift",
	"body",
	"It is waiting to see what you do next.",
	{ "Your Next Line", 32, "Becomes whatever your hunting style needs most right now.", { op = "adaptive" } },
	{ "adaptive", 0.2 },
	"First Draft|bolt:none;Rewrite|heal:haste;The End|blast:silence"
)
W("LeviathanSeed", "Leviathan Seed", "Tide", "Mythical", "O", "serpent", "2E7FBF", "9FF3FF", "swim", "weakpoint", "Small now.", {
	"Pressure",
	36,
	"Drags the whole area under: heavy pull and 50% slow for 8s.",
	{ op = "mod", on = "area", mod = "pull", r = 90, pow = 0.8, dur = 8 },
	{ op = "mod", on = "area", mod = "slow", r = 90, pow = 0.5, dur = 8 },
}, { "energy", 0.32 }, "Tail Whip|cone:push;Riptide|pull:slow;Deep Pressure|field:drain")
W(
	"ParadoxCrown",
	"Paradox Crown",
	"Chrono",
	"Mythical",
	"KV",
	"crown",
	"FFD166",
	"7A5CFF",
	"blink",
	"illusion",
	"Inherited by its own ancestor.",
	{
		"Before and After",
		38,
		"Rewinds every power near your aim point, then holds it.",
		{ op = "mod", on = "area", mod = "rewind", r = 60, dur = 4 },
		{ op = "mod", on = "area", mod = "stop", r = 60, dur = 2.5, delay = 4 },
	},
	{ "crit", 0.4 },
	"Royal Second|bolt:slow;Abdicate|blink:haste;Paradox|blast:reverse"
)
W(
	"GlassCathedral",
	"Glass Cathedral",
	"Mirror",
	"Mythical",
	"CV",
	"cathedral",
	"BFEFFF",
	"FFB6E1",
	"hover",
	"mirror",
	"You cannot hit it. Its reflection is another matter.",
	{
		"Stained Light",
		36,
		"Your next 4 hits split toward two more powers.",
		{ op = "shots", mod = "chain", n = 4, pow = 0.75, dur = 18 },
		{ op = "reveal", what = "weak", r = 200, dur = 12 },
	},
	{ "redirect", 0.8 },
	"Pane|volley:none;Mirror Nave|shield:none;Shatterlight|nova:blind"
)

---------------------------------------------------------------- CELESTIAL
W(
	"SleepingGalaxy",
	"Sleeping Galaxy",
	"Dream",
	"Celestial",
	"OV",
	"galaxy",
	"5B4BBF",
	"FFD1FF",
	"spiral",
	"glimmer",
	"A hundred billion stars, snoring.",
	{
		"Shared Dream",
		40,
		"All powers in a huge area slow by 60% and reveal themselves for 9s.",
		{ op = "mod", on = "area", mod = "slow", r = 140, pow = 0.6, dur = 9 },
		{ op = "reveal", what = "hidden", r = 260, dur = 9 },
	},
	{ "radius", 0.4 },
	"Star Drift|summon:none;Lullaby|field:slow;Heat Death|nova:freeze"
)
W(
	"WhiteDwarf",
	"White Dwarf",
	"Gravity",
	"Celestial",
	"V",
	"star",
	"FFFFFF",
	"9FF3FF",
	"orbit",
	"charge",
	"A teaspoon of it would ruin the table.",
	{
		"Event Horizon",
		40,
		"Nothing nearby can leave: powers are pinned around one point for 9s.",
		{ op = "mod", on = "area", mod = "anchor", r = 70, pow = 10, dur = 9 },
	},
	{ "energy", 0.42 },
	"Dense Shot|bolt:push;Collapse|pull:root;Supernova|blast:push"
)
W(
	"TheLongNote",
	"The Long Note",
	"Echo",
	"Celestial",
	"YV",
	"ribbon",
	"8CF0D2",
	"FFF3C4",
	"eight",
	"frequency",
	"It started before you were born. It is nearly done.",
	{
		"Sustain",
		40,
		"+60% energy and +60% recharge for 9s, then the song breathes.",
		{ op = "buff", stat = "energy", mul = 1.6, dur = 9 },
		{ op = "buff", stat = "recharge", mul = 1.6, dur = 9 },
		{ op = "debt", stat = "recharge", mul = 0.7, dur = 4, after = 9 },
	},
	{ "double", 0.45 },
	"Hum|beam:none;Resonate|field:weaken;Final Cadence|nova:silence"
)

---------------------------------------------------------------- ANOMALY
W(
	"ErrorChild",
	"Error Child",
	"Rift",
	"Anomaly",
	"YV",
	"glitchcube",
	"FF6B4A",
	"3BE8FF",
	"blink",
	"phase",
	"Two of its sides are on the inside of a different room.",
	{
		"Undefined",
		42,
		"Your next 5 shots ignore every rule a power has.",
		{ op = "shots", mod = "pierce", n = 5, pow = 0.5, dur = 16 },
		{ op = "mod", on = "area", mod = "open", r = 80, dur = 8 },
	},
	{ "pierce", 1 },
	"Null Shot|bolt:reverse;Clip|blink:none;Overflow|volley:reverse"
)
W(
	"UpsideMoon",
	"Upside Moon",
	"Gravity",
	"Anomaly",
	"FV",
	"moon",
	"CFC4FF",
	"FF6B4A",
	"tide",
	"coop",
	"Tides go out when it looks at you.",
	{
		"Low Tide",
		42,
		"Raises everything in a vast area and leaves it hanging for 8s.",
		{ op = "mod", on = "area", mod = "lift", r = 130, pow = 30, dur = 8 },
		{ op = "mod", on = "area", mod = "slow", r = 130, pow = 0.5, dur = 8 },
	},
	{ "energy", 0.45 },
	"Moonrock|blast:none;Low Gravity|field:lift;Moonfall|blast:root"
)

---------------------------------------------------------------- SECRET (puzzle or event gated)
W(
	"ReflectedOne",
	"The Reflected One",
	"Mirror",
	"Secret",
	"C",
	"shade",
	"E9F9FF",
	"7FD9FF",
	"drift",
	"mirror",
	"There is nobody standing next to you.",
	{
		"Behind You",
		38,
		"Steps through the nearest reflection: +80% crit energy for 10s.",
		{ op = "buff", stat = "crit", mul = 1.8, dur = 10 },
		{ op = "reveal", what = "real", r = 260, dur = 12 },
	},
	{ "crit", 0.6 },
	"Not Me|blink:none;Copy|summon:none;Which One|field:blind",
	{ secret = "CoastMirrorAlign" }
)
W(
	"GardenersKey",
	"The Gardener's Key",
	"Bloom",
	"Secret",
	"M",
	"key",
	"FFE58A",
	"7DBE6A",
	"hover",
	"quiet",
	"Somebody planted a door here once.",
	{
		"Unlock",
		36,
		"Opens every shield nearby for 8s and calms the area.",
		{ op = "mod", on = "area", mod = "open", r = 140, dur = 8 },
		{ op = "mod", on = "area", mod = "calm", r = 140, dur = 12 },
	},
	{ "bounty", 0.25 },
	"Turn|beam:root;Locked|trap:root;Every Door|nova:silence",
	{ secret = "MeadowTrail" }
)
W(
	"ThirteenthHour",
	"The Thirteenth Hour",
	"Chrono",
	"Secret",
	"K",
	"clockface",
	"FFE2A8",
	"2B2D52",
	"stutter",
	"rhythm",
	"Between twelve and one there is a small room.",
	{
		"Overtime",
		40,
		"Time stops for powers around you for 4s. You keep going.",
		{ op = "mod", on = "area", mod = "stop", r = 140, dur = 4 },
	},
	{ "recharge", 0.45 },
	"Minute Hand|beam:slow;Overtime|field:slow;Thirteen|nova:freeze",
	{ secret = "CanyonBells" }
)

---------------------------------------------------------------- ORIGIN
W(
	"FirstLight",
	"First Light",
	"Radiant",
	"Origin",
	"V",
	"engineheart",
	"FFF3C4",
	"9FF3FF",
	"orbit",
	"frequency",
	"The Engine's opening word.",
	{
		"Let There Be",
		48,
		"Everything is revealed, slowed and open for 10s.",
		{ op = "reveal", what = "hidden", r = 320, dur = 10 },
		{ op = "mod", on = "area", mod = "slow", r = 160, pow = 0.6, dur = 10 },
		{ op = "mod", on = "area", mod = "open", r = 160, dur = 10 },
	},
	{ "energy", 0.7 },
	"Ray|beam:blind;Dawn|heal:haste;Let There Be|nova:burn"
)
W(
	"FinalSilence",
	"Final Silence",
	"Rift",
	"Origin",
	"V",
	"impossible",
	"2B2D52",
	"FFF3C4",
	"eight",
	"coop",
	"The Engine's last word, which it never got to say.",
	{
		"Unmake",
		48,
		"For 12s your shots strike twice, pierce everything and chain.",
		{ op = "shots", mod = "double", n = 6, pow = 0.6, dur = 12 },
		{ op = "shots", mod = "pierce", n = 6, pow = 0.4, dur = 12 },
		{ op = "shots", mod = "chain", n = 6, pow = 0.5, dur = 12 },
	},
	{ "chain", 0.6 },
	"Erase|bolt:silence;Void Step|blink:none;Unmake|field:drain"
)

return { list = list, byId = byId, add = W }
