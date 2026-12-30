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
	"Flower",
	"Bloom",
	"Common",
	"M",
	"flower",
	"FF9EC4",
	"FFE58A",
	"hover",
	"body",
	"A happy flower. The first power most hunters catch.",
	{
		"Sleepy Pollen",
		18,
		"Pollen slows one power for 5s.",
		{ op = "mod", on = "target", mod = "slow", pow = 0.45, dur = 5 },
	},
	{ "stability", 0.10 },
	"Petal Shot|bolt:slow;Pollen Cloud|field:slow;Flower Burst|nova:root"
)
W(
	"Pebblehum",
	"Rock",
	"Gravity",
	"Common",
	"MF",
	"pebbles",
	"9FB4C9",
	"A98BFF",
	"hop",
	"body",
	"Three stones that hop around like one animal.",
	{ "Heavy Shots", 18, "Your next 3 shots land 30% heavier.", { op = "shots", mod = "heavy", n = 3, pow = 0.3, dur = 15 } },
	{ "energy", 0.06 },
	"Rock Throw|bolt:none;Ground Shake|nova:slow;Rockfall|blast:root"
)
W(
	"LanternMoth",
	"Light Bulb",
	"Radiant",
	"Common",
	"M",
	"bulb",
	"FFE27A",
	"FFF6D8",
	"drift",
	"body",
	"It lights up when it has a good idea.",
	{
		"Night Light",
		20,
		"Light powers fly toward your aim point for 6s.",
		{ op = "mod", on = "area", mod = "pull", r = 45, pow = 0.6, dur = 6, family = "Radiant" },
	},
	{ "zoom", 1 },
	"Spark|bolt:none;Bright Light|cone:blind;Big Flash|nova:blind"
)
W("PaperWren", "Paper", "Fold", "Common", "M", "paper", "FFF4E3", "FF8E72", "zigzag", "body", "One sheet of paper with a lot to say.", {
	"Paperweight",
	18,
	"Flattens one power, making it 40% easier to hit for 5s.",
	{ op = "mod", on = "target", mod = "flat", pow = 0.4, dur = 5 },
}, { "handling", 0.12 }, "Paper Cut|volley:none;Paper Slide|dash:none;Paper Storm|volley:silence")
W(
	"DewSprite",
	"Water",
	"Tide",
	"Common",
	"MF",
	"droplet",
	"5CC8FF",
	"DFFBFF",
	"hop",
	"body",
	"A drop of clean, cool water.",
	{ "Refill", 25, "Refills 40% of your rifle's energy.", { op = "refill", pow = 0.4 } },
	{ "capacity", 1 },
	"Splash|bolt:none;Water Shield|shield:none;Water Blast|cone:push"
)
W(
	"TickTot",
	"Gear",
	"Clockwork",
	"Common",
	"MK",
	"gear",
	"D9A05B",
	"FFE2A8",
	"stutter",
	"rhythm",
	"It turns and turns and never gets tired.",
	{ "Wind Up", 20, "Rifle recharges 40% faster for 6s.", { op = "buff", stat = "recharge", mul = 1.4, dur = 6 } },
	{ "recharge", 0.06 },
	"Gear Shot|bolt:none;Speed Up|heal:haste;Alarm|nova:silence"
)
W(
	"RootWhisper",
	"Plant",
	"Bloom",
	"Common",
	"F",
	"sprout",
	"7DBE6A",
	"C9F29B",
	"rise",
	"body",
	"Give it water and it will be your friend.",
	{ "Calm Down", 20, "Calms powers near your aim point for 8s.", { op = "mod", on = "area", mod = "calm", r = 35, dur = 8 } },
	{ "calm", 0.2 },
	"Thorn|bolt:slow;Root Trap|trap:root;Pull Up|blast:lift"
)
W(
	"GlassGnat",
	"Magnifier",
	"Mirror",
	"Common",
	"C",
	"magnifier",
	"BFEFFF",
	"FFCF6B",
	"zigzag",
	"body",
	"It makes small secrets look big.",
	{ "Find Weak Points", 18, "Shows weak points in view for 8s.", { op = "reveal", what = "weak", r = 160, dur = 8 } },
	{ "crit", 0.12 },
	"Glass Shot|volley:none;Shine|cone:blind;Hot Light|nova:burn"
)
W(
	"BubbleBuddy",
	"Bubble",
	"Tide",
	"Common",
	"O",
	"bubble",
	"7FE8F2",
	"FFC7F0",
	"swim",
	"shield",
	"Round, shiny and easy to pop.",
	{ "Pop", 18, "Opens one power's shield for 4s.", { op = "mod", on = "target", mod = "open", dur = 4 } },
	{ "energy", 0.08 },
	"Bubble Shot|bolt:lift;Bubble Wall|wall:none;Big Pop|blast:push"
)
W(
	"StaticMote",
	"Lightning",
	"Echo",
	"Common",
	"Y",
	"bolt",
	"FFE14D",
	"FF9A3D",
	"stutter",
	"body",
	"Fast, bright and very loud.",
	{ "Auto Tune", 16, "Matches your rifle to the target's frequency.", { op = "shots", mod = "tune", n = 4, pow = 0, dur = 20 } },
	{ "tune", 1 },
	"Lightning Shot|bolt:none;Electric Zone|field:silence;Thunder|nova:silence"
)
W(
	"ColdSnap",
	"Ice",
	"Frost",
	"Common",
	"MF",
	"icecube",
	"8FE0FF",
	"DDF7FF",
	"hover",
	"body",
	"A cold cube that can freeze anything.",
	{ "Freeze", 22, "Freezes one power solid for 2.5s.", { op = "mod", on = "target", mod = "stop", dur = 2.5 } },
	{ "chill", 0.12 },
	"Ice Shot|bolt:slow;Freeze Ring|nova:freeze;Deep Freeze|blast:freeze"
)
W(
	"CogCricket",
	"Spring",
	"Clockwork",
	"Common",
	"K",
	"spring",
	"FF8A5C",
	"7FE0C0",
	"hop",
	"rhythm",
	"Boing! It never sits still.",
	{ "Slow Beat", 18, "Rhythm windows stay open 60% longer for 10s.", { op = "mod", on = "area", mod = "open", r = 60, dur = 3 } },
	{ "recharge", 0.07 },
	"Spring Shot|bolt:push;Big Jump|leap:none;Bounce Bomb|blast:silence"
)

