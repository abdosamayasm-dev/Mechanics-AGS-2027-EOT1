-- Prints and checks the real spawn odds of every place, using the server's own roll.
local process = require("@lune/process")
local S = require("../tools/sim")
local T = require("./lib/t")
local E = S.E
T.suite("odds")
S.boot(process.args[1])
S.serverBoot()
local Spawn, Dims, Rarity, Powers =
	S.service("SpawnService"), S.shared("Data/DimensionDatabase"), S.shared("Config/Rarity"), S.shared("Data/Powers")
for _, x in Dims.list do
	if #x.zones > 0 then
		local count, value, N = {}, 0, 40000
		E.run(E.server, function()
			for _ = 1, N do
				local p = Spawn.roll(x.id, 1)
				count[p.rarity] = (count[p.rarity] or 0) + 1
				value += Rarity.byId[p.rarity].value
			end
			return true
		end)
		local s = {}
		for _, r in Rarity.list do
			if count[r.id] then table.insert(s, string.format("%s %.2f%%", r.id, count[r.id] / N * 100)) end
		end
		T.note(string.format("%-8s average value %5d x%s  %s", x.id, value / N, x.tier, table.concat(s, ", ")))
		T.ok((count.Origin or 0) / N < 0.01, "Origin powers stay rare in " .. x.id, count.Origin)
		T.ok((count.Celestial or 0) / N < 0.03, "Celestial powers stay rare in " .. x.id, count.Celestial)
	end
end
T.finish(E)
