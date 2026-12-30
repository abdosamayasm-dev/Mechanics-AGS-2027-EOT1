--!strict
-- Special variations. `chance` is per spawn. Every one changes the model visibly (see PowerModels.applyVariant).
local function v(id, tag, chance, value, prod, desc)
	return { id = id, tag = tag, chance = chance, value = value, production = prod, desc = desc }
end
local list = {
	v("Golden", "★", 1 / 60, 2.0, 1.8, "Plated in warm gold. Worth double."),
	v("Transparent", "○", 1 / 75, 1.6, 1.4, "Glass-bodied and hard to see."),
	v("Inverted", "◐", 1 / 90, 1.8, 1.5, "Its colours have swapped and it hangs upside down."),
	v("Glitched", "▚", 1 / 110, 2.2, 1.7, "Pieces of it keep arriving late."),
	v("Ancient", "◊", 1 / 130, 2.4, 2.0, "Stone-crusted, slow and very old."),
	v("Fractured", "✂", 1 / 150, 2.4, 1.8, "Split apart, still moving as one."),
	v("Dreamborn", "☁", 1 / 180, 2.8, 2.2, "Soft pastel, trailing sleep."),
	v("Astral", "☾", 1 / 240, 3.4, 2.6, "Made of night sky."),
	v("LivingConstellation", "✧", 1 / 400, 4.5, 3.2, "Only its stars and the lines between them remain."),
	v("RealityShifted", "⌬", 1 / 700, 6.0, 4.0, "It exists in two places. Both are looking at you."),
}
local byId: { [string]: any } = {}
for _, x in list do
	byId[x.id] = x
end
return { list = list, byId = byId }
