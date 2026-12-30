-- Contact sheets of every procedural model. Usage: lune run tools/preview_models <place.rbxl> <out.json>
local process, fs, serde = require("@lune/process"), require("@lune/fs"), require("@lune/serde")
local E = require("./engine")
local X = require("./exporter")
local game = E.roblox.deserializePlace(fs.readFile(process.args[1]))
local V3, CF = E.roblox.Vector3.new, E.roblox.CFrame.new
local req = E.makeRequire(E.server, game)
local Sh = game:GetService("ReplicatedStorage").Shared
local A = Sh.Assets
local W, D, S, C, P = req(A.WeaponModels), req(A.DecorModels), req(A.SanctuaryModel), req(A.CharacterModels), req(A.PowerModels)
local list = {}
local function sheet(name: string, n: number, cols: number, gap: number, make: (number) -> any?, extra: any?)
	local all, rows = {}, math.ceil(n / cols)
	for i = 1, n do
		local m = make(i)
		if m then
			m:PivotTo(
				CF(((i - 1) % cols - (cols - 1) / 2) * gap, 0, 0)
					* CF(0, ((rows - 1) / 2 - (i - 1) // cols) * gap * (extra and extra.vy or 0.8), 0)
					* (extra and extra.rot or CF())
			)
			for _, x in X.parts({ m }) do
				table.insert(all, x)
			end
		end
	end
	local h = rows * gap * (extra and extra.vy or 0.8)
	local w = cols * gap
	local dist = math.max(h / 2 / math.tan(math.rad(15)), w / 2 / math.tan(math.rad(15)) / 1.6)
	table.insert(list, {
		name = name,
		parts = all,
		eye = { 0, extra and extra.up or 0, -dist },
		at = { 0, 0, 0 },
		fov = 30,
		nofog = true,
		look = { top = "#1B1F4A", bottom = "#2B2F6A" },
		w = 1600,
		h = 1000,
		shadow = 60,
	})
end
local guns = req(Sh.Data.WeaponDatabase).list
sheet(
	"weapons",
	#guns,
	4,
	5.4,
	function(i) return W.build(guns[i].id, nil, { up = { scope = 3, core = 3, recharge = 3, stability = 3 }, path = "precision", tier = 2 }) end,
	{ rot = E.roblox.CFrame.Angles(0, math.rad(72), 0) * E.roblox.CFrame.Angles(0, 0, 0), vy = 0.6 }
)
local npcs = req(Sh.Data.NpcDatabase).list
sheet("npcs", #npcs + 1, 6, 8, function(i)
	if i > #npcs then return C.echoFighter(E.roblox.Color3.fromHex("FF9EC4"), E.roblox.Color3.fromHex("FFE58A")) end
	return C.npc(npcs[i], i)
end, { vy = 0.95 })
local kinds = {
	"lanternTree",
	"bench",
	"pond",
	"crystals",
	"arch",
	"clock",
	"paper",
	"stones",
	"telescope",
	"rack",
	"trophy",
	"minimeadow",
	"miniocean",
	"engineshard",
	"totem",
	"hammock",
}
sheet("decor", #kinds, 6, 14, function(i) return D.build(kinds[i], { weapon = "PrismRifle", power = "PetalWink" }) end, { up = 30 })
local pw = req(Sh.Data.Powers).list
for page = 0, 3 do
	sheet("powers" .. page + 1, 24, 6, 7.4, function(i)
		local p = pw[page * 24 + (i - 1) // 6 * 6 + 6 - (i - 1) % 6] -- the picture is seen from the front, so columns run right to left
		if not p then return nil end
		local v = P.build(p.id, nil, { scale = 1.5, aura = process.args[3] ~= "plain" })
		local holder = E.roblox.Instance.new("Model")
		P.pose(v, CF(), 1.3)
		for _, c in v.model:GetChildren() do
			c.Parent = holder
		end
		local root = E.roblox.Instance.new("Part")
		root.Transparency = 1
		root.CFrame = CF()
		root.Parent = holder
		holder.PrimaryPart = root
		return holder
	end)
end
local items = req(Sh.Data.ShopDatabase)
for _, lv in { 1, 8 } do
	local m = S.build(lv, items.byId[lv == 1 and "ThemeDawn" or "ThemeTwilight"], 4 + 2 * (lv - 1), 2 + lv * 2)
	table.insert(list, {
		name = "sanctuary" .. lv,
		parts = X.parts({ m }),
		eye = { 60, 50, -100 },
		at = { 0, 0, 0 },
		fov = 60,
		nofog = true,
		look = {},
		shadow = 120,
	})
end
fs.writeFile(process.args[2], serde.encode("json", { list = list }))
print("scenes", #list)
