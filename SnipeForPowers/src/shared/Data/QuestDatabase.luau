--!nonstrict
--[[ Q(id, category, giver, name, text, requires, { objective... }, reward)
	objective = O(eventType, count, label, filter?)
	filter keys compare against the event payload: plain = equality, min_x = payload.x >= value, any_x = payload.x in list ]]
local list: { any } = {}
local byId: { [string]: any } = {}
local function O(type_, n, label, filter: any?) return { type = type_, n = n, label = label, filter = filter or {} } end
local function Q(id, cat, giver, name, text, req, objs, reward)
	local q = {
		id = id,
		category = cat,
		giver = giver,
		name = name,
		text = text,
		requires = req,
		objectives = objs,
		reward = reward,
		order = #list + 1,
	}
	assert(not byId[id], "duplicate quest " .. id)
	table.insert(list, q)
	byId[id] = q
end

-------------------------------------------------------------- BEGINNER (teaches the loop)
Q(
	"B1",
	"Beginner",
	"Orbit",
	"First Contact",
	"Something just escaped. Aim, breathe, capture it.",
	{},
	{ O("capture", 1, "Capture any power") },
	{ credits = 60 }
)
Q(
	"B2",
	"Beginner",
	"Orbit",
	"A Place to Sleep",
	"Powers settle in your Sanctuary. Give it a pad.",
	{ "B1" },
	{ O("place", 1, "Place a power in your Sanctuary") },
	{ credits = 60 }
)
Q(
	"B3",
	"Beginner",
	"Bolt",
	"Tune-Up",
	"Bolt can make that rifle sing. One upgrade, any track.",
	{ "B2" },
	{ O("upgrade", 1, "Buy a Workshop upgrade") },
	{ credits = 120 }
)
Q(
	"B4",
	"Beginner",
	"Mido",
	"Meadow Manners",
	"Mido wants to see how different they all are.",
	{ "B3" },
	{ O("discover", 4, "Discover new powers", {}) },
	{ credits = 220, shards = 2 }
)
Q(
	"B5",
	"Beginner",
	"Orbit",
	"Borrowed Talent",
	"Take a power from your Sanctuary and equip it as an ability.",
	{ "B2" },
	{ O("equip", 1, "Equip an ability power"), O("ability", 1, "Use an ability") },
	{ credits = 150, shards = 2 }
)
Q(
	"B6",
	"Beginner",
	"Bolt",
	"Second Opinion",
	"A second rifle is a second way to think.",
	{ "B3" },
	{ O("buyWeapon", 1, "Buy a rifle from the Gun Shop") },
	{ credits = 200, shards = 3 }
)
Q(
	"B7",
	"Beginner",
	"Professor Luma",
	"What Happens If",
	"Two powers go into the Fusion Lab. One comes out.",
	{ "B4" },
	{ O("fuse", 1, "Complete any fusion") },
	{ credits = 300, shards = 5 }
)
Q(
	"B8",
	"Beginner",
	"Mido",
	"Lights On",
	"Shoot a bell-flower and see who shows up.",
	{ "B4" },
	{ O("node", 2, "Shoot bell-flowers in the Meadows", { kind = "lure" }) },
	{ credits = 180 }
)

