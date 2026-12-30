local process = require("@lune/process")
local S = require("../tools/sim")
local E = S.E
S.boot(process.args[1]) S.serverBoot()
local fx = require("./fixture")
local h = S.join("Ana", { client = true })
local real = os.clock
local function t(n, f) local a = real() f() print(n, string.format("%.2f", real() - a)) end
t("rich", function() fx.rich(S, h) end)
t("nexus 1s", function() E.step(1) end)
t("travel", function() h.call("Travel", "Meadows") end)
t("hunt 1s", function() E.step(1) end)
-- cost of each frame listener
local names = {}
for n, c in h.C do if type(c) == "table" and type(rawget(c, "step")) == "function" then table.insert(names, n) end end
for _, n in names do t("  20x " .. n, function() for _ = 1, 20 do E.run(h.ctx, function() h.C[n].step(0.05) return true end) end end) end
t("20x pollTags", function() for _ = 1, 4 do E.step(0.26) end end)
t("20x poll", function() for _ = 1, 20 do E.poll() end end)
