--!nonstrict
-- Deterministic recipes. Order never matters. Results are strictly rarer than their ingredients' average,
-- cost credits + shards, and fusion-only powers recycle for less than their ingredients: no loops, no profit.
local recipes: { any } = {}
local byPair: { [string]: any } = {}
local function key(a: string, b: string): string return if a < b then a .. "+" .. b else b .. "+" .. a end
local function R(a, b, out, credits, shards, hint)
	local r = { id = out, a = a, b = b, result = out, credits = credits, shards = shards, hint = hint }
	assert(not byPair[key(a, b)], "duplicate recipe " .. key(a, b))
	table.insert(recipes, r)
	byPair[key(a, b)] = r
end
R("DewSprite", "ColdSnap", "FrostFern", 120, 0, "Water that got very, very cold.") -- starter recipe
R("PaperWren", "PetalWink", "PaperUniverse", 150, 0, "Paper with something pretty on it.") -- starter recipe
R("Pebblehum", "LanternMoth", "OrbitMaker", 150, 0, "A bright idea strong enough to lift stones.") -- starter recipe
R("TimeDebt", "ForgottenSeconds", "BorrowedTomorrow", 900, 10, "Go very fast, but not backwards.")
R("GravityInk", "CloudWeaver", "SkyArchitect", 900, 10, "Strong pull below, soft white floor above.")
R("LivingShadow", "MirrorHunger", "ReflectionBeast", 1400, 16, "A shadow that has no reflection.")
R("RealityStitch", "WanderingDoor", "ImpossiblePassage", 3500, 28, "One way in needs one way out.")
R("HollowSun", "ColorEater", "BlackSunrise", 9000, 50, "Paint the sun.")
R("MemoryGlass", "DreamLeak", "LostDream", 4200, 30, "A picture from last night.")
R("ReverseRain", "GravityBlossom", "FloatingGarden", 2600, 18, "Rain, and ground that floats.")
R("EchoThief", "SecondShadow", "EchoColony", 2400, 18, "Copy it. Then do it twice.")
R("GlacierHeart", "TimeDebt", "PermafrostClock", 2600, 20, "So cold that even speed stops.")
R("PaperUniverse", "LeviathanSeed", "PaperLeviathan", 12000, 60, "A deck of cards and a monster.")
R("GearHeron", "MossGolem", "ClockworkForest", 1200, 14, "A machine that grows leaves.")
R("NebulaRay", "GlassGnat", "GlassTide", 3200, 24, "Make the water around a big fin look bigger.")
R("UpsideMoon", "ProbabilityBloom", "MoonOrchard", 16000, 70, "What will the moon look like tomorrow?")
R("StaticMote", "SecretFrequency", "StaticSaint", 1600, 18, "A bright signal from the sky.")
R("LostKite", "TickTot", "KiteOfHours", 900, 10, "Give a kite an engine.")
R("TheUnwritten", "DreamLeak", "NightLibrary", 14000, 60, "Magic you can read before bed.")
R("LuckCompass", "ProbabilityBloom", "CompassRose", 1100, 12, "Luck that knows where to go.")
R("ClockworkKoi", "TideLark", "TideEngine", 1500, 16, "Power and water, going round.")
R("SilenceGarden", "OrbitMaker", "SilentStorm", 2400, 24, "Spores, lifted and spun by the mind.")
R("LastLight", "PhantomAnchor", "GhostLantern", 2600, 18, "A cold fire that something is pulling on.")
R("WhiteDwarf", "PaperWren", "FoldedStar", 26000, 110, "Fold a star.")
R("BubbleBuddy", "TheLongNote", "DeepChoir", 26000, 110, "A bubble that sings like a king.")
R("GardenersKey", "HollowSun", "SecondGenesis", 45000, 200, "Open the door for the sun.")
R("ErrorChild", "SecondShadow", "ParallelHunter", 42000, 190, "A mistake that made two of you.")
R("FirstLight", "FinalSilence", "OriginChord", 150000, 600, "The brightest and the darkest.")
return { list = recipes, key = key, find = function(a: string, b: string) return byPair[key(a, b)] end }
