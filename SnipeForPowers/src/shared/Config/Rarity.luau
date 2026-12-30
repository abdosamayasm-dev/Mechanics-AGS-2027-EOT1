--!strict
-- Ten rarities. Each has a colour AND an icon AND an aura so nobody has to rely on colour.
export type Rarity = {
	id: string,
	order: number,
	color: Color3,
	icon: string,
	aura: string,
	weight: number,
	stability: number,
	value: number,
	sockets: number,
	shards: number,
	scale: number,
}
local function r(order, id, hex, icon, aura, weight, stability, value, shards, scale)
	return {
		id = id,
		order = order,
		color = Color3.fromHex(hex),
		icon = icon,
		aura = aura,
		weight = weight,
		stability = stability,
		value = value,
		shards = shards,
		scale = scale,
	}
end
local list = {
	r(1, "Common", "B8C7D9", "●", "none", 1000, 26, 12, 1, 1),
	r(2, "Uncommon", "6FE3A1", "▲", "motes", 480, 54, 30, 2, 1.05),
	r(3, "Rare", "5CB8FF", "◆", "ring", 190, 105, 90, 5, 1.1),
	r(4, "Epic", "B98CFF", "✦", "doublering", 70, 190, 260, 12, 1.2),
	r(5, "Legendary", "FFC65C", "★", "rays", 22, 330, 800, 30, 1.35),
	r(6, "Mythical", "FF7FA8", "✹", "petals", 8, 520, 2200, 70, 1.45),
	r(7, "Celestial", "9FF3FF", "☾", "stars", 3, 800, 5600, 150, 1.55),
	r(8, "Anomaly", "FF6B4A", "⌬", "shards", 1.4, 1050, 11000, 260, 1.5),
	r(9, "Secret", "E9E4FF", "?", "veil", 0.5, 1150, 15000, 340, 1.5),
	r(10, "Origin", "FFF3C4", "◎", "engine", 0.25, 1700, 36000, 700, 1.8),
}
local byId: { [string]: any } = {}
for _, v in list do
	byId[v.id] = v
end
return { list = list, byId = byId }