---------------------------------------------------------------- UNCOMMON
W(
	"SilenceGarden",
	"Mushroom",
	"Bloom",
	"Uncommon",
	"MF",
	"mushroom",
	"E9566B",
	"B7F5C8",
	"hover",
	"quiet",
	"Sleepy and quiet. Do not wake it up.",
	{
		"Sleep Dust",
		26,
		"A quiet bubble: sound-sensitive powers calm down and stop running for 9s.",
		{ op = "mod", on = "area", mod = "calm", r = 55, dur = 9 },
		{ op = "mod", on = "area", mod = "slow", r = 55, dur = 9, pow = 0.25 },
	},
	{ "calm", 0.4 },
	"Spore Shot|bolt:silence;Spore Cloud|field:silence;Mushroom Burst|nova:silence"
)
W("ReverseRain", "Rain", "Tide", "Uncommon", "FO", "droplet", "7FB8FF", "E3F4FF", "rise", "body", "This rain falls up.", {
	"Rain Lift",
	24,
	"Lifts everything near your aim point into the open for 7s.",
	{ op = "mod", on = "area", mod = "lift", r = 40, pow = 26, dur = 7 },
}, { "range", 0.08 }, "Raindrop|bolt:lift;Rising Rain|field:lift;Sky Flood|blast:lift")
W("SecondShadow", "Double", "Echo", "Uncommon", "FY", "pair", "7C8CFF", "FF9ED0", "drift", "body", "Two are better than one.", {
	"Double Hit",
	24,
	"Your next 3 hits repeat at 50% strength half a second later.",
	{ op = "shots", mod = "double", n = 3, pow = 0.5, dur = 18 },
}, { "double", 0.18 }, "Double Punch|bolt:none;Late Hit|mark:none;Double Strike|volley:weaken")
W(
	"LuckCompass",
	"Lucky Clover",
	"Radiant",
	"Uncommon",
	"MK",
	"clover",
	"54C878",
	"FFE27A",
	"orbit",
	"body",
	"Four leaves. Lots of luck.",
	{ "Lucky Find", 30, "Points to the most unusual thing nearby.", { op = "compass", dur = 12 } },
	{ "bounty", 0.05 },
	"Lucky Shot|bolt:none;Lucky Step|blink:haste;Lucky Friends|summon:none"
)
W(
	"OrbitMaker",
	"Telekinesis",
	"Gravity",
	"Uncommon",
	"FO",
	"brain",
	"FF9EC0",
	"9C7BFF",
	"orbit",
	"body",
	"Moves things using only the mind.",
	{
		"Mind Move",
		26,
		"Nearby powers circle your aim point, then hang still.",
		{ op = "mod", on = "area", mod = "orbit", r = 45, pow = 14, dur = 6 },
		{ op = "mod", on = "area", mod = "stop", r = 45, dur = 2, delay = 6 },
	},
	{ "radius", 0.10 },
	"Mind Throw|bolt:none;Mind Shield|shield:none;Mind Pull|pull:slow"
)
W(
	"MemoryGlass",
	"Camera",
	"Mirror",
	"Uncommon",
	"CF",
	"camera",
	"5B6BD6",
	"9FE8FF",
	"drift",
	"weakpoint",
	"It remembers everything it has seen.",
	{
		"Old Photos",
		28,
		"Shows glowing traces of rare powers that crossed this area recently.",
		{ op = "reveal", what = "traces", r = 260, dur = 12 },
	},
	{ "crit", 0.16 },
	"Photo Flash|bolt:none;Step Back|blink:none;Good Memory|heal:haste"
)
W(
	"PocketHorizon",
	"Zoom",
	"Rift",
	"Uncommon",
	"KY",
	"telescope",
	"4B7BE0",
	"FFD08A",
	"dash",
	"body",
	"It makes far things feel close.",
	{ "Long Shot", 26, "+45% effective range for 10s.", { op = "buff", stat = "range", mul = 1.45, dur = 10 } },
	{ "range", 0.12 },
	"Pull Shot|bolt:pull;Quick Step|blink:none;Zoom Pull|pull:root"
)
W("PaperUniverse", "Cards", "Fold", "Uncommon", "MY", "cards", "FF5C6E", "3D4C9C", "spiral", "body", "Pick a card. Any card.", {
	"Flat As A Card",
	26,
	"Every power near your aim point becomes flat and wide for 7s.",
	{ op = "mod", on = "area", mod = "flat", r = 45, pow = 0.8, dur = 7 },
}, { "radius", 0.14 }, "Card Throw|beam:none;Card Wall|wall:none;Card Trick|field:weaken")
W("FrostFern", "Snow", "Frost", "Uncommon", "FC", "snowheart", "CFF4FF", "7FE0C9", "hover", "weakpoint", "No two flakes are the same.", {
	"Snow Patch",
	25,
	"Snow slows everything inside by 55% for 7s.",
	{ op = "mod", on = "area", mod = "slow", r = 38, pow = 0.55, dur = 7 },
}, { "chill", 0.18 }, "Snow Shot|bolt:slow;Snow Zone|field:slow;Snowstorm|nova:freeze")
W(
	"GearHeron",
	"Robot",
	"Clockwork",
	"Uncommon",
	"K",
	"robot",
	"7FA6D9",
	"6BFFD0",
	"pendulum",
	"rhythm",
	"Beep boop. Ready to help.",
	{ "Steady Aim", 24, "+50% stability and no scope shake for 10s.", { op = "buff", stat = "stability", mul = 1.5, dur = 10 } },
	{ "stability", 0.18 },
	"Robot Laser|beam:none;Rocket Dash|dash:push;Power Punch|blast:silence"
)
W("TideLark", "Whirlpool", "Tide", "Uncommon", "O", "whirl", "2F9FE8", "8FE3FF", "swim", "body", "Round and round and down.", {
	"Pull In",
	24,
	"Pulls nearby powers toward your aim point for 6s.",
	{ op = "mod", on = "area", mod = "pull", r = 45, pow = 0.75, dur = 6 },
}, { "capacity", 1 }, "Water Spin|bolt:lift;Whirlpool Pull|pull:none;Giant Splash|cone:push")

