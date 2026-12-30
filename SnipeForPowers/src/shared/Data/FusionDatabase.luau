--!nonstrict
-- Deterministic recipes. Order never matters. Results are strictly rarer than their ingredients' average,
-- cost credits + shards, and fusion-only powers recycle for less than their ingredients: no loops, no profit.
local recipes: { any } = {}
local byPair: { [string]: any } = {}
local function key(a: string, b: string): string
	return if a < b then a .. "+" .. b else b .. "+" .. a
end
local function R(a, b, out, credits, shards, hint)
	local r = { id = out, a = a, b = b, result = out, credits = credits, shards = shards, hint = hint }
	assert(not byPair[key(a, b)], "duplicate recipe " .. key(a, b))
	table.insert(recipes, r); byPair[key(a, b)] = r
end
R("DewSprite", "ColdSnap", "FrostFern", 120, 0, "Morning water, one cold second.") -- starter recipe
R("PaperWren", "PetalWink", "PaperUniverse", 150, 0, "Fold something that blinks.") -- starter recipe
R("Pebblehum", "LanternMoth", "OrbitMaker", 150, 0, "Give a stone something to circle.") -- starter recipe
R("TimeDebt", "ForgottenSeconds", "BorrowedTomorrow", 900, 10, "What you owe, plus what you lost.")
R("GravityInk", "CloudWeaver", "SkyArchitect", 900, 10, "Draw on the weather.")
R("LivingShadow", "MirrorHunger", "ReflectionBeast", 1400, 16, "A friendly shape meets a hungry glass.")
R("RealityStitch", "WanderingDoor", "ImpossiblePassage", 3500, 28, "Sew a door to another door.")
R("HollowSun", "ColorEater", "BlackSunrise", 9000, 50, "Feed colour to a false dawn.")
R("MemoryGlass", "DreamLeak", "LostDream", 4200, 30, "Remember something you only slept through.")
R("ReverseRain", "GravityBlossom", "FloatingGarden", 2600, 18, "Water a flower from below.")
R("EchoThief", "SecondShadow", "EchoColony", 2400, 18, "Steal from something that is always late.")
R("GlacierHeart", "TimeDebt", "PermafrostClock", 2600, 20, "Freeze a loan.")
R("PaperUniverse", "LeviathanSeed", "PaperLeviathan", 12000, 60, "Something enormous, on one sheet.")
R("GearHeron", "MossGolem", "ClockworkForest", 1200, 14, "Wind up something ancient and green.")
R("NebulaRay", "GlassGnat", "GlassTide", 3200, 24, "A wave that admires itself.")
R("UpsideMoon", "ProbabilityBloom", "MoonOrchard", 16000, 70, "Plant every maybe under a wrong moon.")
R("StaticMote", "SecretFrequency", "StaticSaint", 1600, 18, "Pray to the hiss between stations.")
R("LostKite", "TickTot", "KiteOfHours", 900, 10, "Fly the afternoon.")
R("TheUnwritten", "DreamLeak", "NightLibrary", 14000, 60, "Shelve a dream nobody finished.")
R("LuckCompass", "ProbabilityBloom", "CompassRose", 1100, 12, "Every direction, all likely.")
R("ClockworkKoi", "TideLark", "TideEngine", 1500, 16, "Gears that swim beside songs that swim.")
R("SilenceGarden", "OrbitMaker", "SilentStorm", 2400, 24, "Something quiet that goes around.")
R("LastLight", "PhantomAnchor", "GhostLantern", 2600, 18, "Hold a light down where ships never were.")
R("WhiteDwarf", "PaperWren", "FoldedStar", 26000, 110, "The heaviest thing, the lightest wing.")
R("BubbleBuddy", "TheLongNote", "DeepChoir", 26000, 110, "Teach a bubble to hold a note.")
R("GardenersKey", "HollowSun", "SecondGenesis", 45000, 200, "Unlock a sunrise in the garden.")
R("ErrorChild", "SecondShadow", "ParallelHunter", 42000, 190, "Late to a place that isn't.")
R("FirstLight", "FinalSilence", "OriginChord", 150000, 600, "The first word and the last one.")
return { list = recipes, key = key, find = function(a: string, b: string) return byPair[key(a, b)] end }
