--!strict
-- Families give powers a shared language: silhouette group, sanctuary synergy and arena temperament. `name` is what players read.
local function f(id, name, icon, hex, trait, synergy)
	return { id = id, name = name, icon = icon, color = Color3.fromHex(hex), trait = trait, synergy = synergy }
end
local list = {
	f("Chrono", "Time", "⏳", "FFC98A", "Stops, starts and jumps.", "speed"), -- neighbours produce faster
	f("Gravity", "Gravity", "⬇", "A98BFF", "Falls the wrong way.", "float"), -- decorations float
	f("Mirror", "Mirror", "◈", "BFEFFF", "Not always where you see it.", "reflect"), -- decorative reflections
	f("Dream", "Dream", "☁", "F6B6FF", "Moves when nobody is looking.", "ambient"), -- recolours the sanctuary light
	f("Rift", "Portal", "◌", "7C9BFF", "Jumps from place to place.", "link"),
	f("Echo", "Sound", "≋", "8CF0D2", "Does everything twice.", "repeat"),
	f("Radiant", "Light", "☀", "FFE27A", "Loves light and being seen.", "glow"),
	f("Bloom", "Nature", "✿", "9BE870", "Likes patient hunters.", "grow"),
	f("Fold", "Paper", "◩", "FFF1DE", "Thin from the side, wide from the front.", "tidy"),
	f("Clockwork", "Machine", "⚙", "E0A45E", "Always moves on the beat.", "beat"),
	f("Tide", "Water", "≈", "5FD6E8", "Swims through the air.", "flow"),
	f("Frost", "Ice", "❄", "CFF4FF", "Keeps everything still.", "still"),
}
local byId: { [string]: any } = {}
for _, x in list do
	byId[x.id] = x
end
return { list = list, byId = byId }