---------------------------------------------------------------- RARE
W("TimeDebt", "Speed", "Chrono", "Rare", "KM", "shoe", "FF5C5C", "7FE0FF", "stutter", "rhythm", "So fast that time gets tired.", {
	"Super Speed",
	34,
	"6s of double recharge and +50% speed, then 4s of slowdown.",
	{ op = "buff", stat = "recharge", mul = 2, dur = 6 },
	{ op = "buff", stat = "speed", mul = 1.5, dur = 6 },
	{ op = "debt", stat = "recharge", mul = 0.6, dur = 4, after = 6 },
	{ op = "debt", stat = "speed", mul = 0.6, dur = 4, after = 6 },
}, { "recharge", 0.12 }, "Slow Shot|bolt:slow;Run Fast|heal:haste;Slow Zone|field:slow")
W(
	"GravityInk",
	"Black Hole",
	"Gravity",
	"Rare",
	"FO",
	"blackhole",
	"8A5CFF",
	"FFB35C",
	"drift",
	"body",
	"Everything falls in. Nothing comes out.",
	{
		"Dark Pull",
		28,
		"A small black hole drags powers in for 8s.",
		{ op = "mod", on = "area", mod = "pull", r = 60, pow = 1, dur = 8 },
	},
	{ "energy", 0.12 },
	"Dark Shot|bolt:blind;Strong Pull|field:pull;Swallow|pull:silence"
)
W(
	"ForgottenSeconds",
	"Rewind",
	"Chrono",
	"Rare",
	"KC",
	"rewind",
	"7FD8FF",
	"C9A9FF",
	"blink",
	"body",
	"Made a mistake? Go back.",
	{ "Go Back", 26, "Sends one power back along its own path for 4s.", { op = "mod", on = "target", mod = "rewind", dur = 4 } },
	{ "stability", 0.2 },
	"Time Shot|bolt:none;Undo|heal:none;Big Rewind|blast:reverse"
)
W(
	"ProbabilityBloom",
	"Future",
	"Dream",
	"Rare",
	"MY",
	"crystalball",
	"B79CFF",
	"FF9ED0",
	"eight",
	"body",
	"It shows what will happen next.",
	{
		"See The Future",
		28,
		"Shows three possible paths and marks the likeliest for 8s.",
		{ op = "reveal", what = "path", r = 220, dur = 8 },
	},
	{ "radius", 0.16 },
	"Guess Shots|volley:none;Lucky Shield|shield:haste;All At Once|volley:slow"
)
W(
	"LivingShadow",
	"Shadow",
	"Echo",
	"Rare",
	"FY",
	"shade",
	"6A5FC0",
	"FF9ED0",
	"dash",
	"body",
	"It follows you everywhere. It is friendly.",
	{
		"Shadow Hold",
		32,
		"A shadow friend holds one power, slowing it and stopping recovery for 9s.",
		{ op = "mod", on = "target", mod = "slow", pow = 0.5, dur = 9 },
		{ op = "mod", on = "target", mod = "still", dur = 9 },
	},
	{ "still", 1 },
	"Shadow Punch|bolt:none;Shadow Grab|pull:none;Shadow Friends|summon:slow"
)
W(
	"CloudWeaver",
	"Cloud",
	"Dream",
	"Rare",
	"MO",
	"cloud",
	"FFFFFF",
	"BFD9FF",
	"drift",
	"body",
	"Soft, white and good to stand on.",
	{ "Cloud Step", 30, "Makes a cloud platform under your aim point for 25s.", { op = "platform", dur = 25, size = 16 } },
	{ "range", 0.14 },
	"Puff|bolt:push;Cloud Jump|leap:none;Thick Fog|field:blind"
)
W("SecretFrequency", "Radar", "Echo", "Rare", "YC", "radar", "5FA8FF", "FF7FB0", "eight", "frequency", "Beep. Beep. It found something.", {
	"Scan",
	28,
	"Reveals hidden powers and tunes your next 5 shots.",
	{ op = "reveal", what = "hidden", r = 220, dur = 10 },
	{ op = "shots", mod = "tune", n = 5, pow = 0, dur = 20 },
}, { "tune", 1 }, "Ping|bolt:none;Jam Signal|field:silence;Signal Off|nova:silence")
W(
	"MirrorHunger",
	"Mirror",
	"Mirror",
	"Rare",
	"C",
	"mirror",
	"9FE8FF",
	"FF7FA8",
	"zigzag",
	"weakpoint",
	"What you throw at it comes back.",
	{
		"Save Misses",
		36,
		"For 20s, near misses are saved. Your next hit uses them all (5 at most).",
		{ op = "shots", mod = "bank", n = 5, pow = 0.28, dur = 20 },
	},
	{ "crit", 0.22 },
	"Mirror Bite|bolt:drain;Mirror Shield|shield:none;Mirror Beam|beam:drain"
)
W(
	"ClockworkKoi",
	"Battery",
	"Clockwork",
	"Rare",
	"KO",
	"battery",
	"3FD07A",
	"FFF3A0",
	"swim",
	"rhythm",
	"Fully charged and ready to go.",
	{ "Power Up", 28, "+35% capture energy for 8s.", { op = "buff", stat = "energy", mul = 1.35, dur = 8 } },
	{ "energy", 0.14 },
	"Spark Shots|volley:none;Power Pull|field:pull;Hot Beam|beam:burn"
)
W(
	"GlacierHeart",
	"Iceberg",
	"Frost",
	"Rare",
	"CO",
	"iceberg",
	"A6E6FF",
	"3C9BE8",
	"hover",
	"charge",
	"What you see is only the top.",
	{ "Freeze All", 30, "Freezes every power near your aim point for 3.5s.", { op = "mod", on = "area", mod = "stop", r = 34, dur = 3.5 } },
	{ "chill", 0.26 },
	"Ice Beam|beam:freeze;Ice Wall|wall:none;Iceberg Crash|blast:freeze"
)
W("LostKite", "Kite", "Fold", "Rare", "MF", "kite", "FF8E72", "FFF1DE", "comet", "body", "It loves windy days.", {
	"Strong Wind",
	26,
	"+60% movement speed for 8s and your shots reach further.",
	{ op = "buff", stat = "speed", mul = 1.6, dur = 8 },
	{ op = "buff", stat = "range", mul = 1.2, dur = 8 },
}, { "handling", 0.22 }, "String Shot|bolt:slow;Wind Dash|dash:haste;Wind Lift|blast:lift")
W("MossGolem", "Tree", "Bloom", "Rare", "F", "tree", "5FC46A", "FF6B6B", "burrow", "body", "Old, strong and full of apples.", {
	"Dig Up",
	30,
	"Lifts buried powers out of the ground and holds them for 4s.",
	{ op = "mod", on = "area", mod = "lift", r = 50, pow = 20, dur = 6 },
	{ op = "mod", on = "area", mod = "slow", r = 50, pow = 0.6, dur = 6 },
}, { "still", 1 }, "Branch Punch|cone:push;Bark Shield|shield:none;Root Field|field:root")

