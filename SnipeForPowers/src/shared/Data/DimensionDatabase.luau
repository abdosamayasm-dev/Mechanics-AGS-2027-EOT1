--!nonstrict
--[[ Where everything is, what it costs to get there, how it feels. The world builder, the server and the client
	all read this file, so positions never drift apart. Zone offsets are relative to `center`. ]]
local function hex(s: string) return Color3.fromHex(s) end
local function at(deg: number, r: number, y: number) local a = math.rad(deg) return Vector3.new(math.sin(a) * r, y, math.cos(a) * r) end
local R = 2600
local function zone(name, x, y, z, r, h) return { name = name, offset = Vector3.new(x, y, z), radius = r, height = h } end

local list: { any } = {
	{ id = "Nexus", name = "The Nexus", subtitle = "Everything gathers here", icon = "◎", order = 1, center = Vector3.new(0, 300, 0), landing = Vector3.new(0, 6, 118), radius = 330,
		cost = 0, discoveries = 0, tier = 1, gravity = 150, zones = {},
		look = { clock = 17.6, ambient = hex("6A6E9C"), outdoor = hex("8A8FC0"), brightness = 2.2, density = 0.24, haze = 1.4, fog = hex("7C7FC8"), decay = hex("3A2E6E"), tint = hex("FFF6EE"), sat = 0.12, bloom = 0.5, top = hex("1B1F4A"), bottom = hex("E59BC0"), stars = 2500 } },

	{ id = "Meadows", name = "Whispering Meadows", subtitle = "Soft ground, curious powers", icon = "✿", order = 2, center = at(0, R, 300), landing = Vector3.new(0, 8, 138), radius = 230,
		cost = 0, discoveries = 0, tier = 1, gravity = 150, mechanic = "lure", mechanicText = "Shoot a glowing bell-flower: nearby powers drift toward it.",
		zones = { zone("Bellflower Hollow", 0, 16, 20, 52, 16), zone("Kite Hill", -98, 34, -56, 46, 22), zone("Falling Rocks", 100, 38, -66, 50, 30) },
		look = { clock = 10.4, ambient = hex("8FA58A"), outdoor = hex("B9CFAE"), brightness = 2.7, density = 0.26, haze = 1.2, fog = hex("CFEBD8"), decay = hex("8FBF9A"), tint = hex("FFFDF2"), sat = 0.16, bloom = 0.35, top = hex("6FBFEA"), bottom = hex("FFF1D0"), stars = 0 } },

	{ id = "Forest", name = "The Upside Forest", subtitle = "Roots above, sky below", icon = "⇅", order = 3, center = at(45, R, 300), landing = Vector3.new(0, 8, 138), radius = 230,
		cost = 900, discoveries = 7, tier = 1.5, gravity = 70, mechanic = "lift", mechanicText = "Gravity is thin here. Shoot a root-node: everything beside it floats up.",
		zones = { zone("Root Gate", 0, 34, 6, 54, 40), zone("Skyward Creek", -104, 52, -60, 48, 44), zone("The Low Canopy", 104, 46, -70, 52, 44) },
		look = { clock = 7.1, ambient = hex("6E8F8C"), outdoor = hex("8FBFB0"), brightness = 2.1, density = 0.34, haze = 2, fog = hex("7FBFA8"), decay = hex("2F5C5A"), tint = hex("EFFFF6"), sat = 0.1, bloom = 0.5, top = hex("2F6E6B"), bottom = hex("D8F5B0"), stars = 300 } },

	{ id = "Coast", name = "Mirror Coast", subtitle = "Believe the reflection", icon = "◈", order = 4, center = at(90, R, 300), landing = Vector3.new(0, 8, 138), radius = 235,
		cost = 4200, discoveries = 14, tier = 2.4, gravity = 150, mechanic = "prism", mechanicText = "Shoot a prism: the shot bends to the nearest power and hits harder.",
		zones = { zone("Prism Shallows", 0, 22, 4, 56, 24), zone("Hall of Facets", -108, 34, -58, 46, 30), zone("The Far Glass", 112, 40, -84, 52, 34) },
		look = { clock = 6.4, ambient = hex("8E9CC4"), outdoor = hex("B7C8EA"), brightness = 2.6, density = 0.22, haze = 0.8, fog = hex("FFD6E8"), decay = hex("8FB7E8"), tint = hex("FFF5FB"), sat = 0.12, bloom = 0.8, top = hex("7FA8E8"), bottom = hex("FFC9DD"), stars = 200 } },

	{ id = "Canyon", name = "Clockwork Canyon", subtitle = "Everything is on time", icon = "⚙", order = 5, center = at(135, R, 300), landing = Vector3.new(0, 8, 138), radius = 240,
		cost = 14000, discoveries = 22, tier = 3.6, gravity = 150, mechanic = "bell", mechanicText = "Shoot a bell: for 6s every hit in the canyon lands 50% harder.",
		zones = { zone("Gearworks", 0, 30, 0, 54, 34), zone("Pendulum Pass", -112, 44, -64, 48, 36), zone("Hour Tower", 110, 60, -78, 52, 44) },
		look = { clock = 16.8, ambient = hex("9C7A5E"), outdoor = hex("D1A679"), brightness = 2.5, density = 0.32, haze = 2.2, fog = hex("FFC98A"), decay = hex("8A4B2E"), tint = hex("FFF3E0"), sat = 0.08, bloom = 0.4, top = hex("D98A4E"), bottom = hex("FFE3B3"), stars = 0 } },

	{ id = "Ocean", name = "The Sleeping Ocean", subtitle = "Breathe normally", icon = "≈", order = 6, center = at(180, R, 300), landing = Vector3.new(0, 8, 138), radius = 245,
		cost = 36000, discoveries = 31, tier = 5, gravity = 95, mechanic = "bubble", mechanicText = "Pop a great bubble: every shield nearby opens for 8s.",
		zones = { zone("Coral Steps", 0, 40, 4, 58, 46), zone("Whale Road", -112, 66, -62, 54, 48), zone("The Drowned Moon", 114, 58, -80, 54, 48) },
		look = { clock = 0.4, ambient = hex("3E6E9C"), outdoor = hex("4F8FBF"), brightness = 1.7, density = 0.4, haze = 2.4, fog = hex("2E8FBF"), decay = hex("0E2A5C"), tint = hex("E3F6FF"), sat = 0.18, bloom = 0.9, top = hex("0B1F4A"), bottom = hex("2FA8C9"), stars = 800 } },

	{ id = "City", name = "Fracture City", subtitle = "Mind the gap between Tuesdays", icon = "▚", order = 7, center = at(225, R, 300), landing = Vector3.new(0, 8, 138), radius = 245,
		cost = 90000, discoveries = 41, tier = 7, gravity = 135, mechanic = "phase", mechanicText = "Shoot a window: the city holds one phase steady for 10s.",
		zones = { zone("Broken Avenue", 0, 40, 0, 58, 44), zone("Window District", -114, 58, -62, 52, 52), zone("The Slipped Block", 116, 66, -78, 54, 52) },
		look = { clock = 19.4, ambient = hex("5A4F86"), outdoor = hex("7A6BB0"), brightness = 1.9, density = 0.34, haze = 2, fog = hex("FF7FA8"), decay = hex("2A1F5C"), tint = hex("FBEFFF"), sat = 0.16, bloom = 1, top = hex("171B33"), bottom = hex("FF8E72"), stars = 1200 } },

	{ id = "Vault", name = "The Origin Vault", subtitle = "Where it broke", icon = "✺", order = 8, center = at(270, R, 300), landing = Vector3.new(0, 8, 138), radius = 260,
		cost = 420000, discoveries = 52, tier = 10, gravity = 110, mechanic = "seal", mechanicText = "Three seals tune the Vault. Light all three and something rare wakes.",
		zones = { zone("The Broken Ring", 0, 46, 0, 62, 50), zone("Unfinished Stair", -120, 66, -66, 54, 54), zone("The Quiet Core", 120, 72, -82, 56, 56) },
		look = { clock = 0, ambient = hex("6E6494"), outdoor = hex("8F86BF"), brightness = 2, density = 0.2, haze = 0.6, fog = hex("FFE9B8"), decay = hex("1A1030"), tint = hex("FFF9EC"), sat = 0.1, bloom = 1.1, top = hex("06060F"), bottom = hex("4A2E7E"), stars = 4500 } },

	{ id = "Arena", name = "The Resonance Arena", subtitle = "Opt-in power duels", icon = "⚔", order = 9, center = at(315, R, 300), landing = Vector3.new(0, 12, 212), radius = 280,
		cost = 0, discoveries = 0, tier = 1, gravity = 150, zones = {}, arena = true,
		look = { clock = 18.2, ambient = hex("7A5E8A"), outdoor = hex("A98BC4"), brightness = 2.4, density = 0.24, haze = 1.2, fog = hex("FFB27A"), decay = hex("4A2E7E"), tint = hex("FFF6EE"), sat = 0.14, bloom = 0.7, top = hex("2B1F5C"), bottom = hex("FF9E5E"), stars = 900 } },
}
local byId: { [string]: any } = {}
for _, d in list do byId[d.id] = d end

local function at_(pos: Vector3): any?
	for _, d in list do
		local dx, dz = pos.X - d.center.X, pos.Z - d.center.Z
		if dx * dx + dz * dz < 1000 * 1000 then return d end
	end
	return nil
end
return { list = list, byId = byId, at = at_, sanctuaryCenter = function(slot: number): Vector3
	local a = (slot - 1) / 12 * math.pi * 2 + math.pi / 12
	return Vector3.new(math.sin(a) * 640, 330, math.cos(a) * 640)
end }
