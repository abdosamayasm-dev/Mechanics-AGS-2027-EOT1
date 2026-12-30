--!nonstrict
-- Cooperative stabilisation encounters. Health scales with players present, never below a solo-possible floor.
return { list = {
	{ id = "ClockEater", name = "The Clock Eater", dim = "Canyon", icon = "⚙", color = Color3.fromHex("FFC98A"), offset = Vector3.new(0, 70, -170), scale = 1,
		energy = 1600, perPlayer = 900, time = 240, reward = { credits = 2600, shards = 30, tokens = 3 },
		text = "It swallows seconds. Hit each hour-stone only while it glows gold.",
		phases = { { name = "Wind-Up", rule = "window", nodes = 4, tip = "Stones glow gold in turn. Shoot the gold one." }, { name = "Double Time", rule = "window", nodes = 6, speed = 1.5, tip = "Faster now. Two stones share the beat." }, { name = "Midnight", rule = "all", nodes = 6, tip = "Every stone open, but only on the bell." } } },
	{ id = "MirrorKing", name = "The Mirror King", dim = "Coast", icon = "◈", color = Color3.fromHex("9FE8FF"), offset = Vector3.new(0, 64, -176), scale = 1,
		energy = 1300, perPlayer = 750, time = 240, reward = { credits = 1800, shards = 24, tokens = 3 },
		text = "Five kings, one crown. The true form casts light upward.",
		phases = { { name = "Audience", rule = "real", nodes = 5, tip = "Only one reflection has a beam of light above it." }, { name = "Shuffle", rule = "real", nodes = 7, speed = 1.6, tip = "They trade places. Follow the light." }, { name = "Bare Glass", rule = "all", nodes = 5, tip = "The crown is cracked: every shard is open." } } },
	{ id = "SleepingLeviathan", name = "The Sleeping Leviathan", dim = "Ocean", icon = "≈", color = Color3.fromHex("5FD6E8"), offset = Vector3.new(0, 96, -150), scale = 1.4,
		energy = 2800, perPlayer = 1500, time = 300, reward = { credits = 6500, shards = 60, tokens = 5 },
		text = "It is having a nightmare. Calm the glowing points along its body.",
		phases = { { name = "Restless", rule = "sequence", nodes = 6, tip = "Calm the points in order: head to tail." }, { name = "Thrashing", rule = "window", nodes = 6, speed = 1.3, tip = "Points open as each fin rises." }, { name = "Lullaby", rule = "all", nodes = 6, tip = "All points open. Keep it steady." } } },
	{ id = "UnfinishedGod", name = "The Unfinished God", dim = "Vault", icon = "✺", color = Color3.fromHex("FFF3C4"), offset = Vector3.new(0, 110, -160), scale = 1.6,
		energy = 5200, perPlayer = 2600, time = 330, reward = { credits = 26000, shards = 160, tokens = 10 },
		text = "It copies the way you hunt. Change how you hunt.",
		phases = { { name = "Draft", rule = "window", nodes = 6, tip = "Hit the finished pieces." }, { name = "Revision", rule = "adapt", nodes = 6, tip = "It resists whatever ability family was used last. Rotate powers." }, { name = "Signature", rule = "sequence", nodes = 8, speed = 1.4, tip = "Trace its name: follow the lit order." } } },
} }