---------------------------------------------------------------- EPIC
W("RealityStitch", "Portal", "Rift", "Epic", "YC", "portal", "7C9BFF", "FF7FA8", "blink", "body", "One step here, one step there.", {
	"Two Portals",
	34,
	"Marks two points. For 14s your shots can enter one and leave the other.",
	{ op = "portal", kind = "pair", dur = 14 },
}, { "redirect", 0.4 }, "Portal Shot|beam:none;Portal Pull|pull:root;Portal Trap|field:root")
W(
	"EchoThief",
	"Copycat",
	"Echo",
	"Epic",
	"YF",
	"cat",
	"FFB35C",
	"4A3F8C",
	"dash",
	"illusion",
	"It copies everything you do.",
	{ "Copy Ability", 30, "Repeats your last ability at 65% strength.", { op = "echo", pow = 0.65 } },
	{ "double", 0.28 },
	"Copy Shot|bolt:none;Steal|dash:drain;Big Copy|nova:weaken"
)
W(
	"FrozenEcho",
	"Snowman",
	"Frost",
	"Epic",
	"CK",
	"snowman",
	"BFF0FF",
	"FF5C6E",
	"comet",
	"weakpoint",
	"Made of three snowballs and one carrot.",
	{
		"Build A Snowman",
		32,
		"A snowman copy of the target stays for 6s. Hitting it counts.",
		{ op = "mod", on = "target", mod = "ghost", dur = 6, pow = 0.7 },
	},
	{ "chill", 0.32 },
	"Snowball|bolt:freeze;Snowman Friend|summon:slow;Snow Bomb|nova:freeze"
)
W(
	"PhantomAnchor",
	"Magnet",
	"Gravity",
	"Epic",
	"OF",
	"magnet",
	"FF4D5E",
	"EEF2FF",
	"orbit",
	"body",
	"It pulls you close and does not let go.",
	{
		"Magnet Lock",
		30,
		"Holds one power near a point; it can only circle for 8s.",
		{ op = "mod", on = "target", mod = "anchor", pow = 9, dur = 8 },
	},
	{ "still", 1 },
	"Magnet Pull|bolt:pull;Magnet Trap|trap:root;Metal Crash|blast:slow"
)
W("ColorEater", "Paint", "Mirror", "Epic", "CY", "palette", "FF5C8A", "7FE0FF", "drift", "glimmer", "Every color you can think of.", {
	"No Color",
	30,
	"The world turns grey for 9s. Hidden things keep their color.",
	{ op = "reveal", what = "hidden", r = 260, dur = 9 },
	{ op = "reveal", what = "weak", r = 260, dur = 9 },
}, { "reveal", 1 }, "Paint Shot|bolt:blind;Grey Zone|field:blind;Color Drain|beam:drain")
W("LastLight", "Fire", "Radiant", "Epic", "KO", "flame", "FF6A2A", "FFD84A", "drift", "body", "Hot, bright and always hungry.", {
	"Keep Burning",
	34,
	"Powers about to escape stay 12s longer and stop recovering.",
	{ op = "mod", on = "area", mod = "extend", r = 120, dur = 12 },
	{ op = "mod", on = "area", mod = "still", r = 120, dur = 12 },
}, { "energy", 0.18 }, "Fireball|bolt:burn;Warm Up|heal:haste;Fire Burst|nova:burn")
W("GravityBlossom", "Gravity", "Gravity", "Epic", "FO", "moon", "A98BFF", "FFB35C", "spiral", "shield", "What goes up may stay up.", {
	"Gravity Field",
	32,
	"A growing field bends all movement around your aim point for 9s.",
	{ op = "mod", on = "area", mod = "orbit", r = 60, pow = 20, dur = 9 },
	{ op = "mod", on = "area", mod = "open", r = 60, dur = 5 },
}, { "radius", 0.24 }, "Gravity Shot|bolt:pull;Gravity Shield|shield:none;Float Zone|field:lift")
W("WanderingDoor", "Magic Door", "Rift", "Epic", "YK", "door", "5B6BD6", "FFD98A", "comet", "body", "Knock knock. Where will it open?", {
	"Open Door",
	32,
	"A floating door bends shots toward the nearest power for 14s.",
	{ op = "portal", kind = "wander", dur = 14 },
}, { "redirect", 0.55 }, "Door Knock|bolt:push;Door Step|blink:none;Door Slam|cone:silence")
W("NebulaRay", "Shark", "Tide", "Epic", "O", "shark", "4C7FC4", "2C5AA0", "swim", "weakpoint", "The fastest swimmer in the sky.", {
	"Shark Speed",
	28,
	"Your next 4 shots pass through scenery and hit 15% harder.",
	{ op = "shots", mod = "pierce", n = 4, pow = 0.15, dur = 16 },
}, { "pierce", 1 }, "Shark Bite|beam:slow;Shark Dash|dash:none;Big Splash|cone:lift")

