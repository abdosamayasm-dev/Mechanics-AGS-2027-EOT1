--!strict
-- Families give powers a shared language: silhouette group, sanctuary synergy and arena temperament.
local function f(id, icon, hex, trait, synergy)
	return { id = id, icon = icon, color = Color3.fromHex(hex), trait = trait, synergy = synergy }
end
local list = {
	f("Chrono", "⏳", "FFC98A", "Pauses, stutters and skips.", "speed"), -- neighbours produce faster
	f("Gravity", "⬇", "A98BFF", "Falls the wrong way.", "float"), -- decorations float
	f("Mirror", "◈", "BFEFFF", "Never where it seems.", "reflect"), -- decorative reflections
	f("Dream", "☁", "F6B6FF", "Wanders when unobserved.", "ambient"), -- recolours the sanctuary light
	f("Rift", "◌", "7C9BFF", "Arrives before it leaves.", "link"),
	f("Echo", "≋", "8CF0D2", "Repeats itself.", "repeat"),
	f("Radiant", "☀", "FFE27A", "Drawn to light and to being seen.", "glow"),
	f("Bloom", "✿", "9BE870", "Grows toward patient hunters.", "grow"),
	f("Fold", "◩", "FFF1DE", "Flat until it is not.", "tidy"),
	f("Clockwork", "⚙", "E0A45E", "Keeps perfect rhythm.", "beat"),
	f("Tide", "≈", "5FD6E8", "Swims through air.", "flow"),
	f("Frost", "❄", "CFF4FF", "Holds everything still.", "still"),
}
local byId: { [string]: any } = {}
for _, x in list do
	byId[x.id] = x
end
return { list = list, byId = byId }
