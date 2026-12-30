--!nonstrict
-- Fourteen secrets. `kind`: touch = reach it, node = shoot it, order = shoot nodes in order, trail = follow lights.
local list = {
	{ id = "NexusUnderside", dim = "Nexus", kind = "touch", name = "Under the Plaza", hint = "The hub has a cellar with no stairs.", reward = { credits = 200, shards = 3 } },
	{ id = "NexusTreehouse", dim = "Nexus", kind = "touch", name = "The Quiet Roof", hint = "One rooftop has a chair on it.", reward = { credits = 200, shards = 3 } },
	{ id = "MeadowTrail", dim = "Meadows", kind = "trail", steps = 5, name = "The Planted Lights", hint = "Walk where the small lights walk.", reward = { credits = 400, shards = 5, tokens = 1 }, unlocks = "GardenersKey" },
	{ id = "MeadowWaterfall", dim = "Meadows", kind = "touch", name = "Behind the Falls", hint = "Water keeps the oldest secrets.", reward = { credits = 250, shards = 3 } },
	{ id = "ForestCrown", dim = "Forest", kind = "touch", name = "The Buried Crown", hint = "The tallest tree has its roots in the clouds.", reward = { credits = 900, shards = 6 } },
	{ id = "ForestLantern", dim = "Forest", kind = "node", name = "The Wrong Lantern", hint = "One lantern hangs up instead of down.", reward = { credits = 900, shards = 6 } },
	{ id = "CoastMirrorAlign", dim = "Coast", kind = "order", steps = 3, name = "Three Mirrors", hint = "Shoot the mirrors: tall, small, broken.", reward = { credits = 4000, shards = 14, tokens = 1 }, unlocks = "ReflectedOne" },
	{ id = "CoastGrotto", dim = "Coast", kind = "touch", name = "The Glass Grotto", hint = "Below the far glass, light goes in and stays.", reward = { credits = 3000, shards = 10 } },
	{ id = "CanyonBells", dim = "Canyon", kind = "order", steps = 4, name = "The Forgotten Order", hint = "Smallest bell first, and climb.", reward = { credits = 9000, shards = 22, tokens = 2 }, unlocks = "ThirteenthHour" },
	{ id = "CanyonCog", dim = "Canyon", kind = "touch", name = "The Cog That Doesn't", hint = "One gear is standing still. Go and ask it why.", reward = { credits = 7000, shards = 16 } },
	{ id = "OceanPearl", dim = "Ocean", kind = "node", name = "The Drowned Pearl", hint = "The moon under the water has an eye.", reward = { credits = 16000, shards = 26, tokens = 1 } },
	{ id = "CityElevator", dim = "City", kind = "touch", name = "Floor Zero", hint = "An elevator stopped between two floors.", reward = { credits = 38000, shards = 40, tokens = 2 } },
	{ id = "CityBillboard", dim = "City", kind = "node", name = "Advertisement", hint = "A billboard is selling yesterday.", reward = { credits = 38000, shards = 40, tokens = 2 } },
	{ id = "VaultSeals", dim = "Vault", kind = "order", steps = 3, name = "The Three Seals", hint = "Gold, then cyan, then the one with no colour.", reward = { credits = 120000, shards = 120, tokens = 6 } },
}
local byId: { [string]: any } = {}
for _, s in list do byId[s.id] = s end
return { list = list, byId = byId }