---------------------------------------------------------------- LEGENDARY
W(
	"DimensionNeedle",
	"Laser",
	"Rift",
	"Legendary",
	"YV",
	"laser",
	"FF3B5C",
	"5A6488",
	"dash",
	"charge",
	"A red beam that goes through anything.",
	{
		"Super Laser",
		34,
		"Your next 3 charged shots ignore walls, shields and phases.",
		{ op = "shots", mod = "pierce", n = 3, pow = 0.45, dur = 20 },
		{ op = "mod", on = "target", mod = "open", dur = 6 },
	},
	{ "pierce", 1 },
	"Laser Beam|beam:none;Laser Dash|dash:none;Giant Laser|beam:silence"
)
W(
	"InfiniteFold",
	"Teleport",
	"Rift",
	"Legendary",
	"YV",
	"swirl",
	"6BE8FF",
	"B07BFF",
	"blink",
	"body",
	"Here. No, there!",
	{ "Blink", 20, "Teleport to the ground you are aiming at (160 studs).", { op = "fold", range = 160 } },
	{ "range", 0.24 },
	"Teleport Shot|bolt:none;Teleport Step|blink:haste;Turn Around|field:reverse"
)
W("HollowSun", "Sun", "Radiant", "Legendary", "KV", "sun", "FFB52E", "FFE27A", "hover", "weakpoint", "Big, warm and smiling.", {
	"Small Sun",
	36,
	"A small sun pulls light powers in and calls one to appear.",
	{ op = "mod", on = "area", mod = "pull", r = 80, pow = 0.9, dur = 9, family = "Radiant" },
	{ op = "lure", family = "Radiant" },
}, { "energy", 0.24 }, "Sun Shot|bolt:burn;Sun Ring|nova:burn;Sun Drop|blast:burn")
W(
	"DreamLeak",
	"Dream",
	"Dream",
	"Legendary",
	"OM",
	"rainbow",
	"FFD6F2",
	"FFE27A",
	"drift",
	"glimmer",
	"A rainbow from last night's dream.",
	{
		"Call A Dream",
		45,
		"Calls one dream power into this place.",
		{ op = "lure", family = "Dream" },
		{ op = "reveal", what = "hidden", r = 200, dur = 8 },
	},
	{ "bounty", 0.12 },
	"Sleepy Shot|bolt:slow;Dream Walk|field:reverse;Dream Lift|nova:lift",
	{ nightBias = true }
)
W("FracturedVoice", "Scream", "Echo", "Legendary", "YV", "megaphone", "FF7B4D", "FFE27A", "stutter", "frequency", "AAAAAAAH!", {
	"Loud Call",
	32,
	"Three echoes sweep outward, revealing the hidden and chaining your next 2 hits.",
	{ op = "reveal", what = "hidden", r = 300, dur = 10 },
	{ op = "shots", mod = "chain", n = 2, pow = 0.6, dur = 15 },
}, { "chain", 0.3 }, "Sound Shots|volley:none;Scream|cone:silence;Super Scream|nova:silence")
W("AuroraStag", "Snow Deer", "Frost", "Legendary", "FC", "stag", "9FF3FF", "9BE870", "comet", "quiet", "Where it walks, winter follows.", {
	"Winter Calm",
	34,
	"Freezes a wide area for 3s and calms everything in it.",
	{ op = "mod", on = "area", mod = "stop", r = 55, dur = 3 },
	{ op = "mod", on = "area", mod = "calm", r = 90, dur = 12 },
}, { "chill", 0.4 }, "Snow Blast|cone:freeze;Snow Charge|dash:freeze;Northern Lights|field:freeze")
W(
	"MidnightCarousel",
	"Spinner",
	"Clockwork",
	"Legendary",
	"KV",
	"top",
	"FF5C8A",
	"FFD24A",
	"orbit",
	"rhythm",
	"It spins and spins and never falls.",
	{
		"Spin Around",
		34,
		"Powers nearby circle in time; +40% energy while they do.",
		{ op = "mod", on = "area", mod = "orbit", r = 60, pow = 18, dur = 8 },
		{ op = "buff", stat = "energy", mul = 1.4, dur = 8 },
	},
	{ "recharge", 0.24 },
	"Spin Shot|bolt:push;Spin Dash|dash:none;Spin Pull|field:pull"
)