-------------------------------------------------------------- MAIN STORY
Q(
	"M1",
	"Story",
	"Professor Luma",
	"The Broken Engine",
	"The Engine in the plaza was one machine once. Luma has a theory.",
	{ "B4" },
	{ O("talk", 1, "Talk to Professor Luma", { npc = "Professor Luma" }), O("capture", 6, "Capture powers for study") },
	{ credits = 300, shards = 3 }
)
Q(
	"M2",
	"Story",
	"Iris",
	"Through the First Gate",
	"The Upside Forest gate can open again, if you help it.",
	{ "M1" },
	{ O("visit", 1, "Enter the Upside Forest", { dim = "Forest" }), O("capture", 3, "Capture powers in the Forest", { dim = "Forest" }) },
	{ credits = 600, shards = 5, tokens = 1 }
)
Q(
	"M3",
	"Story",
	"The Archivist",
	"A Reflection of a Reflection",
	"The Archivist lost a page on Mirror Coast. It was mostly mirror.",
	{ "M2" },
	{
		O("visit", 1, "Enter Mirror Coast", { dim = "Coast" }),
		O("capture", 3, "Hit weak points: capture with a precise shot", { crit = true, dim = "Coast" }),
	},
	{ credits = 2200, shards = 10, tokens = 1 }
)
Q("M4", "Story", "Bolt", "Everything On Time", "Bolt's grandfather built the Canyon clocks. All of them are wrong now.", { "M3" }, {
	O("visit", 1, "Enter Clockwork Canyon", { dim = "Canyon" }),
	O("node", 4, "Ring canyon bells", { kind = "bell" }),
	O("capture", 4, "Capture rhythm-keepers", { capture = "rhythm" }),
}, { credits = 7000, shards = 16, tokens = 2 })
Q(
	"M5",
	"Story",
	"The Sleeper",
	"Breathe Normally",
	"The Sleeper says the ocean is only pretending to be asleep.",
	{ "M4" },
	{ O("visit", 1, "Enter the Sleeping Ocean", { dim = "Ocean" }), O("capture", 5, "Capture swimmers", { behavior = "swim" }) },
	{ credits = 18000, shards = 28, tokens = 2 }
)
Q("M6", "Story", "Iris", "Two Cities, One Street", "Iris walked down a street in Fracture City and met herself.", { "M5" }, {
	O("visit", 1, "Enter Fracture City", { dim = "City" }),
	O("node", 5, "Hold the phase with dimension windows", { kind = "phase" }),
	O("capture", 5, "Capture powers in the City", { dim = "City" }),
}, { credits = 45000, shards = 45, tokens = 3 })
Q(
	"M7",
	"Story",
	"The Archivist",
	"Where It Broke",
	"The Vault. The last page. Bring everyone.",
	{ "M6" },
	{ O("visit", 1, "Enter the Origin Vault", { dim = "Vault" }), O("node", 3, "Light the Vault's seals", { kind = "seal" }) },
	{ credits = 120000, shards = 80, tokens = 5 }
)
Q("M8", "Story", "Professor Luma", "The First Word", "The Engine did not break. It was interrupted.", { "M7" }, {
	O("capture", 1, "Capture an Origin power", { rarity = "Origin" }),
	O("encounter", 1, "Calm the Unfinished God", { id = "UnfinishedGod" }),
}, { credits = 400000, shards = 300, tokens = 20, item = "ThemeOrigin" })

-------------------------------------------------------------- PRECISION
Q(
	"P1",
	"Precision",
	"Mido",
	"No Magnifying Glass",
	"Mido bets you can't do it without the strongest zoom.",
	{ "B4" },
	{ O("capture", 3, "Capture without maximum zoom", { maxZoom = false }) },
	{ credits = 250 }
)
Q(
	"P2",
	"Precision",
	"Bolt",
	"Dead Centre",
	"Weak points glow for a reason.",
	{ "B6" },
	{ O("crit", 15, "Hit weak points") },
	{ credits = 500, shards = 4 }
)
Q(
	"P3",
	"Precision",
	"Iris",
	"Postcard Distance",
	"Capture something that thinks it is safe.",
	{ "P1" },
	{ O("capture", 3, "Capture from 120+ studs", { min_dist = 120 }) },
	{ credits = 900, shards = 6 }
)
Q(
	"P4",
	"Precision",
	"Iris",
	"Standing on Something Moving",
	"Steady hands, unsteady floor.",
	{ "P3" },
	{ O("capture", 1, "Capture while standing on a moving platform", { platform = true }) },
	{ credits = 1500, shards = 10, tokens = 1 }
)
Q(
	"P5",
	"Precision",
	"The Archivist",
	"One Breath",
	"One shot. One capture. Five times.",
	{ "P2" },
	{ O("capture", 5, "Capture with a single shot", { shots = 1 }) },
	{ credits = 1800, shards = 10 }
)
Q(
	"P6",
	"Precision",
	"Bolt",
	"The Long Way Round",
	"Bend it. Use a prism, a portal, anything but a straight line.",
	{ "M3" },
	{ O("redirect", 5, "Hit powers with redirected shots") },
	{ credits = 5000, shards = 20, tokens = 1 }
)
Q(
	"P7",
	"Precision",
	"Iris",
	"Horizon Club",
	"Membership: three captures past 280 studs.",
	{ "P3" },
	{ O("capture", 3, "Capture from 280+ studs", { min_dist = 280 }) },
	{ credits = 26000, shards = 40, tokens = 3 }
)

