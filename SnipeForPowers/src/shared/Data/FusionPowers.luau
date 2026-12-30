--!nonstrict
-- Fusion-only entities. They never spawn in the wild; dims = "" marks them.
return function(W: any)
	W(
		"BorrowedTomorrow",
		"Fast Forward",
		"Chrono",
		"Epic",
		"",
		"forward",
		"FFB27A",
		"7FE0FF",
		"stutter",
		"rhythm",
		"Skip to the good part.",
		{
			"Turbo",
			30,
			"Triple recharge for 5s, then a small slowdown.",
			{ op = "buff", stat = "recharge", mul = 3, dur = 5 },
			{ op = "debt", stat = "recharge", mul = 0.75, dur = 3, after = 5 },
		},
		{ "recharge", 0.3 },
		"Fast Shots|volley:slow;Fast Start|blink:haste;Time Crash|blast:slow"
	)
	W("SkyArchitect", "Castle", "Gravity", "Epic", "", "castle", "C9B8F2", "FF6B8A", "hover", "body", "A castle that lives in the sky.", {
		"Sky Floor",
		26,
		"Builds a large platform for 40s and pulls powers toward it.",
		{ op = "platform", dur = 40, size = 26 },
		{ op = "mod", on = "area", mod = "pull", r = 70, pow = 0.6, dur = 8 },
	}, { "range", 0.28 }, "Stone Shot|bolt:push;Castle Wall|wall:none;Sky Lift|blast:lift")
	W(
		"ReflectionBeast",
		"Vampire Bat",
		"Echo",
		"Legendary",
		"",
		"bat",
		"5A3F8C",
		"E0455E",
		"dash",
		"weakpoint",
		"It hears you before it sees you.",
		{
			"Night Hunt",
			32,
			"Saves misses, slows the target and stops its recovery.",
			{ op = "shots", mod = "bank", n = 5, pow = 0.4, dur = 20 },
			{ op = "mod", on = "target", mod = "still", dur = 12 },
			{ op = "mod", on = "target", mod = "slow", pow = 0.5, dur = 12 },
		},
		{ "crit", 0.42 },
		"Vampire Bite|cone:drain;Bat Dash|dash:none;Drain Zone|field:drain"
	)
	W(
		"ImpossiblePassage",
		"Double Portal",
		"Rift",
		"Legendary",
		"",
		"doubleportal",
		"4DA3FF",
		"FF8A3D",
		"blink",
		"body",
		"In through blue, out through orange.",
		{
			"Portal Party",
			30,
			"Two linked portals AND a door that finds powers for 16s.",
			{ op = "portal", kind = "pair", dur = 16 },
			{ op = "portal", kind = "wander", dur = 16 },
		},
		{ "redirect", 0.9 },
		"Double Beam|beam:push;Portal Jump|blink:haste;Lost Portal|pull:reverse"
	)
	W("BlackSunrise", "Black Sun", "Radiant", "Mythical", "", "eclipse", "FFB52E", "FF5C3D", "hover", "body", "A sun that shines dark.", {
		"Dark Day",
		38,
		"The color goes away, light powers rush in, hidden things glow.",
		{ op = "reveal", what = "hidden", r = 300, dur = 10 },
		{ op = "mod", on = "area", mod = "pull", r = 100, pow = 1, dur = 9 },
	}, { "energy", 0.4 }, "Dark Ray|beam:blind;Dark Cloud|field:blind;Black Sun Bomb|blast:burn")
	W("LostDream", "Sleep", "Dream", "Legendary", "", "pillow", "BFD4FF", "9C7BFF", "drift", "glimmer", "Five more minutes, please.", {
		"Good Night",
		34,
		"Shows traces of rare powers and calls a dream power.",
		{ op = "reveal", what = "traces", r = 340, dur = 14 },
		{ op = "lure", family = "Dream" },
	}, { "bounty", 0.2 }, "Pillow Shot|bolt:silence;Nap|heal:none;Sleepwalk|field:reverse")
	W(
		"FloatingGarden",
		"Garden",
		"Bloom",
		"Epic",
		"",
		"island",
		"7FD67A",
		"FF9EC4",
		"rise",
		"body",
		"A small garden that learned to fly.",
		{
			"Garden Lift",
			28,
			"Lifts and orbits a wide area for 9s.",
			{ op = "mod", on = "area", mod = "lift", r = 70, pow = 24, dur = 9 },
			{ op = "mod", on = "area", mod = "orbit", r = 70, pow = 14, dur = 9 },
		},
		{ "radius", 0.3 },
		"Seed Shot|bolt:lift;Plant Wall|wall:none;Flower Lift|field:lift"
	)
	W(
		"EchoColony",
		"Echo",
		"Echo",
		"Epic",
		"",
		"echo",
		"7FE8D0",
		"4C8CFF",
		"orbit",
		"body",
		"Hello... hello... hello...",
		{ "Echo Shots", 30, "Your next 5 hits echo at 70% strength.", { op = "shots", mod = "double", n = 5, pow = 0.7, dur = 18 } },
		{ "double", 0.4 },
		"Echo Shot|volley:none;Echo Friends|summon:none;Loud Echo|nova:push"
	)
	W(
		"PermafrostClock",
		"Frozen Time",
		"Frost",
		"Legendary",
		"",
		"clockface",
		"CFF4FF",
		"FFC98A",
		"stutter",
		"rhythm",
		"The clock is too cold to move.",
		{ "Long Freeze", 34, "Freezes a wide area for 5s.", { op = "mod", on = "area", mod = "stop", r = 60, dur = 5 } },
		{ "chill", 0.5 },
		"Cold Shot|bolt:freeze;Cold Zone|field:freeze;Frozen Clock|nova:freeze"
	)
	W(
		"PaperLeviathan",
		"Paper Dragon",
		"Fold",
		"Mythical",
		"",
		"dragon",
		"FFF4E3",
		"FF5C5C",
		"swim",
		"weakpoint",
		"Big, scary and made of paper.",
		{
			"Paper Crush",
			36,
			"Flattens and drags a huge area for 9s.",
			{ op = "mod", on = "area", mod = "flat", r = 110, pow = 1, dur = 9 },
			{ op = "mod", on = "area", mod = "pull", r = 110, pow = 0.6, dur = 9 },
		},
		{ "radius", 0.45 },
		"Paper Fire|volley:slow;Paper Wrap|pull:root;Paper Wings|cone:push"
	)
	W(
		"ClockworkForest",
		"Metal Tree",
		"Clockwork",
		"Epic",
		"",
		"metaltree",
		"E0A45E",
		"9BE870",
		"pendulum",
		"rhythm",
		"Its leaves are made of gears.",
		{
			"Metal Power",
			28,
			"+35% energy, and every rhythm power nearby stays open.",
			{ op = "buff", stat = "energy", mul = 1.35, dur = 10 },
			{ op = "mod", on = "area", mod = "open", r = 80, dur = 6 },
		},
		{ "recharge", 0.26 },
		"Metal Leaves|volley:none;Metal Roots|trap:root;Hot Metal|blast:burn"
	)
	W("GlassTide", "Giant Wave", "Tide", "Legendary", "", "wave", "2F8CE8", "9FE8FF", "swim", "weakpoint", "Grab your surfboard.", {
		"Wave Shots",
		32,
		"Pierces, chains, and shows every weak point.",
		{ op = "shots", mod = "chain", n = 4, pow = 0.6, dur = 16 },
		{ op = "reveal", what = "weak", r = 240, dur = 14 },
	}, { "pierce", 1 }, "Wave Hit|cone:none;Smooth Water|shield:none;Wave Crash|beam:push")
	W(
		"MoonOrchard",
		"Moon Garden",
		"Bloom",
		"Mythical",
		"",
		"moon",
		"9BE870",
		"CFC4FF",
		"tide",
		"body",
		"Trees that only grow on the moon.",
		{
			"Moon Bonus",
			38,
			"Next capture pays +60%; everything nearby floats.",
			{ op = "bounty", pow = 0.6, dur = 30 },
			{ op = "mod", on = "area", mod = "lift", r = 90, pow = 22, dur = 8 },
		},
		{ "bounty", 0.35 },
		"Moon Seed|bolt:root;Moon Heal|heal:none;Moon Lift|blast:lift"
	)
	W(
		"StaticSaint",
		"Angel",
		"Echo",
		"Legendary",
		"",
		"angel",
		"CFE8FF",
		"7FD8FF",
		"stutter",
		"frequency",
		"It looks after good hunters.",
		{
			"Angel Help",
			30,
			"Tunes your next 8 shots and reveals the hidden.",
			{ op = "shots", mod = "tune", n = 8, pow = 0.2, dur = 25 },
			{ op = "reveal", what = "hidden", r = 280, dur = 12 },
		},
		{ "tune", 1 },
		"Halo Shot|bolt:silence;Angel Shield|shield:haste;Angel Beam|beam:silence"
	)
	W("KiteOfHours", "Paper Plane", "Fold", "Epic", "", "plane", "FFFFFF", "FF7B5C", "comet", "body", "Fold, throw, fly.", {
		"Fly Fast",
		28,
		"+70% speed and +30% recharge for 9s.",
		{ op = "buff", stat = "speed", mul = 1.7, dur = 9 },
		{ op = "buff", stat = "recharge", mul = 1.3, dur = 9 },
	}, { "handling", 0.35 }, "Plane Shots|volley:slow;Glide|leap:haste;Slow Sky|field:slow")
	W(
		"NightLibrary",
		"Magic Book",
		"Dream",
		"Mythical",
		"",
		"book",
		"FFE27A",
		"5A3FC0",
		"drift",
		"body",
		"Every page is a different spell.",
		{
			"Quiet Reading",
			36,
			"Calms and slows a vast area and repeats your last ability.",
			{ op = "mod", on = "area", mod = "calm", r = 150, dur = 14 },
			{ op = "mod", on = "area", mod = "slow", r = 150, pow = 0.4, dur = 10 },
			{ op = "echo", pow = 0.6 },
		},
		{ "adaptive", 0.3 },
		"Word Shot|bolt:silence;Book Wall|wall:none;Be Quiet|nova:silence"
	)
	W("CompassRose", "Compass", "Radiant", "Epic", "", "compass", "FF7FA8", "FFD166", "orbit", "body", "It always knows the way.", {
		"Find Everything",
		28,
		"Finds the unusual and marks every weak point.",
		{ op = "compass", dur = 15 },
		{ op = "reveal", what = "weak", r = 260, dur = 15 },
	}, { "bounty", 0.16 }, "Arrow Shots|volley:none;North Dash|dash:haste;Fire Ring|nova:burn")
	W(
		"TideEngine",
		"Steam Train",
		"Clockwork",
		"Legendary",
		"",
		"train",
		"3F9FC4",
		"FF8A5C",
		"orbit",
		"rhythm",
		"Choo choo! Full steam ahead.",
		{
			"Full Steam",
			32,
			"Refills your rifle and doubles recharge for 6s.",
			{ op = "refill", pow = 1 },
			{ op = "buff", stat = "recharge", mul = 2, dur = 6 },
		},
		{ "capacity", 3 },
		"Steam Jet|cone:push;Steam Pull|field:pull;Steam Explosion|blast:push"
	)
	W(
		"SilentStorm",
		"Tornado",
		"Gravity",
		"Legendary",
		"",
		"tornado",
		"8C9CC8",
		"C4D0EA",
		"spiral",
		"quiet",
		"It picks up everything on its way.",
		{
			"Eye Of The Storm",
			34,
			"Spins, calms and quiets a wide area for 9s.",
			{ op = "mod", on = "area", mod = "orbit", r = 85, pow = 22, dur = 9 },
			{ op = "mod", on = "area", mod = "still", r = 85, dur = 9 },
		},
		{ "still", 1 },
		"Wind Shot|bolt:silence;Wind Shield|shield:none;Super Tornado|field:silence"
	)
	W("GhostLantern", "Ghost", "Radiant", "Epic", "", "ghost", "F2F0FF", "8FF0D0", "drift", "body", "Boo! It only wants to play.", {
		"Ghost Copy",
		28,
		"A frozen copy of the target glows for 8s; hitting it counts.",
		{ op = "mod", on = "target", mod = "ghost", dur = 8, pow = 0.85 },
	}, { "reveal", 1 }, "Ghost Fire|bolt:burn;Ghost Friend|summon:slow;Boo|nova:blind")
	W(
		"FoldedStar",
		"Ninja Star",
		"Fold",
		"Celestial",
		"",
		"shuriken",
		"3D4C7C",
		"9FD8FF",
		"blink",
		"charge",
		"Folded from paper, sharp as steel.",
		{
			"Ninja Trick",
			40,
			"Flattens and holds everything around one point for 9s.",
			{ op = "mod", on = "area", mod = "flat", r = 90, pow = 1, dur = 9 },
			{ op = "mod", on = "area", mod = "anchor", r = 90, pow = 8, dur = 9 },
		},
		{ "energy", 0.5 },
		"Ninja Stars|volley:none;Ninja Rest|heal:haste;Ninja Bomb|blast:push"
	)
	W("DeepChoir", "Jelly King", "Tide", "Celestial", "", "jelly", "2E7FBF", "8CF0D2", "swim", "frequency", "The king of the deep sea.", {
		"Royal Power",
		40,
		"+70% energy for 10s and your hits chain.",
		{ op = "buff", stat = "energy", mul = 1.7, dur = 10 },
		{ op = "shots", mod = "chain", n = 5, pow = 0.7, dur = 12 },
	}, { "chain", 0.5 }, "Jelly Beam|beam:slow;Jelly Shield|shield:none;Jelly Sting|field:drain")
	W("SecondGenesis", "Life", "Bloom", "Anomaly", "", "heart", "FF5C7A", "8CF0A0", "spiral", "body", "It makes everything grow again.", {
		"New Life",
		44,
		"Everything opens, slows and is revealed; your next capture pays double.",
		{ op = "mod", on = "area", mod = "open", r = 140, dur = 10 },
		{ op = "mod", on = "area", mod = "slow", r = 140, pow = 0.5, dur = 10 },
		{ op = "bounty", pow = 1, dur = 30 },
	}, { "adaptive", 0.5 }, "Life Shot|bolt:drain;Heal|heal:haste;Life Burst|nova:lift")
	W(
		"ParallelHunter",
		"Clone",
		"Rift",
		"Anomaly",
		"",
		"clone",
		"4C7FE8",
		"7FE0FF",
		"blink",
		"phase",
		"It has your rifle. It has your aim.",
		{
			"Clone Shots",
			42,
			"For 10s another you repeats every hit at 90%.",
			{ op = "shots", mod = "double", n = 10, pow = 0.9, dur = 10 },
		},
		{ "double", 0.6 },
		"Two Shots|volley:none;Swap Places|blink:none;Clone Attack|summon:drain"
	)
	W(
		"OriginChord",
		"Infinity",
		"Echo",
		"Origin",
		"",
		"infinity",
		"FFF0B8",
		"8A5CFF",
		"eight",
		"frequency",
		"Light and Darkness together, forever.",
		{
			"All Powers",
			50,
			"All shot effects at once, everything open, for 12s.",
			{ op = "shots", mod = "double", n = 8, pow = 0.8, dur = 12 },
			{ op = "shots", mod = "chain", n = 8, pow = 0.6, dur = 12 },
			{ op = "shots", mod = "pierce", n = 8, pow = 0.5, dur = 12 },
			{ op = "mod", on = "area", mod = "open", r = 200, dur = 12 },
		},
		{ "adaptive", 0.8 },
		"Infinity Beam|beam:weaken;Infinity Shield|shield:haste;Infinity Blast|nova:lift"
	)
end