---------------------------------------------------------------- MYTHICAL
W(
	"TheUnwritten",
	"Magic",
	"Fold",
	"Mythical",
	"MFCKOYV",
	"magichat",
	"5A4DC0",
	"FF7FC8",
	"drift",
	"body",
	"Nobody knows what comes out of the hat.",
	{ "Magic Trick", 32, "Becomes whatever your hunting style needs most right now.", { op = "adaptive" } },
	{ "adaptive", 0.2 },
	"Magic Shot|bolt:none;Magic Heal|heal:haste;Magic Bomb|blast:silence"
)
W("LeviathanSeed", "Octopus", "Tide", "Mythical", "O", "octopus", "8A4DDB", "FFA3C4", "swim", "weakpoint", "Eight arms, one big hug.", {
	"Deep Water",
	36,
	"Drags the whole area under: heavy pull and 50% slow for 8s.",
	{ op = "mod", on = "area", mod = "pull", r = 90, pow = 0.8, dur = 8 },
	{ op = "mod", on = "area", mod = "slow", r = 90, pow = 0.5, dur = 8 },
}, { "energy", 0.32 }, "Arm Slap|cone:push;Eight Arms|pull:slow;Ink Cloud|field:drain")
W(
	"ParadoxCrown",
	"Time King",
	"Chrono",
	"Mythical",
	"KV",
	"crown",
	"FFD166",
	"7A5CFF",
	"blink",
	"illusion",
	"He rules yesterday and tomorrow.",
	{
		"Rewind All",
		38,
		"Rewinds every power near your aim point, then holds it.",
		{ op = "mod", on = "area", mod = "rewind", r = 60, dur = 4 },
		{ op = "mod", on = "area", mod = "stop", r = 60, dur = 2.5, delay = 4 },
	},
	{ "crit", 0.4 },
	"King Shot|bolt:slow;King Step|blink:haste;Time Flip|blast:reverse"
)
W(
	"GlassCathedral",
	"Diamond",
	"Mirror",
	"Mythical",
	"CV",
	"diamond",
	"6FE3FF",
	"FFFFFF",
	"hover",
	"mirror",
	"The hardest and shiniest of them all.",
	{
		"Split Shots",
		36,
		"Your next 4 hits split toward two more powers.",
		{ op = "shots", mod = "chain", n = 4, pow = 0.75, dur = 18 },
		{ op = "reveal", what = "weak", r = 200, dur = 12 },
	},
	{ "redirect", 0.8 },
	"Diamond Shots|volley:none;Diamond Shield|shield:none;Diamond Flash|nova:blind"
)