-------------------------------------------------------------- DISCOVERY
Q(
	"D1",
	"Discovery",
	"Professor Luma",
	"How Do They Move?",
	"Three captures, three completely different walks.",
	{ "B4" },
	{ O("captureKinds", 3, "Capture powers with different movements", { key = "behavior" }) },
	{ credits = 350, shards = 3 }
)
Q(
	"D2",
	"Discovery",
	"Professor Luma",
	"Family Tree",
	"Luma is colour-coding her notes. She needs six families.",
	{ "D1" },
	{ O("captureKinds", 6, "Capture six different families", { key = "family" }) },
	{ credits = 1200, shards = 8 }
)
Q(
	"D3",
	"Discovery",
	"The Archivist",
	"Only in the Glass",
	"Some things exist only where they are reflected.",
	{ "M3" },
	{ O("capture", 1, "Capture a power that must be hit by reflection", { capture = "mirror" }) },
	{ credits = 9000, shards = 30, tokens = 2 }
)
Q(
	"D4",
	"Discovery",
	"Mido",
	"One of Five",
	"Mido shot the wrong one. Four times.",
	{ "M2" },
	{ O("illusion", 3, "Hit the real one among its illusions") },
	{ credits = 2600, shards = 14 }
)
Q(
	"D5",
	"Discovery",
	"The Sleeper",
	"Odd Ones Out",
	"Dreams leave marks on ordinary things.",
	{ "D1" },
	{ O("capture", 2, "Capture special variations", { variant = true }) },
	{ credits = 2400, shards = 14, tokens = 1 }
)
Q(
	"D6",
	"Discovery",
	"Professor Luma",
	"What Hides",
	"If you can't see it, tune in.",
	{ "D2" },
	{ O("capture", 2, "Capture hidden powers", { any_capture = { "glimmer", "phase" } }) },
	{ credits = 7500, shards = 26, tokens = 1 }
)

-------------------------------------------------------------- EXPLORATION
Q(
	"E1",
	"Exploration",
	"Iris",
	"Follow the Lights",
	"Small lights cross the Meadows at walking pace. Someone planted them.",
	{ "B4" },
	{ O("secret", 1, "Follow the trail in Whispering Meadows", { id = "MeadowTrail" }) },
	{ credits = 500, shards = 5, tokens = 1 }
)
Q(
	"E2",
	"Exploration",
	"Iris",
	"Every Corner of Home",
	"The Nexus keeps two secrets of its own.",
	{ "E1" },
	{ O("secret", 2, "Find secrets in the Nexus", { dim = "Nexus" }) },
	{ credits = 800, shards = 6 }
)
Q(
	"E3",
	"Exploration",
	"Iris",
	"Upward",
	"The Forest hides things on the ceiling.",
	{ "M2" },
	{ O("secret", 2, "Find secrets in the Upside Forest", { dim = "Forest" }) },
	{ credits = 2200, shards = 12, tokens = 1 }
)
Q(
	"E4",
	"Exploration",
	"The Archivist",
	"Thirteen Bells",
	"Ring the bells in the order the clocks forgot.",
	{ "M4" },
	{ O("secret", 1, "Solve the canyon bells", { id = "CanyonBells" }) },
	{ credits = 16000, shards = 40, tokens = 3 }
)
Q(
	"E5",
	"Exploration",
	"Iris",
	"Grand Tour",
	"Stand in seven dimensions. Send a postcard from each.",
	{ "M6" },
	{ O("visitKinds", 7, "Visit every hunting dimension", {}) },
	{ credits = 60000, shards = 60, tokens = 5 }
)

-------------------------------------------------------------- WEAPON MASTERY
Q(
	"W1",
	"Weapons",
	"Bolt",
	"Know Your Tool",
	"Twenty-five captures. Then we can talk about sockets.",
	{ "B6" },
	{ O("capture", 25, "Capture powers") },
	{ credits = 900, shards = 8 }
)
Q(
	"W2",
	"Weapons",
	"Bolt",
	"Plug It In",
	"A power in a socket changes how the whole rifle thinks.",
	{ "B6" },
	{ O("socket", 1, "Socket a power into a rifle") },
	{ credits = 400, shards = 4 }
)
Q(
	"W3",
	"Weapons",
	"Bolt",
	"Pick a Path",
	"Precision, Resonance or Containment. You can change your mind later.",
	{ "W1" },
	{ O("path", 1, "Choose an upgrade path") },
	{ credits = 1500, shards = 10 }
)
Q(
	"W4",
	"Weapons",
	"Bolt",
	"Three Styles",
	"Capture with three different rifles.",
	{ "W1" },
	{ O("captureKinds", 3, "Capture with different rifles", { key = "weapon" }) },
	{ credits = 4500, shards = 18, tokens = 1 }
)
Q(
	"W5",
	"Weapons",
	"Bolt",
	"Fully Tuned",
	"Max out any one Workshop track.",
	{ "W3" },
	{ O("upgrade", 1, "Reach level 5 on a track", { min_level = 5 }) },
	{ credits = 9000, shards = 30 }
)

