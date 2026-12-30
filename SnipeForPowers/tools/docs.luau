-- Writes docs that list game data straight from the built game, so they never disagree with it.
-- lune run tools/docs <place.rbxl>
local process, fs = require("@lune/process"), require("@lune/fs")
local S = require("./sim")
S.boot(process.args[1])
S.serverBoot()
local h = S.join("Docs", { client = true })
local C = h.C
local Powers, Weapons, Dims = S.shared("Data/Powers"), S.shared("Data/WeaponDatabase"), S.shared("Data/DimensionDatabase")
local Combat, Rarity, Rules, Fusion =
	S.shared("Util/CombatRules"), S.shared("Config/Rarity"), S.shared("Config/CaptureRules"), S.shared("Data/FusionDatabase")
local Quests, Shop, Events, Bosses =
	S.shared("Data/QuestDatabase"), S.shared("Data/ShopDatabase"), S.shared("Data/EventDatabase"), S.shared("Data/EncounterDatabase")
local San, Up, Progress, Variants =
	S.shared("Util/SanctuaryRules"), S.shared("Data/UpgradeDatabase"), S.shared("Data/ProgressDatabase"), S.shared("Config/Variants")
local function num(n: number): string
	local s = tostring(math.floor(n))
	repeat
		local k
		s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1,%2")
	until k == 0
	return s
end
local ORDER = { "credits", "shards", "tokens", "eventTokens" }
local NAME = { credits = "Credits", shards = "Shards", tokens = "Dimension Tokens", eventTokens = "Event Tokens" }
local function price(c: any): string
	local out = {}
	for _, k in ORDER do
		if c and c[k] and c[k] > 0 then table.insert(out, num(c[k]) .. " " .. NAME[k]) end
	end
	return #out > 0 and table.concat(out, " + ") or "free"
end
local out: { string } = {}
local function w(s: string) table.insert(out, s) end
local function save(name: string)
	fs.writeFile(name, table.concat(out, "\n") .. "\n")
	print(name, #out, "lines")
	out = {}
end

w("# Power database\n\nGenerated from the game data by `tools/docs.luau`; do not edit by hand.\n")
w(
	`{#Powers.list} powers. Every power has a Sanctuary income, one hunting ability, one rifle-socket effect and three Resonance Arena moves.\n`
)
w("| Rarity | Icon | Spawn weight | Stability (energy to capture) | Income per second | Powers |\n|---|---|---|---|---|---|")
for _, r in Rarity.list do
	local n = 0
	for _, p in Powers.list do
		if p.rarity == r.id then
			n += 1
		end
	end
	w(`| {r.id} | {r.icon} | {r.weight} | {r.stability} | {string.format("%.2f", r.value * San.PRODUCTION)} | {n} |`)
end
w("\nSpecial variations (chance per spawn): " .. (function()
	local l = {}
	for _, v in Variants.list do
		table.insert(l, `{v.id} 1/{math.floor(1 / v.chance + 0.5)}`)
	end
	return table.concat(l, ", ")
end)() .. ".\n")
for _, r in Rarity.list do
	w(`## {r.id}\n`)
	for _, p in Powers.list do
		if p.rarity == r.id then
			local home = {}
			for _, d in p.dims or {} do
				table.insert(home, Dims.byId[d].name)
			end
			local where = p.wild and table.concat(home, ", ") or "Fusion only"
			if p.wild and p.spawn.secret then
				where ..= " (after solving a secret)"
			end
			w(`### {p.name}\n`)
			w(`{p.family} · {where} · moves: {p.behavior} · capture rule: {Rules[p.capture] and Rules[p.capture].name or p.capture}\n`)
			w(`- **Ability, {p.ability.name}** ({p.ability.cooldown}s): {p.ability.text}`)
			w(`- **In a rifle:** {C.socketText(p)}`)
			for i = 1, 3 do
				local m = Combat.move(p.id, i)
				w(`- **Arena {({ "strike", "special", "ultimate" })[i]}, {m.name}:** {m.text}`)
			end
			w("")
		end
	end
end
w("## Fusion recipes\n\n| Result | Ingredients | Cost |\n|---|---|---|")
for _, x in Fusion.list do
	w(`| {Powers.byId[x.result].name} ({Powers.byId[x.result].rarity}) | {Powers.byId[x.a].name} + {Powers.byId[x.b].name} | {price(x)} |`)
end
save("POWER_DATABASE.md")

w("# Economy tables\n\nGenerated from the game data by `tools/docs.luau`; do not edit by hand. The reasoning is in ECONOMY.md.\n")
w(
	"## Rifles\n\n| Rifle | Price | Discoveries needed | Mode | Energy | Interval | Cell | Range | Trait |\n|---|---|---|---|---|---|---|---|---|"
)
for _, x in Weapons.list do
	w(
		`| {x.name} | {price({ credits = x.price, shards = x.shards })} | {x.need} | {x.mode} | {x.energy} | {x.interval}s | {x.cap} | {x.range} | {x.passive.text} |`
	)
end
w("\n## Workshop\n\nPrice of the next level, cheapest and dearest rifle.\n\n| Level | Spark Scout | Origin Resonator |\n|---|---|---|")
for l = 0, 4 do
	local a, b = Up.trackCost(Weapons.list[1], l)
	local c, d = Up.trackCost(Weapons.list[#Weapons.list], l)
	w(`| {l} to {l + 1} | {price({ credits = a, shards = b })} | {price({ credits = c, shards = d })} |`)
end
w("\n## Dimensions\n\n| Place | Price | Discoveries needed | Capture payout |\n|---|---|---|---|")
for _, d in Dims.list do
	w(`| {d.name} | {price({ credits = d.cost })} | {d.discoveries} | x{d.tier} |`)
end
w("\n## Sanctuary\n\n| Island level | Price | Pads |\n|---|---|---|\n| 1 | free | " .. San.pads(1) .. " |")
for i, c in San.expandCost do
	w(`| {i + 1} | {price(c)} | {San.pads(i + 1)} |`)
end
w(`\nAuto collector: {price(San.autoCost)}.`)
w("\n## Shops\n\n| Item | Kind | Price |\n|---|---|---|")
local items = {}
for _, i in Shop.byId do
	table.insert(items, i)
end
table.sort(items, function(a, b) return a.kind < b.kind or a.kind == b.kind and a.name < b.name end)
for _, i in items do
	w(`| {i.name} | {i.kind} | {i.cost and price(i.cost) or "earned, never sold"} |`)
end
w("\n## Atlas milestones\n\n| Discoveries | Reward |\n|---|---|")
for _, m in Progress.milestones do
	w(`| {m.at} | {price(m.reward)} |`)
end
w("\n## Quests\n\n| Quest | Category | From | Reward |\n|---|---|---|---|")
for _, q in Quests.list do
	w(`| {q.name} | {q.category} | {q.giver} | {price(q.reward)} |`)
end
w("\n## World events and great entities\n\n| Name | Kind |\n|---|---|")
for _, e in Events.list do
	w(`| {e.name} | World event |`)
end
for _, e in Bosses.list do
	w(`| {e.name} ({Dims.byId[e.dim].name}) | Co-op encounter, {price(e.reward)} |`)
end
save("docs/ECONOMY_TABLES.md")