---------------------------------------------------------------- CELESTIAL
W(
	"SleepingGalaxy",
	"Galaxy",
	"Dream",
	"Celestial",
	"OV",
	"galaxy",
	"8A6BFF",
	"FFD9F2",
	"spiral",
	"glimmer",
	"A hundred billion stars in one power.",
	{
		"Star Sleep",
		40,
		"All powers in a huge area slow by 60% and reveal themselves for 9s.",
		{ op = "mod", on = "area", mod = "slow", r = 140, pow = 0.6, dur = 9 },
		{ op = "reveal", what = "hidden", r = 260, dur = 9 },
	},
	{ "radius", 0.4 },
	"Star Friends|summon:none;Sleep Zone|field:slow;Galaxy Freeze|nova:freeze"
)
W("WhiteDwarf", "Star", "Gravity", "Celestial", "V", "star", "FFE27A", "FFF6D8", "orbit", "charge", "A real star, small enough to catch.", {
	"No Escape",
	40,
	"Nothing nearby can leave: powers are pinned around one point for 9s.",
	{ op = "mod", on = "area", mod = "anchor", r = 70, pow = 10, dur = 9 },
}, { "energy", 0.42 }, "Star Shot|bolt:push;Star Pull|pull:root;Star Explosion|blast:push")
W("TheLongNote", "Music", "Echo", "Celestial", "YV", "note", "5FD6A8", "FF9ED0", "eight", "frequency", "The song that never ends.", {
	"Long Song",
	40,
	"+60% energy and +60% recharge for 9s, then a short rest.",
	{ op = "buff", stat = "energy", mul = 1.6, dur = 9 },
	{ op = "buff", stat = "recharge", mul = 1.6, dur = 9 },
	{ op = "debt", stat = "recharge", mul = 0.7, dur = 4, after = 9 },
}, { "double", 0.45 }, "Sound Beam|beam:none;Music Zone|field:weaken;Last Song|nova:silence")