-------------------------------------------------------------- FUSION RESEARCH
Q(
	"F1",
	"Fusion",
	"Professor Luma",
	"Reproducible Results",
	"Five fusions. Take notes.",
	{ "B7" },
	{ O("fuse", 5, "Complete fusions") },
	{ credits = 1200, shards = 10 }
)
Q(
	"F2",
	"Fusion",
	"Professor Luma",
	"Nobody Told You This One",
	"Find a recipe that wasn't on the starter list.",
	{ "F1" },
	{ O("recipe", 4, "Discover fusion recipes") },
	{ credits = 3600, shards = 20, tokens = 1 }
)
Q(
	"F3",
	"Fusion",
	"The Sleeper",
	"Borrowed Tomorrow",
	"Owe time. Lose time. Put them together.",
	{ "F1" },
	{ O("fuse", 1, "Create Borrowed Tomorrow", { id = "BorrowedTomorrow" }) },
	{ credits = 5000, shards = 24 }
)
Q(
	"F4",
	"Fusion",
	"Professor Luma",
	"Half the Book",
	"Fourteen recipes. Luma has started a second notebook.",
	{ "F2" },
	{ O("recipe", 14, "Discover fusion recipes") },
	{ credits = 45000, shards = 90, tokens = 5 }
)

-------------------------------------------------------------- SANCTUARY
Q(
	"S1",
	"Sanctuary",
	"Mido",
	"Room for More",
	"Your island can grow. So can your collection.",
	{ "B2" },
	{ O("expand", 1, "Expand your Sanctuary") },
	{ credits = 300, shards = 3 }
)
Q(
	"S2",
	"Sanctuary",
	"Mido",
	"Good Neighbours",
	"Some powers bring out the best in each other.",
	{ "S1" },
	{ O("synergy", 1, "Create a family synergy (two of one family)") },
	{ credits = 600, shards = 6 }
)
Q(
	"S3",
	"Sanctuary",
	"Professor Luma",
	"Bad Neighbours",
	"Put Frost beside Radiant. Stand back. Write it down.",
	{ "S2" },
	{ O("clash", 1, "Place Frost and Radiant powers together") },
	{ credits = 900, shards = 8 }
)
Q(
	"S4",
	"Sanctuary",
	"Mido",
	"Make It Yours",
	"Four decorations. No rules.",
	{ "S1" },
	{ O("decor", 4, "Place decorations") },
	{ credits = 1000, shards = 6 }
)
Q(
	"S5",
	"Sanctuary",
	"Orbit",
	"Hands Free",
	"Unlock automatic collection and never look back.",
	{ "S2" },
	{ O("auto", 1, "Unlock automatic collection") },
	{ credits = 2500, shards = 12 }
)

-------------------------------------------------------------- COOPERATIVE
Q(
	"C1",
	"Cooperative",
	"Iris",
	"Weather Report",
	"Contribute to any world event.",
	{ "B4" },
	{ O("event", 1, "Contribute to a world event") },
	{ credits = 600, eventTokens = 8 }
)
Q(
	"C2",
	"Cooperative",
	"Professor Luma",
	"Hold the Gate",
	"Help the Nexus Engine or its lamps during an event.",
	{ "C1" },
	{ O("event", 1, "Help during Wandering Island or Origin Awakening", { any_id = { "WanderingIsland", "OriginAwakening" } }) },
	{ credits = 2500, eventTokens = 15 }
)
Q(
	"C3",
	"Cooperative",
	"The Archivist",
	"Calm the Great Ones",
	"They are not evil. They are enormous and upset.",
	{ "M3" },
	{ O("encounter", 2, "Help calm great entities") },
	{ credits = 12000, shards = 40, tokens = 4 }
)
Q(
	"C4",
	"Cooperative",
	"The Sleeper",
	"The Whole Sky",
	"Help calm all four.",
	{ "C3" },
	{ O("encounterKinds", 4, "Calm all four great entities", {}) },
	{ credits = 120000, shards = 160, tokens = 15 }
)

