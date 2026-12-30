--!nonstrict
-- Characters: short, optional, skippable. `shop` opens that screen after the first line.
local function N(id, title, hex, hex2, shape, shop, lines)
	return { id = id, title = title, c1 = Color3.fromHex(hex), c2 = Color3.fromHex(hex2), shape = shape, shop = shop, lines = lines }
end
local list = {
	N("Professor Luma", "Power Researcher", "F6B6FF", "FFF3C4", "scholar", "Research", {
		"Oh good, a hunter with working eyes. Tell me EVERYTHING.",
		"The Engine didn't explode. It... let go. I'd like to know why.",
		"If two powers hum the same note, put them side by side.",
	}),
	N("Bolt", "Weapon Engineer", "FF9E5E", "3A4468", "engineer", "Workshop", {
		"If it rattles, that's a feature. If it stops, that's also a feature.",
		"Precision, Resonance, Containment. Pick one. Change it later. I won't judge.",
		"Never point it at something you don't want to take home.",
	}),
	N("Iris", "Dimension Explorer", "7FE0C9", "FFF1DE", "explorer", "Travel", {
		"I've been to seven dimensions and lost a hat in six.",
		"Landmarks first. Then secrets. Then snacks.",
		"The Forest is easy once you stop caring which way is up.",
	}),
	N(
		"Mido",
		"Curious Beginner Hunter",
		"9BE870",
		"FFD166",
		"kid",
		nil,
		{ "I caught one! Then it caught me. Long story.", "Do they like us? I think mine likes me.", "Whoa, is that a real rifle?" }
	),
	N("The Archivist", "Guardian of Forgotten Discoveries", "7C9BFF", "E9E4FF", "archivist", "Artifacts", {
		"You are standing where someone important forgot something important.",
		"Artifacts are just memories with better posture.",
		"There are thirteen bells. There are twelve hours. Think about it.",
	}),
	N("Orbit", "Floating Guide", "4FD8E8", "FFFFFF", "robot", "Quests", {
		"Beep! That means hello. It also means most other things.",
		"I've marked the way. I'm very good at marking.",
		"Lost? Press Home. I made that button.",
	}),
	N(
		"The Sleeper",
		"Dream Traveler",
		"C39BFF",
		"2B2D52",
		"sleeper",
		nil,
		{ "Shh. You're in the good part.", "I dreamed you'd ask that.", "The ocean isn't asleep. It's being polite." }
	),
	N(
		"Nova",
		"Gun Shop Keeper",
		"FFD166",
		"FF7A5C",
		"keeper",
		"GunShop",
		{ "Every rifle here has a personality. Some of them are difficult.", "Try before you buy. The range is right there." }
	),
	N(
		"Fern",
		"The Decorator",
		"FF9EC4",
		"7DBE6A",
		"keeper",
		"Decorator",
		{ "Your island has potential. That's a compliment AND a warning." }
	),
	N(
		"Velvet",
		"Boutique Owner",
		"C39BFF",
		"FF7FA8",
		"keeper",
		"Boutique",
		{ "None of this makes you stronger. All of it makes you better." }
	),
	N(
		"Sable",
		"Travelling Merchant",
		"B9804A",
		"FFE2A8",
		"explorer",
		"Market",
		{ "New stock every four hours. Old stock? Never heard of it." }
	),
	N(
		"Tumble",
		"Event Merchant",
		"8ECBFF",
		"FFFFFF",
		"robot",
		"EventMerchant",
		{ "Storm today? Storm tomorrow? I take tokens either way!" }
	),
	N(
		"Gritt",
		"Recycling Technician",
		"7FA0A8",
		"9BE870",
		"engineer",
		"Recycling",
		{ "Duplicates go in. Shards come out. Nobody gets hurt, they just... relax." }
	),
	N(
		"Blaze",
		"Arena Host",
		"FF6B4A",
		"FFD166",
		"engineer",
		"Arena",
		{ "Three powers. Three moves each. One very loud crowd.", "No rifles in my ring. Bring what you've raised." }
	),
	N("Weaver", "Fusion Technician", "8CF0D2", "7A5CFF", "scholar", "Fusion", { "Mix gently. Or don't. I have goggles." }),
}
local byId: { [string]: any } = {}
for _, n in list do
	byId[n.id] = n
end
return { list = list, byId = byId }