---------------------------------------------------------------- ANOMALY
W(
	"ErrorChild",
	"Glitch",
	"Rift",
	"Anomaly",
	"YV",
	"glitchcube",
	"FF6B4A",
	"3BE8FF",
	"blink",
	"phase",
	"Oops. This was not supposed to be here.",
	{
		"Break The Rules",
		42,
		"Your next 5 shots ignore every rule a power has.",
		{ op = "shots", mod = "pierce", n = 5, pow = 0.5, dur = 16 },
		{ op = "mod", on = "area", mod = "open", r = 80, dur = 8 },
	},
	{ "pierce", 1 },
	"Glitch Shot|bolt:reverse;Glitch Step|blink:none;Glitch Storm|volley:reverse"
)
W("UpsideMoon", "Moon", "Gravity", "Anomaly", "FV", "crescent", "FFF0B8", "9FB8FF", "tide", "coop", "It lights up the night.", {
	"Zero Gravity",
	42,
	"Raises everything in a vast area and leaves it hanging for 8s.",
	{ op = "mod", on = "area", mod = "lift", r = 130, pow = 30, dur = 8 },
	{ op = "mod", on = "area", mod = "slow", r = 130, pow = 0.5, dur = 8 },
}, { "energy", 0.45 }, "Moon Rock|blast:none;Low Gravity|field:lift;Moon Drop|blast:root")

---------------------------------------------------------------- SECRET (puzzle or event gated)
W(
	"ReflectedOne",
	"Invisible",
	"Mirror",
	"Secret",
	"C",
	"invisible",
	"DDEBFF",
	"8C6BD6",
	"drift",
	"mirror",
	"You can only see its clothes.",
	{
		"Sneak Behind",
		38,
		"Steps through the nearest reflection: +80% crit energy for 10s.",
		{ op = "buff", stat = "crit", mul = 1.8, dur = 10 },
		{ op = "reveal", what = "real", r = 260, dur = 12 },
	},
	{ "crit", 0.6 },
	"Disappear|blink:none;Fake Copies|summon:none;Can't See Me|field:blind",
	{ secret = "CoastMirrorAlign" }
)
W("GardenersKey", "Golden Key", "Bloom", "Secret", "M", "key", "FFE58A", "7DBE6A", "hover", "quiet", "It opens every lock there is.", {
	"Unlock",
	36,
	"Opens every shield nearby for 8s and calms the area.",
	{ op = "mod", on = "area", mod = "open", r = 140, dur = 8 },
	{ op = "mod", on = "area", mod = "calm", r = 140, dur = 12 },
}, { "bounty", 0.25 }, "Key Beam|beam:root;Lock|trap:root;Open All|nova:silence", { secret = "MeadowTrail" })
W(
	"ThirteenthHour",
	"Time Stop",
	"Chrono",
	"Secret",
	"K",
	"clockface",
	"FFF1DA",
	"FF5C6E",
	"stutter",
	"rhythm",
	"Everybody freezes. Except you.",
	{
		"Stop Time",
		40,
		"Time stops for powers around you for 4s. You keep going.",
		{ op = "mod", on = "area", mod = "stop", r = 140, dur = 4 },
	},
	{ "recharge", 0.45 },
	"Clock Beam|beam:slow;Slow Time|field:slow;Time Stop|nova:freeze",
	{ secret = "CanyonBells" }
)

---------------------------------------------------------------- ORIGIN
W(
	"FirstLight",
	"Light",
	"Radiant",
	"Origin",
	"V",
	"radiance",
	"FFE27A",
	"FFF6D8",
	"orbit",
	"frequency",
	"The very first light in the world.",
	{
		"Full Light",
		48,
		"Everything is revealed, slowed and open for 10s.",
		{ op = "reveal", what = "hidden", r = 320, dur = 10 },
		{ op = "mod", on = "area", mod = "slow", r = 160, pow = 0.6, dur = 10 },
		{ op = "mod", on = "area", mod = "open", r = 160, dur = 10 },
	},
	{ "energy", 0.7 },
	"Light Beam|beam:blind;Sunrise|heal:haste;Light Explosion|nova:burn"
)
W("FinalSilence", "Darkness", "Rift", "Origin", "V", "darkness", "2E2650", "B06BFF", "eight", "coop", "When it comes, the lights go out.", {
	"Dark Power",
	48,
	"For 12s your shots strike twice, pierce everything and chain.",
	{ op = "shots", mod = "double", n = 6, pow = 0.6, dur = 12 },
	{ op = "shots", mod = "pierce", n = 6, pow = 0.4, dur = 12 },
	{ op = "shots", mod = "chain", n = 6, pow = 0.5, dur = 12 },
}, { "chain", 0.6 }, "Dark Bolt|bolt:silence;Dark Step|blink:none;Dark Zone|field:drain")

return { list = list, byId = byId, add = W }