-------------------------------------------------------------- ARENA (opt-in)
Q(
	"R1",
	"Arena",
	"Blaze",
	"Step Into the Ring",
	"Equip a power in your Sanctuary, then finish one arena round.",
	{ "B5" },
	{ O("arenaMatch", 1, "Finish an arena round") },
	{ credits = 500, shards = 5 }
)
Q(
	"R2",
	"Arena",
	"Blaze",
	"Crowd Pleaser",
	"Win ten exchanges. Echo fighters count.",
	{ "R1" },
	{ O("arenaKO", 10, "Win arena exchanges") },
	{ credits = 2500, shards = 12 }
)
Q(
	"R3",
	"Arena",
	"Blaze",
	"Different Every Time",
	"Win with five different powers.",
	{ "R2" },
	{ O("arenaKinds", 5, "Win exchanges with different powers", { key = "power" }) },
	{ credits = 6000, shards = 25, tokens = 1 }
)

-------------------------------------------------------------- SECRET INVESTIGATIONS (hidden until started)
Q(
	"X1",
	"Secret",
	"The Archivist",
	"The Page That Was a Mirror",
	"Three mirrors on the Coast face the wrong way.",
	{ "D3" },
	{ O("secret", 1, "Align the three mirrors", { id = "CoastMirrorAlign" }) },
	{ credits = 14000, shards = 40, tokens = 3 }
)
Q(
	"X2",
	"Secret",
	"The Sleeper",
	"Honest Mirror",
	"Capture The Reflected One. Then look behind you.",
	{ "X1" },
	{ O("capture", 1, "Capture The Reflected One", { id = "ReflectedOne" }) },
	{ credits = 30000, shards = 80, item = "RelicMirror" }
)

-------------------------------------------------------------- templates
local function T(id, name, obj, credits, extra) return { id = id, name = name, objective = obj, credits = credits, extra = extra or {} } end
local daily = {
	T("dCap", "Daily Hunt", O("capture", 12, "Capture powers"), 1),
	T("dCrit", "Sharp Morning", O("crit", 12, "Hit weak points"), 1),
	T("dDist", "Far Sighted", O("capture", 4, "Capture from 100+ studs", { min_dist = 100 }), 1.1),
	T("dFam", "Mixed Bouquet", O("captureKinds", 4, "Capture four different families", { key = "family" }), 1.1),
	T("dAbility", "Show Off", O("ability", 8, "Use abilities"), 0.9),
	T("dNode", "Use the Room", O("node", 5, "Trigger environment nodes"), 0.9),
	T("dRare", "Something Special", O("capture", 2, "Capture Rare or better", { min_rarityOrder = 3 }), 1.3),
	T("dArena", "Warm Up", O("arenaMatch", 1, "Finish an arena round"), 1.1),
	T("dRecycle", "Tidy Shelves", O("recycle", 4, "Recycle duplicate powers"), 0.8),
}
local weekly = {
	T("wCap", "Weekly Hunt", O("capture", 80, "Capture powers"), 6, { shards = 25, tokens = 1 }),
	T("wEvent", "Storm Chaser", O("event", 4, "Contribute to world events"), 6, { eventTokens = 40 }),
	T("wBoss", "Gentle Giants", O("encounter", 2, "Help calm great entities"), 7, { shards = 30, tokens = 3 }),
	T("wFuse", "Lab Week", O("fuse", 6, "Complete fusions"), 6, { shards = 30 }),
	T("wEpic", "High Shelf", O("capture", 5, "Capture Epic or better", { min_rarityOrder = 4 }), 7, { shards = 40, tokens = 2 }),
	T("wArena", "Regular", O("arenaKO", 20, "Win arena exchanges"), 6, { shards = 25 }),
}
local templates: { [string]: any } = {}
for _, t in daily do
	templates[t.id] = t
end
for _, t in weekly do
	templates[t.id] = t
end
return { list = list, byId = byId, daily = daily, weekly = weekly, templates = templates }
